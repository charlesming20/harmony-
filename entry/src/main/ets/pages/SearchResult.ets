import { songs } from '../constant/music'
import { SongType } from '../model/music'
import router from '@ohos.router'
import AVPlayerClass from '../utils/AVPlayerClass'

@Entry
@Component
struct SearchResult {
  @State keyword: string = ''
  @State searchResults: SongType[] = []

  aboutToAppear() {
    const params = router.getParams() as Record<string, string>
    this.keyword = params.keyword
    this.searchSongs()
  }

  searchSongs() {
    this.searchResults = songs.filter(song =>
    song.name.toLowerCase().includes(this.keyword.toLowerCase()) ||
    song.author.toLowerCase().includes(this.keyword.toLowerCase())
    )
  }

  build() {
    Column() {
      // 优化顶部导航栏
      Row() {
        Row({ space: 16 }) {
          Image($r('app.media.ic_back'))
            .width(24)
            .height(24)
            .fillColor('#fff')
            .onClick(() => router.back())
          Text('搜索结果')
            .fontSize(18)
            .fontColor('#fff')
        }

        Text(`"${this.keyword}"`)
          .fontSize(14)
          .fontColor('#999')
      }
      .width('100%')
      .height(56)
      .padding({ left: 16, right: 16 })
      .backgroundColor('#1b1b25')
      .justifyContent(FlexAlign.SpaceBetween)

      // 搜索结果数量显示
      if (this.searchResults.length > 0) {
        Text(`找到 ${this.searchResults.length} 个结果`)
          .fontSize(14)
          .fontColor('#999')
          .width('100%')
          .padding({ left: 16, top: 12, bottom: 12 })
      }

      // 优化搜索结果列表
      List() {
        ForEach(this.searchResults, (song: SongType, index) => {
          ListItem() {
            Row() {
              Image(song.img)
                .width(56)
                .height(56)
                .borderRadius(8)

              Column({ space: 4 }) {
                Text(song.name)
                  .fontSize(16)
                  .fontColor('#fff')
                  .maxLines(1)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })

                Row({ space: 8 }) {
                  Text(song.author)
                    .fontSize(14)
                    .fontColor('#999')

                  Text('黑胶唱片')
                    .fontSize(12)
                    .fontColor(Color.Orange)
                    .padding({ left: 6, right: 6, top: 1, bottom: 1 })
                    .borderRadius(4)
                    .border({ width: 1, color: Color.Orange })
                }
              }
              .layoutWeight(1)
              .alignItems(HorizontalAlign.Start)
              .margin({ left: 12 })

              Image($r('app.media.ic_more'))
                .width(20)
                .height(20)
                .fillColor('#999')
            }
            .width('100%')
            .padding({ left: 16, right: 16, top: 8, bottom: 8 })
          }
          .onClick(() => {
            AVPlayerClass.paly_music(song.id, index)
            router.pushUrl({
              url: 'pages/Play'
            })
          })
        })
      }
      .width('100%')
      .layoutWeight(1)
      .backgroundColor('#1b1b25')

      // 优化无结果显示
      if (this.searchResults.length === 0) {
        Column({ space: 12 }) {
          Image($r('app.media.ic_no_result'))  // 添加一个无结果图标
            .width(120)
            .height(120)
            .opacity(0.6)

          Text('未找到相关歌曲')
            .fontSize(16)
            .fontColor('#999')

          Text('换个关键词试试吧')
            .fontSize(14)
            .fontColor('#666')
        }
        .width('100%')
        .height('60%')
        .justifyContent(FlexAlign.Center)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#1b1b25')
  }
}