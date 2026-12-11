import { ApiService } from '../service/ApiService';
import { WeatherInfo, QuoteInfo, ContentItem, SentimentResult } from '../model/Models';
import { MockData } from '../service/MockData';
import { WeatherCard } from '../components/WeatherCard';
import { QuoteCard } from '../components/QuoteCard';
import { ContentCard } from '../components/ContentCard';
import { SkeletonCard } from '../components/SkeletonCard';
import { router } from '@kit.ArkUI';

/**
 * 首页 Tab：天气卡片 + 每日一言 + 分类入口 + 下拉刷新 + 骨架屏
 * 技术要求：①ArkUI 组件 ③状态管理 ④动画（骨架屏）⑤网络请求
 */
@Component
export struct HomeTab {
  @State weather: WeatherInfo = MockData.weather;
  @State quote: QuoteInfo = MockData.quote;
  @State sentiment: SentimentResult = { label: '', confidence: 0, source: '' };
  @State contents: ContentItem[] = [];
  @State isLoading: boolean = true;
  @State isRefreshing: boolean = false;

  aboutToAppear(): void {
    this.loadData();
  }

  async loadData(): Promise<void> {
    this.isLoading = true;
    this.weather = await ApiService.getWeather();
    this.quote = await ApiService.getQuote();
    // 百度 NLP：分析当前一言的情绪（在线代理 → 本地规则降级）
    this.sentiment = await ApiService.analyzeSentiment(this.quote.text);
    this.contents = await ApiService.getContents();
    this.isLoading = false;
  }

  build() {
    Column() {
      Text('HarmonyDaily')
        .fontSize(22)
        .fontWeight(FontWeight.Bold)
        .fontColor('#14456E')
        .width('100%')
        .padding({ left: 20, top: 20, bottom: 4 })

      Text('每一天，都值得被记录')
        .fontSize(12)
        .fontColor('#9AA7B5')
        .width('100%')
        .padding({ left: 20, bottom: 12 })

      Refresh({ refreshing: $$this.isRefreshing }) {
        Scroll() {
          Column() {
            if (this.isLoading) {
              SkeletonCard()
                .height(150)
                .margin({ bottom: 14 })
              SkeletonCard()
                .height(110)
                .margin({ bottom: 14 })
              SkeletonCard()
                .height(110)
            } else {
              WeatherCard({ weather: this.weather })
                .margin({ bottom: 14 })

              QuoteCard({ quote: this.quote, sentiment: this.sentiment })
                .margin({ bottom: 20 })
                .onClick(() => {
                  router.pushUrl({ url: 'pages/DetailPage', params: { id: 'quote' } });
                })

              Row() {
                Text('精选内容')
                  .fontSize(16)
                  .fontWeight(FontWeight.Medium)
                  .fontColor('#16263D')
                Blank()
                Text('下拉可刷新 ›')
                  .fontSize(11)
                  .fontColor('#9AA7B5')
              }
              .width('100%')
              .padding({ left: 2, right: 2, bottom: 10 })

              ForEach(this.contents, (item: ContentItem) => {
                ContentCard({ item: item })
                  .margin({ bottom: 10 })
                  .onClick(() => {
                    router.pushUrl({ url: 'pages/DetailPage', params: { id: item.id } });
                  })
              }, (item: ContentItem) => item.id)
            }
          }
          .padding({ left: 16, right: 16, top: 4, bottom: 20 })
        }
        .width('100%')
      }
      .onRefreshing(() => {
        this.loadData().then(() => {
          this.isRefreshing = false;
        });
      })
      .width('100%')
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F8FC')
  }
}
