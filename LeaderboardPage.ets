import { router } from '@kit.ArkUI';

interface LeaderboardEntry {
  rank: number;
  name: string;
  time: string;
  score: number;
  car: string;
  isPlayer: boolean;
}

@Entry
@Component
struct LeaderboardPage {
  @State logoOpacity: number = 0;
  @State selectedTab: number = 0;
  @State entries: LeaderboardEntry[] = [];
  private tabs: string[] = ['GLOBAL', 'FRIENDS', 'WEEKLY'];

  aboutToAppear(): void {
    this.loadLeaderboard();
    animateTo({ duration: 600, curve: Curve.EaseOut }, () => {
      this.logoOpacity = 1;
    });
  }

  loadLeaderboard(): void {
    // Mock leaderboard data — will be replaced with Firebase in Phase 10
    this.entries = [
      { rank: 1, name: 'SPEEDKING', time: '0:42.31', score: 9850, car: '🏎', isPlayer: false },
      { rank: 2, name: 'NITRO_ACE', time: '0:43.88', score: 9720, car: '🏎', isPlayer: false },
      { rank: 3, name: 'DRIFTLORD', time: '0:44.12', score: 9600, car: '🚗', isPlayer: false },
      { rank: 4, name: 'TURBO_X', time: '0:45.00', score: 9480, car: '🏎', isPlayer: false },
      { rank: 5, name: 'YOU', time: '0:46.55', score: 9200, car: '🏎', isPlayer: true },
      { rank: 6, name: 'PHANTOM99', time: '0:47.20', score: 9100, car: '🚘', isPlayer: false },
      { rank: 7, name: 'RACER77', time: '0:48.01', score: 8950, car: '🚗', isPlayer: false },
      { rank: 8, name: 'BLAZE_X', time: '0:49.33', score: 8800, car: '🏎', isPlayer: false },
      { rank: 9, name: 'SHADOW_R', time: '0:50.12', score: 8650, car: '🚘', isPlayer: false },
      { rank: 10, name: 'NITROBOY', time: '0:51.44', score: 8500, car: '🚗', isPlayer: false },
    ];
  }

  goBack(): void {
    animateTo({ duration: 300, curve: Curve.EaseIn }, () => {
      this.logoOpacity = 0;
    });
    setTimeout(() => {
      router.back();
    }, 300);
  }

  getRankColor(rank: number): string {
    switch (rank) {
      case 1: return '#FFD700';
      case 2: return '#C0C0C0';
      case 3: return '#CD7F32';
      default: return '#ffffff44';
    }
  }

  getRankIcon(rank: number): string {
    switch (rank) {
      case 1: return '🥇';
      case 2: return '🥈';
      case 3: return '🥉';
      default: return `#${rank}`;
    }
  }

  @Builder
  TabBar() {
    Row() {
      ForEach(this.tabs, (tab: string, index: number) => {
        Column() {
          Text(tab)
            .fontSize(13)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.selectedTab === index ? '#21d4fd' : '#ffffff55')
            .letterSpacing(2)
            .padding({ top: 12, bottom: 12 })

          Row()
            .width('100%')
            .height(2)
            .backgroundColor(
              this.selectedTab === index ? '#21d4fd' : 'transparent'
            )
            .shadow(
              this.selectedTab === index ?
                { radius: 6, color: '#21d4fd', offsetX: 0, offsetY: 0 } :
                { radius: 0, color: 'transparent', offsetX: 0, offsetY: 0 }
            )
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Center)
        .onClick(() => {
          this.selectedTab = index;
          this.loadLeaderboard();
        })
      })
    }
    .width('100%')
    .backgroundColor('#C0C0C0')
    .border({ width: { bottom: 1 }, color: '#ffffff15' })
  }

  @Builder
  EntryRow(entry: LeaderboardEntry) {
    Row({ space: 16 }) {
      // Rank
      Text(entry.rank <= 3 ? this.getRankIcon(entry.rank) : `#${entry.rank}`)
        .fontSize(entry.rank <= 3 ? 22 : 15)
        .fontColor(this.getRankColor(entry.rank))
        .fontWeight(FontWeight.Bold)
        .width(40)
        .textAlign(TextAlign.Center)

      // Car icon
      Text(entry.car)
        .fontSize(20)

      // Name
      Column({ space: 2 }) {
        Text(entry.name)
          .fontSize(14)
          .fontWeight(FontWeight.Bold)
          .fontColor(entry.isPlayer ? '#21d4fd' : '#ffffff')
          .letterSpacing(2)

        Text(entry.isPlayer ? '← YOU' : '')
          .fontSize(10)
          .fontColor('#b721ff')
          .letterSpacing(1)
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)

      // Time
      Column({ space: 2 }) {
        Text(entry.time)
          .fontSize(14)
          .fontWeight(FontWeight.Bold)
          .fontColor('#ffffff')

        Text('TIME')
          .fontSize(9)
          .fontColor('#ffffff44')
          .letterSpacing(2)
      }
      .alignItems(HorizontalAlign.End)

      // Score
      Column({ space: 2 }) {
        Text(`${entry.score}`)
          .fontSize(14)
          .fontWeight(FontWeight.Bold)
          .fontColor('#ffaa00')

        Text('PTS')
          .fontSize(9)
          .fontColor('#ffffff44')
          .letterSpacing(2)
      }
      .alignItems(HorizontalAlign.End)
    }
    .width('100%')
    .height(64)
    .padding({ left: 16, right: 16 })
    .backgroundColor(entry.isPlayer ? '#21d4fd0f' : '#21d4fd')
    .borderRadius(10)
    .border({
      width: 1,
      color: entry.isPlayer ? '#21d4fd33' :
        entry.rank <= 3 ? this.getRankColor(entry.rank) + '33' : '#ffffff10'
    })
    .margin({ bottom: 8 })
  }

  build() {
    Stack() {
      // Background
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('#050510')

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

          Text('LEADERBOARD')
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
        .backgroundColor('#ffffff')
        .border({ width: { bottom: 1 }, color: '#21d4fd33' })

        // Tabs
        this.TabBar()

        // Trophy header
        Column({ space: 4 }) {
          Text('🏆')
            .fontSize(36)
          Text('TOP RACERS')
            .fontSize(12)
            .fontColor('#ffaa00')
            .letterSpacing(4)
        }
        .margin({ top: 16, bottom: 16 })

        // Entries list
        Scroll() {
          Column() {
            ForEach(this.entries, (entry: LeaderboardEntry) => {
              this.EntryRow(entry)
            })

            Text('POWERED BY FIREBASE  •  UPDATES LIVE')
              .fontSize(10)
              .fontColor('#ffffff22')
              .letterSpacing(2)
              .margin({ top: 16, bottom: 32 })
          }
          .width('100%')
          .padding({ left: 16, right: 16 })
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