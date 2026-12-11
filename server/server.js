#!/usr/bin/env node
/**
 * HarmonyDaily AI 代理服务
 * ------------------------------------------------------------------
 * 职责：把大模型 API Key 留在服务端，客户端（鸿蒙 App）只请求本服务，
 *       不接触任何密钥。对应方案书 P1「自建服务端代理」与 AI 降级链第一级。
 *
 * 特性：零第三方依赖（Node 原生 http/https），可直接部署到百度智能云
 *       轻量应用服务器；支持真实大模型（OpenAI 兼容接口）与 Mock 演示模式。
 *
 * 路由：GET  /health          —— 健康检查 / 配置状态
 *       POST /api/ai/chat     —— AI 问答，body: { "question": "..." }
 *       POST /api/ai/sentiment —— 百度 NLP 情感倾向分析，body: { "text": "..." }
 *
 * 配置：见 .env.example（复制为 .env 后填写）
 */
'use strict';

const http = require('http');
const https = require('https');
const fs = require('fs');
const path = require('path');

/* ---------------------- 轻量 .env 读取（零依赖） ---------------------- */
function loadEnv() {
  const file = path.join(__dirname, '.env');
  if (!fs.existsSync(file)) {
    return;
  }
  const text = fs.readFileSync(file, 'utf8');
  for (const line of text.split(/\r?\n/)) {
    const trimmed = line.trim();
    if (!trimmed || trimmed.startsWith('#')) {
      continue;
    }
    const eq = trimmed.indexOf('=');
    if (eq < 0) {
      continue;
    }
    const key = trimmed.slice(0, eq).trim();
    let value = trimmed.slice(eq + 1).trim();
    if ((value.startsWith('"') && value.endsWith('"')) ||
        (value.startsWith("'") && value.endsWith("'"))) {
      value = value.slice(1, -1);
    }
    if (!(key in process.env)) {
      process.env[key] = value;
    }
  }
}
loadEnv();

/* ------------------------------ 配置 ------------------------------ */
const PORT = parseInt(process.env.PORT || '8080', 10);
const LLM_BASE_URL = (process.env.LLM_BASE_URL || 'https://api.deepseek.com/v1').replace(/\/+$/, '');
const LLM_API_KEY = process.env.LLM_API_KEY || '';
const LLM_MODEL = process.env.LLM_MODEL || 'deepseek-chat';
const LLM_MOCK = process.env.LLM_MOCK === 'true';
const UPSTREAM_TIMEOUT_MS = parseInt(process.env.UPSTREAM_TIMEOUT_MS || '15000', 10);
const MAX_BODY_BYTES = 1024 * 1024; // 1 MB

// 百度智能云 NLP（情感倾向分析）
const BAIDU_API_KEY = process.env.BAIDU_API_KEY || '';
const BAIDU_SECRET_KEY = process.env.BAIDU_SECRET_KEY || '';
const baiduNlp = require('./baidu-nlp');

const SYSTEM_PROMPT =
  '你是 HarmonyDaily 应用内的智能助手，面向在校学生。回答学习、生活、科技相关问题，' +
  '语言简洁友好，控制在 200 字以内；不确定时如实说明，不编造事实。';

function log(level, message) {
  console.log(`[${new Date().toISOString()}] [${level}] ${message}`);
}

/* ---------------------------- 工具函数 ---------------------------- */
function sendJson(res, status, payload) {
  const body = JSON.stringify(payload);
  res.writeHead(status, {
    'Content-Type': 'application/json; charset=utf-8',
    'Content-Length': Buffer.byteLength(body),
    'Access-Control-Allow-Origin': '*'
  });
  res.end(body);
}

function readBody(req) {
  return new Promise((resolve, reject) => {
    const chunks = [];
    let size = 0;
    req.on('data', (chunk) => {
      size += chunk.length;
      if (size > MAX_BODY_BYTES) {
        reject(new Error('请求体超过 1MB 限制'));
        req.destroy();
        return;
      }
      chunks.push(chunk);
    });
    req.on('end', () => resolve(Buffer.concat(chunks).toString('utf8')));
    req.on('error', reject);
  });
}

/** Mock 模式：无需真实 Key 即可演示完整「在线代理」链路 */
function mockAnswer(question) {
  const q = question.toLowerCase();
  if (q.includes('你好') || q.includes('hi') || q.includes('hello')) {
    return '你好！我是 HarmonyDaily 智能助手（服务端 Mock 模式），可以回答学习、生活与科技相关的问题。';
  }
  if (q.includes('arkts')) {
    return 'ArkTS 是鸿蒙原生应用开发语言，基于 TypeScript 扩展，支持声明式 UI 与状态管理。本应用就用它开发。';
  }
  if (q.includes('收藏')) {
    return '在内容详情页点击底部「收藏」按钮即可加入收藏，数据通过 Preferences 本地持久化保存。';
  }
  if (q.includes('服务器') || q.includes('代理')) {
    return '本应用的服务端代理部署在百度智能云，大模型密钥只保存在服务端，客户端不接触密钥。';
  }
  return '这是服务端 Mock 回答：「' + question + '」。配置真实大模型 Key 后即可获得智能回答；未配置时客户端会自动降级到本地 FAQ。';
}

/** Mock 情感分析：无百度 Key 时按关键词模拟，保证链路可演示 */
function mockSentiment(text) {
  const positive = ['好', '喜欢', '开心', '愉快', '棒', '赞', '美好', '高兴', '优秀'];
  const negative = ['差', '难过', '失望', '讨厌', '糟糕', '差劲', '伤心', '垃圾', '烦'];
  let score = 0;
  for (const w of positive) { if (text.includes(w)) { score += 1; } }
  for (const w of negative) { if (text.includes(w)) { score -= 1; } }
  const sentiment = score > 0 ? 2 : (score < 0 ? 0 : 1);
  const label = sentiment === 2 ? '正面' : (sentiment === 0 ? '负面' : '中性');
  return {
    sentiment: sentiment,
    label: label,
    confidence: 0.8,
    positiveProb: 0,
    negativeProb: 0,
    source: 'Mock 规则匹配'
  };
}

/** 调用 OpenAI 兼容的大模型 chat/completions 接口 */
function callLLM(question) {
  return new Promise((resolve, reject) => {
    if (!LLM_API_KEY) {
      reject(new Error('服务端未配置 LLM_API_KEY'));
      return;
    }
    const payload = JSON.stringify({
      model: LLM_MODEL,
      messages: [
        { role: 'system', content: SYSTEM_PROMPT },
        { role: 'user', content: question }
      ],
      stream: false,
      temperature: 0.7,
      max_tokens: 512
    });
    let target;
    try {
      target = new URL(`${LLM_BASE_URL}/chat/completions`);
    } catch (e) {
      reject(new Error('LLM_BASE_URL 配置非法: ' + e.message));
      return;
    }
    const transport = target.protocol === 'https:' ? https : http;
    const req = transport.request({
      hostname: target.hostname,
      port: target.port || (target.protocol === 'https:' ? 443 : 80),
      path: target.pathname + target.search,
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'Authorization': `Bearer ${LLM_API_KEY}`,
        'Content-Length': Buffer.byteLength(payload)
      },
      timeout: UPSTREAM_TIMEOUT_MS
    }, (upstream) => {
      let data = '';
      upstream.setEncoding('utf8');
      upstream.on('data', (chunk) => {
        data += chunk;
      });
      upstream.on('end', () => {
        try {
          if (upstream.statusCode < 200 || upstream.statusCode >= 300) {
            reject(new Error(`上游返回 ${upstream.statusCode}: ${data.slice(0, 200)}`));
            return;
          }
          const json = JSON.parse(data);
          const answer = json.choices && json.choices[0] &&
            json.choices[0].message && json.choices[0].message.content;
          if (!answer) {
            reject(new Error('上游响应缺少 choices[0].message.content'));
            return;
          }
          resolve(String(answer).trim());
        } catch (e) {
          reject(new Error('解析上游响应失败: ' + e.message));
        }
      });
    });
    req.on('timeout', () => {
      req.destroy(new Error('上游请求超时'));
    });
    req.on('error', (e) => {
      reject(new Error('上游请求失败: ' + e.message));
    });
    req.write(payload);
    req.end();
  });
}

/* ------------------------------ 路由 ------------------------------ */
const server = http.createServer(async (req, res) => {
  const start = Date.now();

  // CORS 预检（鸿蒙客户端跨域请求）
  if (req.method === 'OPTIONS') {
    res.writeHead(204, {
      'Access-Control-Allow-Origin': '*',
      'Access-Control-Allow-Methods': 'GET, POST, OPTIONS',
      'Access-Control-Allow-Headers': 'Content-Type'
    });
    res.end();
    return;
  }

  // 健康检查
  if (req.method === 'GET' && req.url === '/health') {
    sendJson(res, 200, {
      status: 'ok',
      service: 'harmonydaily-ai-proxy',
      mode: LLM_MOCK ? 'mock' : 'llm',
      model: LLM_MODEL,
      configured: LLM_MOCK || LLM_API_KEY.length > 0,
      baiduNlpConfigured: BAIDU_API_KEY.length > 0 && BAIDU_SECRET_KEY.length > 0,
      uptimeSeconds: Math.round(process.uptime())
    });
    return;
  }

  // AI 问答
  if (req.method === 'POST' && req.url === '/api/ai/chat') {
    try {
      const raw = await readBody(req);
      let body;
      try {
        body = JSON.parse(raw);
      } catch (e) {
        sendJson(res, 400, { error: '请求体不是合法 JSON' });
        return;
      }
      const question = typeof body.question === 'string' ? body.question.trim() : '';
      if (question.length === 0) {
        sendJson(res, 400, { error: 'question 不能为空' });
        return;
      }
      if (question.length > 1000) {
        sendJson(res, 400, { error: 'question 不能超过 1000 字' });
        return;
      }

      let answer;
      let source;
      if (LLM_MOCK) {
        answer = mockAnswer(question);
        source = '服务端 Mock 模式';
      } else {
        answer = await callLLM(question);
        source = `${LLM_MODEL}（服务端代理）`;
      }
      sendJson(res, 200, { answer: answer, source: source });
      log('INFO', `chat ok (${Date.now() - start}ms): ${question.slice(0, 40)}`);
    } catch (e) {
      log('ERROR', `chat fail: ${e.message}`);
      sendJson(res, 502, { error: e.message, answer: '', source: '服务端异常' });
    }
    return;
  }

  // 百度 NLP 情感倾向分析
  if (req.method === 'POST' && req.url === '/api/ai/sentiment') {
    try {
      const raw = await readBody(req);
      let body;
      try {
        body = JSON.parse(raw);
      } catch (e) {
        sendJson(res, 400, { error: '请求体不是合法 JSON' });
        return;
      }
      const text = typeof body.text === 'string' ? body.text.trim() : '';
      if (text.length === 0) {
        sendJson(res, 400, { error: 'text 不能为空' });
        return;
      }
      if (text.length > 500) {
        sendJson(res, 400, { error: 'text 不能超过 500 字' });
        return;
      }

      let result;
      let source;
      if (BAIDU_API_KEY && BAIDU_SECRET_KEY) {
        result = await baiduNlp.analyzeSentiment(text, BAIDU_API_KEY, BAIDU_SECRET_KEY);
        source = '百度智能云 NLP';
      } else {
        result = mockSentiment(text);
        source = result.source;
      }
      sendJson(res, 200, {
        text: text,
        sentiment: result.sentiment,
        label: result.label,
        confidence: result.confidence,
        positiveProb: result.positiveProb,
        negativeProb: result.negativeProb,
        source: source
      });
      log('INFO', `sentiment ok (${Date.now() - start}ms): ${result.label} - ${text.slice(0, 30)}`);
    } catch (e) {
      log('ERROR', `sentiment fail: ${e.message}`);
      sendJson(res, 502, { error: e.message, label: '', source: '服务端异常' });
    }
    return;
  }

  sendJson(res, 404, {
    error: 'Not Found',
    hint: 'GET /health  |  POST /api/ai/chat  |  POST /api/ai/sentiment'
  });
});

server.listen(PORT, '0.0.0.0', () => {
  log('INFO', `AI proxy listening on 0.0.0.0:${PORT}`);
  log('INFO', `mode=${LLM_MOCK ? 'MOCK' : 'LLM'} model=${LLM_MODEL} base=${LLM_BASE_URL}`);
  if (!LLM_MOCK && !LLM_API_KEY) {
    log('WARN', 'LLM_API_KEY 未配置：/api/ai/chat 将返回 502，客户端会自动降级到本地 FAQ');
  }
  if (BAIDU_API_KEY && BAIDU_SECRET_KEY) {
    log('INFO', '百度 NLP 已配置：/api/ai/sentiment 走真实情感分析');
  } else {
    log('WARN', '百度 NLP 未配置：/api/ai/sentiment 走 Mock 规则匹配');
  }
});
