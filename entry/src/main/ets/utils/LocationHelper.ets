// utils/LocationHelper.ets
import { geoLocationManager } from '@kit.LocationKit';
import { BusinessError } from '@kit.BasicServicesKit';

export class LocationHelper {



  static async getCurrentLocation(): Promise<geoLocationManager.Location> {
    try {
      const requestInfo: geoLocationManager.CurrentLocationRequest = {
        'priority': geoLocationManager.LocationRequestPriority.ACCURACY,
        'scenario': geoLocationManager.LocationRequestScenario.NAVIGATION,
        'maxAccuracy': 10
      };

      const location: geoLocationManager.Location = await geoLocationManager.getCurrentLocation(requestInfo);
      console.info(`Location obtained: ${location.latitude}, ${location.longitude}`);
      return location;
    } catch (err) {
      const error = err as BusinessError;
      console.error(`Failed to get location. Code:${error.code}, message:${error.message}`);
      // throw error;
      return {} as geoLocationManager.Location;
    }
  }

  static async checkLocationServiceEnabled(): Promise<boolean> {
    return geoLocationManager.isLocationEnabled();
  }

  static calculateDistance(lat1: number, lon1: number, lat2: number, lon2: number): number {
    const R = 6371000; // 地球半径，单位米
    const dLat = LocationHelper.deg2rad(lat2 - lat1);
    const dLon = LocationHelper.deg2rad(lon2 - lon1);
    const a = Math.sin(dLat / 2) * Math.sin(dLat / 2) +
      Math.cos(LocationHelper.deg2rad(lat1)) * Math.cos(LocationHelper.deg2rad(lat2)) *
      Math.sin(dLon / 2) * Math.sin(dLon / 2);
    const c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
    const distance = R * c; // 距离，单位米
    return distance;
  }

  private static deg2rad(deg: number): number {
    return deg * (Math.PI / 180);
  }

  static blurCoordinate(coord: number): number {
    return Number(coord.toFixed(3));
  }
}