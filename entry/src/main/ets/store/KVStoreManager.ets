// 导入所需的模块和类
import { bundleManager } from '@kit.AbilityKit';
import { distributedKVStore } from '@kit.ArkData';
import TodoItem from '../model/TodoItem';
import GlobalContext from '../utils/GlobalContext';
import LogUtil from '../utils/LogUtil';
import { BusinessError } from '@kit.BasicServicesKit';

// KVStoreManager类用于管理分布式KV存储
class KVStoreManager {
  // 定义私有静态常量STORE_ID，用于标识存储实例
  private static readonly STORE_ID = 'storeId';
  // kvManager用于管理KV存储实例
  private kvManager: distributedKVStore.KVManager | undefined = undefined;
  // kvStore用于操作具体的KV存储
  private kvStore: distributedKVStore.SingleKVStore | undefined = undefined;
  // instance用于存储KVStoreManager的单例实例
  private static instance: KVStoreManager;

  // 私有构造函数，确保单例模式
  private constructor() {
  }

  // 获取KVStoreManager的单例实例
  public static getInstance(): KVStoreManager {
    if (!KVStoreManager.instance) {
      KVStoreManager.instance = new KVStoreManager();
    }
    return KVStoreManager.instance;
  }

  // 创建数据库并初始化KV存储
  async createDb() {
    let bundleFlags = bundleManager.BundleFlag.GET_BUNDLE_INFO_DEFAULT;
    let context: Context = GlobalContext.getContext().getObject('globalContext') as Context;

    await bundleManager.getBundleInfoForSelf(bundleFlags)
      .then(async (data: bundleManager.BundleInfo) => {
        const kvManagerConfig: distributedKVStore.KVManagerConfig = {
          context: context,
          bundleName: data.name
        };
        this.kvManager = distributedKVStore.createKVManager(kvManagerConfig);
        const options: distributedKVStore.Options = {
          createIfMissing: true,
          backup: false,
          autoSync: false,
          kvStoreType: distributedKVStore.KVStoreType.SINGLE_VERSION,
          encrypt: false,
          securityLevel: distributedKVStore.SecurityLevel.S3
        };
        await this.kvManager.getKVStore<distributedKVStore.SingleKVStore>(KVStoreManager.STORE_ID, options)
          .then((store: distributedKVStore.SingleKVStore) => {
            LogUtil.info('Succeeded in getting KVStore.');
            this.kvStore = store;
          })
          .catch((err: Error) => {
            let error = err as BusinessError;
            LogUtil.error(`Failed to get KVStore: Code:${error.code},message:${error.message}`);
          })
      })
      .catch((err: Error) => {
        let error = err as BusinessError;
        LogUtil.error(`Failed to get BundleInfo: Code:${error.code},message:${error.message}`);
      })
  }

  // 插入新的TodoItem到KV存储中
  async insertValue(item: TodoItem) {
    // @ObservedV2和@Trace标记的类及字段，使用JSON.stringify之后字段名称前会加上"__ob_"字串
    // 如字段名称为title，使用JSON.stringify之后，字段名称显示为"__ob_title"
    await this.kvStore?.put(item.key, JSON.stringify(item))
      .then(() => {
        LogUtil.info('Succeeded in putting data: ' + JSON.stringify(item));
      })
      .catch((err: BusinessError) => {
        if (err !== undefined) {
          LogUtil.error(`failed to put data. Code:${err.code},message:${err.message}`);
          return;
        }
      });
  }

  // 更新TodoItem到KV存储中
  async updateValue(item: TodoItem) {
    await this.insertValue(item);
  }

  // 从KV存储中删除指定键的TodoItem
  async deleteValue(key: string) {
    this.kvStore?.delete(key)
      .then(() => {
        LogUtil.info('Succeeded in deleting data. key: ' + key);
      })
      .catch((err: BusinessError) => {
        if (err !== undefined) {
          LogUtil.error(`Failed to delete data. Code:${err.code},message:${err.message}`);
          return;
        }
      });
  }

  // 从KV存储中查询所有的TodoItem
  async queryAll(): Promise<TodoItem[]> {
    let allKVStore: TodoItem[] = [];
    await this.kvStore?.getEntries('^').then((entries: distributedKVStore.Entry[]) => {
      let i = 0;
      let todoItem: TodoItem;
      for (i; i < entries.length; i++) {
        let item = JSON.parse(this.convertString(entries[i].value.value as string)) as TodoItem;
        todoItem = new TodoItem(item.title, item.content, item.hasDone);
        todoItem.key = item.key;
        todoItem.time = item.time;
        allKVStore.push(todoItem);
      }
    });
    LogUtil.info(`query result: ${JSON.stringify(allKVStore)}`);
    return allKVStore;
  }

  // 将字符串中的"__ob_"替换为空字符串
  convertString(originStr: string): string {
    // 将__ob_替换成''
    return originStr.replace(/(__ob_)/g, (_match: string, _letter: string): string => {
      return '';
    })
  }
}

export default KVStoreManager;
