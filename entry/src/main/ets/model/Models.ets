/**
 * 数据模型集中定义
 * 采用接口与转换函数，隔离"接口原始 JSON"与"UI 直接使用的数据"
 */

// ---------- 天气 ----------
export interface WeatherInfo {
  temperature: number;
  weatherCode: number;
  weatherText: string;
  maxTemp: number;
  minTemp: number;
  updateTime: string;
}

// WMO 天气码 → 中文文案映射
export function weatherCodeToText(code: number): string {
  if (code === 0) {
    return '晴';
  } else if (code === 1 || code === 2) {
    return '多云';
  } else if (code === 3) {
    return '阴';
  } else if (code >= 45 && code <= 48) {
    return '雾';
  } else if (code >= 51 && code <= 67) {
    return '雨';
  } else if (code >= 71 && code <= 77) {
    return '雪';
  } else if (code >= 80 && code <= 82) {
    return '阵雨';
  } else if (code >= 95) {
    return '雷阵雨';
  }
  return '未知';
}

// ---------- 一言 ----------
export interface QuoteInfo {
  text: string;
  author: string;
  source: string;
}

// ---------- 情感分析（百度 NLP）----------
export interface SentimentResult {
  label: string;       // 正面 / 负面 / 中性
  confidence: number;  // 置信度 0~1
  source: string;      // 来源：百度智能云 NLP / Mock 规则匹配 / 本地规则
}

// ---------- 内容条目 ----------
export interface ContentItem {
  id: string;
  category: string;
  title: string;
  summary: string;
  cover: string;       // 封面占位色或图片名
  readMinutes: number;
}

// ---------- AI 问答 ----------
export interface ChatMessage {
  id: string;
  role: 'user' | 'assistant';
  content: string;
  source?: string;     // 来源标注
  answering?: boolean; // 生成中标记
}
