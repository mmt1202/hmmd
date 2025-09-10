// model/Capsule.ets

// export class Capsule {
//   capsuleId: number = 0; // 业务唯一ID
//   title: string = '';
//   fullText: string = '';
//   highResImageUri: string = '';
//   audioUri: string = '';
//   latitude: number = 0.0;
//   longitude: number = 0.0;
//   isPublic: boolean = false;
//   unlockCondition.type: string = ''; // 'TIME' | UnlockType.LOCATION | UnlockType.HYBRID
//   unlockTime: Date = new Date();
//   geofenceRadius: number = 100.0; // 单位：米
//   isUnlocked: boolean = false;
//   createTime: Date = new Date();
//   mood: string = '';
//   tags: Array<string> = [];
//
//   constructor() {
//     // this.capsuleId = this.generateUUID();
//   }
//
//   private generateUUID(): string {
//     // 简单的UUID生成逻辑，实际项目可使用更严谨的方案
//     return 'xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx'.replace(/[xy]/g, (c) => {
//       const r = Math.random() * 16 | 0;
//       const v = c === 'x' ? r : (r & 0x3 | 0x8);
//       return v.toString(16);
//     });
//   }
// }