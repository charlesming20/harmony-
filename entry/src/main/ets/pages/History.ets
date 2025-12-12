import router from '@ohos.router'
import PreferenceUtil from '../vieww/PreferenceUtil'
import { SongType } from '../model/music'
import AVPlayerClass from '../utils/AVPlayerClass'

const PREF_HISTORY_LIST = 'play_history_list'

@Entry
@Component
export struct History {
  @State historyList: SongType[] = []

  async aboutToAppear() {
    await this.loadHistory()
  }

  private async loadHistory() {
    try {
      const listStr = await PreferenceUtil.getPreferenceValue(PREF_HISTORY_LIST, '')
      if (listStr) {
        const list = JSON.parse(String(listStr)) as SongType[]
        this.historyList = list
      } else {
        this.historyList = []
      }
    } catch (err) {
      console.error('load history list failed', err)
      this.historyList = []
    }
  }

  private playSong(song: SongType) {
    const foundIndex = AVPlayerClass.playList.findIndex(item => item.id === song.id)
    if (foundIndex >= 0) {
      AVPlayerClass.paly_music(song.id, foundIndex)
    } else {
      AVPlayerClass.singlePlay([song])
      AVPlayerClass.paly_music(song.id, 0)
    }
    router.pushUrl({ url: 'pages/Play' })
  }

  build() {
    Column() {
      // 頂部導航
      Row() {
        Image($r('app.media.ic_back'))
          .width(24)
          .height(24)
          .onClick(() => router.back())
        Text('播放历史')
          .fontSize(18)
          .fontColor('#fff')
          .margin({ left: 12 })
      }
      .width('100%')
      .height(48)
      .padding({ left: 16, right: 16 })
      .alignItems(VerticalAlign.Center)

      if (this.historyList.length === 0) {
        Column() {
          Text('暂无播放记录')
            .fontSize(16)
            .fontColor('#ffffff90')
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
      } else {
        List() {
          ForEach(this.historyList, (song: SongType, index: number) => {
            ListItem() {
              Row() {
                Image(song.img)
                  .width(60)
                  .height(60)
                  .borderRadius(8)
                Column() {
                  Text(song.name)
                    .fontSize(16)
                    .fontColor('#fff')
                    .maxLines(1)
                  Text(song.author)
                    .fontSize(14)
                    .fontColor('#ffffff90')
                }
                .padding({ left: 12 })
                .layoutWeight(1)
              }
              .padding(12)
            }
            .onClick(() => {
              this.playSong(song)
            })
          })
        }
        .width('100%')
        .height('100%')
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#1b1b25')
  }
}


