#!/usr/bin/env node
/**
 * 代理服务自测：以 Mock 模式启动服务，验证健康检查、问答、参数校验三个端点。
 * 运行：cd server && npm test   （不需要真实 API Key）
 */
'use strict';

const { spawn } = require('child_process');
const http = require('http');
const assert = require('assert');

const PORT = 18080;
const child = spawn(process.execPath, ['server.js'], {
  cwd: __dirname,
  env: Object.assign({}, process.env, {
    PORT: String(PORT),
    LLM_MOCK: 'true',
    LLM_API_KEY: ''
  }),
  stdio: 'ignore'
});

function request(method, route, body) {
  return new Promise((resolve, reject) => {
    const data = body ? JSON.stringify(body) : null;
    const headers = data
      ? { 'Content-Type': 'application/json', 'Content-Length': Buffer.byteLength(data) }
      : {};
    const req = http.request({
      hostname: '127.0.0.1',
      port: PORT,
      path: route,
      method: method,
      headers: headers
    }, (res) => {
      let raw = '';
      res.setEncoding('utf8');
      res.on('data', (chunk) => {
        raw += chunk;
      });
      res.on('end', () => {
        try {
          resolve({ status: res.statusCode, body: raw ? JSON.parse(raw) : {} });
        } catch (e) {
          reject(new Error('响应不是合法 JSON: ' + raw));
        }
      });
    });
    req.on('error', reject);
    if (data) {
      req.write(data);
    }
    req.end();
  });
}

(async () => {
  try {
    await new Promise((resolve) => setTimeout(resolve, 600));

    const health = await request('GET', '/health');
    assert.strictEqual(health.status, 200, '/health 应返回 200');
    assert.strictEqual(health.body.status, 'ok', '/health status 应为 ok');
    console.log('PASS  GET  /health -> 200, status=ok, mode=' + health.body.mode);

    const chat = await request('POST', '/api/ai/chat', { question: 'ArkTS 是什么' });
    assert.strictEqual(chat.status, 200, '/api/ai/chat 应返回 200');
    assert.ok(chat.body.answer && chat.body.answer.length > 0, 'answer 不应为空');
    console.log('PASS  POST /api/ai/chat -> 200, answer="' + chat.body.answer.slice(0, 30) + '..."');

    const invalid = await request('POST', '/api/ai/chat', { question: '' });
    assert.strictEqual(invalid.status, 400, '空问题应返回 400');
    console.log('PASS  POST /api/ai/chat (空问题) -> 400');

    const senti = await request('POST', '/api/ai/sentiment', { text: '今天天气真好，非常开心！' });
    assert.strictEqual(senti.status, 200, '/api/ai/sentiment 应返回 200');
    assert.ok(['正面', '负面', '中性'].indexOf(senti.body.label) >= 0, 'label 应为三类之一');
    console.log('PASS  POST /api/ai/sentiment -> 200, label=' + senti.body.label + ', source=' + senti.body.source);

    const sentiInvalid = await request('POST', '/api/ai/sentiment', { text: '' });
    assert.strictEqual(sentiInvalid.status, 400, '空文本应返回 400');
    console.log('PASS  POST /api/ai/sentiment (空文本) -> 400');

    console.log('ALL TESTS PASSED');
  } catch (e) {
    console.error('TEST FAILED: ' + e.message);
    process.exitCode = 1;
  } finally {
    child.kill();
  }
})();
