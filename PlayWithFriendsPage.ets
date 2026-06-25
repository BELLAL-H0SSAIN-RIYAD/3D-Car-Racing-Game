import { router } from '@kit.ArkUI';

@Entry
@Component
struct PlayWithFriendsPage {
  @State logoOpacity: number = 0;
  @State roomCode: string = '';
  @State playerName: string = '';

  aboutToAppear(): void {
    this.playerName = AppStorage.get<string>('playerName') ?? 'RACER';
    animateTo({ duration: 600, curve: Curve.EaseOut }, () => {
      this.logoOpacity = 1;
    });
  }

  goBack(): void {
    router.back();
  }

  createRoom(): void {
    const code = Math.random().toString(36).substring(2, 8).toUpperCase();
    this.roomCode = code;
    AppStorage.setOrCreate('roomCode', code);
    AppStorage.setOrCreate('isHost', true);
    router.pushUrl({ url: 'pages/RaceLobbyPage' });
  }

  joinRoom(): void {
    if (this.roomCode.length === 6) {
      AppStorage.setOrCreate('roomCode', this.roomCode);
      AppStorage.setOrCreate('isHost', false);
      router.pushUrl({ url: 'pages/RaceLobbyPage' });
    }
  }

  build() {
    Stack() {
      // Background
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('#050510')

      // Main content
      Column() {
        // Header
        Row() {
          Button('← BACK')
            .fontSize(14)
            .fontColor('#21d4fd')
            .backgroundColor('transparent')
            .onClick(() => this.goBack())

          Text('PLAY WITH FRIENDS')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor('#ffffff')
            .letterSpacing(4)
            .layoutWeight(1)
            .textAlign(TextAlign.Center)

          Text('')
            .width(60)
        }
        .width('100%')
        .padding({ left: 20, right: 20, top: 50 })
        .alignItems(VerticalAlign.Center)

        // Content
        Column({ space: 24 }) {
          // Create Room Card
          Column({ space: 16 }) {
            Text('CREATE A ROOM')
              .fontSize(14)
              .fontColor('#21d4fd')
              .letterSpacing(3)

            Button('➕ CREATE NEW ROOM')
              .width('100%')
              .height(56)
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .backgroundColor('#21d4fd')
              .fontColor('#000000')
              .borderRadius(12)
              .onClick(() => this.createRoom())
          }
          .width('100%')
          .padding(20)
          .backgroundColor('#ffffff08')
          .borderRadius(16)
          .border({ width: 1, color: '#21d4fd33' })

          // Join Room Card
          Column({ space: 16 }) {
            Text('JOIN A ROOM')
              .fontSize(14)
              .fontColor('#21d4fd')
              .letterSpacing(3)

            Row() {
              TextInput({ placeholder: 'ENTER ROOM CODE', text: this.roomCode })
                .height(50)
                .layoutWeight(1)
                .backgroundColor('#ffffff0a')
                .borderRadius(8)
                .fontColor('#ffffff')
                .placeholderColor('#ffffff44')
                .onChange((value: string) => {
                  this.roomCode = value.toUpperCase();
                })

              Button('JOIN')
                .height(50)
                .padding({ left: 20, right: 20 })
                .fontSize(14)
                .fontWeight(FontWeight.Bold)
                .backgroundColor('#21d4fd')
                .fontColor('#000000')
                .borderRadius(8)
                .onClick(() => this.joinRoom())
            }
            .width('100%')
          }
          .width('100%')
          .padding(20)
          .backgroundColor('#ffffff08')
          .borderRadius(16)
          .border({ width: 1, color: '#21d4fd33' })
        }
        .width('100%')
        .padding(20)
        .layoutWeight(1)
      }
      .width('100%')
      .height('100%')
      .opacity(this.logoOpacity)
    }
    .width('100%')
    .height('100%')
  }
}