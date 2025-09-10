// pages/CreateCapsule.ets
import { LocationHelper } from '../utils/LocationHelper';
// import { CapsuleState } from '../model/CapsuleModel';
import { promptAction, router } from '@kit.ArkUI';
import { Capsule, CapsuleViewModel, UnlockType } from '../model/CapsuleModel';

@ComponentV2
export struct CreateCapsulePage {
  @Local CapsuleViewModel: CapsuleViewModel = new CapsuleViewModel();
  @Local currentStep: number = 1; // 1: 内容, 2: 解锁条件, 3: 高级设置
  @Local newCapsule: Capsule = new Capsule();
  @Local selectedContentType: string = 'text'; // text, image, audio
  @Local isLocationLoading: boolean = false;
  @Local locationError: string = '';
  @Consumer('pageStack') pageStack: NavPathStack = new NavPathStack();

  // 处理内容输入
  handleContentInput(text: string): void {
    this.newCapsule.content = text;
  }

  // 处理标题输入
  handleTitleInput(text: string): void {
    this.newCapsule.title = text;
  }

  // 获取当前位置
  async getCurrentLocation(): Promise<void> {
    this.isLocationLoading = true;
    this.locationError = '';

    try {
      const location = await LocationHelper.getCurrentLocation();
      this.newCapsule.position.latitude = location.latitude;
      this.newCapsule.position.longitude = location.longitude;
    } catch (err) {
      this.locationError = `获取位置失败: ${err.message}`;
    } finally {
      this.isLocationLoading = false;
    }
  }

  // 选择解锁条件类型
  selectUnlockType(type: string): void {
    this.newCapsule.unlockCondition.type = type as UnlockType;
  }

  // 处理时间选择
  handleTimeSelect(date: number): void {
    this.newCapsule.unlockTime = date;
  }

  // 处理半径输入
  handleRadiusInput(radius: string): void {
    this.newCapsule.position.radius = Number.parseFloat(radius);
  }

  // 处理标签输入
  handleTagsInput(tags: string): void {
    this.newCapsule.tags = tags.split(',').map(tag => tag.trim()).filter(tag => tag !== '');
  }

  // 处理心情选择
  selectMood(mood: string): void {
    this.newCapsule.mood = mood;
  }

  // 保存胶囊
  async saveCapsule(): Promise<void> {
    if (!this.newCapsule.title.trim()) {
      promptAction.showToast({ message: '请输入标题', duration: 2000 });
      return;
    }

    if (!this.newCapsule.content.trim()) {
      promptAction.showToast({ message: '请输入内容', duration: 2000 });
      return;
    }

    const success = await this.CapsuleViewModel.createCapsule(getContext(this), this.newCapsule);
    if (success) {
      promptAction.showToast({ message: '创建成功', duration: 2000 });
      router.back();
    }
  }

  build() {
    NavDestination() {
      Column() {
        // 步骤指示器
        Row() {
          ForEach([1, 2, 3], (step: number) => {
            Column() {
              Text(step.toString())
                .fontSize(16)
                .fontWeight(FontWeight.Bold)
                .fontColor(this.currentStep === step ? Color.White : $r('app.color.primary_color'))
                .width(30)
                .height(30)
                .backgroundColor(this.currentStep === step ? $r('app.color.primary_color') : Color.Transparent)
                .border({
                  color: $r('app.color.primary_color'),
                  width: this.currentStep === step ? 0 : 2,
                  radius: 15
                })
                .textAlign(TextAlign.Center)

              Text(step === 1 ? '内容' : step === 2 ? '条件' : '设置')
                .fontSize(12)
                .margin({ top: 4 })
                .fontColor(this.currentStep === step ? $r('app.color.primary_color') :
                  $r('app.color.on_surface_variant'))
            }
            .margin({ right: step < 3 ? 32 : 0 })
          })
        }
        .padding(24)
        .width('100%')
        .justifyContent(FlexAlign.SpaceBetween)

        Divider()

        // 步骤内容
        Scroll() {
          Column() {
            if (this.currentStep === 1) {
              // 第一步：内容输入
              Column() {
                Text('创建内容')
                  .fontSize(18)
                  .fontWeight(FontWeight.Bold)
                  .margin({ bottom: 24 })
                  .width('100%')

                // 标题输入
                TextInput({ text: this.newCapsule.title })
                // .placeholder('输入标题')
                  .height(50)
                  .width('100%')
                  .padding(12)
                  .backgroundColor($r('app.color.surface'))
                  .borderRadius(8)
                  .margin({ bottom: 16 })
                  .onChange((value: string) => {
                    this.handleTitleInput(value);
                  })

                // 内容类型选择
                Row() {
                  Button('文字', { type: ButtonType.Capsule })
                    .stateEffect(true)
                    .backgroundColor(this.selectedContentType === 'text' ? $r('app.color.primary_color') :
                      $r('app.color.surface_variant'))
                    .fontColor(this.selectedContentType === 'text' ? Color.White : $r('app.color.on_surface_variant'))
                    .onClick(() => {
                      this.selectedContentType = 'text';
                    })

                  Button('图片', { type: ButtonType.Capsule })
                    .stateEffect(true)
                    .margin({ left: 8 })
                    .backgroundColor(this.selectedContentType === 'image' ? $r('app.color.primary_color') :
                      $r('app.color.surface_variant'))
                    .fontColor(this.selectedContentType === 'image' ? Color.White : $r('app.color.on_surface_variant'))
                    .onClick(() => {
                      this.selectedContentType = 'image';
                    })

                  Button('音频', { type: ButtonType.Capsule })
                    .stateEffect(true)
                    .margin({ left: 8 })
                    .backgroundColor(this.selectedContentType === 'audio' ? $r('app.color.primary_color') :
                      $r('app.color.surface_variant'))
                    .fontColor(this.selectedContentType === 'audio' ? Color.White : $r('app.color.on_surface_variant'))
                    .onClick(() => {
                      this.selectedContentType = 'audio';
                    })
                }
                .margin({ bottom: 16 })
                .width('100%')

                // 内容输入区域
                if (this.selectedContentType === 'text') {
                  TextInput({ text: this.newCapsule.content })
                  // .placeholder('写下你的记忆...')
                    .height(200)
                    .width('100%')
                    .padding(12)
                    .backgroundColor($r('app.color.surface'))
                    .borderRadius(8)
                    .onChange((value: string) => {
                      this.handleContentInput(value);
                    })
                } else if (this.selectedContentType === 'image') {
                  Button('选择图片', { type: ButtonType.Normal })
                    .width('100%')
                    .height(120)
                    .backgroundColor($r('app.color.surface_variant'))
                    .onClick(() => {
                      // 图片选择逻辑
                    })
                } else {
                  Button('录制音频', { type: ButtonType.Normal })
                    .width('100%')
                    .height(120)
                    .backgroundColor($r('app.color.surface_variant'))
                    .onClick(() => {
                      // 音频录制逻辑
                    })
                }
              }
            } else if (this.currentStep === 2) {
              // 第二步：解锁条件
              Column() {
                Text('解锁条件')
                  .fontSize(18)
                  .fontWeight(FontWeight.Bold)
                  .margin({ bottom: 24 })
                  .width('100%')

                // 解锁类型选择
                Column() {
                  Row() {
                    Radio({ value: UnlockType.LOCATION, group: 'unlockType' })
                      .checked(this.newCapsule.unlockCondition.type === UnlockType.LOCATION)
                      .onChange((checked: boolean) => {
                        if (checked) {
                          this.selectUnlockType(UnlockType.LOCATION);
                        }
                      })
                    Text('到达此地解锁')
                      .fontSize(16)
                      .margin({ left: 8 })
                      .onClick(() => {
                        this.selectUnlockType(UnlockType.LOCATION);
                      })
                  }
                  .margin({ bottom: 16 })
                  .width('100%')

                  Row() {
                    Radio({ value: 'TIME', group: 'unlockType' })
                      .checked(this.newCapsule.unlockCondition.type === 'time')
                      .onChange((checked: boolean) => {
                        if (checked) {
                          this.selectUnlockType('TIME');
                        }
                      })
                    Text('指定时间解锁')
                      .fontSize(16)
                      .margin({ left: 8 })
                      .onClick(() => {
                        this.selectUnlockType('TIME');
                      })
                  }
                  .margin({ bottom: 16 })
                  .width('100%')

                  Row() {
                    Radio({ value: UnlockType.HYBRID, group: 'unlockType' })
                      .checked(this.newCapsule.unlockCondition.type === UnlockType.HYBRID)
                      .onChange((checked: boolean) => {
                        if (checked) {
                          this.selectUnlockType(UnlockType.HYBRID);
                        }
                      })
                    Text('两者都要')
                      .fontSize(16)
                      .margin({ left: 8 })
                      .onClick(() => {
                        this.selectUnlockType(UnlockType.HYBRID);
                      })
                  }
                  .width('100%')
                }
                .margin({ bottom: 24 })

                // 位置设置
                if (this.newCapsule.unlockCondition.type === UnlockType.LOCATION ||
                  this.newCapsule.unlockCondition.type === UnlockType.HYBRID) {
                  Column() {
                    Text('位置设置')
                      .fontSize(16)
                      .fontWeight(FontWeight.Medium)
                      .margin({ bottom: 12 })
                      .width('100%')

                    if (this.isLocationLoading) {
                      Row() {
                        // LoadingIndicator()
                        LoadingProgress()
                          .width(50)
                          .height(50)
                        Text('获取位置中...')
                          .fontSize(14)
                          .margin({ left: 8 })
                          .fontColor($r('app.color.on_surface_variant'))
                      }
                      .width('100%')
                      .margin({ bottom: 12 })
                    } else if (this.locationError) {
                      Text(this.locationError)
                        .fontSize(14)
                        .fontColor($r('app.color.error'))
                        .margin({ bottom: 12 })
                        .width('100%')
                    } else if (this.newCapsule.position.latitude && this.newCapsule.position.longitude) {
                      Text(`当前位置: ${this.newCapsule.position.latitude.toFixed(4)}, ${this.newCapsule.position.longitude.toFixed(4)}`)
                        .fontSize(14)
                        .margin({ bottom: 12 })
                        .width('100%')
                    }

                    Button('使用当前位置', { type: ButtonType.Normal })
                      .width('100%')
                      .onClick(() => {
                        this.getCurrentLocation();
                      })
                      .margin({ bottom: 12 })

                    Row() {
                      Text('围栏半径:')
                        .fontSize(14)
                        .fontColor($r('app.color.on_surface_variant'))
                      TextInput({ text: this.newCapsule.position.radius.toString() })
                        .width(80)
                        .height(36)
                        .margin({ left: 8 })
                        .textAlign(TextAlign.End)
                        .onChange((value: string) => {
                          this.handleRadiusInput(value);
                        })
                      Text('米')
                        .fontSize(14)
                        .margin({ left: 4 })
                        .fontColor($r('app.color.on_surface_variant'))
                    }
                    .width('100%')
                    .margin({ bottom: 24 })
                  }
                }

                // 时间设置
                if (this.newCapsule.unlockCondition.type === 'time' ||
                  this.newCapsule.unlockCondition.type === UnlockType.HYBRID) {
                  Column() {
                    Text('时间设置')
                      .fontSize(16)
                      .fontWeight(FontWeight.Medium)
                      .margin({ bottom: 12 })
                      .width('100%')

                    DatePicker({
                      start: new Date(),
                      selected: new Date(this.newCapsule.unlockTime)
                    })
                      .onChange((value: DatePickerResult) => {
                        // const date = new Date(value.year, value.month - 1, value.day);
                        // this.handleTimeSelect(date);
                      })
                      .margin({ bottom: 24 })
                  }
                }
              }
            } else {
              // 第三步：高级设置
              Column() {
                Text('高级设置')
                  .fontSize(18)
                  .fontWeight(FontWeight.Bold)
                  .margin({ bottom: 24 })
                  .width('100%')

                // 公开设置
                Row() {
                  Toggle({ type: ToggleType.Checkbox })
                  // .isOn(this.newCapsule.isPublic)
                    .onChange((value: boolean) => {
                      this.newCapsule.isPublic = value;
                    })
                  Text('公开此胶囊')
                    .fontSize(16)
                    .margin({ left: 8 })
                    .onClick(() => {
                      this.newCapsule.isPublic = !this.newCapsule.isPublic;
                    })
                }
                .margin({ bottom: 24 })
                .width('100%')

                // 心情选择
                Column() {
                  Text('心情')
                    .fontSize(16)
                    .fontWeight(FontWeight.Medium)
                    .margin({ bottom: 12 })
                    .width('100%')

                  Row() {
                    ForEach(['happy', 'sad', 'excited', 'thoughtful'], (mood: string) => {
                      Button(this.getMoodText(mood), { type: ButtonType.Capsule })
                        .stateEffect(true)
                        .backgroundColor(this.newCapsule.mood === mood ? $r('app.color.primary_color') :
                          $r('app.color.surface_variant'))
                        .fontColor(this.newCapsule.mood === mood ? Color.White : $r('app.color.on_surface_variant'))
                        .margin({ right: 8 })
                        .onClick(() => {
                          this.selectMood(mood);
                        })
                    })
                  }
                  .width('100%')
                }
                .margin({ bottom: 24 })

                // 标签输入
                Column() {
                  Text('标签')
                    .fontSize(16)
                    .fontWeight(FontWeight.Medium)
                    .margin({ bottom: 12 })
                    .width('100%')

                  TextInput({ text: this.newCapsule.tags.join(', ') })
                  // .placeholder('输入标签，用逗号分隔')
                    .height(50)
                    .width('100%')
                    .padding(12)
                    .backgroundColor($r('app.color.surface'))
                    .borderRadius(8)
                    .onChange((value: string) => {
                      this.handleTagsInput(value);
                    })
                }
                .margin({ bottom: 24 })
              }
            }
          }
          .padding(24)
        }
        .layoutWeight(1)

        // 导航按钮
        Row() {
          if (this.currentStep > 1) {
            Button('上一步', { type: ButtonType.Normal })
              .layoutWeight(1)
              .margin({ right: 12 })
              .onClick(() => {
                this.currentStep--;
              })
          }

          if (this.currentStep < 3) {
            Button('下一步', { type: ButtonType.Normal })
              .layoutWeight(1)
              .onClick(() => {
                this.currentStep++;
              })
          } else {
            Button('完成', { type: ButtonType.Normal })
              .layoutWeight(1)
              .onClick(() => {
                this.saveCapsule();
              })
          }
        }
        .padding(24)
        .width('100%')
      }
    }
    .title('创建时空胶囊')
    .hideBackButton(false)
  }

  // 获取心情显示文本
  private getMoodText(mood: string): string {
    const moodMap: Record<string, string> = {
      'happy': '开心',
      'sad': '伤感',
      'excited': '兴奋',
      'thoughtful': '思考'
    };
    return moodMap[mood] || mood;
  }
}