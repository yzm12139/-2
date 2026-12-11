import { HomeTab } from './HomeTab';
import { ExploreTab } from './ExploreTab';
import { AiTab } from './AiTab';
import { MineTab } from './MineTab';

/**
 * 主页面：Tabs 容器，承载首页/发现/AI/我的四个主 Tab
 * 详情页为独立页面，由列表卡片 router.pushUrl 跳转（见 ExploreTab）
 * 技术要求：①ArkUI组件 ②组件导航 ③状态管理
 */
@Entry
@Component
struct Index {
  @State currentTabIndex: number = 0;

  @Builder
  tabBuilder(index: number, icon: string, label: string) {
    Column() {
      Text(icon)
        .fontSize(21)
        .fontColor(this.currentTabIndex === index ? '#0E7C86' : '#9AA7B5')
      Text(label)
        .fontSize(11)
        .fontColor(this.currentTabIndex === index ? '#0E7C86' : '#9AA7B5')
        .margin({ top: 2 })
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
  }

  build() {
    Tabs({ barPosition: BarPosition.End, index: this.currentTabIndex }) {
      TabContent() {
        HomeTab()
      }
      .tabBar(this.tabBuilder(0, '⌂', '首页'))

      TabContent() {
        ExploreTab()
      }
      .tabBar(this.tabBuilder(1, '☰', '发现'))

      TabContent() {
        AiTab()
      }
      .tabBar(this.tabBuilder(2, '✦', 'AI'))

      TabContent() {
        MineTab()
      }
      .tabBar(this.tabBuilder(3, '◉', '我的'))
    }
    .onChange((index: number) => {
      this.currentTabIndex = index;
    })
    .width('100%')
    .height('100%')
    .barHeight(56)
  }
}
