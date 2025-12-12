import router from '@ohos.router'
import DBHelper from '../utils/DBHelper'
import promptAction from '@ohos.promptAction'

@Entry
@Component
struct Register {
  @State phoneNumber: string = ''
  @State password: string = ''
  @State confirmPassword: string = ''

  build() {
    Stack({ alignContent: Alignment.Center }) {

      Column() {
        // 标题
        Text('注册账号')
          .fontSize(28)
          .fontWeight(FontWeight.Bold)
          .margin({ top: 50, bottom: 30 })

        // 输入框
        TextInput({ placeholder: '请输入手机号' })
          .type(InputType.Number)
          .width('80%')
          .height(40)
          .margin({ bottom: 20 })
          .onChange((value: string) => {
            this.phoneNumber = value
          })

        TextInput({ placeholder: '请输入密码' })
          .type(InputType.Password)
          .width('80%')
          .height(40)
          .margin({ bottom: 20 })
          .onChange((value: string) => {
            this.password = value
          })

        TextInput({ placeholder: '请确认密码' })
          .type(InputType.Password)
          .width('80%')
          .height(40)
          .margin({ bottom: 40 })
          .onChange((value: string) => {
            this.confirmPassword = value
          })

        // 注册按钮
        Button('注册')
          .width('80%')
          .height(40)
          .enabled(this.phoneNumber.length === 11 &&
            this.password.length > 5 &&
            this.password === this.confirmPassword)
          .onClick(async () => {
            try {
              const success = await DBHelper.registerUser(this.phoneNumber, this.password)
              if (success) {
                promptAction.showToast({ message: '注册成功' })
                router.back()
              } else {
                promptAction.showToast({ message: '注册失败，手机号可能已被注册' })
              }
            } catch (err) {
              promptAction.showToast({ message: '注册失败，请稍后重试' })
            }
          })

        // 返回登录
        Text('返回登录')
          .fontSize(14)
          .fontColor(Color.Blue)
          .margin({ top: 20 })
          .onClick(() => {
            router.back()
          })
      }
      .width('100%')
      .padding(20)
    }
    .width('100%')
    .height('100%')
    .linearGradient({
      angle: 135,  // 对角线方向的渐变
      colors: [
        ['#F8FCFF', 0.0],  // 白色起始
        ['#E8F5FF', 0.4],
        ['#D8EEFF', 0.6],
        ['#C8E7FF', 0.75],
        ['#B8E0FF', 0.85],
        ['#A8D9FF', 1.0]   // 浅红色结束
      ]
    })
  }
}