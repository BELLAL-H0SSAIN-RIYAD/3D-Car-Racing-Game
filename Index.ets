import { router } from '@kit.ArkUI';

@Entry
@Component
struct Index {
  @State currentPage: string = 'splash';

  aboutToAppear(): void {
    // Initialize global app state
    AppStorage.setOrCreate('currentPage', 'splash');
    AppStorage.setOrCreate('appInForeground', true);
    AppStorage.setOrCreate('playerName', '');
    AppStorage.setOrCreate('isLoggedIn', false);
    AppStorage.setOrCreate('selectedCar', 'ferrari');
    AppStorage.setOrCreate('selectedMap', 'city');
    AppStorage.setOrCreate('nitroCount', 3);
    AppStorage.setOrCreate('playerScore', 0);
    AppStorage.setOrCreate('isRacing', false);
    AppStorage.setOrCreate('isDayMode', true);
    AppStorage.setOrCreate('sfxEnabled', true);
    AppStorage.setOrCreate('musicEnabled', true);
    AppStorage.setOrCreate('graphicsQuality', 'high');

    // Navigate to splash after short delay
    setTimeout(() => {
      router.pushUrl({ url: 'pages/SplashPage' });
    }, 100);
  }

  build() {
    Stack() {
      // Black background while routing
      Column() {
        Text('RACE TO THE FINISH')
          .fontSize(28)
          .fontWeight(FontWeight.Bold)
          .fontColor('#21d4fd')
          .letterSpacing(4)
      }
      .width('100%')
      .height('100%')
      .justifyContent(FlexAlign.Center)
      .alignItems(HorizontalAlign.Center)
      .backgroundColor('#000000')
    }
    .width('100%')
    .height('100%')
  }
}