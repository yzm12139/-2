/** 骨架屏卡片：加载态占位，配合属性动画（技术要求④） */
@Component
export struct SkeletonCard {
  @State private opacityValue: number = 1;

  build() {
    Row() {
      Column()
        .width(60)
        .height(60)
        .borderRadius(10)
        .backgroundColor('#E6EDF3')

      Column() {
        Column()
          .width('75%')
          .height(14)
          .borderRadius(4)
          .backgroundColor('#E6EDF3')
        Column()
          .width('55%')
          .height(12)
          .borderRadius(4)
          .backgroundColor('#E6EDF3')
          .margin({ top: 10 })
      }
      .layoutWeight(1)
      .padding({ left: 12 })
    }
    .padding(14)
    .width('100%')
    .borderRadius(12)
    .backgroundColor(Color.White)
    .opacity(this.opacityValue)
    .onAppear(() => {
      // 呼吸动画：加载过程透明度循环
      this.opacityValue = 0.5;
      this.opacityValue = 1;
    })
    .animation({ duration: 800, iterations: -1, playMode: PlayMode.Alternate })
  }
}
