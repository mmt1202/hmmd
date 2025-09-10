// model/DatabaseHelper.ets
import relationalStore from '@ohos.data.relationalStore';
import { Capsule, MediaType, UnlockType } from './CapsuleModel';
import { common } from '@kit.AbilityKit';

export class DatabaseHelper {
  private static instance: DatabaseHelper | null = null;
  private rdbStore: relationalStore.RdbStore | null = null;

  private readonly DB_NAME: string = 'timelock.db';
  private readonly TABLE_NAME: string = 'capsules';
  private readonly SQL_CREATE_TABLE: string =
    `CREATE TABLE IF NOT EXISTS ${this.TABLE_NAME} (
      capsuleId INTEGER PRIMARY KEY AUTOINCREMENT,
      userId INTEGER,
      title TEXT,
      content TEXT,
      mediaType TEXT,
      mediaPath TEXT,
      createTime INTEGER,
      latitude REAL,
      longitude REAL,
      radius INTEGER,
      unlockType TEXT,
      unlockTime INTEGER,
      isUnlocked INTEGER,
      isPublic INTEGER,
      publicPreview TEXT,
      mood TEXT,
      tags TEXT
    )`;

  private constructor() {}

  public static getInstance(): DatabaseHelper {
    if (DatabaseHelper.instance === null) {
      DatabaseHelper.instance = new DatabaseHelper();
    }
    return DatabaseHelper.instance;
  }

  async getRdbStore(context: Context): Promise<relationalStore.RdbStore> {
    if (!this.rdbStore) {
      await this.initDatabase(context);
    }
    return this.rdbStore as relationalStore.RdbStore;
  }

  /**
   * 初始化数据库
   */
  public async initDatabase(context: common.Context): Promise<void> {
    const storeConfig: relationalStore.StoreConfig = {
      name: this.DB_NAME,
      securityLevel: relationalStore.SecurityLevel.S1
    };

    try {
      this.rdbStore = await relationalStore.getRdbStore(context, storeConfig);
      await this.rdbStore.executeSql(this.SQL_CREATE_TABLE);
    } catch (error) {
      // TODO: Implement error handling.
    }
  }

  /**
   * 插入 Capsule
   */
  public async insertCapsule(capsule: Capsule): Promise<number> {
    if (!this.rdbStore) throw new Error('Database not initialized');

    const values: relationalStore.ValuesBucket = {
      userId: capsule.userId?.toString() ?? '',
      title: capsule.title,
      content: capsule.content,
      mediaType: capsule.mediaType,
      mediaPath: capsule.mediaPath,
      createTime: capsule.createTime,
      latitude: capsule.position.latitude,
      longitude: capsule.position.longitude,
      radius: capsule.position.radius,
      unlockType: capsule.unlockCondition.type,
      unlockTime: capsule.unlockCondition.unlockTime ?? 0,
      isUnlocked: capsule.isUnlocked ? 1 : 0,
      isPublic: capsule.isPublic ? 1 : 0,
      publicPreview: capsule.publicPreview,
      mood: capsule.mood,
      tags: JSON.stringify(capsule.tags)
    };

    return await this.rdbStore.insert(this.TABLE_NAME, values);
  }

  /**
   * 查询所有 Capsule（按 createTime 降序）
   */
  public async queryAllCapsules(): Promise<Capsule[]> {
    if (!this.rdbStore) throw new Error('Database not initialized');

    const predicates: relationalStore.RdbPredicates = new relationalStore.RdbPredicates(this.TABLE_NAME);
    predicates.orderByDesc('createTime'); // 按创建时间倒序

    const resultSet: relationalStore.ResultSet = await this.rdbStore.query(predicates);
    const out: Capsule[] = [];

    while (resultSet.goToNextRow()) {
      const capsule = this.processResultSet(resultSet);
      out.push(capsule);
    }

    resultSet.close();
    return out;
  }

  public async queryCapsuleById(context: Context, capsuleId: number): Promise<Capsule | null> {
    const store = await this.getRdbStore(context);
    const predicates = new relationalStore.RdbPredicates(this.TABLE_NAME);
    predicates.equalTo('CAPSULE_ID', capsuleId);
    const resultSet = await store.query(predicates, ['*']);

    const count = resultSet.rowCount;
    if (count === 0) {
      resultSet.close();
      return null;
    }

    await resultSet.goToFirstRow();
    const capsule = this.processResultSet(resultSet)

      resultSet.close();
    return capsule;
  }

  private processResultSet(resultSet:relationalStore.ResultSet):Capsule{
    return new Capsule({
      capsuleId: resultSet.getLong(resultSet.getColumnIndex('capsuleId')),
      userId: resultSet.getLong(resultSet.getColumnIndex('userId')),
      title: resultSet.getString(resultSet.getColumnIndex('title')) ?? '',
      content: resultSet.getString(resultSet.getColumnIndex('content')) ?? '',
      mediaType: (resultSet.getString(resultSet.getColumnIndex('mediaType')) as MediaType) ?? MediaType.TEXT,
      mediaPath: resultSet.getString(resultSet.getColumnIndex('mediaPath')) ?? '',
      createTime: resultSet.getLong(resultSet.getColumnIndex('createTime')) ?? Date.now(),
      position: {
        latitude: resultSet.getDouble(resultSet.getColumnIndex('latitude')) ?? 0,
        longitude: resultSet.getDouble(resultSet.getColumnIndex('longitude')) ?? 0,
        radius: resultSet.getValue(resultSet.getColumnIndex('radius')) as number ?? 100
      },
      unlockCondition: {
        type: (resultSet.getString(resultSet.getColumnIndex('unlockType')) as UnlockType) ?? UnlockType.LOCATION,
        unlockTime: resultSet.getLong(resultSet.getColumnIndex('unlockTime')) ?? 0
      },
      isUnlocked: (resultSet.getValue(resultSet.getColumnIndex('isUnlocked')) ?? 0) === 1,
      unlockTime: resultSet.getLong(resultSet.getColumnIndex('unlockTime')) ?? 0,
      isPublic: (resultSet.getValue(resultSet.getColumnIndex('isPublic')) ?? 0) === 1,
      publicPreview: resultSet.getString(resultSet.getColumnIndex('publicPreview')) ?? '',
      mood: resultSet.getString(resultSet.getColumnIndex('mood')) ?? '',
      tags:JSON.parse(resultSet.getString(resultSet.getColumnIndex('tags')) ?? '[]')
    });
  }

  public async updateCapsuleUnlockStatus(context: Context, capsuleId: number, isUnlocked: boolean): Promise<void> {
    try {
      const store = await this.getRdbStore(context);
      const valueBucket: relationalStore.ValuesBucket = {
        'IS_UNLOCKED': isUnlocked ? 1 : 0
      };
      const predicates = new relationalStore.RdbPredicates(this.TABLE_NAME);
      predicates.equalTo('CAPSULE_ID', capsuleId);
      const affectedRows = await store.update(valueBucket, predicates);
      if (affectedRows > 0) {
        console.info(`Capsule ${capsuleId} unlock status updated to ${isUnlocked}.`);
      }
    } catch (err) {
      // const error = err as BusinessError;
      // console.error(`Failed to update capsule. Code:${error.code}, message:${error.message}`);
      // throw error;
    }
  }
  /**
   * 更新解锁状态
   */
  public async updateCapsuleUnlocked(capsuleId: number, unlocked: boolean): Promise<number> {
    if (!this.rdbStore) throw new Error('Database not initialized');

    const values: relationalStore.ValuesBucket = {
      isUnlocked: unlocked ? 1 : 0,
      unlockTime: unlocked ? Date.now() : 0
    };

    const predicates: relationalStore.RdbPredicates = new relationalStore.RdbPredicates(this.TABLE_NAME);
    predicates.equalTo('capsuleId', capsuleId);

    return await this.rdbStore.update(values, predicates);
  }

  /**
   * 删除胶囊
   */
  public async deleteCapsule(capsuleId: number): Promise<number> {
    if (!this.rdbStore) throw new Error('Database not initialized');

    const predicates: relationalStore.RdbPredicates = new relationalStore.RdbPredicates(this.TABLE_NAME);
    predicates.equalTo('capsuleId', capsuleId);

    return await this.rdbStore.delete(predicates);
  }
}
