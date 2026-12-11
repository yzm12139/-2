import { ContentItem } from '../model/Models';

/** 内容卡片：列表页与收藏页复用（@Prop 只读数据） */
@Component
export struct ContentCard {
  @Prop item: ContentItem = {
    id: '', category: '', title: '', summary: '', cover: '#14456E', readMinutes: 0
  };
  @Prop favorite: boolean = false;
  @State private appearOpacity: number = 0;

  build() {
    Row() {
      Column() {
        Text(this.item.category)
          .fontSize(12)
          .fontColor(Color.White)
      }
      .width(60)
      .height(60)
      .borderRadius(10)
      .backgroundColor(this.item.cover)
      .justifyContent(FlexAlign.Center)

      Column() {
        Text(this.item.title)
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor('#16263D')
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        Text(this.item.summary)
          .fontSize(12)
          .fontColor('#5B6F88')
          .maxLines(2)
          .margin({ top: 6 })
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        Text(`${this.item.readMinutes} 分钟阅读`)
          .fontSize(11)
          .fontColor('#9AA7B5')
          .margin({ top: 6 })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
      .padding({ left: 12 })

      if (this.favorite) {
        Text('★')
          .fontSize(18)
          .fontColor('#F5A623')
      }
    }
    .padding(14)
    .width('100%')
    .borderRadius(12)
    .backgroundColor(Color.White)
    .opacity(this.appearOpacity)
    // 显式动画：卡片进入列表时淡入（技术要求④）
    .onAppear(() => {
      this.getUIContext().animateTo({ duration: 320, curve: Curve.EaseOut }, () => {
        this.appearOpacity = 1;
      });
    })
  }
}
