// entry/src/main/ets/pages/Index.ets
import { CapsuleMap } from '../components/CapsuleMap';
import { Capsule } from '../model/CapsuleModel';
import { DatabaseHelper } from '../model/DatabaseHelper';
import { CreateCapsulePage } from './CreateCapsule';
import { common } from '@kit.AbilityKit';
import { CapsuleDetailPage } from './CapsuleDetail';
import { TimelinePage } from './Timeline';
import { ExploreWaterFlow } from './ExploreWaterFlow';


const primaryColor = '#5A8E9B' // 主色调
const bgColor = '#F5F0E5' // 背景色
const tabActiveColor = '#3C5A65' // 选中态颜色
const tabInactiveColor = '#8EA8B1' // 未选中颜色

@Entry
@ComponentV2
export struct Index {
  @Local capsules: Capsule[] = [];
  @Local currentTab: number = 0;
  @Local searchText: string = '';
  @Local unlockedCount: number = 0;
  private controllerTab: TabsController = new TabsController();
  @Provider('pageStack') pageStack: NavPathStack = new NavPathStack();
  private context: common.UIAbilityContext = this.getUIContext().getHostContext() as common.UIAbilityContext;
  // 使用明确类型并延迟初始化 DB（不传 any/unknown）
  private dbHelper: DatabaseHelper | null = null;

  aboutToAppear() {
    // 异步初始化（不依赖外部 Context 参数，避免编译时报错）
    (async (): Promise<void> => {
      try {
        this.dbHelper = DatabaseHelper.getInstance();
        await this.dbHelper.initDatabase(this.context); // 当前实现为 no-op / in-memory，后续可替换成真实 rdb 初始化
        this.capsules = await this.dbHelper.queryAllCapsules();
      } catch (e) {
        console.warn('[Index] setup failed:', (e && e.message) ? e.message : String(e));
        this.capsules = [];
      }
    })();
  }

  @Builder
  pageMap(name: string) {
    if (name === "CapsuleDetailPage") {
      CapsuleDetailPage()
    } else if (name === "AllClass") {
      // AllClass()
    } else if (name === "CreateCapsulePage") {

    } else if (name === "LoginPage") {

    } else if (name === "VerifyPage") {
      // VerifyPage()
    }
  }

  build() {
    Navigation(this.pageStack) {
      Stack() {
        // Tabs: 地图 / 探索 / 我的
        Tabs({ index: this.currentTab, barPosition: BarPosition.End, controller: this.controllerTab, }) {
          TabContent() {
            Column() {

              CapsuleMap({
                capsules: this.capsules,
                onCapsuleClick: (c: Capsule) => {
                  console.info('[Index] capsule click id=', c.capsuleId);
                  // TODO: push to detail page, e.g. this.pageStack.pushPathByName('CapsuleDetail', c.id);
                }
              })
                .width('100%')
                .height('100%');
            }
          }
          .tabBar(this.BottomTab('地图', '🗺️', 0)).backgroundColor(bgColor)

          TabContent() {
            Column() {
              // ExploreMapPage()
              ExploreWaterFlow()
            }
          }
          .tabBar(this.BottomTab('探索', '🔎', 1)).backgroundColor(bgColor)


          TabContent() {
            Column() {
              TimelinePage()
            }
          }
          .tabBar(this.BottomTab('我的', '📜', 2)).backgroundColor(bgColor)

          TabContent() {
            Column() {
              // TimelinePage()
              CreateCapsulePage()
            }
          }
          .tabBar(this.AddBottomTab())

        }
        .scrollable(false)
        .onChange((index: number) => {
          this.currentTab = index; // 同步当前选中状态
        })
        .barHeight(56)
        .width('100%')
        .height('100%')
        .animationDuration(400)
        // .curve(Curve.EaseInOut)
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#F5F0E5')
    }
    .hideTitleBar(true)
    .width('100%')
    .mode(NavigationMode.Stack)
    .navDestination(this.pageMap)

    // 注意：NavigationAttribute 没有 onDestinationChange，这里用 Tabs 的 onChange 来处理 tab 切换（在 Tabs 中已经处理）
  }

  @Builder
  BottomTab(title: string, iconText: string, index: number) {
    Column() {
      Text(iconText)
        .fontSize(18)
        .fontColor(this.currentTab === index ? tabActiveColor : tabInactiveColor)
        .margin({ bottom: 4 })
        .transition({ type: TransitionType.All,  })
      Text(title)
        .fontSize(12)
        .fontColor(this.currentTab === index ? tabActiveColor : tabInactiveColor)
    }
    .onClick(() => {
      // 添加点击动效
      animateTo({ duration: 100 }, () => {
        this.currentTab = index
      })
    })
  }

  @Builder
  AddBottomTab() {
    Column() {
      Image($r('app.media.ic_add_capsule')).height(36).width(36)
    }
    .align(Alignment.Center)
    .justifyContent(FlexAlign.Center)
    .width('100%')
    .height(56)
    .borderRadius('50%')
  }
}
