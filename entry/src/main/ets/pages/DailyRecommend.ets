import { songs } from '../constant/music'
import { SongType } from '../model/music'
import router from '@ohos.router'
import AVPlayerClass from '../utils/AVPlayerClass'

@Entry
@Component
struct DailyRecommend {
  @State recommendSongs: SongType[] = []
  @StorageLink('favoriteUpdated') favoriteUpdated: boolean = false

  aboutToAppear() {
    // 随机获取10首歌
    this.getRandomSongs()
  }

  // 添加更新收藏图片的方法
  private updateRecommendSongs() {
    this.recommendSongs = [...this.recommendSongs]  // 更新推荐歌曲列表
  }

  getRandomSongs() {
    let tempSongs: SongType[] = [...songs]  // 明确指定类型
    let result: SongType[] = []  // 明确指定类型
    for (let i = 0; i < 10 && tempSongs.length > 0; i++) {
      const randomIndex = Math.floor(Math.random() * tempSongs.length)
      result.push(tempSongs[randomIndex])
      tempSongs.splice(randomIndex, 1)
    }
    this.recommendSongs = result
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

          Row({ space: 8 }) {
            Image($r('app.media.ic_calendar'))
              .width(24)
              .height(24)
              .fillColor('#fff')
            Text('每日推荐')
              .fontSize(20)
              .fontColor('#fff')
          }
        }
      }
      .width('100%')
      .height(56)
      .padding({ left: 16, right: 16 })
      .backgroundColor('#1b1b25')

      // 推荐歌曲列表
      List() {
        ForEach(this.recommendSongs, (song: SongType, index: number) => {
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

                  Text('每日推荐')
                    .fontSize(12)
                    .fontColor('#ff7c44')
                    .padding({ left: 6, right: 6, top: 1, bottom: 1 })
                    .borderRadius(4)
                    .border({ width: 1, color: '#ff7c44' })
                }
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
            router.pushUrl({
              url: 'pages/Play'
            })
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