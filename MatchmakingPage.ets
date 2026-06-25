import { router } from '@kit.ArkUI';
import { webview } from '@kit.ArkWeb'; // ✅ Added WebView import

interface Player {
  id: string;
  name: string;
  car: string;
  rank: number;
  ping: number;
  ready: boolean;
}

type MatchmakingStatus = 'idle' | 'searching' | 'found' | 'ready';

@Entry
@Component
struct MatchmakingPage {
  @State logo0pacity: number = 0;
  @State status: MatchmakingStatus = 'idle';
  @State searchTime: number = 0;
  @State players: Player[] = [];
  @State dotCount: number = 0;
  @State playerReady: boolean = false;
  @State showGame: boolean = false; // ✅ Added state to toggle WebView

  private searchTimer: number = -1;
  private dotTimer: number = -1;
  private countdownTimer: number = -1;
  @State countdown: number = 5;

  // ✅ Added WebView controller
  private webController: webview.WebviewController = new webview.WebviewController();

  aboutToAppear(): void {
    animateTo({ duration: 600, curve: Curve.EaseOut }, () => {
      this.logo0pacity = 1;
    });

    // Dot animation for searching text
    this.dotTimer = setInterval(() => {
      this.dotCount = (this.dotCount + 1) % 4;
    }, 500);
  }

  aboutToDisappear(): void {
    this.clearAllTimers();
  }

  clearAllTimers(): void {
    clearInterval(this.searchTimer);
    clearInterval(this.dotTimer);
    clearInterval(this.countdownTimer);
  }

  goBack(): void {
    this.clearAllTimers();
    animateTo({ duration: 300, curve: Curve.EaseIn }, () => {
      this.logo0pacity = 0;
    });
    setTimeout(() => {
      router.back();
    }, 300);
  }

  startSearch(): void {
    this.status = 'searching';
    this.searchTime = 0;
    this.players = [];

    // Add local player
    this.players.push({
      id: 'local',
      name: AppStorage.get<string>('playerName') ?? 'YOU',
      car: '🏎',
      rank: 1250,
      ping: 0,
      ready: false
    });

    // Simulate finding players — will be replaced with Firebase in Phase 10
    this.searchTimer = setInterval(() => {
      this.searchTime++;

      // Simulate opponent found after 3 seconds
      if (this.searchTime === 3 && this.players.length < 2) {
        this.players.push({
          id: 'opponent1',
          name: 'SPEEDKING',
          car: '🚗',
          rank: 1280,
          ping: 42,
          ready: false
        });
      }

      // Simulate second opponent found after 5 seconds
      if (this.searchTime === 5 && this.players.length < 3) {
        this.players.push({
          id: 'opponent2',
          name: 'NITRO_ACE',
          car: '🏎',
          rank: 1190,
          ping: 78,
          ready: false
        });
        this.status = 'found';
        clearInterval(this.searchTimer);
      }
    }, 1000);
  }

  setReady(): void {
    this.playerReady = true;
    this.players[0].ready = true;

    // Simulate opponents getting ready
    setTimeout(() => {
      if (this.players.length > 1) {
        this.players[1].ready = true;
      }
    }, 1000);

    setTimeout(() => {
      if (this.players.length > 2) {
        this.players[2].ready = true;
      }
      this.status = 'ready';
      this.startCountdown();
    }, 2000);
  }

  startCountdown(): void {
    this.countdown = 5;
    this.countdownTimer = setInterval(() => {
      this.countdown--;
      if (this.countdown <= 0) {
        clearInterval(this.countdownTimer);
        // ✅ CHANGED: Show the HTML game instead of navigating to RacePage
        this.showGame = true;
      }
    }, 1000);
  }

  getDots(): string {
    return '.'.repeat(this.dotCount);
  }

  getPingColor(ping: number): string {
    if (ping === 0) return '#21d4fd';
    if (ping < 50) return '#00ff88';
    if (ping < 100) return '#ffaa00';
    return '#ff4444';
  }

  @Builder
  PlayerSlot(player: Player, isEmpty: boolean) {
    Row({ space: 12 }) {
      // Car icon
      Text(isEmpty ? '❓' : player.car)
        .fontSize(28)
        .opacity(isEmpty ? 0.3 : 1.0)

      // Player info
      Column({ space: 4 }) {
        Text(isEmpty ? 'WAITING...' : player.name)
          .fontSize(15)
          .fontWeight(FontWeight.Bold)
          .fontColor(isEmpty ? '#ffffff33' :
            player.id === 'local' ? '#21d4fd' : '#ffffff')
          .letterSpacing(2)

        if (!isEmpty) {
          Row({ space: 8 }) {
            Text(`RANK ${player.rank}`)
              .fontSize(11)
              .fontColor('#ffaa00')
              .letterSpacing(1)

            if (player.ping > 0) {
              Text(`${player.ping}ms`)
                .fontSize(11)
                .fontColor(this.getPingColor(player.ping))
            }
          }
        }
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)

      // Ready status
      if (!isEmpty) {
        Text(player.ready ? '✓ READY' : 'NOT READY')
          .fontSize(12)
          .fontWeight(FontWeight.Bold)
          .fontColor(player.ready ? '#00ff88' : '#ffffff44')
          .letterSpacing(1)
          .padding({ left: 10, right: 10, top: 6, bottom: 6 })
          .backgroundColor(player.ready ? '#00ff8815' : '#ffffff08')
          .borderRadius(6)
          .border({
            width: 1,
            color: player.ready ? '#00ff8833' : '#ffffff15'
          })
      }
    }
    .width('100%')
    .height(72)
    .padding({ left: 16, right: 16 })
    .backgroundColor(isEmpty ? '#ffffff05' : '#ffffff0a')
    .borderRadius(12)
    .border({
      width: 1,
      color: isEmpty ? '#ffffff10' : '#ffffff20'
    })
  }

  build() {
    Stack() {
      // Background
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('#050510')

      // ✅ ADDED: When countdown hits 0, show the HTML game in WebView
      if (this.showGame) {
        Web({ src: $rawfile('game.html'), controller: this.webController })
          .width('100%')
          .height('100%')
          .backgroundColor('#050510')
          .javaScriptAccess(true)
          .domStorageAccess(true)
      }

      // ✅ CHANGED: Only show the matchmaking UI if the game hasn't started yet
      if (!this.showGame) {
        // Animated radar circle when searching
        if (this.status === 'searching') {
          Stack() {
            Circle()
              .width(300)
              .height(300)
              .fill('transparent')
              .stroke('#21d4fd')
              .strokeWidth(1)
              .opacity(0.1)

            Circle()
              .width(200)
              .height(200)
              .fill('transparent')
              .stroke('#21d4fd')
              .strokeWidth(1)
              .opacity(0.15)

            Circle()
              .width(100)
              .height(100)
              .fill('transparent')
              .stroke('#21d4fd')
              .strokeWidth(1)
              .opacity(0.2)

            Text('📡')
              .fontSize(32)
          }
          .opacity(0.4)
        }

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

            Text('MATCHMAKING')
              .fontSize(22)
              .fontWeight(FontWeight.Bold)
              .fontColor('#ffffff')
              .letterSpacing(4)
              .layoutWeight(1)
              .textAlign(TextAlign.Center)

            Text('')
              .width(80)
          }
          .width('100%')
          .height(60)
          .padding({ left: 16, right: 16 })
          .alignItems(VerticalAlign.Center)
          .backgroundColor('#ffffff08')
          .border({ width: { bottom: 1 }, color: '#21d4fd33' })

          // Main content
          Column({ space: 24 }) {

            // Status display
            if (this.status === 'idle') {
              Column({ space: 12 }) {
                Text('🌐')
                  .fontSize(64)
                Text('ONLINE RACE')
                  .fontSize(22)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#ffffff')
                  .letterSpacing(4)
                Text('COMPETE AGAINST REAL PLAYERS')
                  .fontSize(12)
                  .fontColor('#ffffff55')
                  .letterSpacing(2)
              }
              .margin({ top: 32 })

            } else if (this.status === 'searching') {
              Column({ space: 8 }) {
                Text('🔍')
                  .fontSize(48)
                Text('SEARCHING' + this.getDots())
                  .fontSize(20)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#21d4fd')
                  .letterSpacing(3)
                Text(`${this.searchTime}s elapsed`)
                  .fontSize(12)
                  .fontColor('#ffffff44')
              }
              .margin({ top: 24 })

            } else if (this.status === 'found' || this.status === 'ready') {
              Column({ space: 8 }) {
                Text(this.status === 'ready' ? '⚡ MATCH READY' : '✅ PLAYERS FOUND')
                  .fontSize(18)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(this.status === 'ready' ? '#ffaa00' : '#00ff88')
                  .letterSpacing(3)

                if (this.status === 'ready') {
                  Text(`RACE STARTS IN ${this.countdown}s`)
                    .fontSize(28)
                    .fontWeight(FontWeight.Bold)
                    .fontColor('#21d4fd')
                    .shadow({ radius: 16, color: '#21d4fd', offsetX: 0, offsetY: 0 })
                }
              }
              .margin({ top: 16 })
            }

            // Player slots
            Column({ space: 10 }) {
              Text('LOBBY')
                .fontSize(12)
                .fontColor('#b721ff')
                .letterSpacing(4)
                .width('100%')
                .textAlign(TextAlign.Start)

              ForEach(this.players, (player: Player) => {
                this.PlayerSlot(player, false)
              })

              // Empty slots
              if (this.players.length < 3) {
                ForEach(
                  Array.from({ length: 3 - this.players.length }),
                  (_: Object) => {
                    this.PlayerSlot({
                      id: '',
                      name: '',
                      car: '',
                      rank: 0,
                      ping: 0,
                      ready: false
                    }, true)
                  }
                )
              }
            }
            .width('90%')
            .padding(16)
            .backgroundColor('#ffffff05')
            .borderRadius(16)
            .border({ width: 1, color: '#ffffff10' })

            // Action button
            if (this.status === 'idle') {
              Button('FIND MATCH')
                .width('85%')
                .height(56)
                .fontSize(16)
                .fontWeight(FontWeight.Bold)
                .backgroundColor('#21d4fd')
                .fontColor('#000000')
                .borderRadius(12)
                .shadow({ radius: 20, color: '#21d4fd66', offsetX: 0, offsetY: 0 })
                .onClick(() => this.startSearch())

            } else if (this.status === 'searching') {
              Button('CANCEL')
                .width('85%')
                .height(56)
                .fontSize(16)
                .fontWeight(FontWeight.Bold)
                .backgroundColor('#ff444415')
                .fontColor('#ff4444')
                .borderRadius(12)
                .border({ width: 1, color: '#ff444433' })
                .onClick(() => {
                  this.clearAllTimers();
                  this.status = 'idle';
                  this.players = [];
                })

            } else if (this.status === 'found') {
              Button(this.playerReady ? '⏳ WAITING FOR OTHERS...' : '✓ READY UP')
                .width('85%')
                .height(56)
                .fontSize(16)
                .fontWeight(FontWeight.Bold)
                .backgroundColor(this.playerReady ? '#ffffff0a' : '#b721ff')
                .fontColor(this.playerReady ? '#ffffff55' : '#ffffff')
                .borderRadius(12)
                .shadow(
                  this.playerReady ?
                    { radius: 0, color: 'transparent', offsetX: 0, offsetY: 0 } :
                    { radius: 20, color: '#b721ff66', offsetX: 0, offsetY: 0 }
                )
                .enabled(!this.playerReady)
                .onClick(() => this.setReady())
            }
          }
          .width('100%')
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Center)
          .justifyContent(FlexAlign.Center)
        }
        .width('100%')
        .height('100%')
        .opacity(this.logo0pacity)
      }
    }
    .width('100%')
    .height('100%')
  }
}