import { songs } from '../constant/music'
import { SongType } from '../model/music'
import router from '@ohos.router'
import { Play_down } from './Play_down'
import AVPlayerClass from '../utils/AVPlayerClass'
import PreferenceUtil from '../vieww/PreferenceUtil'
import DBHelper from '../utils/DBHelper'

const PREF_FAVORITES = 'favorites'  // 添加存储键名
const PREF_USER_PHONE = 'user_phone' // 存储当前登录用户手机号的键
const PREF_KEYstartloig2 = 'isLoggedIn' // 添加新的键

@Entry
@Component
struct MyFavorites {
  @State favoriteSongs: SongType[] = songs.filter(song => song.likes)
  @State isManageMode: boolean = false

  aboutToAppear() {
    // 页面加载时读取收藏状态
    this.loadFavorites()
  }

  // 加载收藏的歌曲
  async loadFavorites() {
    try {
      // 检查登录状态
      const isLoggedIn = await PreferenceUtil.getPreferenceValue(PREF_KEYstartloig2, false)
      if (!isLoggedIn) {
        console.error('用户未登录')
        // 可以跳转到登录页或显示提示
        return
      }

      // 获取当前登录用户的手机号
      const userPhone = await PreferenceUtil.getPreferenceValue(PREF_USER_PHONE, '')
      if (!userPhone) {
        console.error('无法获取用户手机号')
        return
      }

      // 使用数据库获取该用户的收藏
      const favoriteIds = await DBHelper.getFavorites(userPhone as string)

      // 更新UI
      this.favoriteSongs = songs.filter(song => favoriteIds.includes(String(song.id)))

      // 更新全局歌曲收藏状态
      songs.forEach(song => {
        song.likes = favoriteIds.includes(String(song.id))
      })

      // 通知其他页面收藏状态已更新
      AppStorage.Set<boolean>('favoriteUpdated', !AppStorage.Get<boolean>('favoriteUpdated'))
    } catch (error) {
      console.error('加载收藏失败:', error)
    }
  }

  async removeFavorite(index: number) {
    try {
      const songId = this.favoriteSongs[index].id
      const userPhone = await PreferenceUtil.getPreferenceValue(PREF_USER_PHONE, '')
      if (!userPhone) {
        console.error('用户未登录或无法获取手机号')
        return
      }

      // 使用数据库移除收藏
      await DBHelper.removeFavorite(userPhone as string, songId)

      // 更新UI
      const originalIndex = songs.findIndex(song => song.id === songId)
      if (originalIndex !== -1) {
        songs[originalIndex].likes = false
      }

      this.favoriteSongs = this.favoriteSongs.filter((_, i) => i !== index)
      AppStorage.Set<boolean>('favoriteUpdated', !AppStorage.Get<boolean>('favoriteUpdated'))
    } catch (error) {
      console.error('移除收藏失败:', error)
    }
  }

  build() {
    Stack() {
      // 背景图（使用第一首收藏歌曲的封面）
      Image(this.favoriteSongs[0]?.img || $r('app.media.default_cover'))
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

        // 收藏信息部分
        Row() {
          Image(this.favoriteSongs[0]?.img || $r('app.media.default_cover'))
            .width(120)
            .height(120)
            .borderRadius(12)
            .objectFit(ImageFit.Cover)

          Column() {
            Text('我喜欢的音乐')
              .fontSize(24)
              .fontWeight(FontWeight.Bold)
              .fontColor('#fff')

            Text(`${this.favoriteSongs.length} 首歌曲`)
              .fontSize(14)
              .fontColor('#ffffff90')
              .margin({ top: 8 })

            Row({ space: 8 }) {
              Text('管理')
                .fontSize(14)
                .fontColor('#fff')

              Image($r('app.media.ic_list'))
                .width(20)
                .height(20)
                .fillColor('#fff')
            }
            .margin({ top: 16 })
            .onClick(() => {
              this.isManageMode = !this.isManageMode
            })
            .margin({ top: 16 })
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
          ForEach(this.favoriteSongs, (song: SongType, index: number) => {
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

                if (this.isManageMode) {
                  Image($r('app.media.ic_remove'))
                    .width(24)
                    .height(24)
                    .fillColor('#ff4444')
                    .onClick(() => {
                      this.removeFavorite(index)
                    })
                }
              }
              .width('100%')
              .padding(12)
              .onClick(() => {
                if (!this.isManageMode) {
                  // 点击播放歌曲
                  AVPlayerClass.paly_music(song.id, index)
                  router.pushUrl({
                    url: 'pages/Play'
                  })
                }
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