import { router } from '@kit.ArkUI';

@Entry
@Component
struct SettingsPage {
  @State logoOpacity: number = 0;
  @StorageLink('sfxEnabled') sfxEnabled: boolean = true;
  @StorageLink('musicEnabled') musicEnabled: boolean = true;
  @StorageLink('isDayMode') isDayMode: boolean = true;
  @StorageLink('graphicsQuality') graphicsQuality: string = 'high';
  @State selectedQuality: number = 2;

  private qualityOptions: string[] = ['LOW', 'MEDIUM', 'HIGH'];

  aboutToAppear(): void {
    animateTo({ duration: 600, curve: Curve.EaseOut }, () => {
      this.logoOpacity = 1;
    });

    switch (this.graphicsQuality) {
      case 'low': this.selectedQuality = 0; break;
      case 'medium': this.selectedQuality = 1; break;
      default: this.selectedQuality = 2; break;
    }
  }

  goBack(): void {
    animateTo({ duration: 300, curve: Curve.EaseIn }, () => {
      this.logoOpacity = 0;
    });
    setTimeout(() => {
      router.back();
    }, 300);
  }

  setQuality(index: number): void {
    this.selectedQuality = index;
    this.graphicsQuality = this.qualityOptions[index].toLowerCase();
    AppStorage.setOrCreate('graphicsQuality', this.graphicsQuality);
  }

  @Builder
  SectionTitle(title: string) {
    Text(title)
      .fontSize(12)
      .fontColor('#21d4fd')
      .letterSpacing(3)
      .fontWeight(FontWeight.Bold)
      .width('85%')
      .margin({ top: 24, bottom: 8 })
  }

  @Builder
  ToggleRow(label: string, icon: string, value: boolean, onChange: (val: boolean) => void) {
    Row() {
      Row({ space: 12 }) {
        Text(icon).fontSize(20)
        Text(label)
          .fontSize(15)
          .fontColor('#ffffff')
          .letterSpacing(1)
      }

      Toggle({ type: ToggleType.Switch, isOn: value })
        .selectedColor('#21d4fd')
        .switchPointColor('#ffffff')
        .onChange((isOn: boolean) => {
          onChange(isOn);
        })
    }
    .width('85%')
    .height(56)
    .justifyContent(FlexAlign.SpaceBetween)
    .alignItems(VerticalAlign.Center)
    .backgroundColor('#21d4fd')
    .borderRadius(12)
    .padding({ left: 16, right: 16 })
    .border({ width: 1, color: '#21d4fd' })
  }

  build() {
    Stack() {
      // Background
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('#050510')

      // Content
      Column() {

        // Header
        Row() {
          Button() {
            Text('← BACK')
              .fontSize(13)
              .fontColor('#21d4fd')
              .letterSpacing(2)
          }
          .backgroundColor('transparent')
          .onClick(() => this.goBack())

          Text('SETTINGS')
            .fontSize(22)
            .fontWeight(FontWeight.Bold)
            .fontColor('#ffffff')
            .letterSpacing(4)
            .layoutWeight(1)
            .textAlign(TextAlign.Center)

          // Spacer
          Text('')
            .width(80)
        }
        .width('100%')
        .height(60)
        .padding({ left: 16, right: 16 })
        .alignItems(VerticalAlign.Center)
        .backgroundColor('#21d4fd')
        .border({ width: { bottom: 1 }, color: '#21d4fd33' })

        Scroll() {
          Column({ space: 12 }) {

            // Audio Section
            this.SectionTitle('🔊  AUDIO')

            this.ToggleRow('Sound Effects', '🎵', this.sfxEnabled, (val: boolean) => {
              this.sfxEnabled = val;
              AppStorage.setOrCreate('sfxEnabled', val);
            })

            this.ToggleRow('Background Music', '🎶', this.musicEnabled, (val: boolean) => {
              this.musicEnabled = val;
              AppStorage.setOrCreate('musicEnabled', val);
            })

            // Visual Section
            this.SectionTitle('🎨  VISUALS')

            this.ToggleRow('Day Mode', '☀️', this.isDayMode, (val: boolean) => {
              this.isDayMode = val;
              AppStorage.setOrCreate('isDayMode', val);
            })

            // Graphics Quality
            Column({ space: 8 }) {
              Row() {
                Text('🖥️')
                  .fontSize(20)
                  .margin({ right: 12 })
                Text('Graphics Quality')
                  .fontSize(15)
                  .fontColor('#ffffff')
                  .letterSpacing(1)
              }
              .width('100%')

              Row({ space: 8 }) {
                ForEach(this.qualityOptions, (option: string, index: number) => {
                  Button(option)
                    .fontSize(13)
                    .fontWeight(FontWeight.Bold)
                    .layoutWeight(1)
                    .height(40)
                    .backgroundColor(this.selectedQuality === index ? '#21d4fd' : '#ffffff0a')
                    .fontColor(this.selectedQuality === index ? '#000000' : '#ffffff')
                    .borderRadius(8)
                    .border({
                      width: 1,
                      color: this.selectedQuality === index ? '#21d4fd' : '#ffffff20'
                    })
                    .onClick(() => this.setQuality(index))
                }, (option: string, index: number) => index.toString())
              }
              .width('100%')
            }
            .width('85%')
            .padding(16)
            .backgroundColor('#21d4fd')
            .borderRadius(12)
            .border({ width: 1, color: '#21d4fd' })
            .alignItems(HorizontalAlign.Start)

            // Game Section
            this.SectionTitle('🎮  GAME')

            // Reset Progress Button - FIXED: removed letterSpacing
            Button() {
              Row({ space: 8 }) {
                Text('🗑️').fontSize(18)
                Text('RESET PROGRESS')
                  .fontSize(14)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#ff4444')
              }
            }
            .width('85%')
            .height(56)
            .backgroundColor('#ff444410')
            .borderRadius(12)
            .border({ width: 1, color: '#ff444433' })
            .onClick(() => {
              AppStorage.setOrCreate('playerScore', 0);
              AppStorage.setOrCreate('nitroCount', 3);
              AppStorage.setOrCreate('selectedCar', 'ferrari');
            })

            // Version info
            Text('Race to the Finish  •  v1.0.0  •  HarmonyOS NEXT')
              .fontSize(11)
              .fontColor('#21d4fd')
              .letterSpacing(1)
              .margin({ top: 24, bottom: 32 })

          }
          .width('100%')
          .alignItems(HorizontalAlign.Center)
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)

      }
      .width('100%')
      .height('100%')
      .opacity(this.logoOpacity)
    }
    .width('100%')
    .height('100%')
  }
}