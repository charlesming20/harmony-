
@Observed
export default class TaskInfo{
  id: number
  // 任务名称
  name: string
  // 任务状态：是否完成
  text: string

  constructor(id: number, name: string,text: string) {
    this.id = id
    this.name = name
    this.text = text
  }
}