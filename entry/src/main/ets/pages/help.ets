import { songs } from '../constant/music'
import { SongType } from '../model/music'
import router from '@ohos.router'
import AVPlayerClass from '../utils/AVPlayerClass'

// 定义ACG歌单类型
interface ACGPlaylistType {
  id: string
  name: string
  description: string
  coverImg: string
  songIds: string[]
}

@Entry
@Component
export default struct ACGPlaylist {
  @State message: string = 'Hello World';
  @State acgPlaylists: ACGPlaylistType[] = [
    {
      id: '001',
      name: '次元日报',
      description: '每日更新的动漫音乐推荐',
      coverImg: '$r(app.media.logo_mygo)',
      songIds: ['0000', '0001', '0002', '0003', '0004', '0005']
    },
    {
      id: '002',
      name: '10s经典回顾',
      description: '经典ACG音乐回顾',
      coverImg: '$r(app.media.logo_mygo1)',
      songIds: ['0006', '0007', '0008', '0009', '0010', '0011']
    },
    {
      id: '003',
      name: '抖腿向那些燃爆',
      description: '超燃ACG音乐合集',
      coverImg: '$r(app.media.logo_dream)',
      songIds: ['0012', '0013', '0014', '0015', '0016', '0017']
    }
  ]

  // 根据歌单ID获取歌曲列表
  getPlaylistSongs(playlistId: string): SongType[] {
    const playlist = this.acgPlaylists.find(p => p.id === playlistId)
    if (playlist) {
      return songs.filter(song => playlist.songIds.includes(song.id))
    }
    return []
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
            Image($r('app.media.logo'))
              .width(24)
              .height(24)
              .fillColor('#fff')
            Text('ACG歌单')
              .fontSize(20)
              .fontColor('#fff')
          }
        }
      }
      .width('100%')
      .height(56)
      .padding({ left: 16, right: 16 })
      .backgroundColor('#1b1b25')

      // 歌单列表
      List() {
        ForEach(this.acgPlaylists, (playlist: ACGPlaylistType) => {
          ListItem() {
            Column() {
              // 歌单封面和标题
              Stack() {
                Image(playlist.coverImg)
                  .width('100%')
                  .height(200)
                  .objectFit(ImageFit.Cover)

                Column() {
                  Text(playlist.name)
                    .fontSize(28)
                    .fontWeight(FontWeight.Bold)
                    .fontColor('#fff')
                  Text(playlist.description)
                    .fontSize(14)
                    .fontColor('#ffffff80')
                    .margin({ top: 8 })
                }
                .padding(20)
                .width('100%')
                .height('100%')
                .linearGradient({
                  angle: 90,
                  colors: [['rgba(0,0,0,0.6)', 0], ['transparent', 0.5]]
                })
                .alignItems(HorizontalAlign.Start)
                .justifyContent(FlexAlign.End)
              }

              // 歌单歌曲列表
              Column() {
                Text('歌曲列表')
                  .fontSize(18)
                  .fontWeight(FontWeight.Medium)
                  .fontColor('#fff')
                  .margin({ top: 16, bottom: 12, left: 16 })

                ForEach(this.getPlaylistSongs(playlist.id), (song: SongType, index: number) => {
                  Row() {
                    Text((index + 1).toString())
                      .fontSize(16)
                      .fontColor('#ffffff80')
                      .width(30)
                      .margin({ left: 16 })

                    Image(song.img)
                      .width(48)
                      .height(48)
                      .borderRadius(6)
                      .margin({ left: 12 })

                    Column({ space: 4 }) {
                      Text(song.name)
                        .fontSize(16)
                        .fontColor('#fff')
                        .maxLines(1)
                        .textOverflow({ overflow: TextOverflow.Ellipsis })

                      Text(song.author)
                        .fontSize(14)
                        .fontColor('#ffffff80')
                    }
                    .layoutWeight(1)
                    .margin({ left: 12 })

                    Image($r('app.media.ic_play_small'))
                      .width(24)
                      .height(24)
                      .fillColor('#fff')
                      .margin({ right: 16 })
                  }
                  .width('100%')
                  .height(60)
                  .alignItems(VerticalAlign.Center)
                  .onClick(() => {
                    // 播放歌曲
                    AVPlayerClass.paly_music(song.id, index)
                    router.pushUrl({
                      url: 'pages/Play'
                    })
                  })
                })
              }
            }
            .backgroundColor('#1b1b25')
          }
          .margin({ bottom: 20 })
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
