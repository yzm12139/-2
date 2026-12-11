import { ApiService } from '../service/ApiService';
import { ContentItem } from '../model/Models';
import { MockData } from '../service/MockData';
import { ContentCard } from '../components/ContentCard';
import { router } from '@kit.ArkUI';

/**
 * 发现 Tab：分类浏览 + 搜索 + 列表跳转详情
 * 状态管理：@State 分类与关键词驱动列表过滤
 */
@Component
export struct ExploreTab {
  @State currentCategory: string = '全部';
  @State keyword: string = '';
  @State contents: ContentItem[] = [];

  aboutToAppear(): void {
    this.loadContents();
  }

  async loadContents(): Promise<void> {
    this.contents = await ApiService.getContents(this.currentCategory);
  }

  // 分类切换：@Watch 也可，这里用显式调用演示状态驱动
  selectCategory(category: string): void {
    this.currentCategory = category;
    this.loadContents();
  }

  get filteredContents(): ContentItem[] {
    if (this.keyword.trim().length === 0) {
      return this.contents;
    }
    return this.contents.filter((item: ContentItem) =>
      item.title.includes(this.keyword) || item.summary.includes(this.keyword));
  }

  build() {
    Column() {
      Text('发现')
        .fontSize(22)
        .fontWeight(FontWeight.Bold)
        .fontColor('#14456E')
        .width('100%')
        .padding({ left: 20, top: 20, bottom: 12 })

      // 搜索框
      Search({ placeholder: '搜索内容...' })
        .width('calc(100% - 32px)')
        .margin({ left: 16, right: 16, bottom: 12 })
        .onChange((value: string) => {
          this.keyword = value;
        })

      // 分类标签
      Scroll() {
        Row() {
          ForEach(MockData.categories, (category: string) => {
            Text(category)
              .fontSize(13)
              .fontColor(this.currentCategory === category ? Color.White : '#45566C')
              .padding({ left: 14, right: 14, top: 7, bottom: 7 })
              .borderRadius(16)
              .backgroundColor(this.currentCategory === category ? '#0E7C86' : '#E8EEF4')
              .margin({ right: 8 })
              .onClick(() => {
                this.selectCategory(category);
              })
          }, (category: string) => category)
        }
      }
      .width('100%')
      .padding({ left: 16, right: 16, bottom: 10 })

      // 内容列表
      if (this.filteredContents.length === 0) {
        Column() {
          Text('没有找到相关内容')
            .fontSize(14)
            .fontColor('#9AA7B5')
            .margin({ top: 60 })
        }
        .width('100%')
      } else {
        List() {
          ForEach(this.filteredContents, (item: ContentItem) => {
            ListItem() {
              ContentCard({ item: item })
                .margin({ bottom: 10 })
                .onClick(() => {
                  router.pushUrl({ url: 'pages/DetailPage', params: { id: item.id } });
                })
            }
          }, (item: ContentItem) => item.id)
        }
        .width('100%')
        .layoutWeight(1)
        .padding({ left: 16, right: 16 })
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F8FC')
  }
}
