/**
 * 首页占位页（工程骨架阶段）
 * 说明：完整五大页面 UI 将在 M3a 阶段实现
 */
@Entry
@Component
struct Index {
  @State private message: string = 'HarmonyDaily 工程骨架已就绪';

  build() {
    Column() {
      Image($r('app.media.app_icon'))
        .width(96)
        .height(96)
        .margin({ top: 120, bottom: 24 })

      Text(this.message)
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor('#14456E')

      Text('每日资讯助手 · 鸿蒙综合实验项目')
        .fontSize(14)
        .fontColor('#7C8B9E')
        .margin({ top: 12 })

      Text('下一步：实现首页 / 列表 / 详情 / AI 问答 / 我的 五大页面')
        .fontSize(12)
        .fontColor('#9AA7B5')
        .margin({ top: 40 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F8FC')
  }
}
