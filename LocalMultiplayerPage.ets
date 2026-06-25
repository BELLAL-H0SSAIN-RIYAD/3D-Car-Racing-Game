import { router } from '@kit.ArkUI';
import { webview } from '@kit.ArkWeb';

// ✅ Interfaces for strict typing
interface CarOption {
  name: string;
  color: string;
}

interface GameMessage {
  type: string;
  progress?: number;
  message?: string;
  coins?: number;
  lap?: number;
  winner?: string;
  winnerColor?: string;
}

interface PlayerProfile {
  name: string;
  avatar: string;
  carIndex: number;
}

@Entry
@Component
struct LocalMultiplayerPage {
  // UI States
  @State gamePhase: string = 'setup'; // 'setup' | 'loading' | 'racing' | 'result'

  // Loading States
  @State loadingProgress: number = 0;
  @State loadingText: string = 'INITIALIZING...';

  // Result States
  @State showResult: boolean = false;
  @State winnerName: string = '';
  @State winnerColor: string = '#21d4fd';
  @State p1Coins: number = 0;
  @State p2Coins: number = 0;
  @State p1Laps: number = 0;
  @State p2Laps: number = 0;

  // Player Setup States (Defaults)
  @State p1Name: string = 'PLAYER1';
  @State p1Avatar: string = 'male'; // 'male' or 'female'
  @State p1CarIndex: number = 0;

  @State p2Name: string = 'PLAYER2';
  @State p2Avatar: string = 'female';
  @State p2CarIndex: number = 1;

  private webviewController: webview.WebviewController = new webview.WebviewController();
  private bridgeRegistered: boolean = false;

  // Car Options Data
  private carOptions: CarOption[] = [
    { name: 'FERRARI', color: '#ff2020' } as CarOption,
    { name: 'BMW', color: '#2060ff' } as CarOption,
    { name: 'LAMBO', color: '#ffc020' } as CarOption,
    { name: 'BUGATTI', color: '#1a1a1a' } as CarOption
  ];

  aboutToAppear(): void {
    // Optional: Get default car for P1 from MainMenu selection
    const savedCarIndex = AppStorage.get<number>('p1SelectedCarIndex');
    if (savedCarIndex !== undefined && savedCarIndex !== null) {
      this.p1CarIndex = savedCarIndex;
    }
  }

  aboutToDisappear(): void {}

  goBack(): void {
    router.back();
  }

  // Inject player data into WebView
  injectPlayerData(): void {
    const p1Car: CarOption = this.carOptions[this.p1CarIndex];
    const p2Car: CarOption = this.carOptions[this.p2CarIndex];

    // Construct JSON strings manually to avoid ArkTS object literal issues
    const p1Json = `{"name":"${this.p1Name}","avatar":"${this.p1Avatar}","car":"${p1Car.name}","carColor":"${p1Car.color}"}`;
    const p2Json = `{"name":"${this.p2Name}","avatar":"${this.p2Avatar}","car":"${p2Car.name}","carColor":"${p2Car.color}"}`;

    const script = `if (window.initPlayerData) { window.initPlayerData(${p1Json}, ${p2Json}); }`;

    try {
      this.webviewController.runJavaScript(script);
    } catch (e) {
      console.error('Failed to inject player data', e);
    }
  }

  // Handle messages from WebView
  handleMessage(msgStr: string): void {
    try {
      const data: GameMessage = JSON.parse(msgStr) as GameMessage;

      switch (data.type) {
        case 'LOADING_PROGRESS':
          if (data.progress !== undefined) this.loadingProgress = data.progress;
          if (data.message !== undefined) this.loadingText = data.message;
          break;
        case 'GAME_READY':
          this.gamePhase = 'racing';
          this.injectPlayerData(); // Send data once game is ready
          break;
        case 'COIN_UPDATE_P1':
          if (data.coins !== undefined) this.p1Coins = data.coins;
          break;
        case 'COIN_UPDATE_P2':
          if (data.coins !== undefined) this.p2Coins = data.coins;
          break;
        case 'LAP_UPDATE_P1':
          if (data.lap !== undefined) this.p1Laps = data.lap;
          break;
        case 'LAP_UPDATE_P2':
          if (data.lap !== undefined) this.p2Laps = data.lap;
          break;
        case 'RACE_FINISHED':
          if (data.winner !== undefined) this.winnerName = data.winner;
          if (data.winnerColor !== undefined) this.winnerColor = data.winnerColor;
          this.showResult = true;
          this.gamePhase = 'result';
          break;
      }
    } catch (e) {
      console.error('MP message parse error', e);
    }
  }

  startRace(): void {
    this.gamePhase = 'loading';
    this.loadingProgress = 0;
    this.p1Coins = 0;
    this.p2Coins = 0;
    this.p1Laps = 0;
    this.p2Laps = 0;

    try {
      this.webviewController.loadUrl('resource://rawfile/multiplayer.html');
    } catch (e) {
      console.error('Load URL error', e);
    }
  }

  restartRace(): void {
    this.showResult = false;
    this.gamePhase = 'loading';
    this.loadingProgress = 0;
    this.p1Coins = 0;
    this.p2Coins = 0;
    this.p1Laps = 0;
    this.p2Laps = 0;
    try {
      this.webviewController.loadUrl('resource://rawfile/multiplayer.html');
    } catch (e) {
      console.error('Restart error', e);
    }
  }

  // Builder for Avatar Selection
  @Builder
  AvatarSelector(isP1: boolean, currentAvatar: string) {
    Row({ space: 12 }) {
      ForEach(['male', 'female'], (gender: string) => {
        Column() {
          Text(gender === 'male' ? '♂' : '♀')
            .fontSize(28)
            .fontColor(currentAvatar === gender ? (isP1 ? '#ff4444' : '#00aaff') : '#ffffff55')
        }
        .width(55)
        .height(55)
        .borderRadius(12)
        .backgroundColor(currentAvatar === gender ? (isP1 ? '#ff444422' : '#00aaff22') : '#ffffff08')
        .border({
          width: currentAvatar === gender ? 2 : 1,
          color: currentAvatar === gender ? (isP1 ? '#ff4444' : '#00aaff') : '#ffffff22'
        })
        .justifyContent(FlexAlign.Center)
        .onClick(() => {
          if (isP1) this.p1Avatar = gender;
          else this.p2Avatar = gender;
        })
      })
    }
  }

  // Builder for Car Selection
  @Builder
  CarSelector(isP1: boolean, currentIndex: number) {
    Column({ space: 8 }) {
      ForEach(this.carOptions, (car: CarOption, index: number) => {
        Row() {
          Row()
            .width(36)
            .height(18)
            .borderRadius(4)
            .backgroundColor(car.color)

          Text(car.name)
            .fontSize(12)
            .fontWeight(FontWeight.Bold)
            .fontColor(currentIndex === index ? '#ffffff' : '#ffffff66')
            .margin({ left: 12 })
        }
        .width('100%')
        .height(42)
        .padding({ left: 12, right: 12 })
        .borderRadius(8)
        .backgroundColor(currentIndex === index ? (isP1 ? '#ff444422' : '#00aaff22') : '#ffffff05')
        .border({
          width: currentIndex === index ? 1 : 0,
          color: currentIndex === index ? (isP1 ? '#ff4444' : '#00aaff') : 'transparent'
        })
        .onClick(() => {
          if (isP1) this.p1CarIndex = index;
          else this.p2CarIndex = index;
        })
      })
    }
    .width('100%')
  }

  @Builder
  SetupScreen() {
    Column() {
      // Header
      Row() {
        Button('← BACK')
          .fontSize(12)
          .fontColor('#21d4fd')
          .backgroundColor('#00000000')
          .onClick(() => this.goBack())

        Text('PLAYER SETUP')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#ffffff')
          .letterSpacing(3)
          .layoutWeight(1)
          .textAlign(TextAlign.Center)

        Text('    ')
          .width(60)
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 48 })

      // Player Columns
      Row() {
        // Player 1
        Column({ space: 12 }) {
          Row() {
            Text('P1')
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor('#ff4444')
          }
          .width(50)
          .height(50)
          .borderRadius(25)
          .backgroundColor('#ff444422')
          .justifyContent(FlexAlign.Center)

          Text('CHARACTER')
            .fontSize(9)
            .fontColor('#ffffff55')
            .letterSpacing(2)

          this.AvatarSelector(true, this.p1Avatar)

          TextInput({ placeholder: 'PLAYER1', text: this.p1Name })
            .width('100%')
            .height(44)
            .fontSize(13)
            .fontColor('#ffffff')
            .backgroundColor('#ffffff08')
            .borderRadius(8)
            .border({ width: 1, color: '#ff444444' })
            .padding({ left: 12, right: 12 })
            .maxLength(10)
            .onChange((value: string) => {
              this.p1Name = value.replace(/[^a-zA-Z0-9]/g, '').toUpperCase() || 'PLAYER1';
            })

          Text('VEHICLE')
            .fontSize(9)
            .fontColor('#ffffff55')
            .letterSpacing(2)

          this.CarSelector(true, this.p1CarIndex)
        }
        .width('48%')
        .padding(12)
        .alignItems(HorizontalAlign.Center)

        // Divider
        Column()
          .width(1)
          .height('75%')
          .backgroundColor('#ffffff15')

        // Player 2
        Column({ space: 12 }) {
          Row() {
            Text('P2')
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor('#00aaff')
          }
          .width(50)
          .height(50)
          .borderRadius(25)
          .backgroundColor('#00aaff22')
          .justifyContent(FlexAlign.Center)

          Text('CHARACTER')
            .fontSize(9)
            .fontColor('#ffffff55')
            .letterSpacing(2)

          this.AvatarSelector(false, this.p2Avatar)

          TextInput({ placeholder: 'PLAYER2', text: this.p2Name })
            .width('100%')
            .height(44)
            .fontSize(13)
            .fontColor('#ffffff')
            .backgroundColor('#ffffff08')
            .borderRadius(8)
            .border({ width: 1, color: '#00aaff44' })
            .padding({ left: 12, right: 12 })
            .maxLength(10)
            .onChange((value: string) => {
              this.p2Name = value.replace(/[^a-zA-Z0-9]/g, '').toUpperCase() || 'PLAYER2';
            })

          Text('VEHICLE')
            .fontSize(9)
            .fontColor('#ffffff55')
            .letterSpacing(2)

          this.CarSelector(false, this.p2CarIndex)
        }
        .width('48%')
        .padding(12)
        .alignItems(HorizontalAlign.Center)
      }
      .width('100%')
      .layoutWeight(1)
      .padding({ left: 8, right: 8 })

      // Start Button
      Button('START RACE')
        .width('85%')
        .height(56)
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .backgroundColor('#21d4fd')
        .fontColor('#000000')
        .borderRadius(28)
        .shadow({ radius: 20, color: '#21d4fd66', offsetX: 0, offsetY: 4 })
        .margin({ bottom: 32 })
        .onClick(() => this.startRace())
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#050510')
  }

  @Builder
  LoadingOverlay() {
    Column({ space: 22 }) {
      Text('🏎  VS  🚙')
        .fontSize(52)
        .shadow({ radius: 24, color: '#21d4fd', offsetX: 0, offsetY: 0 })

      Text('LOCAL MULTIPLAYER')
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor('#21d4fd')
        .letterSpacing(4)

      Text(this.loadingText)
        .fontSize(12)
        .fontColor('#ffffff88')
        .letterSpacing(2)

      Stack() {
        Row()
          .width(280).height(4)
          .backgroundColor('#ffffff15')
          .borderRadius(2)
        Row()
          .width(this.loadingProgress * 2.8)
          .height(4)
          .backgroundColor('#21d4fd')
          .borderRadius(2)
          .shadow({ radius: 8, color: '#21d4fd', offsetX: 0, offsetY: 0 })
      }
      .width(280).height(4)

      Text(`${Math.floor(this.loadingProgress)}%`)
        .fontSize(12)
        .fontColor('#ffffff44')
        .fontFamily('monospace')
    }
    .width('100%').height('100%')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
    .backgroundColor('#000000f2')
  }

  @Builder
  WinnerScreen() {
    Column({ space: 24 }) {
      Text('🏆')
        .fontSize(80)
        .shadow({ radius: 30, color: '#FFD700', offsetX: 0, offsetY: 0 })

      Text(this.winnerName + ' WINS!')
        .fontSize(36)
        .fontWeight(FontWeight.Bold)
        .fontColor(this.winnerColor)
        .letterSpacing(4)
        .shadow({ radius: 20, color: this.winnerColor, offsetX: 0, offsetY: 0 })

      Row({ space: 32 }) {
        Column({ space: 6 }) {
          Text('🏎  P1')
            .fontSize(14).fontColor('#ff4444').letterSpacing(2)
          Text(`${this.p1Laps} LAPS`)
            .fontSize(18).fontWeight(FontWeight.Bold).fontColor('#ffffff')
          Text(`🪙 ${this.p1Coins}`)
            .fontSize(14).fontColor('#ffaa00')
        }
        .padding(16)
        .backgroundColor('#ffffff08')
        .borderRadius(12)
        .border({ width: 1, color: '#ff444433' })

        Column({ space: 6 }) {
          Text('🚙  P2')
            .fontSize(14).fontColor('#21d4fd').letterSpacing(2)
          Text(`${this.p2Laps} LAPS`)
            .fontSize(18).fontWeight(FontWeight.Bold).fontColor('#ffffff')
          Text(`🪙 ${this.p2Coins}`)
            .fontSize(14).fontColor('#ffaa00')
        }
        .padding(16)
        .backgroundColor('#ffffff08')
        .borderRadius(12)
        .border({ width: 1, color: '#21d4fd33' })
      }

      Column({ space: 12 }) {
        Button('🔄  PLAY AGAIN')
          .width(240).height(52)
          .fontSize(15).fontWeight(FontWeight.Bold)
          .backgroundColor('#21d4fd').fontColor('#000000')
          .borderRadius(12)
          .shadow({ radius: 16, color: '#21d4fd66', offsetX: 0, offsetY: 0 })
          .onClick(() => this.restartRace())

        Button('🏠  MAIN MENU')
          .width(240).height(52)
          .fontSize(15).fontWeight(FontWeight.Bold)
          .backgroundColor('#ffffff0a').fontColor('#ffffff')
          .borderRadius(12)
          .border({ width: 1, color: '#ffffff25' })
          .onClick(() => this.goBack())
      }
    }
    .width('100%').height('100%')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
    .backgroundColor('#000000ee')
  }

  build() {
    Stack() {
      // WebView (Always present but hidden during setup)
      Web({
        src: '',
        controller: this.webviewController
      })
        .width('100%').height('100%')
        .backgroundColor('#000000')
        .javaScriptAccess(true)
        .domStorageAccess(true)
        .visibility(this.gamePhase === 'setup' ? Visibility.None : Visibility.Visible)
        .onControllerAttached(() => {
          if (!this.bridgeRegistered) {
            this.bridgeRegistered = true;
            try {
              this.webviewController.registerJavaScriptProxy(
                {
                  postMessage: (msg: string) => {
                    this.handleMessage(msg);
                  }
                },
                'harmonyBridge',
                ['postMessage']
              );
            } catch (e) {
              console.error('Bridge registration error', e);
            }
          }
        })

      // Setup Screen
      if (this.gamePhase === 'setup') {
        this.SetupScreen()
      }

      // Loading Overlay
      if (this.gamePhase === 'loading') {
        this.LoadingOverlay()
      }

      // Winner Screen
      if (this.gamePhase === 'result' && this.showResult) {
        this.WinnerScreen()
      }

      // Back button (during race only)
      if (this.gamePhase === 'racing') {
        Button('✕')
          .width(40).height(40)
          .fontSize(18)
          .fontColor('#ffffff88')
          .backgroundColor('#ffffff0a')
          .borderRadius(20)
          .border({ width: 1, color: '#ffffff15' })
          .position({ x: 12, y: 12 })
          .onClick(() => this.goBack())
      }
    }
    .width('100%').height('100%')
  }
}