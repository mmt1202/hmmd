import _ from '@wolfx/lodash';
import { DatabaseHelper } from './DatabaseHelper';
import { common } from '@kit.AbilityKit';

// model/CapsuleModel.ets
export enum MediaType {
  TEXT = 'text',
  IMAGE = 'image',
  AUDIO = 'audio',
  MIXED = 'mixed'
}

export enum UnlockType {
  LOCATION = 'location',
  TIME = 'time',
  HYBRID = 'location_time'
}

export interface GeoPosition {
  latitude: number;
  longitude: number;
  radius: number; // meters
}

export interface UnlockCondition {
  type: UnlockType;
  unlockTime?: number; // timestamp ms, optional
}

interface CapsuleInfo {
  capsuleId?: number;
  userId?: number;
  title: string;
  content: string;
  mediaType: MediaType;
  mediaPath: string;
  createTime: number;
  position: GeoPosition;
  unlockCondition: UnlockCondition;
  isUnlocked: boolean;
  unlockTime?: number;
  isPublic: boolean;
  publicPreview: string;
  mood: string;
  tags: string[];
}

@ObservedV2
export class Capsule {
  capsuleId?: number;
  userId?: number = 0;
  @Trace title: string = '';
  @Trace content: string = '';
  @Trace mediaType: MediaType = MediaType.TEXT;
  @Trace mediaPath: string = '';
  @Trace createTime: number = Date.now();
  @Trace position: GeoPosition = { latitude: 0, longitude: 0, radius: 100 };
  @Trace unlockCondition: UnlockCondition = { type: UnlockType.LOCATION };
  @Trace isUnlocked: boolean = false;
  @Trace unlockTime: number = Date.now();
  @Trace isPublic: boolean = false;
  @Trace publicPreview: string = '';
  @Trace mood: string = '';
  @Trace tags: string[] = [];

  constructor(initialValues?: CapsuleInfo) {
    if (initialValues) {
      _.assign(this, initialValues)
    }
  }

  // 解锁胶囊的方法
  unlock(): void {
    this.isUnlocked = true;
    this.unlockTime = Date.now();
  }

  // 更新位置的方法
  updatePosition(latitude: number, longitude: number, radius: number = 100): void {
    this.position = { latitude, longitude, radius };
  }

  // 添加标签的方法
  addTag(tag: string): void {
    if (!this.tags.includes(tag)) {
      this.tags = [...this.tags, tag];
    }
  }

  // 移除标签的方法
  removeTag(tag: string): void {
    this.tags = this.tags.filter(t => t !== tag);
  }
}

// 胶囊工厂函数
export function createCapsule(initialValues?: CapsuleInfo): Capsule {
  return new Capsule(initialValues);
}

// model/CapsuleState.ets

@ObservedV2
export class CapsuleViewModel {
  @Trace capsules: Capsule[] = [];
  @Trace selectedCapsule: Capsule | null = null;
  @Trace isLoading: boolean = false;
  @Trace error: string = '';

  private databaseHelper: DatabaseHelper = DatabaseHelper.getInstance();

  // 加载所有胶囊
  async loadAllCapsules(context: Context): Promise<void> {
    this.isLoading = true;
    this.error = '';

    try {
      // 这里需要导入databaseHelper
      // const { databaseHelper } = require('../utils/DatabaseHelper');
      this.capsules = await this.databaseHelper.queryAllCapsules();
    } catch (err) {
      this.error = `加载失败: ${err.message}`;
      console.error('Failed to load capsules:', err);
    } finally {
      this.isLoading = false;
    }
  }

  // 根据ID选择胶囊
  async selectCapsuleById(context: Context, capsuleId: number): Promise<void> {
    this.isLoading = true;
    this.error = '';

    try {
      this.selectedCapsule = await this.databaseHelper.queryCapsuleById(context, capsuleId);

      if (!this.selectedCapsule) {
        this.error = '未找到指定的胶囊';
      }
    } catch (err) {
      this.error = `加载详情失败: ${err.message}`;
      console.error('Failed to load capsule details:', err);
    } finally {
      this.isLoading = false;
    }
  }

  // 创建新胶囊
  async createCapsule(context: Context, capsule: Capsule): Promise<boolean> {
    this.isLoading = true;
    this.error = '';

    try {
      await this.databaseHelper.insertCapsule(capsule);
      await this.loadAllCapsules(context); // 重新加载列表
      return true;
    } catch (err) {
      this.error = `创建失败: ${err.message}`;
      console.error('Failed to create capsule:', err);
      return false;
    } finally {
      this.isLoading = false;
    }
  }

  // 更新胶囊解锁状态
  async updateCapsuleUnlockStatus(context: Context, capsuleId: number, isUnlocked: boolean): Promise<void> {
    try {
      await this.databaseHelper.updateCapsuleUnlockStatus(context, capsuleId, isUnlocked);

      // 更新列表中的胶囊状态
      const index = this.capsules.findIndex(c => c.capsuleId === capsuleId);
      if (index !== -1) {
        this.capsules[index].isUnlocked = isUnlocked;
      }

      // 更新当前选中的胶囊状态
      if (this.selectedCapsule && this.selectedCapsule.capsuleId === capsuleId) {
        this.selectedCapsule.isUnlocked = isUnlocked;
      }
    } catch (err) {
      console.error('Failed to update capsule status:', err);
      // throw err;
    }
  }
}