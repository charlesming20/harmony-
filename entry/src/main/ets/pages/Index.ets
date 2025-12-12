import { songs } from '../constant/music'
import router from '@ohos.router'
import { SongType } from '../model/music'
import AVPlayerClass from '../utils/AVPlayerClass'
import { PlayState } from '../model/music'
import { emitter } from '@kit.BasicServicesKit'
import { Play_down } from './Play_down'
import PreferenceUtil from '../vieww/PreferenceUtil'
import MyMusic from './MyMusic'
import DBHelper from '../utils/DBHelper'
import promptAction from '@ohos.promptAction'
import common from '@ohos.app.ability.common'
import UIAbilityContext from '@ohos.app.ability.UIAbility'

const LI_IMG = 'https://p1.music.126.net/1hepagzoCf-T4e3LWZR99w==/109951163859314307.jpg?param=300y300'

const PREF_KEYstartloig2 = 'falseKey'
const PREF_SONG_id_22 = 'song_id22'
const PREF_KEYstart = 'KEYstart'
const PREF_FAVORITES = 'favorites'  // 添加存储键名
const PREF_USER_PHONE = 'user_phone' // 存储当前登录用户手机号的键

interface DialogResult {
  index: number;
}

@Entry
@Component
export default struct Index {
  @StorageLink('favoriteUpdated') favoriteUpdated: boolean = false
  @State verifyCodeButtonEnable: boolean = true
  @State phoneNumber: string = ''
  @State verifyCode: string = ''
  @State Loing: boolean = false
  @State Password: string = ''
  @State plays: Resource = $r('app.media.ic_pause')
  @State plays2: Resource = $r('app.media.ic_start')
  @State switchMusic: boolean = true
  @Provide currentIndex: number = 0
  @State texColor: string = '#fff'
  @State playState: PlayState = {} as PlayState
  @State songsed22: SongType[] = songs
  @State xiaogio: boolean = true
  static cundex: number = 0
  @State fists: boolean = true
  @State searchText: string = ''
  // 添加轮播图相关变量
  private swiperController: SwiperController = new SwiperController()
  private bannerImages: Resource[] = [
    $r('app.media.guang_gao1'),
    $r('app.media.guang_gao2'),
    $r('app.media.guang_gao3')
  ]

  private updateFavoriteImage() {
    // 强制更新状态
    this.songsed22 = [...songs]
    // 触发重新渲染
    AppStorage.Set<boolean>('favoriteUpdated', !AppStorage.Get<boolean>('favoriteUpdated'))
  }

  private getFavoriteImage(): Resource | string {
    // 获取第一首收藏的歌曲
    const favoriteSong = songs.find(song => song.likes)
    // 如果有收藏的歌曲，返回其封面
    if (favoriteSong) {
      return favoriteSong.img
    }
    // 如果没有收藏的歌曲，返回默认封面
    return $r('app.media.default_cover')
  }
  private isProcessing: boolean = false
  private readonly debounceTime: number = 500


  searchSongs() {
    if (this.searchText.trim() === '') {
      return
    }
    router.pushUrl({
      url: 'pages/SearchResult',
      params: {
        keyword: this.searchText
      }
    })
  }

  async onPageShow() {
    if (this.xiaogio) {
      setTimeout(() => {
        this.songsed22 = songs
        this.dang_music2(this.playState.playIndex)
      }, 3000)
      this.xiaogio = false
    } else {
      setTimeout(() => {
        this.songsed22 = songs
        this.dang_music2(this.playState.playIndex)
      }, 900)
    }
    let isAgree = await PreferenceUtil.getPreferenceValue(PREF_KEYstartloig2, false)
    this.Loing = Boolean(isAgree)
    // 添加对收藏状态的更新
    this.updateFavoriteImage()
  }





  async aboutToAppear(): Promise<void> {
    // 初始化数据库 - 修正上下文获取方式
    try {
      // 直接获取上下文
      const context = getContext(this) as common.UIAbilityContext
      await DBHelper.initDB(context)
    } catch (error) {
      console.error('初始化数据库失败:', error)
    }

    AVPlayerClass.singlePlay(songs)
    this.updateFavoriteImage()

    emitter.on({
      eventId: 0
    }, (data) => {
      this.playState = data.data as PlayState
    })

    let isAgree = await PreferenceUtil.getPreferenceValue(PREF_KEYstart, false)
    if (isAgree) {
      setTimeout(() => {
        AVPlayerClass.Uesdtate()
      }, 1600)
    }

    let isAgree33 = await PreferenceUtil.getPreferenceValue(PREF_KEYstartloig2, false)
    this.Loing = Boolean(isAgree33)

    await this.loadUserFavorites()
  }

  @Builder
  TabBuilder(title: string, targetIndex: number, selectedImg: Resource, normalImg: Resource) {
    Column() {
      Image(this.currentIndex === targetIndex ? selectedImg : normalImg)
        .width(30)
        .aspectRatio(1)
      Text(title)
        .fontSize(13)
        .margin({ top: 4 })
    }
    .width('100%')
    .height(56)
    .border({ width: { top: 1 }, color: '#eee' })
    .justifyContent(FlexAlign.Center)
    .onClick(() => {
      this.currentIndex = targetIndex;
    })
  }


  build() {
    Tabs({ index: this.currentIndex, barPosition: BarPosition.End }) {
      TabContent() {
        Column() {
          // 搜索栏
          Row() {
            TextInput({
              placeholder: '搜索歌曲/歌手',
              text: this.searchText
            })
              .backgroundColor('#2a2a2a')
              .height(40)
              .borderRadius(20)
              .padding({ left: 15, right: 15 })
              .layoutWeight(1)
              .placeholderColor('#666')
              .fontColor('#fff')
              .onChange((value: string) => {
                this.searchText = value
              })

            Image($r('app.media.ic_search'))
              .width(24)
              .height(24)
              .margin({ left: 10 })
              .fillColor('#fff')
              .onClick(() => this.searchSongs())
          }
          .padding(15)
          .width('100%')
          .backgroundColor('#1b1b25')

          Scroll() {
            Column() {
              // 轮播图部分
              Stack() {
                Swiper(this.swiperController) {
                  ForEach(this.bannerImages, (image: Resource) => {
                    Stack() {
                      Image(image)
                        .width('100%')
                        .height(150)
                        .borderRadius(5)
                        .objectFit(ImageFit.Cover)
                        .shadow({
                          radius: 8,
                          color: '#00000040',
                          offsetX: 0,
                          offsetY: 4
                        })
                    }
                  })
                }
                .width('100%')
                .height(160)
                .margin({ top: 8, bottom: 16 })
                .borderRadius(12)
                .autoPlay(true)
                .interval(3000)
                .indicator(true)
                .loop(true)
                .duration(500)
                .indicatorStyle({
                  bottom: 8,
                  color: '#ffffff60',
                  selectedColor: Color.White,
                  size: 8,
                })
              }
              .width('100%')
              .height(180)
              .padding({ left: '4%', right: '4%' })
              .backgroundColor('#2d2d2d')


              // 推荐部分
              Column() {
                // 推荐标题
                Text('推荐')
                  .fontSize(24)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#fff')
                  .padding({ left: 16, top: 20, bottom: 16 })
                  .width('100%')

                // 推荐卡片容器
                Row() {
                  // 每日推荐卡片
                  Column() {
                    // 标题栏
                    Row({ space: 8 }) {
                      Image($r('app.media.ic_calendar'))
                        .width(20)
                        .height(20)
                        .fillColor('#fff')
                      Text('每日推荐')
                        .fontSize(16)
                        .fontWeight(FontWeight.Medium)
                        .fontColor('#fff')
                    }
                    .width('100%')
                    .padding(12)

                    // 随机显示一首歌的封面（改为李荣浩）
                    Stack() {
                      Image(LI_IMG)
                        .width('100%')
                        .height(140)
                        .borderRadius(8)
                        .objectFit(ImageFit.Cover)

                      // 渐变遮罩
                      Column()
                        .width('100%')
                        .height(140)
                        .borderRadius(8)
                        .linearGradient({
                          angle: 90,
                          colors: [['rgba(0,0,0,0.6)', 0], ['transparent', 0.5]]
                        })
                    }
                  }
                  .width('48%')
                  .backgroundColor('#2a2a2a')
                  .borderRadius(12)
                  .margin({ right: 8 })
                  .onClick(() => {
                    router.pushUrl({
                      url: 'pages/DailyRecommend'
                    })
                  })

                  // 我的收藏卡片
                  Column() {
                    // 标题栏
                    Row({ space: 8 }) {
                      Image($r('app.media.like_yes'))
                        .width(20)
                        .height(20)
                        .fillColor('#fff')
                      Text('我的收藏')
                        .fontSize(16)
                        .fontWeight(FontWeight.Medium)
                        .fontColor('#fff')
                    }
                    .width('100%')
                    .padding(12)

                    // 显示收藏封面（改为李荣浩）
                    Stack() {
                      Image(LI_IMG)
                        .width('100%')
                        .height(140)
                        .borderRadius(8)
                        .objectFit(ImageFit.Cover)


                      // 渐变遮罩
                      Column()
                        .width('100%')
                        .height(140)
                        .borderRadius(8)
                        .linearGradient({
                          angle: 90,
                          colors: [['rgba(0,0,0,0.6)', 0], ['transparent', 0.5]]
                        })
                    }
                  }
                  .width('48%')
                  .backgroundColor('#2a2a2a')
                  .borderRadius(12)
                  .margin({ left: 8 })
                  .onClick(() => {
                    router.pushUrl({
                      url: 'pages/MyFavorites'
                    })
                  })
                }
                .width('100%')
                .padding({ left: 16, right: 16 })

                // 排行榜标题
                Text('排行榜')
                  .fontSize(24)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#fff')
                  .padding({ left: 16, top: 24, bottom: 16 })
                  .width('100%')

                // 排行榜入口：中国榜 / 欧美榜
                Row({
                  space: 12
                }) {
                  Column() {
                    Image($r('app.media.ic_chart1'))
                      .width(72)
                      .height(72)
                      .objectFit(ImageFit.Cover)
                      .margin({ bottom: 8 })
                    Text('中国排行榜')
                      .fontSize(16)
                      .fontColor('#fff')
                      .textAlign(TextAlign.Center)
                  }
                  .width('48%')
                  .padding(16)
                  .onClick(() => {
                    router.pushUrl({ url: 'pages/ChinaChart' })
                  })
                  .backgroundColor('#2a2a2a')
                  .borderRadius(10)

                  Column() {
                    Image($r('app.media.ic_chart'))
                      .width(72)
                      .height(72)
                      .objectFit(ImageFit.Cover)
                      .margin({ bottom: 8 })
                    Text('欧美排行榜')
                      .fontSize(16)
                      .fontColor('#fff')
                      .textAlign(TextAlign.Center)
                  }
                  .width('48%')
                  .padding(16)
                  .onClick(() => {
                    router.pushUrl({ url: 'pages/GlobalChart' })
                  })
                  .backgroundColor('#2a2a2a')
                  .borderRadius(10)
                }
                .padding({ left: 16, right: 16, bottom: 24 })
                .margin({ top: 8 })
                .width('100%')
              }
              .width('100%')
              .backgroundColor('#1b1b25')
            }
          }
          .scrollBar(BarState.Off)
        }
        .width('100%')
        .height('100%')
        .backgroundColor('#1b1b25')
      }
      .tabBar(this.TabBuilder('首页', 0, $r('app.media.MaterialSymbolsHomeAndGardenRounded'),
        $r('app.media.MaterialSymbolsHomeAndGardenOutlineRounded')))

      TabContent() {
        Column() {
          Column() {
            Column() {
              Text('发现')
                .fontColor('#fff')
                .fontSize(26)
              Blank()
            }
            .width('100%')
            .padding(24)

            Row() {
              List({ space: 10 }) {
                ForEach(songs, (song: SongType, idem) => {
                  ListItem() {
                    Row() {
                      Image(song.img)
                        .width(60)
                        .borderRadius(8)
                      Column({ space: 10 }) {
                        Text(song.name)
                          .textAlign(TextAlign.Start)
                          .fontColor(this.songsed22[idem].color)
                          .maxLines(1)
                          .textOverflow({ overflow: TextOverflow.Ellipsis })
                          .width('90%')
                        Row({ space: 5 }) {
                          Text(song.author)
                            .fontColor('#fff')
                            .fontSize(15)
                          Text('黑胶唱片')
                            .fontSize(14)
                            .fontColor(Color.Orange)
                            .padding({
                              left: 8,
                              right: 8,
                              top: 2,
                              bottom: 2
                            })
                            .borderRadius(6)
                            .border({
                              width: 1,
                              color: Color.Orange
                            })
                        }
                      }
                      .padding({
                        left: 16
                      })
                      .layoutWeight(1)
                      .alignItems(HorizontalAlign.Start)

                      Row({ space: 5 }) {
                        if (this.songsed22[idem].present) {
                          Image($r('app.media.dong'))
                            .width(45)
                        }
                        Blank()
                        // 修改收藏按钮的点击事件（当前是已收藏状态）
                        if (this.songsed22[idem].likes) {
                          Image($r('app.media.like_yes'))
                            .width(30)
                            .onClick(async () => {
                              try {
                                // 检查登录状态
                                const isLoggedIn = await PreferenceUtil.getPreferenceValue(PREF_KEYstartloig2, false)
                                const userPhone = await PreferenceUtil.getPreferenceValue(PREF_USER_PHONE, '')

                                if (!isLoggedIn || !userPhone) {
                                  // 简化提示方案
                                  promptAction.showToast({
                                    message: '请先登录后再操作',
                                    duration: 3000
                                  })

                                  // 询问用户是否跳转到登录页
                                  promptAction.showDialog({
                                    title: '提示',
                                    message: '是否前往登录页面？',
                                    buttons: [
                                      {
                                        text: '取消',
                                        color: '#666666'
                                      },
                                      {
                                        text: '确定',
                                        color: '#3478f6'
                                      }
                                    ]
                                  })
                                    .then((result: DialogResult) => {
                                      if (result.index === 1) {
                                        router.pushUrl({ url: 'pages/login0' })
                                      } else {
                                        console.info('用户取消登录')
                                      }
                                    })
                                    .catch((err: Error) => {
                                      console.error('对话框错误:', err.message)
                                    })

                                  return
                                }

                                // 已登录状态下取消收藏
                                await DBHelper.removeFavorite(userPhone as string, String(songs[idem].id))
                                songs[idem].likes = false

                                this.songsed22 = [...songs]
                                AppStorage.Set<boolean>('favoriteUpdated', !AppStorage.Get<boolean>('favoriteUpdated'))
                              } catch (error) {
                                console.error('更新收藏状态失败:', error)
                              }
                            })
                        } else {
                          Image($r('app.media.like_no'))
                            .width(30)
                            .onClick(async () => {
                              try {
                                // 检查登录状态
                                const isLoggedIn = await PreferenceUtil.getPreferenceValue(PREF_KEYstartloig2, false)
                                const userPhone = await PreferenceUtil.getPreferenceValue(PREF_USER_PHONE, '')

                                if (!isLoggedIn || !userPhone) {
                                  // 简化提示方案
                                  promptAction.showToast({
                                    message: '请先登录后再操作',
                                    duration: 3000
                                  })

                                  // 询问用户是否跳转到登录页
                                  promptAction.showDialog({
                                    title: '提示',
                                    message: '是否前往登录页面？',
                                    buttons: [
                                      {
                                        text: '取消',
                                        color: '#666666'
                                      },
                                      {
                                        text: '确定',
                                        color: '#3478f6'
                                      }
                                    ]
                                  })
                                    .then((result: DialogResult) => {
                                      if (result.index === 1) {
                                        router.pushUrl({ url: 'pages/login0' })
                                      } else {
                                        console.info('用户取消登录')
                                      }
                                    })
                                    .catch((err: Error) => {
                                      console.error('对话框错误:', err.message)
                                    })

                                  return
                                }

                                // 已登录状态下添加收藏
                                await DBHelper.addFavorite(userPhone as string, String(songs[idem].id))
                                songs[idem].likes = true

                                this.songsed22 = [...songs]
                                AppStorage.Set<boolean>('favoriteUpdated', !AppStorage.Get<boolean>('favoriteUpdated'))
                              } catch (error) {
                                console.error('更新收藏状态失败:', error)
                              }
                            })
                        }
                        Blank()
                        Image($r('app.media.ic_more'))
                          .width(20)
                      }
                    }
                  }
                  .onClick(async () => {
                    this.dang_music(idem)
                    router.pushUrl({
                      url: 'pages/Play',
                    })
                    router.RouterMode.Standard
                    AVPlayerClass.paly_music(song.id, idem)
                  })
                })
                ListItem() {
                  Column() {
                    Text('共有' + songs.length + '首歌 ')
                      .padding(6)
                      .width('100%')
                      .fontColor('#ccc')
                      .textAlign(TextAlign.Center)
                    Text('没有更多啦~')
                      .padding(8)
                      .width('100%')
                      .fontColor('#ccc')
                      .textAlign(TextAlign.Center)
                  }
                }
              }
              .width('100%')
              .height('100%')
              .padding({
                left: 24,
                right: 24
              })
            }
            .layoutWeight(1)
          }
          .width('100%')
          .height('100%')
          .backgroundColor('#1b1b25')
          .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])

          Play_down()
            .margin({ top: '-18%' })
        }
      }
      .tabBar(this.TabBuilder('发现', 1, $r('app.media.MaterialSymbolsRecommendSharp'),
        $r('app.media.MaterialSymbolsRecommendOutlineSharp')))

      TabContent() {
        MyMusic()
      }
      .tabBar(this.TabBuilder('我的音乐', 2, $r('app.media.FluentPerson32Filled'),
        $r('app.media.defaultloginimage')))
    }
    .barMode(BarMode.Fixed)
    .padding({ bottom: 0 })
  }

  public async dang_music(valu: number) {
    for (let i = 0; i < songs.length; i++) {
      songs[i].present = false
      songs[i].color = '#dfdfdf'
    }
    songs[valu].present = true
    songs[valu].color = 'red'
    this.songsed22 = songs
  }

  public async dang_music2(valu: number) {
    let newid = await PreferenceUtil.getPreferenceValue(PREF_SONG_id_22, valu)
    for (let i = 0; i < songs.length; i++) {
      songs[i].present = false
      songs[i].color = '#dfdfdf'
    }
    songs[valu].present = true
    songs[valu].color = 'red'
  }

  async loadUserFavorites() {
    try {
      // 检查登录状态
      const isLoggedIn = await PreferenceUtil.getPreferenceValue(PREF_KEYstartloig2, false)
      if (!isLoggedIn) return;

      const userPhone = await PreferenceUtil.getPreferenceValue(PREF_USER_PHONE, '')
      if (!userPhone) return;

      // 获取当前用户的收藏列表
      const favoriteIds = await DBHelper.getFavorites(userPhone as string)

      // 更新全局歌曲收藏状态
      songs.forEach(song => {
        song.likes = favoriteIds.includes(String(song.id))
      })

      // 更新UI
      this.songsed22 = [...songs]
      AppStorage.Set<boolean>('favoriteUpdated', !AppStorage.Get<boolean>('favoriteUpdated'))

      console.info(`已加载用户${userPhone}的收藏记录: ${favoriteIds.length}首`)
    } catch (error) {
      console.error('加载用户收藏失败:', error)
    }
  }
}