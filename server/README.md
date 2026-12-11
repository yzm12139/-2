# HarmonyDaily AI 代理服务

零第三方依赖的 Node.js 服务。作用：**把大模型 API Key 留在服务端**，鸿蒙客户端只请求本服务，不接触任何密钥。对应方案书中的 P1「自建服务端代理」与 AI 能力降级链第一级。

## 1. 目录与接口

```
server/
├── server.js        # 服务主体（零依赖）
├── baidu-nlp.js     # 百度 NLP 客户端（情感分析 + token 缓存 + QPS 节流）
├── package.json     # 启动与测试脚本
├── .env.example     # 配置样例
├── .env             # 实际配置（含密钥，不入库）
└── test-server.js   # 自测脚本
```

| 方法 | 路径 | 说明 | 请求体 | 响应 |
|---|---|---|---|---|
| GET | `/health` | 健康检查 / 配置状态 | — | `{status, mode, model, configured, baiduNlpConfigured}` |
| POST | `/api/ai/chat` | AI 问答 | `{"question":"..."}` | `{answer, source}` |
| POST | `/api/ai/sentiment` | **百度情感倾向分析** | `{"text":"..."}` | `{label, sentiment, confidence, source}` |

情感分析响应示例：

```json
{
  "text": "今天天气真好，心情特别愉快！",
  "sentiment": 2,
  "label": "正面",
  "confidence": 0.99971,
  "source": "百度智能云 NLP"
}
```

> `sentiment` 取值：0=负面、1=中性、2=正面。`confidence` 为置信度（0~1）。
> 未配置百度 Key 时自动走 Mock 规则匹配，`source` 为 `Mock 规则匹配`，链路仍可演示。

## 2. 本地运行

需要 Node.js 16 及以上。

```bash
cd server
cp .env.example .env
# 编辑 .env：演示可设 LLM_MOCK=true；正式使用填真实 Key 并设 LLM_MOCK=false
npm start
# 另开终端验证
curl http://localhost:8080/health
curl -X POST http://localhost:8080/api/ai/chat \
  -H "Content-Type: application/json" -d '{"question":"ArkTS 是什么"}'
```

自测（无需真实 Key）：

```bash
npm test
```

## 3. 部署到百度智能云轻量应用服务器

1. 在百度智能云领取新用户免费试用服务器（常见 1 核 2GB / 1 个月，具体以官网当前页面为准），系统选 Ubuntu/CentOS 均可。
2. 安装 Node.js 16+：`curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash - && sudo apt install -y nodejs`（Ubuntu 示例）。
3. 把整个 `server/` 目录上传到服务器，例如 `/opt/harmonydaily-server`。
4. 进入目录执行 `cp .env.example .env` 并编辑：填入百度 `BAIDU_API_KEY` / `BAIDU_SECRET_KEY`（情感分析用），大模型按需填 `LLM_API_KEY` 并设 `LLM_MOCK=false`。
5. 在云控制台**安全组放行 8080 端口**（TCP），否则客户端连不上。
6. 后台常驻运行（二选一）：
   - 简单方式：`sudo apt install -y pm2 && pm2 start server.js --name harmonydaily-ai && pm2 save`
   - 系统服务方式：新建 `/etc/systemd/system/harmonydaily-ai.service`，`ExecStart=/usr/bin/node /opt/harmonydaily-server/server.js`，然后 `systemctl enable --now harmonydaily-ai`。
7. 验证：`curl http://<公网IP>:8080/health` 返回 `status: ok`。
8. 回到鸿蒙工程，把 `entry/src/main/ets/common/Constants.ets` 中的 `AI_PROXY_URL` 改成：
   `'http://<公网IP>:8080/api/ai/chat'`（问答）
   情感分析另用 `SENTIMENT_URL`：`'http://<公网IP>:8080/api/ai/sentiment'`

9. 百度 NLP 配置说明：在百度智能云控制台创建应用，勾选「情感倾向分析」免费接口，创建应用后得到 API Key / Secret Key，填入 `.env`。服务端内置 token 缓存（约 30 天）与 600ms 请求节流，规避免费版 QPS 限流。

> 课程一次性交付：免费服务器仅用于演示。到期后把 `AI_PROXY_URL` / `SENTIMENT_URL` 留空即可，客户端会自动降级到本地 FAQ 与本地规则，P0 功能不受影响。

## 4. 安全与边界

- `.env` 含密钥，已写入根 `.gitignore`，**不要提交**；如误提交，立即在模型平台吊销并重建 Key。
- 当前 CORS 为 `*` 便于课程演示；若用于公网正式服务，应改为白名单 Origin 并加访问令牌。
- 请求体上限 1MB、`question` 上限 1000 字、上游超时 15 秒，防止异常请求拖垮服务。
- 服务端返回 502/超时时，客户端 `ApiService.askAI` 自动走本地 FAQ，演示链路不中断。
