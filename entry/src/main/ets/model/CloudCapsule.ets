// model/CloudCapsule.ets
import { cloudDatabase } from '@kit.CloudFoundationKit';

export class CloudCapsule extends cloudDatabase.DatabaseObject {
  id: string = '';
  userId: string = '';
  title: string = '';
  previewText: string = '';
  fuzzyLatitude: number = 0.0;
  fuzzyLongitude: number = 0.0;
  thumbnailUrl: string = '';
  mood: string = '';
  tags: string = ''; // 以逗号分隔的字符串存储
  unlockCondition: string = '';
  isUnlocked: boolean = false;
  createTime: number = 0;
  updateTime: number = 0;

  naturalbase_ClassName(): string {
    return "CloudCapsule";
  }

  constructor() {
    super();
  }
}