// pages/CapsuleDetail.ets
import { UnlockAnimation } from '../components/UnlockAnimation';
import { Capsule, CapsuleViewModel, UnlockType } from '../model/CapsuleModel';
import { MapState } from '../model/GeofenceManager';
import { promptAction } from '@kit.ArkUI';

@ComponentV2
export struct CapsuleDetailPage {
  @Local CapsuleViewModel: CapsuleViewModel = new CapsuleViewModel();
  @Local mapState: MapState = new MapState();
  @Local showUnlockAnimation: boolean = false;
  @Local capsuleId: number = 0;

  aboutToAppear() {
    // 获取路由参数
    // const params = router.getParams();
    // if (params && 'capsuleId' in params) {
    //   this.capsuleId = params['capsuleId'] as string;
    //   this.loadCapsuleDetail();
    // }
  }

  // 加载胶囊详情
  async loadCapsuleDetail(): Promise<void> {
    await this.CapsuleViewModel.selectCapsuleById(getContext(this), this.capsuleId);
  }

  // 检查是否可以解锁
  canUnlock(): boolean {
    if (!this.CapsuleViewModel.selectedCapsule) {
      return false;
    }

    const capsule:Capsule = this.CapsuleViewModel.selectedCapsule;
    const now = Date.now();

    // 检查时间条件
    const timeConditionMet = capsule.unlockCondition.type !== UnlockType.TIME || now >= (capsule.unlockTime || 0);

    // 检查位置条件
    let locationConditionMet = true;
    if (capsule.unlockCondition.type === UnlockType.LOCATION || capsule.unlockCondition.type === UnlockType.HYBRID) {
      locationConditionMet = this.mapState.checkIfInGeofence(capsule);
    }

    return timeConditionMet && locationConditionMet && !capsule.isUnlocked;
  }

  // 处理解锁
  async handleUnlock(): Promise<void> {
    if (!this.CapsuleViewModel.selectedCapsule) {
      return;
    }

    if (this.canUnlock()) {
      this.showUnlockAnimation = true;
    } else {
      let message = '无法解锁：';

      if (this.CapsuleViewModel.selectedCapsule.isUnlocked) {
        message += '已解锁';
      } else {
        const now = Date.now();
        if (this.CapsuleViewModel.selectedCapsule.unlockCondition.type === UnlockType.TIME &&
          now < this.CapsuleViewModel.selectedCapsule.unlockTime) {
          // message += `未到解锁时间（${this.CapsuleViewModel.selectedCapsule.unlockTime.toLocaleDateString()}）`;
        } else {
          message += '未到达指定位置';
        }
      }

      promptAction.showToast({ message, duration: 3000 });
    }
  }

  // 动画结束回调
  async onAnimationEnd(): Promise<void> {
    this.showUnlockAnimation = false;
    if (this.CapsuleViewModel.selectedCapsule) {
      await this.CapsuleViewModel.updateCapsuleUnlockStatus(
        getContext(this),
        this.CapsuleViewModel.selectedCapsule.capsuleId ||0,
        true
      );
      promptAction.showToast({ message: '解锁成功！', duration: 2000 });
    }
  }

  build() {
    Navigation() {
      Column() {
        if (this.CapsuleViewModel.isLoading) {
          // 加载状态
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
          .height('100%')
        } else if (this.CapsuleViewModel.error) {
          // 错误状态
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
                this.loadCapsuleDetail();
              })
          }
          .justifyContent(FlexAlign.Center)
          .alignItems(HorizontalAlign.Center)
          .height('100%')
        } else if (this.CapsuleViewModel.selectedCapsule) {
          // 内容显示
          Scroll() {
            Column() {
              // 标题区域
              Text(this.CapsuleViewModel.selectedCapsule.title)
                .fontSize(24)
                .fontWeight(FontWeight.Bold)
                .margin({ bottom: 16 })
                .width('100%')

              // 内容区域
              if (this.CapsuleViewModel.selectedCapsule.mediaPath) {
                Image(this.CapsuleViewModel.selectedCapsule.mediaPath)
                  .width('100%')
                  .height(200)
                  .objectFit(ImageFit.Cover)
                  .borderRadius(12)
                  .margin({ bottom: 16 })
              }

              Text(this.CapsuleViewModel.selectedCapsule.content)
                .fontSize(16)
                .lineHeight(24)
                .margin({ bottom: 24 })
                .width('100%')

              // 元信息
              Column() {
                Row() {
                  Text('创建时间:')
                    .fontSize(14)
                    .fontColor($r('app.color.on_surface_variant'))
                  Text(this.CapsuleViewModel.selectedCapsule.createTime.toString())
                    .fontSize(14)
                    .fontColor($r('app.color.on_surface'))
                    .margin({ left: 4 })
                }
                .margin({ bottom: 8 })
                .width('100%')

                if (this.CapsuleViewModel.selectedCapsule.unlockCondition.type === 'time' ||
                  this.CapsuleViewModel.selectedCapsule.unlockCondition.type === UnlockType.HYBRID) {
                  Row() {
                    Text('解锁时间:')
                      .fontSize(14)
                      .fontColor($r('app.color.on_surface_variant'))
                    Text(this.CapsuleViewModel.selectedCapsule.unlockTime.toString())
                      .fontSize(14)
                      .fontColor($r('app.color.on_surface'))
                      .margin({ left: 4 })
                  }
                  .margin({ bottom: 8 })
                  .width('100%')
                }

                if (this.CapsuleViewModel.selectedCapsule.unlockCondition.type === UnlockType.LOCATION ||
                  this.CapsuleViewModel.selectedCapsule.unlockCondition.type === UnlockType.HYBRID) {
                  Row() {
                    Text('位置:')
                      .fontSize(14)
                      .fontColor($r('app.color.on_surface_variant'))
                    Text(`${this.CapsuleViewModel.selectedCapsule.position.latitude.toFixed(4)}, ${this.CapsuleViewModel.selectedCapsule.position.longitude.toFixed(4)}`)
                      .fontSize(14)
                      .fontColor($r('app.color.on_surface'))
                      .margin({ left: 4 })
                  }
                  .margin({ bottom: 8 })
                  .width('100%')
                }

                if (this.CapsuleViewModel.selectedCapsule.mood) {
                  Row() {
                    Text('心情:')
                      .fontSize(14)
                      .fontColor($r('app.color.on_surface_variant'))
                    Text(this.CapsuleViewModel.selectedCapsule.mood)
                      .fontSize(14)
                      .fontColor($r('app.color.on_surface'))
                      .margin({ left: 4 })
                  }
                  .margin({ bottom: 8 })
                  .width('100%')
                }

                if (this.CapsuleViewModel.selectedCapsule.tags.length > 0) {
                  Column() {
                    Text('标签:')
                      .fontSize(14)
                      .fontColor($r('app.color.on_surface_variant'))
                      .margin({ bottom: 4 })

                    // WaterFlow() {
                    //   ForEach(this.CapsuleViewModel.selectedCapsule.tags, (tag: string) => {
                    //     Text(`#${tag}`)
                    //       .fontSize(12)
                    //       .fontColor($r('app.color.primary_color'))
                    //       .padding({
                    //         left: 8,
                    //         right: 8,
                    //         top: 4,
                    //         bottom: 4
                    //       })
                    //       .backgroundColor($r('app.color.primary_light'))
                    //       .borderRadius(4)
                    //       .margin({ right: 8, bottom: 8 })
                    //   })
                    // }
                  }
                  .width('100%')
                }
              }
              .padding(16)
              .backgroundColor($r('app.color.surface_variant'))
              .borderRadius(12)
              .margin({ bottom: 24 })

              // 解锁按钮
              if (!this.CapsuleViewModel.selectedCapsule.isUnlocked) {
                Button('解锁胶囊', { type: ButtonType.Capsule })
                  .width('100%')
                  .height(50)
                  .backgroundColor($r('app.color.primary_color'))
                  .fontColor(Color.White)
                  .onClick(() => {
                    this.handleUnlock();
                  })
              } else {
                Text('已解锁')
                  .fontSize(16)
                  .fontColor($r('app.color.success'))
                  .padding(16)
                  .width('100%')
                  .textAlign(TextAlign.Center)
              }
            }
            .padding(24)
          }
        } else {
          // 空状态
          Column() {
            Image($r('app.media.ic_search'))
              .width(100)
              .height(100)
            Text('未找到胶囊内容')
              .fontSize(16)
              .margin({ top: 16 })
              .fontColor($r('app.color.on_surface_variant'))
          }
          .justifyContent(FlexAlign.Center)
          .alignItems(HorizontalAlign.Center)
          .height('100%')
        }

        // 解锁动画
        if (this.showUnlockAnimation) {
          UnlockAnimation({
            onAnimationEnd: () => {
              this.onAnimationEnd();
            }
          })
        }
      }
    }
    .title('胶囊详情')
    .hideBackButton(false)
  }
}