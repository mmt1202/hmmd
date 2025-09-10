// components/MapMarker.ets
import { MapComponent, mapCommon, map } from '@kit.MapKit';
import { Capsule } from '../model/CapsuleModel';

@ComponentV2
export struct MapMarker {
  @Param capsule: Capsule = new Capsule();
  @Param onMarkerClick: (capsule: Capsule) => void = () => {};

  build() {
    // 在地图组件中作为子组件使用
    // Marker({
    //   position: {
    //     latitude: this.capsule.latitude,
    //     longitude: this.capsule.longitude
    //   },
    //   icon: this.capsule.isUnlocked ? $r('app.media.ic_map_marker_unlocked') : $r('app.media.ic_map_marker_locked'),
    //   title: this.capsule.title
    // })
    //   .onClick(() => {
    //     this.onMarkerClick(this.capsule);
    //   })
  }
}