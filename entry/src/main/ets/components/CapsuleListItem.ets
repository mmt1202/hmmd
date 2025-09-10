// components/CapsuleListItem.ets
import { Capsule } from "../model/CapsuleModel";

@ComponentV2
export struct CapsuleListItem {
  @Param capsule: Capsule = new Capsule();
  @Param onItemClick: (capsule: Capsule) => void = () => {};

  build() {
    Row() {
      // 左侧图标区域
      Column() {
        if (this.capsule.isUnlocked) {
          Image($r('app.media.ic_search'))
            .width(24)
            .height(24)
            .objectFit(ImageFit.Contain);
        } else {
          Image($r('app.media.ic_search'))
            .width(24)
            .height(24)
            .objectFit(ImageFit.Contain);
        }
      }
      .width(40)
      .height(40)
      .justifyContent(FlexAlign.Center)
      .alignItems(HorizontalAlign.Center)

      // 中间内容区域
      Column() {
        Text(this.capsule.title)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width('100%');

        Text(this.capsule.createTime.toString())
          .fontSize(12)
          .fontColor($r('app.color.on_surface_variant'))
          .margin({ top: 4 })
          .width('100%');

        if (this.capsule.tags.length > 0) {
          Row() {
            ForEach(this.capsule.tags, (tag: string) => {
              Text(`#${tag}`)
                .fontSize(10)
                .fontColor($r('app.color.primary_color'))
                .padding({ left: 6, right: 6, top: 2, bottom: 2 })
                .backgroundColor($r('app.color.primary_light'))
                .borderRadius(4)
                .margin({ right: 4 });
            })
          }
          .margin({ top: 6 })
          .width('100%');
        }
      }
      .margin({ left: 12 })
      .layoutWeight(1)
      .justifyContent(FlexAlign.SpaceBetween)

      // 右侧箭头图标
      Image($r('app.media.ic_search'))
        .width(20)
        .height(20)
        .objectFit(ImageFit.Contain);
    }
    .padding(16)
    .backgroundColor($r('app.color.surface'))
    .borderRadius(8)
    .width('100%')
    .onClick(() => {
      this.onItemClick(this.capsule);
    });
  }
}