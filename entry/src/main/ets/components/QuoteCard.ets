import { QuoteInfo } from '../model/Models';

/** 每日一言卡片（@Prop 只读数据） */
@Component
export struct QuoteCard {
  @Prop quote: QuoteInfo = { text: '', author: '', source: '' };

  build() {
    Column() {
      Text('"')
        .fontSize(40)
        .fontColor('#0E7C86')
        .height(28)
        .fontWeight(FontWeight.Bold)
      Text(this.quote.text)
        .fontSize(16)
        .fontColor('#16263D')
        .lineHeight(25)
      Row() {
        Text(`— ${this.quote.author}`)
          .fontSize(12)
          .fontColor('#5B6F88')
        Blank()
        Text(this.quote.source)
          .fontSize(11)
          .fontColor('#9AA7B5')
      }
      .width('100%')
      .margin({ top: 12 })
    }
    .padding(18)
    .width('100%')
    .borderRadius(14)
    .backgroundColor('#EAF5F3')
    .alignItems(HorizontalAlign.Start)
  }
}
