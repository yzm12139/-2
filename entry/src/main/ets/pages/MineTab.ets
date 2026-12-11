import { PreferencesUtil } from '../common/PreferencesUtil';
import { Constants } from '../common/Constants';
import { ContentItem } from '../model/Models';
import { MockData } from '../service/MockData';
import { ContentCard } from '../components/ContentCard';
import { router } from '@kit.ArkUI';

/**
 * 我的 Tab：收藏列表 + 离线开关 + 关于
 * 状态管理：@State 收藏ID列表，@Link 通过收藏按钮双向更新（见 DetailPage）
 * 数据层：Preferences 持久化（P1）
 */
@Component
export struct MineTab {
  @State favoriteIds: string[] = [];
  @State offlineMode: boolean = false;

  aboutToAppear(): void {
    this.loadFavorites();
  }

  async loadFavorites(): Promise<void> {
    const raw = await PreferencesUtil.get(Constants.KEY_FAVORITES, '[]');
    try {
      this.favoriteIds = JSON.parse(raw) as string[];
    } catch (e) {
      this.favoriteIds = [];
    }
    const offline = await PreferencesUtil.get(Constants.KEY_OFFLINE_MODE, 'false');
    this.offlineMode = offline === 'true';
  }

  favoriteContents(): ContentItem[] {
    return MockData.contents.filter((item: ContentItem) =>
      this.favoriteIds.includes(item.id));
  }

  build() {
    Column() {
      Text('我的')
        .fontSize(22)
        .fontWeight(FontWeight.Bold)
        .fontColor('#14456E')
        .width('100%')
        .padding({ left: 20, top: 20, bottom: 16 })

      Scroll() {
        Column() {
          // 离线模式开关
          Row() {
            Column() {
              Text('离线缓存模式')
                .fontSize(15)
                .fontColor('#16263D')
              Text('开启后仅使用本地数据，不发起网络请求')
                .fontSize(11)
                .fontColor('#9AA7B5')
                .margin({ top: 3 })
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)

            Toggle({ type: ToggleType.Switch, isOn: this.offlineMode })
              .onChange((isOn: boolean) => {
                this.offlineMode = isOn;
                PreferencesUtil.save(Constants.KEY_OFFLINE_MODE, isOn ? 'true' : 'false');
              })
          }
          .width('100%')
          .padding(16)
          .backgroundColor(Color.White)
          .borderRadius(12)
          .margin({ bottom: 20 })

          // 收藏列表
          Text(`我的收藏（${this.favoriteContents().length}）`)
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor('#16263D')
            .width('100%')
            .padding({ left: 2, bottom: 10 })

          if (this.favoriteContents().length === 0) {
            Column() {
              Text('还没有收藏内容')
                .fontSize(14)
                .fontColor('#9AA7B5')
              Text('在详情页点击收藏即可添加')
                .fontSize(12)
                .fontColor('#B8C2CD')
                .margin({ top: 6 })
            }
            .width('100%')
            .padding({ top: 40, bottom: 40 })
          } else {
            ForEach(this.favoriteContents(), (item: ContentItem) => {
              ContentCard({ item: item, favorite: true })
                .margin({ bottom: 10 })
                .onClick(() => {
                  router.pushUrl({ url: 'pages/DetailPage', params: { id: item.id } });
                })
            }, (item: ContentItem) => item.id)
          }

          Text('HarmonyDaily v1.0.0')
            .fontSize(11)
            .fontColor('#B8C2CD')
            .margin({ top: 30 })
        }
        .padding({ left: 16, right: 16 })
      }
      .width('100%')
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F8FC')
  }
}
