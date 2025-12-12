import { songs } from '../constant/music'
import { PlayState } from '../model/music'
import AVPlayerClass from '../utils/AVPlayerClass'
import { emitter } from '@kit.BasicServicesKit'
import { router } from '@kit.ArkUI'
import Comment from '../model/Comment'
import TaskModel from '../model/TaskModel'
import pust_take from '../vieww/pust_take'
import { common } from '@kit.AbilityKit'
import PreferenceUtil from '../vieww/PreferenceUtil'

//用户名
const PREF_Nane = '633'

//登录状态
const PREF_KEYstartloig2 = 'falseKey'

@Entry
@Component
struct comments {
  @State plays2: Resource = $r('app.media.ic_start')
  @State idtimes: string = ''
  @State playState: PlayState = {} as PlayState
  @State Commen_list: Comment[] =[]

  context = getContext(this) as common.UIAbilityContext
  controller: CustomDialogController = new CustomDialogController({
    builder: pust_take({
      confirm: (): void => this.onConfirm(),
      cancel: (): void => this.exitApp()
    })
  , autoCancel: false
  })

  exitApp(): void {
    this.controller.close()

    console.log('testTag', '查询到取消了：',)
  }

  onConfirm() {

    this.controller.close()

    if (pust_take.take_text.length > 66) {
      this.chang_ltext()
      pust_take.take_text = ''
    } else {
      TaskModel.addTask(this.idtimes, pust_take.take_text)
      console.log('testTag', '查询到数据确定了：', pust_take.take_text)
      pust_take.take_text = ''
      setTimeout(async () => {
        this.chang_take()
      }, 800)

    }


  }

  onPageShow(): void {
    this.chang_take()
    setTimeout(async () => {
      let isAgree = await PreferenceUtil.getPreferenceValue(PREF_Nane, '633')

      this.idtimes = String(isAgree)
    }, 800)
  }

  async aboutToAppear(): Promise<void> {


    emitter.on({
      eventId: 0
    }, (data) => {
      this.playState = data.data as PlayState


    })
  }

  build() {
    // 播放
    Column() {

      Row() {
        Text(`评论(${this.Commen_list.length})`)
          .fontSize(26)
          .fontColor('#ffffff')
          .layoutWeight(1)
        
        Button('清空所有评论')
          .width(120)
          .height(30)
          .fontSize(12)
          .backgroundColor('#ff4444')
          .fontColor('#ffffff')
          .margin({ right: 10 })
          .onClick(() => {
            this.clearAllComments()
          })
      }
      .padding({ right: 20 })
      .justifyContent(FlexAlign.SpaceBetween)
      .alignItems(VerticalAlign.Center)

      List({ space: 3 }) {
        ForEach(this.Commen_list, (Commlist: Comment, idem) => {
          ListItem() {

            Column({ space: 11 }) {
              Row() {
                Image($r('app.media.mine'))
                  .width(50)
                  .margin({ right: 5 })
                Column({ space: 6 }) {
                  Text(`用户:${Commlist.name}`)
                    .fontColor('#d8d8d8')
                    .width(160)
                    .margin({ left: 40 })
                  Text(`12-1${idem} · 广州`)

                    .fontSize(14)
                    .fontColor('#d8d8d8')
                    .margin({ right: 30 })
                }

              }
              .margin({ right: 160 })

              Column() {
                Text(Commlist.text)
                  .fontSize(16)
                  .width('100%')
                  .fontColor('#ffffff')
                  .textAlign(TextAlign.Start)

              }
              .margin({ left: '36%' })

              .width('92%')
              .height('20%')

              //        .backgroundColor('#d8d8d8')
            }
          }

        })
        ListItem() {

          Column() {
            Text('共有' + this.Commen_list.length + '评论 ')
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

      .margin({ right: 30 })
      .width('96%')

      //.backgroundColor('red')
      Button('评论+')
        .onClick(async () => {

          let isAgree22 = await PreferenceUtil.getPreferenceValue(PREF_KEYstartloig2, false)
          if (isAgree22) {
            this.controller.open()

          } else {

            this.chang_login()
          }


        })
        .position({ x: 150, y: 600 })
    }
    .width('100%')
    .height('100%')
    .backgroundImage(this.playState.img)
    .backgroundImageSize(ImageSize.Cover)
    .backgroundBlurStyle(BlurStyle.BACKGROUND_ULTRA_THICK)
    // 添加一个半透明的黑色背景
    .backgroundColor('#1b1b25')

    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
    .animation({
      duration: 500
    })
  }

  chang_take() {
    TaskModel.getTaskList()
      .then(take => {
        this.Commen_list = take
      })

  }

  chang_login() {
    AlertDialog.show(
      {
        title: '提示',
        message: '请先登录',
        autoCancel: true,
        alignment: DialogAlignment.Bottom,
        offset: { dx: 0, dy: -20 },
        confirm: {
          value: '登录',
          action: () => {
            router.pushUrl({ url: 'pages/login0' })
          }
        },
        cancel: () => {
          console.info('Closed callbacks')
        }
      }
    )

  }

  chang_ltext() {
    AlertDialog.show(
      {
        title: '提示',
        message: '不能超过66个字符',
        autoCancel: true,
        alignment: DialogAlignment.Bottom,
        offset: { dx: 0, dy: -20 },
        confirm: {
          value: '确定',
          action: () => {

          }
        },
        cancel: () => {
          console.info('Closed callbacks')
        }
      }
    )

  }
  
  // 清空所有评论
  clearAllComments() {
    AlertDialog.show(
      {
        title: '警告',
        message: '确定要清空所有评论吗？此操作不可恢复！',
        autoCancel: true,
        alignment: DialogAlignment.Bottom,
        offset: { dx: 0, dy: -20 },
        confirm: {
          value: '确定',
          action: () => {
            try {
              // 使用新添加的清空方法
              const success = TaskModel.clearAllComments()
              if (success) {
                console.log('所有评论已清空')
                // 刷新评论列表
                setTimeout(() => {
                  this.chang_take()
                }, 300)
              } else {
                console.error('清空评论失败：数据库未初始化')
              }
            } catch (error) {
              console.error('清空评论失败:', error)
            }
          }
        },
        cancel: () => {
          console.info('取消清空评论')
        }
      }
    )
  }
}


