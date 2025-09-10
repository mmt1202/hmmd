// entry/src/main/ets/components/FloatingButton.ets

@ComponentV2
export struct FloatingButton {
  @Param @Require iconText: string;
  @Param @Require onPress: () => void;

  build() {
    Row() {
      Button(this.iconText)
        .width(56)
        .height(56)
        .borderRadius(28)
        .fontSize(28)
        .fontWeight(FontWeight.Medium)
        .backgroundColor('#CD7F32') // 青铜色点缀
        .onClick(() => {
          try {
            this.onPress();
          } catch (e) {
            console.warn('[FloatingButton] onPress failed', String(e));
          }
        });
    }
    .justifyContent(FlexAlign.Center)
    .alignItems(VerticalAlign.Center)
    .padding({ right: 8, bottom: 8 });
  }
}
