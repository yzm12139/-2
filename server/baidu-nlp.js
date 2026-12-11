#!/usr/bin/env node
/**
 * 百度智能云 NLP 客户端（零第三方依赖，Node 原生 https）
 * ------------------------------------------------------------------
 * 当前接入：情感倾向分析 sentiment_classify
 *   - 官方文档：https://ai.baidu.com/ai-doc/NLP/zk523dylb
 *   - token 接口：GET https://aip.baidubce.com/oauth/2.0/token
 *   - 分析接口：POST https://aip.baidubce.com/rpc/2.0/nlp/v1/sentiment_classify
 *
 * 密钥只在服务端使用，经 .env 读取，绝不下发到客户端。
 * access_token 有效期约 30 天，本模块在内存中缓存，过期前自动刷新。
 */
'use strict';

const https = require('https');

let cachedToken = '';
let tokenExpireAt = 0;

// 百度免费版 NLP 有 QPS 限制（约 2 次/秒），用串行队列 + 最小间隔节流
let callChain = Promise.resolve();
let lastCallAt = 0;
const MIN_INTERVAL_MS = 600;

function throttle(task) {
  const run = async () => {
    const wait = Math.max(MIN_INTERVAL_MS - (Date.now() - lastCallAt), 0);
    if (wait > 0) {
      await new Promise((resolve) => setTimeout(resolve, wait));
    }
    lastCallAt = Date.now();
    return task();
  };
  const result = callChain.then(run, run);
  callChain = result.catch(() => {});
  return result;
}

/** 原生 https JSON 请求 */
function httpsJson(url, method, body) {
  return new Promise((resolve, reject) => {
    let target;
    try {
      target = new URL(url);
    } catch (e) {
      reject(new Error('URL 非法: ' + e.message));
      return;
    }
    const payload = body ? JSON.stringify(body) : null;
    const headers = { 'Content-Type': 'application/json' };
    if (payload) {
      headers['Content-Length'] = Buffer.byteLength(payload);
    }
    const req = https.request({
      hostname: target.hostname,
      path: target.pathname + target.search,
      method: method,
      headers: headers,
      timeout: 15000
    }, (res) => {
      let data = '';
      res.setEncoding('utf8');
      res.on('data', (chunk) => { data += chunk; });
      res.on('end', () => {
        try {
          resolve(JSON.parse(data));
        } catch (e) {
          reject(new Error('解析百度响应失败: ' + data.slice(0, 200)));
        }
      });
    });
    req.on('timeout', () => req.destroy(new Error('百度请求超时')));
    req.on('error', reject);
    if (payload) {
      req.write(payload);
    }
    req.end();
  });
}

/** 获取（并缓存）access_token */
async function getAccessToken(apiKey, secretKey) {
  const now = Date.now();
  if (cachedToken && now < tokenExpireAt) {
    return cachedToken;
  }
  if (!apiKey || !secretKey) {
    throw new Error('服务端未配置 BAIDU_API_KEY / BAIDU_SECRET_KEY');
  }
  const url = 'https://aip.baidubce.com/oauth/2.0/token' +
    '?grant_type=client_credentials' +
    '&client_id=' + encodeURIComponent(apiKey) +
    '&client_secret=' + encodeURIComponent(secretKey);
  const json = await httpsJson(url, 'GET', null);
  if (!json.access_token) {
    throw new Error('获取 access_token 失败: ' +
      (json.error_description || json.error || '未知错误'));
  }
  cachedToken = json.access_token;
  const expires = parseInt(json.expires_in || '2592000', 10);
  tokenExpireAt = now + Math.max(expires - 3600, 60) * 1000; // 提前 1 小时刷新
  return cachedToken;
}

/**
 * 情感倾向分析
 * @returns {{sentiment:number, label:string, confidence:number,
 *            positiveProb:number, negativeProb:number}}
 *          sentiment: 0=负面 1=中性 2=正面
 */
async function analyzeSentiment(text, apiKey, secretKey) {
  return throttle(async () => {
    const token = await getAccessToken(apiKey, secretKey);
    const url = 'https://aip.baidubce.com/rpc/2.0/nlp/v1/sentiment_classify' +
      '?charset=UTF-8&access_token=' + encodeURIComponent(token);
    const json = await httpsJson(url, 'POST', { text: text });
    if (json.error_code) {
      throw new Error(`百度 NLP 错误 ${json.error_code}: ${json.error_msg || ''}`);
    }
    const item = json.items && json.items[0];
    if (!item) {
      throw new Error('百度 NLP 响应缺少 items');
    }
    const label = item.sentiment === 2 ? '正面' : (item.sentiment === 0 ? '负面' : '中性');
    return {
      sentiment: item.sentiment,
      label: label,
      confidence: item.confidence,
      positiveProb: item.positive_prob,
      negativeProb: item.negative_prob
    };
  });
}

module.exports = { analyzeSentiment, getAccessToken };
