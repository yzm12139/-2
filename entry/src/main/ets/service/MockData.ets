import { WeatherInfo, QuoteInfo, ContentItem } from '../model/Models';

/**
 * 内置兜底数据：断网 / 接口失败 / 无 Key 时使用
 * 保证演示永不中断（P0 要求）
 */
export class MockData {
  static readonly weather: WeatherInfo = {
    temperature: 26,
    weatherCode: 1,
    weatherText: '多云',
    maxTemp: 29,
    minTemp: 22,
    updateTime: '本地示例'
  };

  static readonly quote: QuoteInfo = {
    text: '生活的意义，在于不断地向前。',
    author: '佚名',
    source: '本地示例'
  };

  static readonly contents: ContentItem[] = [
    {
      id: 'c1',
      category: '学习',
      title: '如何高效学习 ArkTS',
      summary: '从声明式 UI 到状态管理，梳理鸿蒙开发的核心思维与常见误区。',
      cover: '#14456E',
      readMinutes: 5
    },
    {
      id: 'c2',
      category: '生活',
      title: '一周健康作息建议',
      summary: '从睡眠、饮食到运动，给出可执行的日常节奏调整方案。',
      cover: '#0E7C86',
      readMinutes: 4
    },
    {
      id: 'c3',
      category: '科技',
      title: 'AI 助手是如何工作的',
      summary: '用通俗语言解释大模型、提示词与检索增强的基本原理。',
      cover: '#D97742',
      readMinutes: 6
    },
    {
      id: 'c4',
      category: '学习',
      title: 'ArkUI 组件速查手册',
      summary: 'Column、Row、List、Swiper、Tabs 等常用组件的用法速览。',
      cover: '#2B5B96',
      readMinutes: 8
    },
    {
      id: 'c5',
      category: '生活',
      title: '广州周末去哪儿',
      summary: '精选城市漫步、展览与公园路线，适合同学周末打卡。',
      cover: '#1F7A5A',
      readMinutes: 3
    },
    {
      id: 'c6',
      category: '科技',
      title: '鸿蒙生态发展观察',
      summary: '从设备协同到原生应用，观察 HarmonyOS NEXT 的应用生态。',
      cover: '#6B4A28',
      readMinutes: 7
    }
  ];

  static readonly categories: string[] = ['全部', '学习', '生活', '科技'];

  /**
   * AI FAQ 本地库：无需 API Key 时按关键词匹配回答
   */
  static readonly faq: Map<string, string> = new Map<string, string>([
    ['你好', '你好！我是 HarmonyDaily 智能助手，可以回答学习、生活与科技相关的问题。'],
    ['天气', '今天的天气信息请查看首页天气卡片，数据来自 Open-Meteo 公开接口。'],
    ['arkts', 'ArkTS 是鸿蒙原生应用开发语言，基于 TypeScript 扩展，支持声明式 UI 与状态管理。'],
    ['arkui', 'ArkUI 是鸿蒙的声明式 UI 框架，常用组件有 Column、Row、List、Swiper、Tabs 等。'],
    ['状态管理', '本应用使用 @State、@Prop、@Link、@Watch 管理组件状态，MVVM 分层避免 UI 与网络耦合。'],
    ['收藏', '在详情页点击收藏按钮即可加入收藏，数据通过 Preferences 本地持久化。'],
    ['网络', '网络请求由 HttpUtil 统一封装，含超时、重试与降级；失败时读取本地 Mock 数据。'],
    ['鸿蒙', 'HarmonyOS 是华为自主研发的操作系统，本应用基于 HarmonyOS NEXT（API 12）开发。']
  ]);

  static matchFaq(question: string): string | undefined {
    const q = question.toLowerCase();
    for (const key of MockData.faq.keys()) {
      if (q.includes(key.toLowerCase())) {
        return MockData.faq.get(key);
      }
    }
    return undefined;
  }
}
