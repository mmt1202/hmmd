// pages/MyCapsules.ets
// import { CapsuleState } from '../model/CapsuleState';
import { CapsuleListItem } from '../components/CapsuleListItem';
import { Capsule, CapsuleViewModel } from '../model/CapsuleModel';
import { router } from '@kit.ArkUI';
import { common } from '@kit.AbilityKit';

@ComponentV2
export struct TimelinePage {
  @Param CapsuleViewModel: CapsuleViewModel = new CapsuleViewModel();
  @Local selectedFilter: number = 0; // 0: 全部, 1: 待解锁, 2: 已解锁
  private context: common.UIAbilityContext = this.getUIContext().getHostContext() as common.UIAbilityContext;


  aboutToAppear() {
    // 页面显示时加载数据
    this.CapsuleViewModel.loadAllCapsules(this.context);
  }

  // 过滤胶囊列表
  get filteredCapsules(): Capsule[] {
    if (this.selectedFilter === 0) {
      return this.CapsuleViewModel.capsules;
    } else if (this.selectedFilter === 1) {
      return this.CapsuleViewModel.capsules.filter(capsule => !capsule.isUnlocked);
    } else {
      return this.CapsuleViewModel.capsules.filter(capsule => capsule.isUnlocked);
    }
  }

  // 处理列表项点击
  handleItemClick(capsule: Capsule): void {
    // 导航到详情页
    router.pushUrl({
      url: 'pages/CapsuleDetail',
      params: { capsuleId: capsule.capsuleId }
    });
  }

  build() {
    Column() {
      // 筛选选项卡
      Row() {
        Button('全部', { type: ButtonType.Capsule })
          .stateEffect(true)
          .backgroundColor(this.selectedFilter === 0 ? $r('app.color.primary_color') : $r('app.color.surface_variant'))
          .fontColor(this.selectedFilter === 0 ? Color.White : $r('app.color.on_surface_variant'))
          .onClick(() => {
            this.selectedFilter = 0;
          })

        Button('待解锁', { type: ButtonType.Capsule })
          .stateEffect(true)
          .margin({ left: 8 })
          .backgroundColor(this.selectedFilter === 1 ? $r('app.color.primary_color') : $r('app.color.surface_variant'))
          .fontColor(this.selectedFilter === 1 ? Color.White : $r('app.color.on_surface_variant'))
          .onClick(() => {
            this.selectedFilter = 1;
          })

        Button('已解锁', { type: ButtonType.Capsule })
          .stateEffect(true)
          .margin({ left: 8 })
          .backgroundColor(this.selectedFilter === 2 ? $r('app.color.primary_color') : $r('app.color.surface_variant'))
          .fontColor(this.selectedFilter === 2 ? Color.White : $r('app.color.on_surface_variant'))
          .onClick(() => {
            this.selectedFilter = 2;
          })
      }
      .padding(16)
      .width('100%')

      Divider()

      // 胶囊列表
      if (this.CapsuleViewModel.isLoading) {
        Column() {
          // LoadingIndicator()
          LoadingProgress()
            .width(50)
            .height(50)
          Text('加载中...')
            .fontSize(16)
            .margin({ top: 12 })
            .fontColor($r('app.color.on_surface_variant'))
        }
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
        .height('80%')
      } else if (this.CapsuleViewModel.error) {
        Column() {
          Image($r('app.media.ic_search'))
            .width(64)
            .height(64)
          Text(this.CapsuleViewModel.error)
            .fontSize(16)
            .margin({ top: 16 })
            .fontColor($r('app.color.error'))
            .textAlign(TextAlign.Center)
          Button('重试')
            .margin({ top: 24 })
            .onClick(() => {
              this.CapsuleViewModel.loadAllCapsules(getContext(this));
            })
        }
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
        .height('80%')
      } else if (this.filteredCapsules.length === 0) {
        Column() {
          Image($r('app.media.ic_search'))
            .width(100)
            .height(100)
          Text(this.selectedFilter === 1 ? '暂无待解锁胶囊' : this.selectedFilter === 2 ? '暂无已解锁胶囊' : '暂无胶囊')
            .fontSize(16)
            .margin({ top: 16 })
            .fontColor($r('app.color.on_surface_variant'))
        }
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
        .height('80%')
      } else {
        List() {
          ForEach(this.filteredCapsules, (capsule: Capsule) => {
            ListItem() {
              CapsuleListItem({
                capsule: capsule,
                onItemClick: (selectedCapsule: Capsule) => {
                  this.handleItemClick(selectedCapsule);
                }
              })
            }
          })
        }
        .width('100%')
        .layoutWeight(1)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.background'))
  }
}