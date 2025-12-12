import { songs } from '../constant/music'
import { SongType } from '../model/music'
import router from '@ohos.router'
import AVPlayerClass from '../utils/AVPlayerClass'

@Entry
@Component
struct GlobalChart {
  @State chartSongs: SongType[] = []

  aboutToAppear() {
    // 筛选欧美歌手的歌曲
    const westernSingers = ['Sebastián Lorca', 'Blackpink', 'BLACKPINK', 'Katy Perry']
    this.chartSongs = songs
      .filter(song => westernSingers.includes(song.author))
      .slice(0, 10)
  }

  build() {
    Column() {
      // 顶部导航栏
      Row() {
        Row({ space: 16 }) {
          Image($r('app.media.ic_back'))
            .width(24)
            .height(24)
            .fillColor('#fff')
            .onClick(() => router.back())

          Text('全球排行榜')
            .fontSize(20)
            .fontColor('#fff')
        }
      }
      .width('100%')
      .height(56)
      .padding({ left: 16, right: 16 })
      .backgroundColor('#1b1b25')

      List() {
        ForEach(this.chartSongs, (song: SongType, index: number) => {
          ListItem() {
            Row() {
              Image(song.img)
                .width(56)
                .height(56)
                .borderRadius(8)

              Column({ space: 4 }) {
                Text((index + 1) + '. ' + song.name)
                  .fontSize(16)
                  .fontColor('#fff')
                  .maxLines(1)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })

                Text(song.author)
                  .fontSize(12)
                  .fontColor('#999')
              }
              .layoutWeight(1)
              .alignItems(HorizontalAlign.Start)
              .margin({ left: 12 })

              Image($r('app.media.ic_play_small'))
                .width(24)
                .height(24)
                .fillColor('#fff')
            }
            .width('100%')
            .padding({ left: 16, right: 16, top: 8, bottom: 8 })
          }
          .onClick(() => {
            AVPlayerClass.paly_music(song.id, index)
            router.pushUrl({ url: 'pages/Play' })
          })
        })
      }
      .width('100%')
      .layoutWeight(1)
      .backgroundColor('#1b1b25')
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#1b1b25')
  }
}
