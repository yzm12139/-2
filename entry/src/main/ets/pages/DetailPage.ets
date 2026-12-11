import { router } from '@kit.ArkUI';
import { ContentItem, QuoteInfo } from '../model/Models';
import { MockData } from '../service/MockData';
import { PreferencesUtil } from '../common/PreferencesUtil';
import { Constants } from '../common/Constants';

/**
 * 详情页：独立页面，通过 router.pushUrl 接收 id 参数
 * 技术要求：②页面数据传递与跳转、③状态管理（@State/@Link 收藏）
 */
@Entry
@Component
struct DetailPage {
  @State contentId: string = '';
  @State item: ContentItem | undefined = undefined;
  @State quote: QuoteInfo = MockData.quote;
  @State @Watch('onFavoriteChange') isFavorite: boolean = false;
  @State favoriteIds: string[] = [];
  @State scaleValue: number = 1.0;

  aboutToAppear(): void {
    const params = router.getParams() as Record<string, string>;
    this.contentId = params['id'] ?? '';
    if (this.contentId === 'quote') {
      this.quote = MockData.quote;
    } else {
      this.item = MockData.contents.find((c: ContentItem) => c.id === this.contentId);
    }
    this.loadFavoriteState();
  }

  async loadFavoriteState(): Promise<void> {
    const raw = await PreferencesUtil.get(Constants.KEY_FAVORITES, '[]');
    try {
      this.favoriteIds = JSON.parse(raw) as string[];
    } catch (e) {
      this.favoriteIds = [];
    }
    this.isFavorite = this.favoriteIds.includes(this.contentId);
  }

  // @Watch 监听收藏态变化：写回本地持久化（数据层）
  async onFavoriteChange(): Promise<void> {
    if (this.isFavorite && !this.favoriteIds.includes(this.contentId)) {
      this.favoriteIds.push(this.contentId);
    } else if (!this.isFavorite) {
      this.favoriteIds = this.favoriteIds.filter((id: string) => id !== this.contentId);
    }
    await PreferencesUtil.save(Constants.KEY_FAVORITES, JSON.stringify(this.favoriteIds));
  }

  build() {
    Column() {
      // 顶部导航：返回按钮（组件导航）
      Row() {
        Text('‹')
          .fontSize(30)
          .fontColor('#14456E')
          .padding({ right: 12 })
          .onClick(() => {
            router.back();
          })
        Text('详情')
          .fontSize(17)
          .fontWeight(FontWeight.Medium)
          .fontColor('#16263D')
        Blank()
      }
      .width('100%')
      .padding({ left: 20, right: 20, top: 16, bottom: 16 })
      .backgroundColor(Color.White)

      Scroll() {
        Column() {
          if (this.contentId === 'quote') {
            Column() {
              Text('每日一言')
                .fontSize(20)
                .fontWeight(FontWeight.Bold)
                .fontColor('#14456E')
              Text(this.quote.text)
                .fontSize(17)
                .fontColor('#16263D')
                .lineHeight(28)
                .margin({ top: 24 })
              Text(`— ${this.quote.author}`)
                .fontSize(14)
                .fontColor('#5B6F88')
                .margin({ top: 12 })
            }
            .width('100%')
            .padding(20)
            .backgroundColor(Color.White)
            .borderRadius(12)
          } else if (this.item) {
            Column() {
              Row() {
                Text(this.item.category)
                  .fontSize(12)
                  .fontColor(Color.White)
                  .backgroundColor('#0E7C86')
                  .borderRadius(12)
                  .padding({ left: 10, right: 10, top: 4, bottom: 4 })
              }
              .width('100%')

              Text(this.item.title)
                .fontSize(21)
                .fontWeight(FontWeight.Bold)
                .fontColor('#16263D')
                .margin({ top: 14 })

              Text(`${this.item.readMinutes} 分钟阅读  ·  HarmonyDaily 精选`)
                .fontSize(12)
                .fontColor('#9AA7B5')
                .margin({ top: 8 })

              Divider().margin({ top: 16, bottom: 16 })

              Text(this.item.summary)
                .fontSize(15)
                .fontColor('#33465C')
                .lineHeight(26)
                .margin({ bottom: 12 })

              Text(this.item.summary + '。本篇内容由 HarmonyDaily 整理，旨在帮助同学快速了解相关知识。你可以收藏本篇内容，在"我的"页面随时回看。')
                .fontSize(15)
                .fontColor('#33465C')
                .lineHeight(26)
            }
            .width('100%')
            .padding(20)
            .backgroundColor(Color.White)
            .borderRadius(12)
          } else {
            Text('内容不存在')
              .fontSize(15)
              .fontColor('#9AA7B5')
              .margin({ top: 40 })
          }
        }
        .width('100%')
        .padding(16)
      }
      .width('100%')
      .layoutWeight(1)

      // 收藏按钮：显式动画（技术要求④）
      Row() {
        Button() {
          Row() {
            Text(this.isFavorite ? '★' : '☆')
              .fontSize(20)
              .fontColor(this.isFavorite ? '#F5A623' : Color.White)
              .scale({ x: this.scaleValue, y: this.scaleValue })
              .animation({ duration: 200, curve: Curve.EaseOut })
            Text(this.isFavorite ? ' 已收藏' : ' 收藏')
              .fontSize(15)
              .fontColor(Color.White)
          }
        }
        .backgroundColor(this.isFavorite ? '#B46A1F' : '#14456E')
        .borderRadius(24)
        .height(46)
        .layoutWeight(1)
        .onClick(() => {
          this.isFavorite = !this.isFavorite;
          this.scaleValue = 1.3;
          this.scaleValue = 1.0;
        })
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 8, bottom: 20 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F8FC')
  }
}
