// pages/ExploreMap.ets
import { MapComponent, mapCommon, map } from '@kit.MapKit';
import { MapMarker } from '../components/MapMarker';
import { Capsule, CapsuleViewModel, UnlockType } from '../model/CapsuleModel';
import { MapState } from '../model/GeofenceManager';
import { promptAction } from '@kit.ArkUI';
import { CapsuleMap } from '../components/CapsuleMap';

@ComponentV2
export  struct ExploreMapPage {
  @Param mapState: MapState = new MapState();
  @Param CapsuleViewModel: CapsuleViewModel = new CapsuleViewModel();

  @Local mapController: map.MapComponentController | null = null;
  @Local showCapsuleDetail: boolean = false;

  aboutToAppear() {
    // 加载胶囊数据
    this.CapsuleViewModel.loadAllCapsules(getContext(this));
  }

  // 处理地图标记点击
  handleMarkerClick(capsule: Capsule): void {
    this.mapState.selectMapCapsule(capsule);
    this.showCapsuleDetail = true;
  }

  // 处理解锁胶囊
  async handleUnlockCapsule(): Promise<void> {
    if (this.mapState.selectedMapCapsule) {
      const isInGeofence = this.mapState.checkIfInGeofence(this.mapState.selectedMapCapsule);

      if (isInGeofence) {
        await this.CapsuleViewModel.updateCapsuleUnlockStatus(
          getContext(this),
          this.mapState.selectedMapCapsule.capsuleId || 0,
          true
        );
        this.showCapsuleDetail = false;
        this.mapState.clearMapSelection();
      } else {
        // 不在围栏范围内，提示用户
        promptAction.showToast({
          message: '尚未到达解锁位置',
          duration: 2000
        });
      }
    }
  }

  build() {
    Column() {
      // 地图组件
      Stack() {
        if (this.mapState.currentLocation) {
          CapsuleMap({
            capsules:this.CapsuleViewModel.capsules,
            onCapsuleClick:()=>{

            }
          })
            // .onReady(() => {
            //   console.info('Map is ready');
            // })

          // 在地图上添加标记
          ForEach(this.CapsuleViewModel.capsules, (capsule: Capsule) => {
            if (capsule.unlockCondition.type === UnlockType.LOCATION || capsule.unlockCondition.type === UnlockType.HYBRID) {
              MapMarker({
                capsule: capsule,
                onMarkerClick: (selectedCapsule: Capsule) => {
                  this.handleMarkerClick(selectedCapsule);
                }
              })
            }
          })
        } else if (this.mapState.isLoading) {
          // 加载指示器
          Column() {
            // LoadingIndicator()
            LoadingProgress()
              .width(50)
              .height(50)
            Text('获取位置中...')
              .fontSize(16)
              .margin({ top: 12 })
              .fontColor($r('app.color.on_surface'))
          }
          .justifyContent(FlexAlign.Center)
          .alignItems(HorizontalAlign.Center)
        } else if (this.mapState.error) {
          // 错误状态
          Column() {
            Image($r('app.media.ic_search'))
              .width(64)
              .height(64)
            Text(this.mapState.error)
              .fontSize(16)
              .margin({ top: 16 })
              .fontColor($r('app.color.error'))
              .textAlign(TextAlign.Center)
            Button('重试')
              .margin({ top: 24 })
              .onClick(() => {
                this.mapState.getCurrentLocation();
              })
          }
          .justifyContent(FlexAlign.Center)
          .alignItems(HorizontalAlign.Center)
        }
      }
      .width('100%')
      .height('100%')

      // 胶囊详情弹层
      if (this.showCapsuleDetail && this.mapState.selectedMapCapsule) {
        Column() {
          // 标题栏
          Row() {
            Text(this.mapState.selectedMapCapsule.title)
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .layoutWeight(1)

            Button() {
              Image($r('app.media.ic_search'))
                .width(20)
                .height(20)
            }
            .type(ButtonType.Circle)
            .backgroundColor($r('app.color.surface_variant'))
            .onClick(() => {
              this.showCapsuleDetail = false;
              this.mapState.clearMapSelection();
            })
          }
          .padding(16)
          .width('100%')

          Divider()

          // 内容区域
          Scroll() {
            Column() {
              if (this.mapState.selectedMapCapsule.mediaPath) {
                Image(this.mapState.selectedMapCapsule.mediaPath)
                  .width('100%')
                  .height(200)
                  .objectFit(ImageFit.Cover)
                  .borderRadius(8)
                  .margin({ bottom: 16 })
              }

              Text(this.mapState.selectedMapCapsule.content)
                .fontSize(14)
                .lineHeight(20)
                .margin({ bottom: 16 })

              Row() {
                Text('创建时间:')
                  .fontSize(12)
                  .fontColor($r('app.color.on_surface_variant'))
                Text(this.mapState.selectedMapCapsule.createTime.toString())
                  .fontSize(12)
                  .fontColor($r('app.color.on_surface'))
                  .margin({ left: 4 })
              }
              .margin({ bottom: 8 })
              .width('100%')

              if (this.mapState.selectedMapCapsule.tags.length > 0) {
                Row() {
                  Text('标签:')
                    .fontSize(12)
                    .fontColor($r('app.color.on_surface_variant'))
                  ForEach(this.mapState.selectedMapCapsule.tags, (tag: string) => {
                    Text(`#${tag}`)
                      .fontSize(12)
                      .fontColor($r('app.color.primary_color'))
                      .margin({ left: 4 })
                  })
                }
                .margin({ bottom: 16 })
                .width('100%')
              }
            }
            .padding(16)
          }
          .margin({ bottom: 16 })

          // 操作按钮
          if (!this.mapState.selectedMapCapsule.isUnlocked) {
            Button('解锁胶囊', { type: ButtonType.Capsule })
              .width('90%')
              .height(44)
              .backgroundColor($r('app.color.primary_color'))
              .fontColor(Color.White)
              .onClick(() => {
                this.handleUnlockCapsule();
              })
          } else {
            Text('已解锁')
              .fontSize(14)
              .fontColor($r('app.color.success'))
              .padding(12)
          }
        }
        .width('90%')
        .height('70%')
        // .maxHeight('70%')
        .backgroundColor($r('app.color.surface'))
        .borderRadius(12)
        .position({ x: '5%', y: '15%' })
        .zIndex(1000)
      }
    }
    .width('100%')
    .height('100%')
  }
}