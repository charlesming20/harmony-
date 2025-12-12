import { AbilityConstant, UIAbility, Want } from '@kit.AbilityKit'
import { hilog } from '@kit.PerformanceAnalysisKit'
import { window } from '@kit.ArkUI'
import AVPlayerClass from '../utils/AVPlayerClass'
import PreferenceUtil from '../vieww/PreferenceUtil'
import TaskModel from '../model/TaskModel'
import DBHelper from '../utils/DBHelper'

const PREF_KEY = 'userPrivacyKey'

export default class EntryAbility extends UIAbility {
  async onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): Promise<void> {
    // 初始化偏好设置
    PreferenceUtil.loadPreference(this.context)
    hilog.info(0x0000, 'testTag', '%{public}s', 'Ability onCreate')

    // 初始化数据库
    try {
      const dbInitialized = await DBHelper.initDB(this.context)
      if (dbInitialized) {
        hilog.info(0x0000, 'testTag', 'Database initialized successfully')
      } else {
        hilog.error(0x0000, 'testTag', 'Failed to initialize database')
      }
    } catch (err) {
      hilog.error(0x0000, 'testTag', 'Error during database initialization:', err)
    }

    // 初始化任务表
    TaskModel.initTaskDB(this.context)

    setTimeout(async () => {
      let isAgree = await PreferenceUtil.getPreferenceValue(PREF_KEY, false)
      if (!isAgree) {
        TaskModel.addTask('136366325922', 'test1')
        TaskModel.addTask('13622669352', 'test2')
        TaskModel.addTask('13622669352', 'test3')
        hilog.info(0x0000, 'testTag', '%{public}s', 'Added test data')
      }
    }, 2500)
  }

  onDestroy(): void {
    hilog.info(0x0000, 'testTag', '%{public}s', 'Ability onDestroy')
  }

  async onWindowStageCreate(windowStage: window.WindowStage): Promise<void> {
    // 初始化播放器
    AVPlayerClass.init()

    setTimeout(() => {
      // AVPlayerClass.Uesdtate()
    }, 1500)

    // 加载欢迎页面
    windowStage.loadContent('pages/Welcom', (err, data) => {
      if (err.code) {
        hilog.error(0x0000, 'testTag', 'Failed to load the content. Cause: %{public}s', JSON.stringify(err) ?? '')
        return
      }
      hilog.info(0x0000, 'testTag', 'Succeeded in loading the content. Data: %{public}s', JSON.stringify(data) ?? '')
    })
  }

  onWindowStageDestroy(): void {
    hilog.info(0x0000, 'testTag', '%{public}s', 'Ability onWindowStageDestroy')

    // 保存播放状态
    AVPlayerClass.Savetate()
    hilog.info(0x0000, 'testTag', '%{public}s', 'Player state saved')
  }

  onForeground(): void {
    hilog.info(0x0000, 'testTag', '%{public}s', 'Ability onForeground')
  }

  onBackground(): void {
    hilog.info(0x0000, 'testTag', '%{public}s', 'Ability onBackground')
  }
}