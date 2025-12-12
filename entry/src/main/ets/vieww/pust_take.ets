
@CustomDialog
export default  struct pust_take {
  controller: CustomDialogController
  static take_text:string=''
  private  confirm: () => void=()=>{}
  private cancel: () => void=()=>{}

  build() {

    Column({space:10}){
      // 1.标题
      Text('评论')
        .fontSize(20)
        .fontWeight(20)
      // 2.内容
      TextInput({ placeholder: '请输入评论',text:pust_take.take_text})
        .width('80%')

        .onChange(value => {
          pust_take.take_text = value
          console.log('Upload--22-------')

        })
      // 3.按钮
      Button('确定')
        .width(150)
        .backgroundColor('##99a1aa')
        .onClick(async () => {

          if (pust_take.take_text.length>0){
            this.confirm()

          }






        })
      Button('取消')
        .fontColor(Color.Black)
        .width(150)

        .backgroundColor('#017dff')
        .onClick(() => {
          this.cancel()

        })

    }

    .width('100%')
    .padding(10)
  }
}