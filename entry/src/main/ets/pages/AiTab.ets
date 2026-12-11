import { ApiService } from '../service/ApiService';
import { ChatMessage } from '../model/Models';

/**
 * AI 问答 Tab：P2 创新项
 * 降级链由 ApiService.askAI 实现：在线代理 → 本地 FAQ → 兜底
 * 状态管理：@State 消息列表驱动 UI
 */
@Component
export struct AiTab {
  @State messages: ChatMessage[] = [
    {
      id: 'welcome',
      role: 'assistant',
      content: '你好！我是 HarmonyDaily 智能助手，可以回答学习、生活与科技相关的问题。试试问我"ArkTS 是什么"？',
      source: '系统'
    }
  ];
  @State inputText: string = '';
  @State answering: boolean = false;

  async sendMessage(): Promise<void> {
    const question = this.inputText.trim();
    if (question.length === 0 || this.answering) {
      return;
    }
    this.messages.push({
      id: `u-${Date.now()}`,
      role: 'user',
      content: question
    });
    this.inputText = '';
    this.answering = true;

    const reply = await ApiService.askAI(question);
    reply.answering = false;
    this.messages.push(reply);
    this.answering = false;
  }

  build() {
    Column() {
      Text('智能问答')
        .fontSize(22)
        .fontWeight(FontWeight.Bold)
        .fontColor('#14456E')
        .width('100%')
        .padding({ left: 20, top: 20, bottom: 8 })

      Text('AI 生成内容仅供参考，请核实关键信息')
        .fontSize(11)
        .fontColor('#B46A1F')
        .width('100%')
        .padding({ left: 20, bottom: 12 })

      List() {
        ForEach(this.messages, (msg: ChatMessage) => {
          ListItem() {
            Column() {
              Row() {
                if (msg.role === 'assistant') {
                  Text('AI')
                    .fontSize(11)
                    .fontColor(Color.White)
                    .backgroundColor('#0E7C86')
                    .borderRadius(10)
                    .padding({ left: 8, right: 8, top: 2, bottom: 2 })
                }
                Blank()
                Text(msg.role === 'user' ? '我' : '')
                  .fontSize(11)
                  .fontColor(Color.White)
                  .backgroundColor('#14456E')
                  .borderRadius(10)
                  .padding({ left: 8, right: 8, top: 2, bottom: 2 })
              }
              .width('100%')

              Text(msg.content)
                .fontSize(14)
                .fontColor('#16263D')
                .lineHeight(21)
                .padding({ top: 8 })
                .width('100%')

              if (msg.source) {
                Text(`来源：${msg.source}`)
                  .fontSize(10)
                  .fontColor('#9AA7B5')
                  .padding({ top: 4 })
              }
            }
            .padding(14)
            .borderRadius(12)
            .backgroundColor(msg.role === 'user' ? '#E3EEF7' : Color.White)
            .margin({ bottom: 10 })
            // 转场动画：新消息插入时淡入并上移（技术要求④）
            .transition({ type: TransitionType.Insert, opacity: 0, translate: { x: 0, y: 10 } })
          }
        }, (msg: ChatMessage) => msg.id)

        if (this.answering) {
          ListItem() {
            Text('正在思考...')
              .fontSize(13)
              .fontColor('#9AA7B5')
              .padding(12)
          }
        }
      }
      .width('100%')
      .layoutWeight(1)
      .padding({ left: 16, right: 16 })

      // 输入区
      Row() {
        TextInput({ placeholder: '输入你的问题...' })
          .layoutWeight(1)
          .height(42)
          .backgroundColor(Color.White)
          .borderRadius(8)
          .onChange((value: string) => {
            this.inputText = value;
          })
          .onSubmit(() => {
            this.sendMessage();
          })

        Button('发送')
          .height(42)
          .margin({ left: 8 })
          .backgroundColor('#0E7C86')
          .onClick(() => {
            this.sendMessage();
          })
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 8, bottom: 16 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F8FC')
  }
}
