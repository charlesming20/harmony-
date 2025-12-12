import { songs } from '../constant/music'
import { SongType } from '../model/music'
import router from '@ohos.router'
import { Play_down } from './Play_down'
import AVPlayerClass from '../utils/AVPlayerClass'

@Entry
@Component
struct RoseliaPlaylist {
  @State roseliaSongs: SongType[] = songs.filter(song => song.author === '李荣浩')

  build() {
    Stack() {
      // 背景图
      Image(this.roseliaSongs[0]?.img || $r('app.media.guang_gao1'))
        .width('100%')
        .height('100%')
        .objectFit(ImageFit.Cover)
        .blur(25)
        .opacity(0.3)

      Column() {
        // 顶部导航栏
        Row() {
          Image($r('app.media.ic_back'))
            .width(24)
            .height(24)
            .fillColor('#fff')
            .onClick(() => router.back())

          Blank()
        }
        .width('100%')
        .height(56)
        .padding({ left: 16, right: 16 })

        // 歌单信息
        Row() {
          Image(this.roseliaSongs[0]?.img || $r('app.media.guang_gao1'))
            .width(120)
            .height(120)
            .borderRadius(12)
            .objectFit(ImageFit.Cover)

          Column() {
            Text('李荣浩的歌单')
              .fontSize(24)
              .fontWeight(FontWeight.Bold)
              .fontColor('#fff')

            Text(`${this.roseliaSongs.length} 首歌曲`)
              .fontSize(14)
              .fontColor('#ffffff90')
              .margin({ top: 8 })
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Start)
          .padding({ left: 16 })
        }
        .width('100%')
        .padding(16)
        .height('33%')

        // 歌曲列表
        List() {
          ForEach(this.roseliaSongs, (song: SongType, index: number) => {
            ListItem() {
              Row() {
                Image(song.img)
                  .width(56)
                  .height(56)
                  .borderRadius(8)

                Column() {
                  Text(song.name)
                    .fontSize(16)
                    .fontColor('#fff')
                    .maxLines(1)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })

                  Text(song.author)
                    .fontSize(14)
                    .fontColor('#ffffff90')
                    .margin({ top: 4 })
                }
                .layoutWeight(1)
                .alignItems(HorizontalAlign.Start)
                .padding({ left: 12 })
              }
              .width('100%')
              .padding(12)
              .onClick(() => {
                AVPlayerClass.paly_music(song.id, index)
                router.pushUrl({
                  url: 'pages/Play'
                })
              })
            }
          })
        }
        .width('100%')
        .layoutWeight(1)
        .backgroundColor('rgba(128, 128, 128, 0.2)')
        .backdropBlur(25)
        .borderRadius({ topLeft: 20, topRight: 20 })
        .clip(true)

        // 底部播放栏
        Play_down()
      }
      .width('100%')
      .height('100%')
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#1b1b25')
  }
}