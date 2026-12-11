/**
 * 全局常量与接口地址集中管理
 * 设计原则：接口地址不散落在页面中，便于调试与在报告"接口设计"章节引用
 */
export class Constants {
  // 网络参数
  static readonly CONNECT_TIMEOUT: number = 10000;   // 连接超时 10s
  static readonly READ_TIMEOUT: number = 10000;      // 读取超时 10s
  static readonly MAX_RETRY: number = 2;             // 最多重试 2 次

  // 公开接口（免密钥）
  static readonly WEATHER_API: string = 'https://api.open-meteo.com/v1/forecast?latitude=23.13&longitude=113.26&current=temperature_2m,weather_code&daily=temperature_2m_max,temperature_2m_min&timezone=Asia%2FShanghai';
  static readonly QUOTE_API: string = 'https://v1.hitokoto.cn/?c=d&encode=json';

  // 自建服务端代理地址（百度智能云部署后填入，留空则走本地 Mock）
  // 例：'http://YOUR_SERVER_IP:8080/api/ai/chat'
  static readonly AI_PROXY_URL: string = '';

  // 百度 NLP 情感分析代理地址（部署后填入，留空则走本地规则匹配）
  // 服务端已内置百度 Key、token 缓存与 QPS 节流；客户端不接触任何密钥
  // 例：'http://YOUR_SERVER_IP:8080/api/ai/sentiment'
  static readonly SENTIMENT_URL: string = '';

  // Preferences 存储键
  static readonly PREF_NAME: string = 'harmony_daily_pref';
  static readonly KEY_FAVORITES: string = 'favorites';
  static readonly KEY_CACHE_WEATHER: string = 'cache_weather';
  static readonly KEY_CACHE_QUOTE: string = 'cache_quote';
  static readonly KEY_OFFLINE_MODE: string = 'offline_mode';
}
