import { songs } from '../constant/music'
import { PlayState } from '../model/music'
import AVPlayerClass from '../utils/AVPlayerClass'
import { emitter } from '@kit.BasicServicesKit'
import { router } from '@kit.ArkUI'
import PreferenceUtil from '../vieww/PreferenceUtil'
const PREF_FAVORITES = 'favorites'

@Entry
@Component
struct Play {
  @State idtimes: number = 0
  @State starttimes: number = 0
  @State playState: PlayState = {} as PlayState
  @State plays: Resource = $r('app.media.ic_pause')
  @State plays2: Resource = $r('app.media.ic_start')
  @State switchMusic: boolean = this.playState.switchMusic
  @State switch_stoe_Music: boolean = true
  @State changpian: number = 105
  //进度条
  @State Slider_value: number = this.playState.time
  @State Slider_max: number = this.playState.duration
  @State Slider_value22: number = 200
  @StorageLink('favoriteUpdated') favoriteUpdated: boolean = false
  @State isLiked: boolean = false // 新增状态跟踪当前歌曲是否收藏
  @State playMode: number = 0  // 0: 顺序播放, 1: 单曲循环, 2: 随机播放
  @State playModeIcon: Resource = $r('app.media.ic_auto')  // 当前显示的图标

  private isProcessing: boolean = false
  private cleanupTimer: number = 0



  aboutToDisappear() {
    // 清理资源
    emitter.off(0)
    if (this.cleanupTimer) {
      clearTimeout(this.cleanupTimer)
    }
  }

  // 添加防抖方法
  private debounceUpdateState(fn: Function) {
    if (this.cleanupTimer) {
      clearTimeout(this.cleanupTimer)
    }
    this.cleanupTimer = setTimeout(() => {
      fn()
    }, 500)
  }



  // 添加方法检查歌曲是否被收藏
  async checkIfLiked() {
    try {
      let favoritesStr = await PreferenceUtil.getPreferenceValue(PREF_FAVORITES, '[]')
      let favoriteIds: number[] = JSON.parse(favoritesStr as string)
      // 使用 playIndex 替代 id
      this.isLiked = favoriteIds.includes(Number(songs[this.playState.playIndex].id))
    } catch (error) {
      console.error('检查收藏状态失败:', error)
    }
  }

  onPageShow(): void {

    AVPlayerClass.last_songis()

    setTimeout(() => {

      AVPlayerClass.updateState()
      this.checkIfLiked()
      console.log('testTag  ' + this.playState.name)
    }, 300)

  }

  async aboutToAppear(): Promise<void> {

    emitter.on({
      eventId: 0
    }, (data) => {
      this.playState = data.data as PlayState
      this.Slider_value = this.playState.time
      this.Slider_max = this.playState.duration
      this.changpian = this.playState.changpian_post
      this.checkIfLiked()
      emitter.on({
        eventId: 0
      }, (data) => {
        this.playState = data.data as PlayState
        this.checkIfLiked() // 每次播放状态更新时检查收藏状态
      })
    })
  }

  starttimesmoev(stoetime: number) {

    if (this.switch_stoe_Music) {
      this.starttimes = stoetime
      return `${this.number2time(this.starttimes)}`

    } else {
      this.starttimes = this.idtimes
      return `${this.number2time(this.starttimes)}`
    }


  }

  handleTouchclick(event: TouchEvent) {

    switch (event.type) {
      case TouchType.Up:

        this.switch_stoe_Music = true
        AVPlayerClass.tiao(this.idtimes)
        break

      case TouchType.Down:
        AVPlayerClass.tiao(this.idtimes)
        this.switch_stoe_Music = false

        break


    }


  }

  number2time(number: number) {
    //   '00:00'    71001  -> 71  59000 -> 59
    //   1.毫秒转秒
    const second = Math.floor(number / 1000)
    // 2 -》 59s 00:59   61s 01:01
    if (second >= 60) {
      //  61s /60  1.01 => 1   -> 01   01:00
      const m = Math.floor(second / 60)

      if (second % 60 < 10) {
        return `${m.toString().padStart(2, '0')}:0${second % 60}`
      } else {
        return `${m.toString().padStart(2, '0')}:${second % 60}`
      }
    } else {
      return `00:${second.toString().padStart(2, '0')}`
    }
  }

  // 切换播放模式的方法
  switchPlayMode() {
    this.playMode = (this.playMode + 1) % 3
    switch (this.playMode) {
      case 0:
        this.playModeIcon = $r('app.media.ic_auto')
        break
      case 1:
        this.playModeIcon = $r('app.media.ic_repeat')
        break
      case 2:
        this.playModeIcon = $r('app.media.ic_random')
        break
    }
    // 通知播放器更新播放模式
    AVPlayerClass.setPlayMode(this.playMode)
  }


  build() {
    // 播放
    Column() {
      Row() {
        if (this.playState.img) {
          // 图片
          Stack({ alignContent: Alignment.Top }) {
            Row() {
              Row() {
                Image(this.playState.img)
                  .width('70%')
                  .borderRadius(400)
              }
              //旋转
              .rotate({ angle: this.playState.angle, centerX: '50%', centerY: '50%' })
              .backgroundImage($r('app.media.ic_cd'))
              .backgroundImageSize(ImageSize.Cover)
              .justifyContent(FlexAlign.Center)
              .width('100%')
              .borderRadius(400)
              .clip(true)
              .aspectRatio(1)
              .animation({
                duration: 500
              })
            }
            .margin({
              top: 50
            })
            .width('55%')
            .aspectRatio(1)
            .justifyContent(FlexAlign.Center)
            .padding(24)

          }

          .position({ x: this.changpian, y: 107 })

          .animation({
            duration: 500
          })

        }


        Image(this.playState.img)
          .width('55%')
          .borderRadius(20)
          .position({ x: this.playState.anglezhen, y: 150 })//    .position({x:80,y:150})
          .animation({
            duration: 500
          })
      }


      // 歌曲信息
      Stack() {
        // 第一个
        Column({ space: 8 }) {
          Text(this.playState.name)
            .fontSize(28)
            .fontWeight(FontWeight.Bold)
            .fontColor('#4bb0c4')
          Text(this.playState.author)
            .fontSize(18)
            .fontColor('#4bb0c4')
        }
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
        .zIndex(1)

        // 第二个
        Column({ space: 8 }) {
          Text(this.playState.name)
            .fontSize(28)
            .fontWeight(FontWeight.Bold)
            .fontColor('#ec5c87')
          Text(this.playState.author)
            .fontSize(18)
            .fontColor('#ec5c87')
        }
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
        .zIndex(2)

        // 第三个
        Column({ space: 8 }) {
          Text(this.playState.name)
            .fontSize(28)
            .fontWeight(FontWeight.Bold)
            .fontColor(Color.White)
          Text(this.playState.author)
            .fontSize(18)
            .fontColor(Color.White)
        }
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
        .zIndex(3)
      }
      .layoutWeight(1)
      .margin({ top: '90%' })

      // 操作
      Row() {
        Badge({ value: '99+', style: { badgeSize: 12, badgeColor: '#45CCCCCC' } }) {
          Image(this.isLiked ? $r('app.media.ic_like_yes') : $r('app.media.ic_like_no'))
            .fillColor(Color.Red)
            .width(30)
            .onClick(async () => {
              try {
                let favoritesStr = await PreferenceUtil.getPreferenceValue(PREF_FAVORITES, '[]')
                let favoriteIds: number[] = JSON.parse(favoritesStr as string)

                if (this.isLiked) {
                  // 取消收藏
                  favoriteIds = favoriteIds.filter(id => id !== Number(songs[this.playState.playIndex].id))
                  songs[this.playState.playIndex].likes = false
                } else {
                  // 添加收藏
                  if (!favoriteIds.includes(Number(songs[this.playState.playIndex].id))) {
                    favoriteIds.push(Number(songs[this.playState.playIndex].id))
                  }
                  songs[this.playState.playIndex].likes = true
                }

                await PreferenceUtil.putPreferenceValue(PREF_FAVORITES, JSON.stringify(favoriteIds))
                this.isLiked = !this.isLiked
                AppStorage.Set<boolean>('favoriteUpdated', !AppStorage.Get<boolean>('favoriteUpdated'))
              } catch (error) {
                console.error('更新收藏状态失败:', error)
              }
            })
        }


        Badge({ value: '10W', style: { badgeSize: 12, badgeColor: '#45cccccc' } }) {
          Image($r("app.media.ic_comment_o"))
            .fillColor(Color.White)
            .width(30)
            .onClick(()=>{

              router.pushUrl({
                url: 'pages/comments'
              })

            })
        }

        Badge({ value: 'hot', style: { badgeSize: 12, badgeColor: '#a8ff3131' } }) {
          Image($r("app.media.ic_bells_o"))
            .fillColor(Color.White)
            .width(30)
        }

        Badge({ value: 'vip', style: { badgeSize: 12, badgeColor: '#b7efd371' } }) {
          Image($r("app.media.ic_download_o"))
            .fillColor(Color.White)
            .width(30)
        }
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceAround)

      // 播放
      Column() {
        // 进度条
        Row({ space: 4 }) {

          Text(this.starttimesmoev(this.Slider_value))
            .fontSize(12)
            .fontColor(Color.White)
          Slider({
            value: this.Slider_value,
            //   value: this.playState.time,
            min: 0,

            max: this.Slider_max,
            //   max: this.playState.duration,
            step: 2

          })

            .animation({
              duration: 10
            })
            .onChange(value => {
              this.idtimes = value

              //跳进度条
              //    this.tiao_music(this.idtimes)

            })
            .layoutWeight(1)
            .blockColor(Color.White)
            .selectedColor(Color.White)
            .trackColor('#ccc5c5c5')
            .trackThickness(2)
            .onTouch(this.handleTouchclick.bind(this))

          //  Text(this.starttimesmoev(this.Slider_value))
          Text(this.number2time(this.playState.duration))
            .fontSize(12)
            .fontColor(Color.White)
        }
        .width('100%')
        .padding(24)

        // 切换
        Row() {
          Image(this.playModeIcon)
            .fillColor(Color.White)
            .width(30)
            .onClick(() => {
              this.switchPlayMode()
            })

          Image($r("app.media.ic_prev"))
            .fillColor(Color.White)
            .width(30)
            .onClick(() => {
              this.switchMusic = true
              this.plays = $r('app.media.ic_pause')
              AVPlayerClass.last_muics()
            })

          // 播放按钮
          Image(this.playState.switchMusic ? this.plays2 : this.plays)
            .fillColor(Color.White)
            .width(70)
            .onClick(() => {
              AVPlayerClass.stop()
            })

          // 下一首
          Image($r('app.media.ic_next'))
            .fillColor(Color.White)
            .width(30)
            .onClick(() => {


              this.switchMusic = true
              this.plays = $r('app.media.ic_pause')
              AVPlayerClass.next_muics()
            })
          // 播放列表
          Image($r('app.media.ic_song_list'))
            .fillColor(Color.White)
            .width(30)

        }
        .width('100%')
        .padding({
          bottom: 24
        })

        .justifyContent(FlexAlign.SpaceAround)
      }
      .width('100%')
    }
    .width('100%')
    .height('100%')
    .backgroundImage(this.playState.img)
    .backgroundImageSize(ImageSize.Cover)
    .backgroundBlurStyle(BlurStyle.BACKGROUND_ULTRA_THICK)
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])

    .animation({
      duration: 500
    })
  }
}


