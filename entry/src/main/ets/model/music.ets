export interface SongType {
  img: string
  name: string
  author: string
  url: string
  id: string
  present:boolean
  color:string,
  likes:boolean
  //
}



export class SongTypeModel implements SongType {
  img: string = ''
  name: string = ''
  author: string = ''
  url: string = ''
  id: string = ''
  present:boolean=false
  color:string=''
likes: boolean=false

  constructor(model: SongType) {
    this.img = model.img
    this.name = model.name
    this.author = model.author
    this.url = model.url
    this.id = model.id
    this.present=false
    this.color=model.color
  }
}

export interface PlayState {
  duration: number
  time: number
  isPlay: boolean
  playMode: 'auto' | 'repeat' | 'random'
  playList: SongType[]
  playIndex: number
  img: string
  name: string
  author: string
  angle: number,
  anglezhen: number,
  ting_start: boolean
  switchMusic: boolean
  changpian_post:number
}
