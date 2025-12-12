import relationalStore from '@ohos.data.relationalStore'
import common from '@ohos.app.ability.common'

export class DBHelper {
  private static instance: DBHelper
  private rdbStore!: relationalStore.RdbStore
  private tableName: string = 'users'
  private favTableName: string = 'favorites'
  private isInitialized: boolean = false

  // 数据库配置
  private static STORE_CONFIG: relationalStore.StoreConfig = {
    name: 'music.db',
    securityLevel: relationalStore.SecurityLevel.S1
  }

  // 创建用户表的SQL语句
  private readonly CREATE_TABLE_USER = `
    CREATE TABLE IF NOT EXISTS users (
      phone TEXT PRIMARY KEY,
      password TEXT NOT NULL,
      created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
    )`

  // 创建收藏表的SQL语句
  private readonly CREATE_TABLE_FAVORITES = `
    CREATE TABLE IF NOT EXISTS favorites (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      user_phone TEXT NOT NULL,
      song_id TEXT NOT NULL,
      created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
      UNIQUE(user_phone, song_id),
      FOREIGN KEY(user_phone) REFERENCES users(phone)
    )`

  private constructor() {
  }

  public static getInstance(): DBHelper {
    if (!DBHelper.instance) {
      DBHelper.instance = new DBHelper()
    }
    return DBHelper.instance
  }

  // 初始化数据库
  public async initDB(context: common.UIAbilityContext): Promise<boolean> {
    try {
      this.rdbStore = await relationalStore.getRdbStore(context, DBHelper.STORE_CONFIG)

      // 获取数据库文件路径
      const databaseDir = context.databaseDir
      console.info('Database directory:', databaseDir)

      // 创建表
      await this.rdbStore.executeSql(this.CREATE_TABLE_USER)
      await this.rdbStore.executeSql(this.CREATE_TABLE_FAVORITES)
      this.isInitialized = true
      console.info('Database and tables created successfully')
      return true
    } catch (err) {
      console.error(`Failed to initialize database:`, err)
      return false
    }
  }

  // 检查数据库是否已初始化
  private checkInitialization() {
    if (!this.isInitialized) {
      console.error('Database not initialized')
      return false
    }
    return true
  }

  // 注册用户
  public async registerUser(phone: string, password: string): Promise<boolean> {
    if (!this.checkInitialization()) return false

    try {
      const sql = `INSERT INTO ${this.tableName} (phone, password) VALUES (?, ?)`
      await this.rdbStore.executeSql(sql, [phone, password])
      console.info('User registered successfully:', phone)
      return true
    } catch (err) {
      console.error('Failed to register user:', err)
      return false
    }
  }

  // 验证登录
  public async verifyLogin(phone: string, password: string): Promise<boolean> {
    if (!this.checkInitialization()) return false

    try {
      const sql = `SELECT * FROM ${this.tableName} WHERE phone = ? AND password = ?`
      const resultSet = await this.rdbStore.querySql(sql, [phone, password])
      const hasResult = resultSet.rowCount > 0
      resultSet.close()
      console.info('Login verification result:', hasResult)
      return hasResult
    } catch (err) {
      console.error('Failed to verify login:', err)
      return false
    }
  }

  // 添加收藏
  public async addFavorite(userPhone: string, songId: string): Promise<boolean> {
    if (!this.checkInitialization()) return false

    try {
      const sql = `INSERT OR IGNORE INTO ${this.favTableName} (user_phone, song_id) VALUES (?, ?)`
      await this.rdbStore.executeSql(sql, [userPhone, songId])
      console.info('Added favorite:', { userPhone, songId })
      return true
    } catch (err) {
      console.error('Failed to add favorite:', err)
      return false
    }
  }

  // 移除收藏
  public async removeFavorite(userPhone: string, songId: string): Promise<boolean> {
    if (!this.checkInitialization()) return false

    try {
      const sql = `DELETE FROM ${this.favTableName} WHERE user_phone = ? AND song_id = ?`
      await this.rdbStore.executeSql(sql, [userPhone, songId])
      console.info('Removed favorite:', { userPhone, songId })
      return true
    } catch (err) {
      console.error('Failed to remove favorite:', err)
      return false
    }
  }

  // 获取用户收藏列表
  public async getFavorites(userPhone: string): Promise<string[]> {
    if (!this.checkInitialization()) return []

    try {
      const sql = `SELECT song_id FROM ${this.favTableName} WHERE user_phone = ?`
      const resultSet = await this.rdbStore.querySql(sql, [userPhone])
      const favorites: string[] = []
      while (resultSet.goToNextRow()) {
        favorites.push(resultSet.getString(resultSet.getColumnIndex('song_id')))
      }
      resultSet.close()
      console.info('Retrieved favorites:', { userPhone, count: favorites.length })
      return favorites
    } catch (err) {
      console.error('Failed to get favorites:', err)
      return []
    }
  }

}


export default DBHelper.getInstance()