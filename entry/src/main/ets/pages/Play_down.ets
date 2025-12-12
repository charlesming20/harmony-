import { PlayState } from '../model/music'
import AVPlayerClass from '../utils/AVPlayerClass'
import { emitter } from '@kit.BasicServicesKit'
import { router } from '@kit.ArkUI'
import Index from '../pages/Index'

@Entry
@Component
export struct Play_down {
  @State plays: Resource = $r('app.media.ic_pause')
  @State plays2: Resource = $r('app.media.ic_start')
  @State playState: PlayState = {} as PlayState
  private isProcessing: boolean = false
  private lastUpdateTime: number = 0
  private readonly updateInterval: number = 100

  aboutToAppear(): void {
    // 初始化时获取当前播放状态
    this.updatePlayState()

    // 监听播放状态变化
    emitter.on({
      eventId: 0
    }, (data) => {
      const currentTime = Date.now()
      if (currentTime - this.lastUpdateTime >= this.updateInterval) {
        this.updatePlayState(data.data as PlayState)
        this.lastUpdateTime = currentTime
      }
    })
  }

  aboutToDisappear() {
    // 清理事件监听
    emitter.off(0)
  }

  private updatePlayState(newState?: PlayState) {
    if (this.isProcessing) return

    this.isProcessing = true
    try {
      if (newState) {
        // 直接赋值属性，不使用展开运算符
        this.playState.duration = newState.duration
        this.playState.time = newState.time
        this.playState.isPlay = newState.isPlay
        this.playState.playMode = newState.playMode
        this.playState.playList = newState.playList
        this.playState.playIndex = newState.playIndex
        this.playState.img = newState.img
        this.playState.name = newState.name
        this.playState.author = newState.author
        this.playState.angle = newState.angle
        this.playState.anglezhen = newState.anglezhen
        this.playState.switchMusic = newState.switchMusic
        this.playState.changpian_post = newState.changpian_post
      } else {
        // 初始化时直接从 AVPlayerClass 获取最新状态
        const currentSong = AVPlayerClass.playList[AVPlayerClass.playIndex]
        if (currentSong) {
          this.playState.duration = AVPlayerClass.duration
          this.playState.time = AVPlayerClass.time
          this.playState.isPlay = AVPlayerClass.isPlay
          this.playState.playMode = AVPlayerClass.getPlayMode()
          this.playState.playList = AVPlayerClass.playList
          this.playState.playIndex = AVPlayerClass.playIndex
          this.playState.img = currentSong.img
          this.playState.name = currentSong.name
          this.playState.author = currentSong.author
          this.playState.angle = AVPlayerClass.angle
          this.playState.anglezhen = AVPlayerClass.anglezhen
          this.playState.switchMusic = AVPlayerClass.switchMusic
          this.playState.changpian_post = AVPlayerClass.changpian_post
          this.playState.ting_start = false  // 添加ting_start属性
        }
      }
    } finally {
      setTimeout(() => {
        this.isProcessing = false
      }, 50)
    }
  }

  build() {
    Row() {
      Row() {
        Stack({ alignContent: Alignment.Center }) {
          Row() {
            Row() {
              Image(this.playState.img || $r('app.media.ic_cd'))
                .width('60%')
                .borderRadius(200)
            }
            .rotate({
              angle: this.playState.angle || 0,
              centerX: '50%',
              centerY: '50%'
            })
            .backgroundImage($r('app.media.ic_cd'))
            .width('66%')
            .backgroundImageSize(ImageSize.Cover)
            .justifyContent(FlexAlign.Center)
            .borderRadius(400)
            .clip(true)
            .aspectRatio(1)
            .animation({
              duration: 500
            })
          }
          .aspectRatio(1)
          .margin({ left: '20%' })
        }
        .position({ x: 45, y: 16 })

        Image(this.playState.img || $r('app.media.ic_cd'))
          .width('13%')
          .borderRadius(6)
          .animation({
            duration: 500
          })
          .position({ x: 26, y: 8 })
      }

      Row() {
        Text(!this.playState.name ? '选择音乐播放吧' : this.playState.name + ' - ' + this.playState.author)
          .fontSize(17)
          .fontColor(Color.White)
          .textAlign(TextAlign.Start)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .margin({ left: -20 })
      }
      .width('43%')
      .height('60%')
      .margin({ left: '34%' })

      Image(this.playState.switchMusic ? this.plays2 : this.plays)
        .fillColor(Color.White)
        .width(45)
        .onClick(() => {
          AVPlayerClass.stop()



        })
    }
    .onClick(() => {
      if (!this.isProcessing) {
        this.isProcessing = true
        try {
          router.pushUrl({
            url: 'pages/Play'
          })
        } finally {
          setTimeout(() => {
            this.isProcessing = false
          }, 300)
        }
      }
    })
    .width('100%')
    .height('9%')
    .backgroundColor('#212529')
  }
}