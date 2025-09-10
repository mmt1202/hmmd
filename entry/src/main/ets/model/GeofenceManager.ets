// model/GeofenceManager.ets
import { Capsule } from './CapsuleModel';
import { geoLocationManager } from '@kit.LocationKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { LocationHelper } from '../utils/LocationHelper';


/**
 * GeofenceManager - 地理围栏管理器（骨架）
 * 注意：需结合真实的鸿蒙地理围栏 API 来实现（例如 @ohos.geofence 或 LocationKit）
 * 这里提供单例与调用接口占位，便于后续替换为真实实现。
 */
export class GeofenceManager {
  private static instance: GeofenceManager | null = null;

  private constructor() {}

  public static getInstance(): GeofenceManager {
    if (!GeofenceManager.instance) {
      GeofenceManager.instance = new GeofenceManager();
    }
    return GeofenceManager.instance;
  }

  /**
   * 为一个 capsule 注册地理围栏
   * TODO: 使用鸿蒙地理围栏 API 实现（LocationKit / @ohos.geofence）
   */
  async addGeofence(capsule: Capsule): Promise<void> {
    try {
      // TODO: 实际接入示例
      // geofenceManager.add({
      //   id: capsule.id,
      //   latitude: capsule.position.latitude,
      //   longitude: capsule.position.longitude,
      //   radius: capsule.position.radius,
      //   expirationDuration: 365 * 24 * 3600 * 1000
      // })
      console.info(`[Geofence] addGeofence placeholder for capsule ${capsule.capsuleId}`);
    } catch (err) {
      console.error('[Geofence] addGeofence error:', err);
    }
  }

  /** 移除围栏 */
  async removeGeofence(id: number): Promise<void> {
    try {
      // TODO: 调用系统 API 移除
      console.info(`[Geofence] removeGeofence placeholder id=${id}`);
    } catch (err) {
      console.error('[Geofence] removeGeofence error:', err);
    }
  }
}


// model/MapState.ets

@ObservedV2
export class MapState {
  @Trace currentLocation: geoLocationManager.Location | null = null;
  @Trace nearbyCapsules: Capsule[] = [];
  @Trace selectedMapCapsule: Capsule | null = null;
  @Trace isLoading: boolean = false;
  @Trace error: string = '';

  // 获取当前位置
  async getCurrentLocation(): Promise<void> {
    this.isLoading = true;
    this.error = '';

    try {
      this.currentLocation = await LocationHelper.getCurrentLocation();
    } catch (err) {
      this.error = `获取位置失败: ${err.message}`;
      console.error('Failed to get current location:', err);
    } finally {
      this.isLoading = false;
    }
  }

  // 检查是否在胶囊的地理围栏范围内
  checkIfInGeofence(capsule: Capsule | null): boolean {
    if (this.currentLocation !== null && capsule !== null) {
      const distance = LocationHelper.calculateDistance(
        this.currentLocation.latitude,
        this.currentLocation.longitude,
        capsule.position.latitude,
        capsule.position.longitude
      );

      return distance <= capsule.position.radius;
    }
    return false;
  }

  // 选择地图上的胶囊
  selectMapCapsule(capsule: Capsule): void {
    this.selectedMapCapsule = capsule;
  }

  // 清除地图选择
  clearMapSelection(): void {
    this.selectedMapCapsule = null;
  }
}