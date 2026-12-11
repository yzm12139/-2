import { WeatherInfo } from '../model/Models';

/** 天气卡片：首页核心组件（@Prop 只读数据） */
@Component
export struct WeatherCard {
  @Prop weather: WeatherInfo = {
    temperature: 0, weatherCode: 0, weatherText: '未知',
    maxTemp: 0, minTemp: 0, updateTime: ''
  };

  build() {
    Column() {
      Row() {
        Column() {
          Text(`${this.weather.temperature}°`)
            .fontSize(44)
            .fontWeight(FontWeight.Bold)
            .fontColor(Color.White)
          Text(this.weather.weatherText)
            .fontSize(14)
            .fontColor(Color.White)
            .opacity(0.9)
            .margin({ top: 4 })
        }
        .alignItems(HorizontalAlign.Start)

        Blank()

        Column() {
          Text(`最高 ${this.weather.maxTemp}°`)
            .fontSize(12)
            .fontColor(Color.White)
          Text(`最低 ${this.weather.minTemp}°`)
            .fontSize(12)
            .fontColor(Color.White)
            .margin({ top: 6 })
        }
        .alignItems(HorizontalAlign.End)
      }
      .width('100%')

      Text(`更新于 ${this.weather.updateTime}`)
        .fontSize(11)
        .fontColor(Color.White)
        .opacity(0.75)
        .margin({ top: 14 })
    }
    .padding(20)
    .width('100%')
    .borderRadius(16)
    .backgroundColor('#14456E')
  }
}
