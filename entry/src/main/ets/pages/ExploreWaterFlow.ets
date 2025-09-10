import { WaterFlowDataSource } from "../model/WaterFlowDataSource";

enum FooterState {
  Loading = 0,
  End = 1
}

@ComponentV2
export struct ExploreWaterFlow{
  @Local minSize: number = 80;
  @Local maxSize: number = 180;
  @Local colors: number[] = [0xFFC0CB, 0xDA70D6, 0x6B8E23, 0x6A5ACD, 0x00FFFF, 0x00FF7F];
  @Local unlockedCount: number = 0;
  @Local footerState: FooterState = FooterState.Loading;
  @Local searchText: string ='';
  scroller: Scroller = new Scroller();
  dataSource: WaterFlowDataSource = new WaterFlowDataSource();
  private itemWidthArray: number[] = [];
  private itemHeightArray: number[] = [];

  // 计算FlowItem宽/高
  getSize() {
    let ret = Math.floor(Math.random() * this.maxSize);
    return (ret > this.minSize ? ret : this.minSize);
  }

  // 设置FlowItem的宽/高数组
  setItemSizeArray() {
    for (let i = 0; i < 100; i++) {
      this.itemWidthArray.push(this.getSize());
      this.itemHeightArray.push(this.getSize());
    }
  }

  // 组件生命周期：在组件即将出现时初始化尺寸数组
  aboutToAppear() {
    this.setItemSizeArray();
  }

  @Builder
  itemFoot() {
    // 注意：不要直接用IfElse节点作为footer的根节点
    // 必须在外面使用(Column/Row/Stack等)容器包裹，确保布局正确
    Column() {
      if (this.footerState == FooterState.Loading) {
        Text(`加载中...`)
          .fontSize(10)
          .backgroundColor(Color.Red)
          .width(50)
          .height(50)
          .align(Alignment.Center)
          .margin({ top: 2 })
      } else if (this.footerState == FooterState.End) {
        Text(`到底啦...`)
          .fontSize(10)
          .backgroundColor(Color.Red)
          .width(50)
          .height(50)
          .align(Alignment.Center)
          .margin({ top: 2 })
      } else {
        Text(`Footer`)
          .fontSize(10)
          .backgroundColor(Color.Red)
          .width(50)
          .height(50)
          .align(Alignment.Center)
          .margin({ top: 2 })
      }
    }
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
      .layoutWeight(1)

      // 胶囊统计标签
      Text(`${this.unlockedCount}个未解锁`)
        .fontSize(12)
        .fontColor($r('app.color.primary'))
        .fontWeight(FontWeight.Medium)
        .padding({ left: 12, right: 12 })
        .height(32)
        .backgroundColor($r('app.color.surface'))
        .borderRadius(16)
        .margin({ left: 12 })
    }
    .width('100%')
    .padding(16)
    .backgroundColor($r('app.color.background'))
  }

  build() {
    Column({ space: 2 }) {
      this.BuildSearchBar()
      WaterFlow({ footer: this.itemFoot() }) {
        LazyForEach(this.dataSource, (item: number) => {
          FlowItem() {
            Column() {
              Text("N" + item).fontSize(12).height('16')
              // 注意：需要确保对应的jpg文件存在才会正常显示
              Image('res/waterFlowTest(' + item % 5 + ').jpg')
                .objectFit(ImageFit.Fill)
                .width('100%')
                .layoutWeight(1)
            }
          }
          .width('100%')
          .height(this.itemHeightArray[item % 100])
          .backgroundColor(this.colors[item % this.colors.length])
        }, (item: string) => item)
      }
      .columnsTemplate("1fr 1fr")    // 设置2列等宽布局
      .columnsGap(10)
      .rowsGap(5)
      .backgroundColor(0xFAEEE0)
      .width('100%')
      .height('100%')
      // 触底加载数据：滚动到底部时触发分页加载
      .onReachEnd(() => {
        console.info("onReachEnd")

        // 模拟分页加载：当数据超过200条时停止加载
        if (this.dataSource.totalCount() > 200) {
          this.footerState = FooterState.End;
          return;
        }
        setTimeout(() => {
          for (let i = 0; i < 100; i++) {
            this.dataSource.addLastItem();
          }
        }, 1000)
      })
      .onReachStart(() => {
        // 滚动到顶部时触发
        console.info('waterFlow reach start');
      })
      .onScrollStart(() => {
        // 开始滚动时触发
        console.info('waterFlow scroll start');
      })
      .onScrollStop(() => {
        // 停止滚动时触发
        console.info('waterFlow scroll stop');
      })
      .onScrollFrameBegin((offset: number, state: ScrollState) => {
        // 滚动帧开始时触发：可以控制滚动行为
        // offset：滚动偏移量，state：滚动状态
        console.info('waterFlow scrollFrameBegin offset: ' + offset + ' state: ' + state.toString());
        return { offsetRemain: offset };  // 返回开发者期望的实际滚动偏移量
      })
    }
  }
}