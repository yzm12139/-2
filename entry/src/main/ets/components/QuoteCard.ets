import { QuoteInfo, SentimentResult } from '../model/Models';

/** 每日一言卡片（@Prop 只读数据 + 情感标签） */
@Component
export struct QuoteCard {
  @Prop quote: QuoteInfo = { text: '', author: '', source: '' };
  @Prop sentiment: SentimentResult = { label: '', confidence: 0, source: '' };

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
        // 情感标签：有分析结果时显示，颜色随情绪变化
        if (this.sentiment.label.length > 0) {
          Text(`${this.sentiment.label === '正面' ? '😊' : (this.sentiment.label === '负面' ? '😔' : '😐')} ${this.sentiment.label}`)
            .fontSize(11)
            .fontColor(this.sentiment.label === '正面' ? '#1F7A5A' :
              (this.sentiment.label === '负面' ? '#A63D40' : '#6B7280'))
            .backgroundColor(this.sentiment.label === '正面' ? '#E3F3EC' :
              (this.sentiment.label === '负面' ? '#FBE9E9' : '#EEF1F5'))
            .padding({ left: 8, right: 8, top: 3, bottom: 3 })
            .borderRadius(10)
            .margin({ right: 8 })
        }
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
