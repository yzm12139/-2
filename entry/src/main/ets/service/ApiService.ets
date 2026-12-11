import { HttpUtil } from './HttpUtil';
import { MockData } from './MockData';
import { Constants } from '../common/Constants';
import { Logger } from '../common/Logger';
import { WeatherInfo, QuoteInfo, ContentItem, weatherCodeToText, ChatMessage, SentimentResult } from '../model/Models';

/**
 * 服务层：统一封装业务接口 + 降级链
 * 视图层只调用本类，不直接碰 HttpUtil
 */
export class ApiService {
  /**
   * 天气：在线失败 → 缓存 → Mock（此处简化为直接 Mock）
   */
  static async getWeather(): Promise<WeatherInfo> {
    try {
      const raw = await HttpUtil.get(Constants.WEATHER_API);
      const json: Record<string, object> = JSON.parse(raw) as Record<string, object>;
      const current = json['current'] as Record<string, number>;
      const daily = json['daily'] as Record<string, number[]>;
      return {
        temperature: current['temperature_2m'],
        weatherCode: current['weather_code'],
        weatherText: weatherCodeToText(current['weather_code']),
        maxTemp: daily['temperature_2m_max'][0],
        minTemp: daily['temperature_2m_min'][0],
        updateTime: new Date().toLocaleTimeString()
      };
    } catch (e) {
      Logger.warn('getWeather fallback to Mock');
      return MockData.weather;
    }
  }

  /**
   * 一言：在线失败 → Mock
   */
  static async getQuote(): Promise<QuoteInfo> {
    try {
      const raw = await HttpUtil.get(Constants.QUOTE_API);
      const json: Record<string, string> = JSON.parse(raw) as Record<string, string>;
      return {
        text: json['hitokoto'] ?? MockData.quote.text,
        author: json['from_who'] ?? '佚名',
        source: json['from'] ?? '一言'
      };
    } catch (e) {
      Logger.warn('getQuote fallback to Mock');
      return MockData.quote;
    }
  }

  /**
   * 内容列表：本期内置数据，预留接口位置
   */
  static async getContents(category?: string): Promise<ContentItem[]> {
    if (!category || category === '全部') {
      return MockData.contents;
    }
    return MockData.contents.filter((item: ContentItem) => item.category === category);
  }

  /**
   * 情感分析降级链：在线代理（百度 NLP）→ 本地关键词规则
   * 密钥保留在服务端，客户端仅传文本；无服务端时自动走本地规则
   */
  static async analyzeSentiment(text: string): Promise<SentimentResult> {
    if (Constants.SENTIMENT_URL.length > 0) {
      try {
        const body = JSON.stringify({ text: text });
        const raw = await HttpUtil.post(Constants.SENTIMENT_URL, body);
        const json: Record<string, object> = JSON.parse(raw) as Record<string, object>;
        return {
          label: String(json['label'] ?? '中性'),
          confidence: Number(json['confidence'] ?? 0),
          source: String(json['source'] ?? '服务端')
        };
      } catch (e) {
        Logger.warn('sentiment proxy failed, fallback to local rule');
      }
    }
    // 本地关键词规则降级
    const positive = ['好', '喜欢', '开心', '愉快', '棒', '赞', '美好', '高兴', '温暖', '希望'];
    const negative = ['差', '难过', '失望', '讨厌', '糟糕', '伤心', '孤独', '遗憾', '痛苦'];
    let score = 0;
    for (const w of positive) {
      if (text.includes(w)) {
        score += 1;
      }
    }
    for (const w of negative) {
      if (text.includes(w)) {
        score -= 1;
      }
    }
    const label = score > 0 ? '正面' : (score < 0 ? '负面' : '中性');
    return { label: label, confidence: 0.75, source: '本地规则' };
  }

  /**
   * AI 问答降级链：在线代理 → 本地 FAQ → 兜底提示
   * 对应方案书"AI 能力降级链"
   */
  static async askAI(question: string): Promise<ChatMessage> {
    // 1) 配置了服务端代理则走在线
    if (Constants.AI_PROXY_URL.length > 0) {
      try {
        const body = JSON.stringify({ question: question });
        const raw = await HttpUtil.post(Constants.AI_PROXY_URL, body);
        const json: Record<string, string> = JSON.parse(raw) as Record<string, string>;
        return {
          id: `${Date.now()}`,
          role: 'assistant',
          content: json['answer'] ?? '暂时无法回答',
          source: json['source'] ?? 'AI 生成，请核实'
        };
      } catch (e) {
        Logger.warn('AI proxy failed, fallback to FAQ');
      }
    }
    // 2) 本地 FAQ 匹配
    const faqAnswer = MockData.matchFaq(question);
    if (faqAnswer) {
      return {
        id: `${Date.now()}`,
        role: 'assistant',
        content: faqAnswer,
        source: '本地知识库'
      };
    }
    // 3) 兜底
    return {
      id: `${Date.now()}`,
      role: 'assistant',
      content: '这个问题我暂时无法回答，你可以试试问我"ArkTS 是什么"或"如何收藏内容"，也可以浏览首页的精选内容。',
      source: '兜底提示'
    };
  }
}
