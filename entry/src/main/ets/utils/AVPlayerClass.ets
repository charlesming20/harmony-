import { media } from '@kit.MediaKit'
import { SongType } from '../model/music'
import { emitter } from '@kit.BasicServicesKit'

import PreferenceUtil from '../vieww/PreferenceUtil'
import { hilog } from '@kit.PerformanceAnalysisKit'
import Index from '../pages/Index'
import { songs } from '../constant/music'


const PREF_TIME = 'start_time'
const PREF_SONG = 'song'
const PREF_SONG_id = 'song_id'
const PREF_SONG_id_22 = 'song_id22'
const PREF_HISTORY_SONG = 'last_song_history'
const PREF_HISTORY_LIST = 'play_history_list'

export default class AVPlayerClass {
  public static playMode: number = 0  // 播放模式，改为public
  //添加 setPlayMode 方法
  public static setPlayMode(mode: number) {
    AVPlayerClass.playMode = mode
  }
  
  // 添加 getPlayMode 方法，返回字符串类型的播放模式
  public static getPlayMode(): 'auto' | 'repeat' | 'random' {
    switch (AVPlayerClass.playMode) {
      case 0:
        return 'auto'
      case 1:
        return 'repeat'
      case 2:
        return 'random'
      default:
        return 'auto'
    }
  }

  //   属性

  static songs_id: number = 1
  //   1.播放器
  static player: media.AVPlayer = {} as media.AVPlayer
  //   2.歌曲时长
  static duration: number = 0
  //碟盘旋转
  static angle: number = 0
  static changpian_post: number = 105
  static anglezhen: number = 80
  //   3.播放时长
  static time: number = 0
  //   4.是否播放
  static isPlay: boolean = false
  //   5.播放模式
  //   6.播放列表
  static playList: SongType[] = []
  //   7.播放索引
  static playIndex: number = 0
  static musicIndex: number
  //开始暂停
  static switchMusic: boolean = true
  static PREF_TIME_T: number = 0
  static PREF_SONG_S: string = ''
  //开始暂停
  static starthMusicBuott: boolean = true

  //   方法
  // 1.初始化播放器
  static async init() {
    // 创建一个播放器  记录再实例的player属性上
    AVPlayerClass.player = await media.createAVPlayer()
    //  监听播放器的状态
    AVPlayerClass.player.on('stateChange', (state) => {
      switch (state) {
      // 初始化状态
        case 'initialized':
          // 准备
          AVPlayerClass.player.prepare()
          AVPlayerClass.anglezhen = 80
          AVPlayerClass.changpian_post = 105
          AVPlayerClass.PREF_SONG_S = AVPlayerClass.playList[AVPlayerClass.playIndex].id
          setTimeout(() => {

            AVPlayerClass.SavetsongID()

          }, 300)


          console.log('8888888888')

          //记录播放的是那首歌
          break
      //   准备状态
        case 'prepared':
          // 播放
          AVPlayerClass.switchMusic = true
          AVPlayerClass.angle = 0
          AVPlayerClass.stop()
          AVPlayerClass.player.play()
          setTimeout(() => {
            AVPlayerClass.anglezhen = 50
            AVPlayerClass.changpian_post = 155
          }, 800)


          break

        case 'paused': // 播放暂停

          break

        case 'completed': // 播放结束
          // 播放
          AVPlayerClass.next_muics()
          break

      }
    })
    //  监听播放器的歌曲时长
    AVPlayerClass.player.on('durationUpdate', (duration) => {
      AVPlayerClass.duration = duration

    })

    //  监听播放器的播放时长
    AVPlayerClass.player.on('timeUpdate', (time) => {
      AVPlayerClass.time = time
      AVPlayerClass.zhuan()
      // 发布出去
      AVPlayerClass.updateState()


    })

  }


  //1.获取歌单
  static async singlePlay(song: SongType[]) {

    AVPlayerClass.playList = song

  }

  // 2.单曲播放
  static async paly_music(id: string, song_id: number) {


    AVPlayerClass.songs_id = song_id

    AVPlayerClass.musicIndex = AVPlayerClass.playList.findIndex(item => item.id === id)

    AVPlayerClass.playIndex = AVPlayerClass.musicIndex

    // 重置播放器，設置新歌曲並準備播放
    await AVPlayerClass.player.reset()
    AVPlayerClass.player.url = AVPlayerClass.playList[AVPlayerClass.musicIndex].url
    AVPlayerClass.player.prepare()
    AVPlayerClass.isPlay = true
    AVPlayerClass.switchMusic = false  // 播放新歌曲时，设置为正在播放状态
    AVPlayerClass.updateState()

    // 保存最近播放記錄
    try {
      const current = AVPlayerClass.playList[AVPlayerClass.musicIndex]
      if (current) {
        const history = JSON.stringify({
          id: current.id,
          name: current.name,
          author: current.author,
          img: current.img,
          url: current.url
        })
        PreferenceUtil.putPreferenceValue(PREF_HISTORY_SONG, history)

        // 更新播放歷史列表（去重，最多 30 條）
        try {
          const listStr = await PreferenceUtil.getPreferenceValue(PREF_HISTORY_LIST, '')
          let list: SongType[] = []
          if (listStr) {
            list = JSON.parse(String(listStr)) as SongType[]
          }
          const filtered = list.filter(item => item.id !== current.id)
          filtered.unshift(current)
          const limited = filtered.slice(0, 30)
          PreferenceUtil.putPreferenceValue(PREF_HISTORY_LIST, JSON.stringify(limited))
        } catch (historyErr) {
          console.error('save history list failed', historyErr)
        }
      }
    } catch (e) {
      console.error('save history failed', e)
    }
  }

  static async next_muics() {
    switch (AVPlayerClass.playMode) { // 使用 AVPlayerClass.playMode 替代 this
      case 0: // 顺序播放
        AVPlayerClass.playIndex = (AVPlayerClass.playIndex + 1) % AVPlayerClass.playList.length
        AVPlayerClass.musicIndex = AVPlayerClass.playIndex
        break
      case 1: // 单曲循环
        // 保持当前索引不变
        break
      case 2: // 随机播放
        AVPlayerClass.playIndex = Math.floor(Math.random() * AVPlayerClass.playList.length)
        AVPlayerClass.musicIndex = AVPlayerClass.playIndex
        break
    }

    await AVPlayerClass.player.reset()
    AVPlayerClass.player.url = AVPlayerClass.playList[AVPlayerClass.musicIndex].url
  }

  static async last_muics() {
    switch (AVPlayerClass.playMode) { // 使用 AVPlayerClass.playMode 替代 this
      case 0: // 顺序播放
        AVPlayerClass.playIndex = AVPlayerClass.playIndex <= 0 ?
          AVPlayerClass.playList.length - 1 : AVPlayerClass.playIndex - 1
        AVPlayerClass.musicIndex = AVPlayerClass.playIndex
        break
      case 1: // 单曲循环
        // 保持当前索引不变
        break
      case 2: // 随机播放
        AVPlayerClass.playIndex = Math.floor(Math.random() * AVPlayerClass.playList.length)
        AVPlayerClass.musicIndex = AVPlayerClass.playIndex
        break
    }

    await AVPlayerClass.player.reset()
    AVPlayerClass.player.url = AVPlayerClass.playList[AVPlayerClass.musicIndex].url
  }


  //唱片和指针旋转
  static stop() {

    if (AVPlayerClass.switchMusic) {
      AVPlayerClass.player.play()


      AVPlayerClass.switchMusic = false


      //  AVPlayerClass.anglezhen =50
      // 发布出去
      AVPlayerClass.updateState()
    } else {
      AVPlayerClass.player.pause()

      //  AVPlayerClass.anglezhen = 80
      // 发布出去
      AVPlayerClass.updateState()

      AVPlayerClass.switchMusic = true
    }

    AVPlayerClass.updateState()
  }

  static zhuan() {


    AVPlayerClass.angle = AVPlayerClass.angle + 2


  }

  static tiao(id_time: number) {


    //AVPlayerClass.handleTouchclick.bind(id_time)

    AVPlayerClass.player.seek(id_time)
  }

  static handlclick(id_time: number) {
    AVPlayerClass.time = id_time
    AVPlayerClass.updateState()
  }

  //保存用户首选项
  static async Savetate() {

    if (AVPlayerClass.time) {
      AVPlayerClass.PREF_TIME_T = AVPlayerClass.time
      // 1.
      PreferenceUtil.putPreferenceValue(PREF_TIME, AVPlayerClass.PREF_TIME_T)
      //  订阅数据
      PreferenceUtil.putPreferenceValue(PREF_SONG, AVPlayerClass.PREF_SONG_S)

    }

  }

  //表示当前播放的歌
  static async SavetsongID() {
    PreferenceUtil.putPreferenceValue(PREF_SONG_id, AVPlayerClass.playIndex)
    console.log('testTag', '%{public}s', 'aboutTo*333* ' + AVPlayerClass.playIndex);

  }


  //使用用户首选项  使用了最后保存的歌曲信息
  static async Uesdtate() {

    let shijian = await PreferenceUtil.getPreferenceValue(PREF_TIME, 16)
    let gequ = await PreferenceUtil.getPreferenceValue(PREF_SONG, '0002')

    AVPlayerClass.paly_music(String(gequ), 1)
    setTimeout(() => {

      AVPlayerClass.stop()
    }, 1000)

    setTimeout(() => {

      AVPlayerClass.tiao(Number(shijian))

    }, 960)


    hilog.info(0x0000, 'testTag', 'Ability onWindeCreate   ' + shijian + '***22' + gequ);

  }

  static last_songis() {
    PreferenceUtil.putPreferenceValue(PREF_SONG_id_22, AVPlayerClass.playIndex)

    hilog.info(0x0000, 'testTag', 'Ability onpppppe   ' + AVPlayerClass.playIndex);
  }

  // 3.发布信息
  static updateState() {
    // 获取字符串类型的播放模式
    let modeStr: 'auto' | 'repeat' | 'random' = 'auto'
    switch (AVPlayerClass.playMode) {
      case 0:
        modeStr = 'auto'
        break
      case 1:
        modeStr = 'repeat'
        break
      case 2:
        modeStr = 'random'
        break
    }
    
    emitter.emit({
      eventId: 0
    }, {
      data: {
        duration: AVPlayerClass.duration,
        time: AVPlayerClass.time,
        isPlay: AVPlayerClass.isPlay,
        playMode: modeStr,
        playList: AVPlayerClass.playList,
        playIndex: AVPlayerClass.playIndex,
        img: AVPlayerClass.playList[AVPlayerClass.playIndex].img,
        name: AVPlayerClass.playList[AVPlayerClass.playIndex].name,
        author: AVPlayerClass.playList[AVPlayerClass.playIndex].author,
        angle: AVPlayerClass.angle,
        anglezhen: AVPlayerClass.anglezhen,
        switchMusic: AVPlayerClass.switchMusic,
        changpian_post: AVPlayerClass.changpian_post,
        ting_start: false  // 添加ting_start属性
      }
    })

  }

}