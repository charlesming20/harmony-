import common from '@ohos.app.ability.common'
import router from '@ohos.router'
import PreferenceUtil from '../vieww/PreferenceUtil'
import UserPrivacyDialog from '../vieww/UserPrivacyDialog'



const PREF_KEYstartloig2='falseKey'
const PREF_KEY = 'userPrivacyKey'

@CustomDialog
@Entry
@Component
struct Welcom {
  @State Loing: boolean = false
  context = getContext(this) as common.UIAbilityContext
  controller: CustomDialogController = new CustomDialogController({
    builder: UserPrivacyDialog({
      confirm: (): void => this.onConfirm(),
      cancel: (): void => this.exitApp()
    })
  , autoCancel: false
  })

  async aboutToAppear() {

    //播放动画
    this.fhkaishi()


    setTimeout(() => {
      this.controller2.start()
    },800)


    // 1.加载首选项
    //
    this.anima3 = setInterval(async () => {
      let isAgree = await PreferenceUtil.getPreferenceValue(PREF_KEY, false)
      // 2.判断是否同意
      clearInterval(this.anima3)
      if (isAgree) {
        // 2.1.同意，跳转首页
        this.jumpToIndex()
        clearInterval(this.anima3)

      } else {
        // 2.2.不同意，弹窗
        this.controller.open()

      }
    }, 3000)

  }

  async jumpToIndex() {

    setTimeout(async () => {
      let isAgree22 = await PreferenceUtil.getPreferenceValue(PREF_KEYstartloig2, false)
      if (isAgree22) {
        router.replaceUrl({
          url: 'pages/Index'
        })

        console.log('2222222222'+this.Loing)
      }
      else {

        router.replaceUrl({
          url: 'pages/login0'
        })


      }





    }, 1500)
  }

  onConfirm() {
    // 1.保存首选项
    PreferenceUtil.putPreferenceValue(PREF_KEY, true)
    // 2.跳转到首页
    this.jumpToIndex()
  }

  exitApp() {
    // 退出APP
    this.context.terminateSelf()
  }

  @State
  speed: number = 1
  controller2: VideoController = new VideoController()

  @State anima: number = 0
  @State anima2: number = 0
  @State anima3: number = 0
  @State panSize: number = 300
  @State panX: number = 50
  @State panZhuan: number = -720
  @State biaoY: number = 490

  build() {
    Column({ space: 20 }) {

      Image($r('app.media.ic_cd'))
        .width(this.panSize)
        .position({ x: this.panX, y: 20 })//-120大   30小
        .rotate({ angle: this.panZhuan, centerX: '50%', centerY: '50%' })// .margin({ left: '-2%' })
        .animation({
          duration: 600
        })

      Column({ space: 10 }) {

        Column({ space: 20 }) {

          Image($r('app.media.logo9'))
            .width(150)
            .borderRadius(40)
            .margin({ top: '20%' })
          //Text('Music')
            //.fontColor('#fff')
            //.fontSize(26)
          //Image($r('app.media.loginlogo'))
            //.width('88%')
          Blank()

          Text('聆听内心的声音')
            .fontColor('#fff')
            .fontSize(26)
        }
        .height('40%')
        .width('60%')
      }
      .borderRadius(40)
      .width('100%')
      .height('70%')
      .backgroundColor('#3b3b3b')
      .position({ x: 0, y: this.biaoY }) //320上  490下
      .animation({
        duration: 600
      })
      Column({ space: 20 }) {
        Video({
          controller: this.controller2,
          currentProgressRate: this.speed,
        })
          .width('0%')
          .aspectRatio(1.4)

      }
      .width('100%')
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#3b3b3b')
    .backgroundImageSize(ImageSize.Cover)
    .backgroundBlurStyle(BlurStyle.BACKGROUND_ULTRA_THICK)
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
    .backgroundColor('#ad6728')
  }

  fhkaishi() {
    //创建随机数

    this.anima = setInterval(() => {

      animateTo({ duration: 600 }, () => {
        this.panSize = this.panSize + 120
        this.panX = this.panX - 62
        this.panZhuan = this.panZhuan + 80
        this.biaoY = this.biaoY - 50

        if (this.panSize > 599 && this.panX < -100) {
          clearInterval(this.anima)
          this.fhkaishi2()
        }
      })


    }, 260)

  }

  fhkaishi2() {
    this.anima2 = setInterval(() => {
      this.panZhuan = this.panZhuan + 3
    }, 300)

  }
}