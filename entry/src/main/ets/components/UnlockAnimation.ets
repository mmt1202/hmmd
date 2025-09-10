// components/UnlockAnimation.ets
@ComponentV2
export struct UnlockAnimation {
  @Local isPlaying: boolean = false;
  @Local progress: number = 0;
  @Param onAnimationEnd: () => void = () => {};

  aboutToAppear() {
    this.playAnimation();
  }

  playAnimation(): void {
    this.isPlaying = true;
    this.progress = 0;

    // 模拟动画过程
    const interval = setInterval(() => {
      this.progress += 0.05;

      if (this.progress >= 1) {
        clearInterval(interval);
        this.isPlaying = false;
        this.onAnimationEnd();
      }
    }, 50);
  }

  build() {
    Stack() {
      // 背景遮罩
      // Rectangle()
      //   .width('100%')
      //   .height('100%')
      //   .backgroundColor(Color.Black)
      //   .opacity(0.5);

      // 动画内容
      Column() {
        // 胶囊图标
        // Image($r('app.media.ic_capsule_large'))
        //   .width(100)
        //   .height(100)
        //   .objectFit(ImageFit.Contain)
        //   .margin({ bottom: 20 });

        // 进度环
        Stack() {
          // 背景环
          Circle({ width: 80, height: 80 })
            .stroke(Color.White)
            .strokeWidth(3)
            .fill(Color.Transparent);

          // 进度弧
          if (this.isPlaying) {
            Circle({ width: 80, height: 80 })
              // .stroke($r('app.color.primary_color'))
              .strokeWidth(3)
              .fill(Color.Transparent)
              .strokeDashArray([Math.PI * 80 * this.progress, Math.PI * 80])
              // .startAngle(0)
              // .endAngle(360 * this.progress);
          }
        }
        .margin({ bottom: 20 });

        // 提示文本
        Text(this.isPlaying ? '解锁中...' : '解锁成功!')
          .fontSize(18)
          .fontColor(Color.White);
      }
      .justifyContent(FlexAlign.Center)
      .alignItems(HorizontalAlign.Center)
    }
    .width('100%')
    .height('100%')
    .position({ x: 0, y: 0 })
    .zIndex(9999);
  }
}