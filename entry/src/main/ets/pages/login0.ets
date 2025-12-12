import { common } from '@kit.AbilityKit'
import { router } from '@kit.ArkUI'
import TaskModel from '../model/TaskModel'
import PreferenceUtil from '../vieww/PreferenceUtil'
import promptAction from '@ohos.promptAction'
import DBHelper from '../utils/DBHelper'

const PREF_KEYstartloig2 = 'falseKey'
const PREF_Nane = '633'
const PREF_USER_PHONE = 'user_phone'

@Entry
@Component
export default struct Login0 {
  @State translateX: number = 0
  @State private isAgreed: boolean = false
  @State verifyCodeButtonEnable: boolean = true
  @State phoneNumber: string = ''
  @State verifyCode: string = ''
  @State Loing: boolean = false
  @State Password: string = ''

  @State anima: number = 0
  @State anima2: number = 0
  @State anima3: number = 0
  @State panSize: number = 300
  @State panX: number = 50
  @State panZhuan: number = -720
  @State biaoY: number = 490

  async aboutToAppear(): Promise<void> {
  }

  build() {
    Column({ space: 20 }) {
      // CD图片部分
      Image($r('app.media.ic_cd'))
        .width(this.panSize)
        .position({ x: this.panX, y: -160 })

      // 下部分模块
      Column({ space: 10 }) {
        Column({ space: 20 }) {
          Image($r('app.media.logo9'))
            .width(150)
            .borderRadius(40)
            .margin({ top: '20%' })
          //Text('Music')
            //.fontColor('#fff')
            //.fontSize(15)
          //Image($r('app.media.loginlogo'))
            //.width('80%')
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
      .position({ x: 0, y: 450 })
      .animation({
        duration: 600
      })

      // 登录模块
      Column({ space: 10 }) {
        Text('欢迎登录')
          .fontSize(40)
          .fontWeight(FontWeight.Bold)
          .fontColor('#fff')

        Divider()

        TextInput({ placeholder: '请输入手机号', text: this.phoneNumber })
          .width('80%')
          .type(InputType.Number)
          .backgroundColor(Color.White)
          .onChange(value => {
            this.phoneNumber = value
          })

        TextInput({ placeholder: '请输入密码' })
          .width('80%')
          .backgroundColor(Color.White)
          .type(InputType.Password)
          .onChange(value => {
            this.Password = value
          })
          .enabled(this.verifyCodeButtonEnable)

        Row() {
          Checkbox()
            .onChange((value) => {
              this.isAgreed = value
            })
          Text("点击代表同意相关使用条例与请求")
            .fontColor('#fff')
        }
        .translate({ x: this.translateX })

        Column({ space: 20 }) {
          // 登录按钮
          Button('登录')
            .width('80%')
            .enabled(this.phoneNumber.length === 11 && this.Password.length > 3 && this.isAgreed)
            .onClick(async () => {
              try {
                const success = await DBHelper.verifyLogin(this.phoneNumber, this.Password)
                if (success) {
                  this.Loing = true
                  PreferenceUtil.putPreferenceValue(PREF_KEYstartloig2, true)
                  PreferenceUtil.putPreferenceValue(PREF_Nane, this.phoneNumber)
                  PreferenceUtil.putPreferenceValue(PREF_USER_PHONE, this.phoneNumber)
                  router.pushUrl({ url: 'pages/Index' })
                } else {
                  promptAction.showToast({ message: '账号或密码错误' })
                }
              } catch (err) {
                promptAction.showToast({ message: '登录失败，请稍后重试' })
              }
            })

          // 注册按钮
          Button('注册新账号')
            .width('80%')
            .backgroundColor('#ffffff')
            .fontColor('#000000')
            .onClick(() => {
              router.pushUrl({ url: 'pages/Register' })
            })

          // 暂时跳过
          Text('暂时跳过')
            .fontColor('#fff')
            .onClick(() => {
              router.pushUrl({
                url: 'pages/Index'
              })
            })
        }
      }
      .width('100%')
      .position({ x: 0, y: 150 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#3b3b3b')
    .backgroundImageSize(ImageSize.Cover)
    .backgroundBlurStyle(BlurStyle.BACKGROUND_ULTRA_THICK)
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
  }
}