// entry/src/main/ets/components/CapsuleMap.ets
import { map, mapCommon, MapComponent } from '@kit.MapKit';
import { Capsule } from '../model/CapsuleModel';
import { AsyncCallback, BusinessError } from '@kit.BasicServicesKit';
import { abilityAccessCtrl, bundleManager, common, PermissionRequestResult, Permissions } from '@kit.AbilityKit';
import { geoLocationManager } from '@kit.LocationKit';
import { FloatingButton } from './FloatingButton';


@ComponentV2
export struct CapsuleMap {
  @Param  capsules: Capsule[] = [];
  @Param onCapsuleClick: (capsule: Capsule) => void = ()=>{};
  @Local searchText: string ='';
  @Local unlockedCount: number = 0;
  @Consumer('pageStack') pageStack: NavPathStack = new NavPathStack();
  private mapOptions?: mapCommon.MapOptions;
  private callback?: AsyncCallback<map.MapComponentController>;
  private mapController?: map.MapComponentController;
  private mapEventManager?: map.MapEventManager;

  aboutToAppear(): void {
    // 地图初始化参数，设置地图中心点坐标及层级
    this.mapOptions = {
      position: {
        target: {
          latitude: 39.9,
          longitude: 116.4
        },
        zoom: 10,
      },
      myLocationControlsEnabled: true,
    };

    // 地图初始化的回调
    this.callback = async (err, mapController) => {
      if (!err) {
        // 获取地图的控制器类，用来操作地图
        this.mapController = mapController;
        this.mapEventManager = this.mapController.getEventManager();
        let callback = () => {
          // console.info(this.TAG, `on-mapLoad`);
        }
        this.mapEventManager.on("mapLoad", callback);
      } else {
        console.error(`地图初始化失败, code is：${err.code}, message is ${err.message}`);
      }
    };

    this.checkPermissions().then(async (result) => {
      if (!result) {
        this.requestPermissions();

      }
      // 获取用户位置坐标
      let location = await geoLocationManager.getCurrentLocation();

      // 设置用户的位置
      this.mapController?.setMyLocation(location);
    })

  }

  // 页面每次显示时触发一次，包括路由过程、应用进入前台等场景，仅@Entry装饰的自定义组件生效
  onPageShow(): void {
    // 将地图切换到前台
    if (this.mapController) {
      this.mapController.show();
    }
  }

  // 页面每次隐藏时触发一次，包括路由过程、应用进入后台等场景，仅@Entry装饰的自定义组件生效
  onPageHide(): void {
    // 将地图切换到后台
    if (this.mapController) {
      this.mapController.hide();
    }
  }

  // 校验应用是否被授予定位权限，可以通过调用checkAccessToken()方法来校验当前是否已经授权。
  async checkPermissions(): Promise<boolean> {
    const permissions: Array<Permissions> = ['ohos.permission.LOCATION', 'ohos.permission.APPROXIMATELY_LOCATION'];
    for (let permission of permissions) {
      let grantStatus: abilityAccessCtrl.GrantStatus = await this.checkAccessToken(permission);
      if (grantStatus === abilityAccessCtrl.GrantStatus.PERMISSION_GRANTED) {
        // 启用我的位置图层，mapController为地图操作类对象，获取方式详见显示地图章节
        this.mapController?.setMyLocationEnabled(true);
        // 启用我的位置按钮
        this.mapController?.setMyLocationControlsEnabled(true);
        return true;
      }
    }
    return false;
  }

  // 如果没有被授予定位权限，动态向用户申请授权
  requestPermissions(): void {
    let atManager: abilityAccessCtrl.AtManager = abilityAccessCtrl.createAtManager();
    atManager.requestPermissionsFromUser(this.getUIContext().getHostContext() as common.UIAbilityContext,
      ['ohos.permission.LOCATION', 'ohos.permission.APPROXIMATELY_LOCATION'])
      .then((data: PermissionRequestResult) => {
        // 启用我的位置图层
        this.mapController?.setMyLocationEnabled(true);
      })
      .catch((err: BusinessError) => {
        console.error(`Failed to request permissions from user. Code is ${err.code}, message is ${err.message}`);
      })
  }

  async checkAccessToken(permission: Permissions): Promise<abilityAccessCtrl.GrantStatus> {
    let atManager: abilityAccessCtrl.AtManager = abilityAccessCtrl.createAtManager();
    let grantStatus: abilityAccessCtrl.GrantStatus = abilityAccessCtrl.GrantStatus.PERMISSION_DENIED;

    // 获取应用程序的accessTokenID
    let tokenId: number = 0;
    let bundleInfo: bundleManager.BundleInfo =
      await bundleManager.getBundleInfoForSelf(bundleManager.BundleFlag.GET_BUNDLE_INFO_WITH_APPLICATION);
    console.info('Succeeded in getting Bundle.');
    let appInfo: bundleManager.ApplicationInfo = bundleInfo.appInfo;
    tokenId = appInfo.accessTokenId;

    // 校验应用是否被授予权限
    grantStatus = await atManager.checkAccessToken(tokenId, permission);
    console.info('Succeeded in checking access token.');
    return grantStatus;
  }

  build() {
    RelativeContainer() {

      // 渲染 MapComponent（SDK 的 MapComponent）
      MapComponent({
        mapOptions: this.mapOptions,
        mapCallback: this.callback

      }).width('100%').height('100%');
      Column(){
        this.BuildSearchBar()
      }.alignRules({
        top: { anchor: "__container__", align: VerticalAlign.Top },
      })

      // 悬浮按钮（右下）
      // Column() {
      //   Blank().layoutWeight(1);
      //   Row() {
      //     Blank().layoutWeight(1);
      //     FloatingButton({
      //       iconText: '+',
      //       onPress: () => {
      //         console.info('[Index] create pressed');
      //         // TODO: 跳转创建页面
      //         this.pageStack.pushPathByName('CreateCapsulePage', null);
      //       }
      //     })
      //       // .margin({ right: 16, bottom: 16 });
      //   }
      //   .height(80)
      //   .width('100%');
      // }
      // .position({
      //   bottom:40,
      //   // left:20
      // })
      // .width('100%')
      // .height(120)
      // .alignRules({
      //   bottom: { anchor: "__container__", align: VerticalAlign.Bottom },
      //   right: { anchor: "__container__", align: HorizontalAlign.Center },
      // })

    }.height('100%');
  }

  @Builder
  BuildSearchBar() {
    Row() {
      // 搜索框
      Row() {
        Image($r('app.media.ic_search')) // 搜索图标
          .width(20)
          .height(20)
          .margin({ left: 12 })

        TextInput({ text: this.searchText, placeholder: '搜索胶囊/标签' })
          .placeholderFont({ size: 14, weight: FontWeight.Regular })
          .height(40)
          .layoutWeight(1)
          .backgroundColor($r('app.color.surface'))
          .margin({ left: 8, right: 8 })
          .onChange((value: string) => {
            this.searchText = value;
            // this.filterCapsules(value);
          })
      }
      .height(40)
      .backgroundColor($r('app.color.surface'))
      .borderRadius(8)
      // .border({ width: 1, color: $r('app.color.border') })
      .layoutWeight(1)

      // 胶囊统计标签
      Text(`${this.unlockedCount}个未解锁`)
        .fontSize(12)
        .fontColor($r('app.color.primary'))
        .fontWeight(FontWeight.Medium)
        .padding({ left: 12, right: 12 })
        .height(32)
        .backgroundColor($r('app.color.surface'))
        // .border({ width: 1, color: $r('app.color.border_light') })
        .borderRadius(16)
        .margin({ left: 12 })
    }
    .width('100%')
    .padding(16)
    .backgroundColor($r('app.color.background'))
  }
}
