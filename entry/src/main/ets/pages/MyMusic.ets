import { songs } from '../constant/music'
import { SongType } from '../model/music'
import router from '@ohos.router'
import PreferenceUtil from '../vieww/PreferenceUtil'
import { Play_down } from './Play_down'
import AVPlayerClass from '../utils/AVPlayerClass'

const PREF_KEYstartloig2 = 'falseKey'
const PREF_Nane = '633'
const PREF_HISTORY_SONG = 'last_song_history'
const PREF_HISTORY_LIST = 'play_history_list'

@Component
export default struct MyMusic {
  @StorageLink('favoriteUpdated') favoriteUpdated: boolean = false
  @State isLogin: boolean = false
  @State userName: string = ''
  @State favoriteSongs: SongType[] = []
  @State roseliaSongs: SongType[] = []
  @State historySong: SongType | undefined = undefined
  @State historyCount: number = 0

  private isProcessing: boolean = false
  private readonly debounceTime: number = 500

  aboutToAppear() {
    this.checkLoginStatus()
  }

  aboutToDisappear() {
    this.favoriteSongs = []
    this.roseliaSongs = []
  }

  aboutToReappear() {
    this.updateMusicLists()
  }

  private async loadHistory() {
    try {
      const listStr = await PreferenceUtil.getPreferenceValue(PREF_HISTORY_LIST, '')
      if (listStr) {
        const list = JSON.parse(String(listStr)) as SongType[]
        this.historySong = list[0]
        this.historyCount = list.length
      } else {
        const historyStr = await PreferenceUtil.getPreferenceValue(PREF_HISTORY_SONG, '')
        if (historyStr) {
          const parsed = JSON.parse(String(historyStr)) as SongType
          this.historySong = parsed
          this.historyCount = 1
        }
      }
    } catch (err) {
      console.error('load history failed', err)
    }
  }

  updateMusicLists() {
    if (!this.isLogin) return

    try {
      const favorites = songs.filter(song => song.likes)
      const roselia = songs.filter(song => song.author === '李荣浩')

      this.favoriteSongs = favorites
      this.roseliaSongs = roselia
      // 模擬一條播放記錄（隨機歌曲），如果未播放過
      if (!this.historySong) {
        const idx = Math.floor(Math.random() * songs.length)
        this.historySong = songs[idx]
      }
    } catch (err) {
      console.error('Failed to update music lists:', err)
    }
  }

  async checkLoginStatus() {
    if (this.isProcessing) return
    this.isProcessing = true

    try {
      const results = await Promise.all([
        PreferenceUtil.getPreferenceValue(PREF_KEYstartloig2, false),
        PreferenceUtil.getPreferenceValue(PREF_Nane, '')
      ])

      const isLogin = results[0]
      const userName = results[1]

      this.isLogin = Boolean(isLogin)
      if (this.isLogin) {
        this.userName = String(userName)
        await this.loadHistory()
        this.updateMusicLists()
      }
    } catch (err) {
      console.error('Failed to check login status:', err)
    } finally {
      setTimeout(() => {
        this.isProcessing = false
      }, this.debounceTime)
    }
  }

  async logout() {
    if (this.isProcessing) return
    this.isProcessing = true

    try {
      await Promise.all([
        PreferenceUtil.putPreferenceValue(PREF_KEYstartloig2, false),
        PreferenceUtil.putPreferenceValue(PREF_Nane, '')
      ])

      this.isLogin = false
      this.userName = ''
      this.favoriteSongs = []
      this.roseliaSongs = []

      router.pushUrl({
        url: 'pages/login0'
      })
    } catch (err) {
      console.error('Logout failed:', err)
    } finally {
      setTimeout(() => {
        this.isProcessing = false
      }, this.debounceTime)
    }
  }

  @Builder
  private buildLoginButton() {
    Row() {
      Text('立即登录')
        .fontSize(16)
        .fontColor('#fff')
      Image($r('app.media.login2'))
        .width(20)
        .height(20)
        .margin({ left: 8 })
    }
    .margin({ top: 16 })
    .onClick(() => {
      if (!this.isProcessing) {
        router.pushUrl({ url: 'pages/login0' })
      }
    })
  }

  @Builder
  private buildLogoutButton() {
    Row() {
      Image($r('app.media.logout'))
        .width(20)
        .height(20)
        .margin({ right: 8 })
      Text('退出登录')
        .fontSize(16)
        .fontColor('#E91E63')
    }
    .width(140)
    .height(40)
    .borderRadius(20)
    .backgroundColor('rgba(255, 255, 255, 0.1)')
    .justifyContent(FlexAlign.Center)
    .onClick(() => {
      if (!this.isProcessing) {
        AlertDialog.show({
          title: '确认退出',
          message: '确定要退出登录吗？',
          primaryButton: {
            value: '取消',
            action: () => {
              console.info('取消退出')
            }
          },
          secondaryButton: {
            value: '确定',
            action: () => {
              this.logout()
            }
          }
        })
      }
    })
  }

  build() {
    Column() {
      Column() {
        Column() {
          Image(this.isLogin ? $r('app.media.logo_mygo') : $r('app.media.defaultloginimage'))
            .width(100)
            .height(100)
            .borderRadius(50)
            .margin({ top: 20 })
            .onClick(() => {
              if (this.isLogin) {
                router.pushUrl({ url: 'pages/ProfileDetail' })
              } else {
                router.pushUrl({ url: 'pages/login0' })
              }
            })

          if (this.isLogin) {
            Column() {
              Text(this.userName)
                .fontSize(18)
                .fontColor('#fff')
                .margin({ top: 12, bottom: 12 })

              this.buildLogoutButton()
            }
          } else {
            this.buildLoginButton()
          }
        }
        .width('100%')
        .height('35%')
        .backgroundColor('rgba(255, 255, 255, 0.05)')
        .backdropBlur(15)
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)

        if (this.isLogin) {
          Scroll() {
            Column() {
              Row() {
                if (this.favoriteUpdated !== undefined) {
                  Image(this.favoriteSongs[0]?.img || $r('app.media.default_cover'))
                    .width(70)
                    .height(70)
                    .borderRadius(8)
                    .objectFit(ImageFit.Cover)
                }

                Column() {
                  Text('我喜欢的音乐')
                    .fontSize(16)
                    .fontColor('#fff')
                    .fontWeight(FontWeight.Medium)
                }
                .alignItems(HorizontalAlign.Start)
                .padding({ left: 16 })
                .layoutWeight(1)
              }
              .width('100%')
              .padding(12)
              .backgroundColor('rgba(255, 255, 255, 0.08)')
              .backdropBlur(20)
              .borderRadius(12)
              .margin({ top: 16, bottom: 12 })
              .onClick(() => {
                router.pushUrl({
                  url: 'pages/MyFavorites'
                })
              })

              Row() {
                Image(this.roseliaSongs[0]?.img || $r('app.media.guang_gao1'))
                  .width(70)
                  .height(70)
                  .borderRadius(8)
                Column() {
                  Text('李荣浩的歌单')
                    .fontSize(16)
                    .fontColor('#fff')
                    .fontWeight(FontWeight.Medium)
                  Text(`${this.roseliaSongs.length} 首歌曲`)
                    .fontSize(14)
                    .fontColor('#ffffff90')
                    .margin({ top: 4 })
                }
                .alignItems(HorizontalAlign.Start)
                .padding({ left: 16 })
                .layoutWeight(1)
              }
              .width('100%')
              .padding(12)
              .backgroundColor('rgba(255, 255, 255, 0.08)')
              .backdropBlur(20)
              .borderRadius(12)
              .margin({ bottom: 12 })
              .onClick(() => {
                router.pushUrl({
                  url: 'pages/RoseliaPlaylist'
                })
              })
              
              if (this.historySong) {
              Row() {
                  Image(this.historySong.img)
                  .width(70)
                  .height(70)
                  .borderRadius(8)
                  .objectFit(ImageFit.Cover)
                Column() {
                    Text('音乐播放记录')
                    .fontSize(16)
                    .fontColor('#fff')
                    .fontWeight(FontWeight.Medium)

                    .fontSize(14)
                    .fontColor('#ffffff90')
                    .margin({ top: 4 })

                      .fontSize(12)
                      .fontColor('#ffffff60')
                      .margin({ top: 4 })
                }
                .alignItems(HorizontalAlign.Start)
                .padding({ left: 16 })
                .layoutWeight(1)
              }
              .width('100%')
              .padding(12)
              .backgroundColor('rgba(255, 255, 255, 0.08)')
              .backdropBlur(20)
              .borderRadius(12)
              .margin({ bottom: 12 })
                .onClick(() => {
                  router.pushUrl({ url: 'pages/History' })
                })
              }
            }
            .width('100%')
            .padding(16)
          }
          .width('100%')
          .scrollable(ScrollDirection.Vertical)
          .scrollBar(BarState.Auto)
          .scrollBarColor(Color.Gray)
          .scrollBarWidth(4)
          .edgeEffect(EdgeEffect.Spring)
          .height('65%')
          .backgroundColor('rgba(128, 128, 128, 0.1)')
          .backdropBlur(25)
          .borderRadius({ topLeft: 20, topRight: 20 })
        }
      }
      .width('100%')
      .layoutWeight(1)
      .backgroundColor('#1b1b25')

      Play_down()
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#1b1b25')
  }
}