import { router } from '@kit.ArkUI';

@Entry
@Component
struct RaceLobbyPage {
  @State logoOpacity: number = 0;
  @State roomCode: string = '';
  @State isHost: boolean = true;
  @State players: string[] = [];

  aboutToAppear(): void {
    this.roomCode = AppStorage.get<string>('roomCode') ?? '';
    this.isHost = AppStorage.get<boolean>('isHost') ?? false;
    this.players = ['RACER (YOU)'];
    if (this.isHost) {
      this.players.push('Waiting for players...');
    }

    animateTo({ duration: 600, curve: Curve.EaseOut }, () => {
      this.logoOpacity = 1;
    });
  }

  goBack(): void {
    router.back();
  }

  startRace(): void {
    if (this.isHost) {
      router.replaceUrl({ url: 'pages/RacePage' });
    }
  }

  copyRoomCode(): void {
    console.info('Room code: ' + this.roomCode);
  }

  build() {
    Stack() {
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('#050510')

      Column() {
        Row() {
          Button('← BACK')
            .fontSize(14)
            .fontColor('#21d4fd')
            .backgroundColor('transparent')
            .onClick(() => this.goBack())

          Text('RACE LOBBY')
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

        Column({ space: 24 }) {
          // Room Code
          Column({ space: 8 }) {
            Text('ROOM CODE')
              .fontSize(12)
              .fontColor('#21d4fd')
              .letterSpacing(3)

            Text(this.roomCode || '------')
              .fontSize(32)
              .fontWeight(FontWeight.Bold)
              .fontColor('#21d4fd')
              .letterSpacing(8)
              .fontFamily('monospace')

            Button('COPY CODE')
              .width(120)
              .height(36)
              .fontSize(12)
              .backgroundColor('#ffffff0a')
              .fontColor('#21d4fd')
              .borderRadius(8)
              .border({ width: 1, color: '#21d4fd33' })
              .onClick(() => this.copyRoomCode())
          }
          .width('100%')
          .padding(20)
          .backgroundColor('#ffffff08')
          .borderRadius(16)
          .border({ width: 1, color: '#21d4fd33' })
          .alignItems(HorizontalAlign.Center)

          // Players
          Column({ space: 12 }) {
            Text('PLAYERS')
              .fontSize(14)
              .fontColor('#21d4fd')
              .letterSpacing(3)
              .alignSelf(ItemAlign.Start)

            ForEach(this.players, (player: string, index: number) => {
              Row() {
                Text('🏎')
                  .fontSize(20)
                  .margin({ right: 12 })
                Text(player)
                  .fontSize(15)
                  .fontColor('#ffffff')
                Blank()
                if (index === 0) {
                  Text('HOST')
                    .fontSize(10)
                    .fontColor('#21d4fd')
                    .padding({ left: 8, right: 8, top: 4, bottom: 4 })
                    .backgroundColor('#21d4fd15')
                    .borderRadius(4)
                }
              }
              .width('100%')
              .padding(12)
              .backgroundColor('#ffffff05')
              .borderRadius(12)
            }, (player: string, index: number) => index.toString())
          }
          .width('100%')
          .padding(20)
          .backgroundColor('#ffffff08')
          .borderRadius(16)
          .border({ width: 1, color: '#21d4fd33' })

          // Start Button (Host only)
          if (this.isHost) {
            Button('START RACE')
              .width('100%')
              .height(56)
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .backgroundColor('#21d4fd')
              .fontColor('#000000')
              .borderRadius(12)
              .shadow({ radius: 16, color: '#21d4fd66', offsetX: 0, offsetY: 0 })
              .onClick(() => this.startRace())
          } else {
            Text('Waiting for host to start...')
              .fontSize(14)
              .fontColor('#ffffff66')
              .textAlign(TextAlign.Center)
              .width('100%')
          }
        }
        .width('100%')
        .padding(20)
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      }
      .width('100%')
      .height('100%')
      .opacity(this.logoOpacity)
    }
    .width('100%')
    .height('100%')
  }
}