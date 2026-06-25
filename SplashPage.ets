import { router } from '@kit.ArkUI';

@Entry
@Component
struct SplashPage {
  @State logoOpacity: number = 0;
  @State logoScale: number = 0.8;
  @State taglineOpacity: number = 0;
  @State progress: number = 0;
  private animationTimer: number = -1;
  private progressTimer: number = -1;

  aboutToAppear(): void {
    // Fade in animation
    setTimeout(() => {
      animateTo({ duration: 1000, curve: Curve.EaseOut }, () => {
        this.logoOpacity = 1;
        this.logoScale = 1.0;
      });
    }, 200);

    // Tagline fade in
    setTimeout(() => {
      animateTo({ duration: 800, curve: Curve.EaseIn }, () => {
        this.taglineOpacity = 1;
      });
    }, 800);

    // Progress bar animation
    this.progressTimer = setInterval(() => {
      if (this.progress >= 100) {
        clearInterval(this.progressTimer);
        this.navigateToMenu();
        return;
      }
      this.progress += 2;
    }, 50);
  }

  aboutToDisappear(): void {
    clearInterval(this.progressTimer);
    clearTimeout(this.animationTimer);
  }

  navigateToMenu(): void {
    animateTo({ duration: 500, curve: Curve.EaseIn }, () => {
      this.logoOpacity = 0;
    });
    setTimeout(() => {
      router.replaceUrl({ url: 'pages/MainMenuPage' });
    }, 500);
  }

  build() {
    Stack() {
      // Background
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('#000000')

      // Neon grid background effect
      Column() {
        ForEach(Array.from({ length: 10 }), (_: Object, i: number) => {
          Row()
            .width('100%')
            .height(1)
            .backgroundColor('#21d4fd')
            .opacity(0.1)
            .margin({ top: i * 80 })
        })
      }
      .width('100%')
      .height('100%')

      // Main content
      Column({ space: 24 }) {

        // Logo
        Column({ space: 8 }) {
          Text('🏎')
            .fontSize(80)
            .opacity(this.logoOpacity)
            .scale({ x: this.logoScale, y: this.logoScale })

          Text('RACE TO THE')
            .fontSize(36)
            .fontWeight(FontWeight.Bold)
            .fontColor('#ffffff')
            .letterSpacing(6)
            .opacity(this.logoOpacity)
            .scale({ x: this.logoScale, y: this.logoScale })

          Text('FINISH')
            .fontSize(56)
            .fontWeight(FontWeight.Bold)
            .fontColor('#21d4fd')
            .letterSpacing(12)
            .opacity(this.logoOpacity)
            .scale({ x: this.logoScale, y: this.logoScale })
            .shadow({
              radius: 20,
              color: '#21d4fd',
              offsetX: 0,
              offsetY: 0
            })
        }

        // Tagline
        Text('FEEL THE SPEED. OWN THE ROAD.')
          .fontSize(14)
          .fontColor('#b721ff')
          .letterSpacing(3)
          .opacity(this.taglineOpacity)

        // Progress bar
        Column({ space: 8 }) {
          Row() {
            Row()
              .width(`${this.progress}%`)
              .height(3)
              .backgroundColor('#21d4fd')
              .borderRadius(2)
              .shadow({
                radius: 8,
                color: '#21d4fd',
                offsetX: 0,
                offsetY: 0
              })
          }
          .width('60%')
          .height(3)
          .backgroundColor('#ffffff22')
          .borderRadius(2)

          Text(`LOADING... ${this.progress}%`)
            .fontSize(11)
            .fontColor('#ffffff66')
            .letterSpacing(2)
        }
        .opacity(this.taglineOpacity)
      }
      .width('100%')
      .height('100%')
      .justifyContent(FlexAlign.Center)
      .alignItems(HorizontalAlign.Center)
    }
    .width('100%')
    .height('100%')
  }
}