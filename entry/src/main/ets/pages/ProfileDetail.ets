import router from '@ohos.router'
import PreferenceUtil from '../vieww/PreferenceUtil'
import promptAction from '@ohos.promptAction'

const PREF_ACCOUNT = '633' // 已有偏好鍵，存放用戶帳號/手機
const PREF_USER_PHONE = 'user_phone'
const PREF_PROFILE_BIO = 'profile_bio'
const PREF_PASSWORD = 'user_password'

@Entry
@Component
export struct ProfileDetail {
  @State account: string = ''
  @State bio: string = ''
  @State password: string = ''
  @State saving: boolean = false

  async aboutToAppear() {
    await this.loadProfile()
  }

  private async loadProfile() {
    try {
      const acc = await PreferenceUtil.getPreferenceValue(PREF_ACCOUNT, '')
      const phone = await PreferenceUtil.getPreferenceValue(PREF_USER_PHONE, '')
      const bio = await PreferenceUtil.getPreferenceValue(PREF_PROFILE_BIO, '')
      const pwd = await PreferenceUtil.getPreferenceValue(PREF_PASSWORD, '')
      this.account = String(acc || phone || '')
      this.bio = String(bio || '')
      this.password = String(pwd || '')
    } catch (err) {
      console.error('Load profile failed', err)
    }
  }

  private async saveProfile() {
    if (this.saving) {
      return
    }
    if (this.password.trim().length < 4) {
      promptAction.showToast({ message: '密碼至少 4 位' })
      return
    }
    this.saving = true
    try {
      await Promise.all([
        PreferenceUtil.putPreferenceValue(PREF_PROFILE_BIO, this.bio.trim()),
        PreferenceUtil.putPreferenceValue(PREF_PASSWORD, this.password.trim()),
      ])
      promptAction.showToast({ message: '已保存' })
    } catch (err) {
      console.error('Save profile failed', err)
      promptAction.showToast({ message: '保存失敗，稍後再試' })
    } finally {
      this.saving = false
    }
  }

  build() {
    Column() {
      // 頂部欄
      Row() {
        Image($r('app.media.ic_back'))
          .width(24)
          .height(24)
          .onClick(() => router.back())
        Text('個人資料')
          .fontSize(18)
          .fontColor('#fff')
          .margin({ left: 12 })
      }
      .width('100%')
      .height(48)
      .padding({ left: 16, right: 16 })
      .alignItems(VerticalAlign.Center)

      // 帳號（只讀）
      Column() {
        Text('帳號')
          .fontSize(14)
          .fontColor('#ffffff90')
          .margin({ bottom: 6 })
        TextInput({ text: this.account, placeholder: '未設置' })
          .width('100%')
          .height(44)
          .backgroundColor('rgba(255,255,255,0.08)')
          .fontColor('#fff')
          .borderRadius(8)
          .padding({ left: 12, right: 12 })
          .enabled(false)
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 12 })

      // 個人簡介
      Column() {
        Text('個人簡介')
          .fontSize(14)
          .fontColor('#ffffff90')
          .margin({ bottom: 6 })
        TextArea({
          text: this.bio,
          placeholder: '填寫你的個人介紹',
        })
          .width('100%')
          .height(100)
          .backgroundColor('rgba(255,255,255,0.08)')
          .fontColor('#fff')
          .borderRadius(8)
          .padding({ left: 12, right: 12, top: 8, bottom: 8 })
          .onChange((value: string) => {
            this.bio = value
          })
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 16 })

      // 密碼（可修改）
      Column() {
        Text('密碼')
          .fontSize(14)
          .fontColor('#ffffff90')
          .margin({ bottom: 6 })
        TextInput({
          text: this.password,
          placeholder: '請輸入新密碼',
        })
          .type(InputType.Password)
          .width('100%')
          .height(44)
          .backgroundColor('rgba(255,255,255,0.08)')
          .fontColor('#fff')
          .borderRadius(8)
          .padding({ left: 12, right: 12 })
          .onChange((value: string) => {
            this.password = value
          })
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 16 })

      // 保存按鈕
      Button(this.saving ? '保存中...' : '保存')
        .width('88%')
        .height(44)
        .margin({ top: 24 })
        .backgroundColor('#3b82f6')
        .fontColor('#fff')
        .borderRadius(22)
        .enabled(!this.saving)
        .onClick(() => {
          this.saveProfile()
        })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#1b1b25')
  }
}

