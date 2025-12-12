
@Entry
@CustomDialog
export default struct UserPrivacyDialog {
  controller: CustomDialogController
 private  confirm: () => void=()=>{}
  private cancel: () => void=()=>{}

  build() {
    Column({space:10}){
      // 1.标题
     Text('《隐私政策》')
        .fontSize(20)
        .fontWeight(20)
      // 2.内容
      Text('   为了更好的保护您的个人信息，建议您仔细阅读本《隐私政策》，' +
        '尤其是以黑色加粗的条款。如您对本隐私政策条款有任何异议或疑问' +
        '，您可通过本《隐私政策》第十条“联系我们”中公布的联系方式与我们沟通。')
      // 3.按钮
      Button('同意')
        .width(150)
        .backgroundColor(Color.Green)
        .onClick(() => {
          this.confirm()
          this.controller.close()
        })
      Button('不同意')
        .width(150)
        .backgroundColor('#3b3b3b')

        .onClick(() => {
          this.cancel()
          this.controller.close()
        })

    }

    .width('100%')
    .padding(10)
  }
}