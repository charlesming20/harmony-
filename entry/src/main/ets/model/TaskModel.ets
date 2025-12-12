import relationalStore from '@ohos.data.relationalStore';
import Comment from './Comment';


interface GeneratedObjectLiteralInterface_1 {
  name: string;
  securityLevel: relationalStore.SecurityLevel.S1;
}

class TaskModel {
  private rdbStore?: relationalStore.RdbStore
  private tableName: string = 'TASK'

  /**
   * 初始化任务表
   */
  initTaskDB(context:Context) {
    // 1.rdb配置
    const config: GeneratedObjectLiteralInterface_1 = {
      name: 'MyApplication.db',
      securityLevel: relationalStore.SecurityLevel.S1
    }
    // 2.初始化SQL语句
    const sql = `CREATE TABLE IF NOT EXISTS TASK (
                  ID INTEGER PRIMARY KEY AUTOINCREMENT,
                  NAME TEXT NOT NULL,
                  TEXT  TEXT NOT NULL
                 )`


    // 3.获取rdb
    relationalStore.getRdbStore(context, config, (err, rdbStore) => {
      if (err) {
        console.log('testTag', '获取rdbStore失败！')
        return
      }
      // 执行Sql
      rdbStore.executeSql(sql)
      console.log('testTag', '创建task表成功！')
      // 保存rdbStore
      this.rdbStore = rdbStore
    })
  }

  /**
   * 查询任务列表
   */
  async getTaskList() {
    // 1.构建查询条件
    let predicates = new relationalStore.RdbPredicates(this.tableName)
    // 2.查询
    let tasks: Comment[] = []


      let result = await this.rdbStore!.query(predicates, ['ID', 'NAME', 'TEXT'])
      // 3.解析查询结果
      // 3.1.定义一个数组，组装最终的查询结果

      // 3.2.遍历封装
      while (!result.isAtLastRow) {
        // 3.3.指针移动到下一行
        result.goToNextRow()
        // 3.4.获取数据
        let id = result.getLong(result.getColumnIndex('ID'))
        let name = result.getString(result.getColumnIndex('NAME'))
        let text = result.getString(result.getColumnIndex('TEXT'))
        // 3.5.封装到数组
        let name2 =new Comment(id,name,text)
        // tasks.push({
        //   id:id,
        //   name: name,
        //   finished: !!finished
        // })
        tasks.push(name2)

      console.log('testTag', '查询到数据：', JSON.stringify(tasks))

    }


    return tasks

  }

  /**
   * 添加一个新的任务
   * @param name 任务名称
   * @returns 任务id
   */
  addTask(name: string,text:string): Promise<number>{

    return this.rdbStore!.insert(this.tableName, {name, text})
  }

  /**
   * 根据id更新任务状态
   * @param id 任务id
   * @param finished 任务是否完成
   */
  updateTaskStatus(id: number, finished: boolean) {
    // 1.要更新的数据

    // 2.更新的条件
    let predicates = new relationalStore.RdbPredicates(this.tableName)
    predicates.equalTo('ID', id)
    // 3.更新操作
    return this.rdbStore!.update({finished}, predicates)
  }

  /**
   * 根据id删除任务
   * @param id 任务id
   */
  deleteTaskById(id: number){
    // 1.删除的条件
    let predicates = new relationalStore.RdbPredicates(this.tableName)
    predicates.equalTo('ID', id)
    // 2.删除操作
    return this.rdbStore!.delete(predicates)
  }

  /**
   * 清空所有评论
   */
  clearAllComments(): boolean {
    if (!this.rdbStore) {
      console.error('清空评论失败：数据库未初始化')
      return false
    }
    try {
      // 1.删除的条件 - 不添加任何条件，即删除所有行
      let predicates = new relationalStore.RdbPredicates(this.tableName)
      // 2.删除操作
      this.rdbStore.delete(predicates)
      console.log('清空所有评论成功')
      return true
    } catch (error) {
      console.error('清空评论失败:', error)
      return false
    }
  }

}
let taskModel = new TaskModel();

export default taskModel as TaskModel;