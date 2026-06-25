import { router } from '@kit.ArkUI';

// ✅ Interfaces must be exported or at top level
interface CarStat {
  turbo: number;
  grip: number;
  brakes: number;
  engine: number;
}

interface CarData {
  name: string;
  icon: string;
  stats: CarStat;
}

interface MenuItem {
  name: string;
  icon: string;
  url: string;
}

// ✅ FIX: Changed StatRow from a @Builder to an @Component to maintain UI reactivity
@Component
struct StatRow {
  @Prop label: string = '';
  @Prop displayValue: number = 0;
  @Prop barValue: number = 0;
  @Prop color: string = '#21d4fd';

  build() {
    Column({ space: 6 }) {
      Row() {
        Text(this.label)
          .fontSize(12)
          .fontWeight(FontWeight.Bold)
          .fontColor('#ffffff99')
          .letterSpacing(3)
          .layoutWeight(1)

        Text(`${this.displayValue}%`)
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.color)
          .fontFamily('monospace')
          .shadow({ radius: 8, color: this.color + '88', offsetX: 0, offsetY: 0 })
      }
      .width('100%')

      Stack({ alignContent: Alignment.Start }) {
        Row()
          .width('100%')
          .height(6)
          .backgroundColor('#ffffff12')
          .borderRadius(3)

        Row()
          .width(`${this.barValue}%`)
          .height(6)
          .backgroundColor(this.color)
          .borderRadius(3)
          .shadow({ radius: 6, color: this.color + '99', offsetX: 0, offsetY: 0 })
      }
      .width('100%')
      .height(6)
    }
    .width('100%')
    .margin({ bottom: 18 })
  }
}

@Entry
@Component
struct MainMenuPage {
  @State logoOpacity: number = 0;
  @State playerName: string = 'RACER';
  @State coins: number = 12458;
  @State selectedCarIndex: number = 0;
  @State isMenuOpen: boolean = false;
  @State carScale: number = 1.0;

  // Animated stat display values
  @State displayTurbo: number = 60;
  @State displayGrip: number = 70;
  @State displayBrakes: number = 65;
  @State displayEngine: number = 40;

  // Bar width values
  @State barTurbo: number = 60;
  @State barGrip: number = 70;
  @State barBrakes: number = 65;
  @State barEngine: number = 40;

  private animTimers: number[] = [];

  // ✅ Car data with your requested unique stats
  private cars: CarData[] = [
    { name: 'FERRARI', icon: '🏎', stats: { turbo: 60, grip: 70, brakes: 65, engine: 40 } as CarStat },
    { name: 'MUSTANG', icon: '🚗', stats: { turbo: 65, grip: 65, brakes: 70, engine: 35 } as CarStat },
    { name: 'LAMBORGHINI', icon: '🏎', stats: { turbo: 70, grip: 70, brakes: 80, engine: 50 } as CarStat },
    { name: 'BMW', icon: '🚙', stats: { turbo: 65, grip: 65, brakes: 75, engine: 45 } as CarStat },
    { name: 'AUDI', icon: '🚘', stats: { turbo: 65, grip: 75, brakes: 55, engine: 45 } as CarStat },
    { name: 'BUGATTI', icon: '🏎', stats: { turbo: 90, grip: 85, brakes: 80, engine: 95 } as CarStat },
    { name: 'MCLAREN', icon: '🏎', stats: { turbo: 70, grip: 78, brakes: 62, engine: 48 } as CarStat }
  ];

  private menuItems: MenuItem[] = [
    { name: 'QUICK RACE', icon: '⚡', url: 'pages/RacePage' } as MenuItem,
    { name: 'LOCAL MULTIPLAYER', icon: '👥', url: 'pages/LocalMultiplayerPage' } as MenuItem,
    { name: 'ONLINE MATCH', icon: '🎮', url: 'pages/MatchmakingPage' } as MenuItem,
    { name: 'GARAGE', icon: '🔧', url: 'pages/GaragePage' } as MenuItem,
    { name: 'LEADERBOARD', icon: '🏆', url: 'pages/LeaderboardPage' } as MenuItem,
    { name: 'SETTINGS', icon: '⚙️', url: 'pages/SettingsPage' } as MenuItem
  ];

  aboutToAppear(): void {
    this.playerName = AppStorage.get<string>('playerName') ?? 'RACER';
    this.coins = AppStorage.get<number>('playerCoins') ?? 12458;

    animateTo({ duration: 700, curve: Curve.EaseOut }, () => {
      this.logoOpacity = 1;
    });
  }

  aboutToDisappear(): void {
    this.animTimers.forEach((t: number) => clearInterval(t));
    this.animTimers = [];
  }

  navigateTo(url: string): void {
    this.isMenuOpen = false;

    if (url === 'pages/LocalMultiplayerPage') {
      AppStorage.setOrCreate('p1SelectedCarIndex', this.selectedCarIndex);
    }

    router.pushUrl({ url: url });
  }

  toggleMenu(): void {
    this.isMenuOpen = !this.isMenuOpen;
  }

  animateStat(from: number, to: number, setter: (v: number) => void): void {
    const steps: number = 20;
    const interval: number = 16;
    let step: number = 0;

    const timer: number = setInterval(() => {
      step++;
      const progress: number = step / steps;
      const eased: number = 1 - Math.pow(1 - progress, 3);
      const current: number = Math.round(from + (to - from) * eased);
      setter(current);

      if (step >= steps) {
        setter(to);
        clearInterval(timer);
        this.animTimers = this.animTimers.filter((t: number) => t !== timer);
      }
    }, interval);

    this.animTimers.push(timer);
  }

  selectCar(index: number): void {
    if (index === this.selectedCarIndex) return;

    this.animTimers.forEach((t: number) => clearInterval(t));
    this.animTimers = [];

    // ✅ MUST capture current display values BEFORE changing the index
    const oldTurbo = this.displayTurbo;
    const oldGrip = this.displayGrip;
    const oldBrakes = this.displayBrakes;
    const oldEngine = this.displayEngine;

    const newStats: CarStat = this.cars[index].stats;

    this.selectedCarIndex = index;

    // Bounce Animation
    animateTo({ duration: 120, curve: Curve.EaseOut }, () => {
      this.carScale = 1.18;
    });
    setTimeout(() => {
      animateTo({ duration: 200, curve: Curve.EaseOut }, () => {
        this.carScale = 1.0;
      });
    }, 120);

    // ✅ Animate from the captured old values to the new unique stats
    this.animateStat(oldTurbo, newStats.turbo, (v: number) => { this.displayTurbo = v; this.barTurbo = v; });
    this.animateStat(oldGrip, newStats.grip, (v: number) => { this.displayGrip = v; this.barGrip = v; });
    this.animateStat(oldBrakes, newStats.brakes, (v: number) => { this.displayBrakes = v; this.barBrakes = v; });
    this.animateStat(oldEngine, newStats.engine, (v: number) => { this.displayEngine = v; this.barEngine = v; });
  }

  build() {
    Stack() {
      // Background
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('#050510')

      // Grid Decoration
      Column() {
        ForEach([0, 1, 2, 3, 4, 5, 6, 7, 8], (_: number, i: number) => {
          Row()
            .width('100%')
            .height(1)
            .backgroundColor('#21d4fd')
            .opacity(0.03)
            .position({ x: 0, y: i * 100 })
        }, (_: number, i: number) => i.toString())

        ForEach([0, 1, 2, 3, 4, 5, 6, 7], (_: number, i: number) => {
          Column()
            .width(1)
            .height('100%')
            .backgroundColor('#b721ff')
            .opacity(0.03)
            .position({ x: i * 60, y: 0 })
        }, (_: number, i: number) => i.toString())
      }
      .width('100%')
      .height('100%')

      // Main Content
      Column() {
        // Top Bar
        Row() {
          Button('☰')
            .width(44)
            .height(44)
            .backgroundColor('#ffffff0a')
            .borderRadius(12)
            .fontSize(22)
            .fontColor('#21d4fd')
            .border({ width: 1, color: '#21d4fd33' })
            .onClick(() => this.toggleMenu())

          Text('RACE TO FINISH')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor('#ffffff')
            .letterSpacing(5)
            .shadow({ radius: 12, color: '#21d4fd66', offsetX: 0, offsetY: 0 })
            .layoutWeight(1)
            .textAlign(TextAlign.Center)

          Row({ space: 8 }) {
            Row({ space: 6 }) {
              Text('💰')
                .fontSize(15)
              Text(`${this.coins}`)
                .fontSize(15)
                .fontWeight(FontWeight.Bold)
                .fontColor('#21d4fd')
            }
            .padding({ left: 12, right: 14, top: 7, bottom: 7 })
            .backgroundColor('#ffffff0a')
            .borderRadius(20)
            .border({ width: 1, color: '#21d4fd33' })

            Button('⚙️')
              .width(40)
              .height(40)
              .backgroundColor('#ffffff0a')
              .borderRadius(20)
              .fontSize(18)
              .border({ width: 1, color: '#21d4fd33' })
              .onClick(() => this.navigateTo('pages/SettingsPage'))
          }
        }
        .width('100%')
        .padding({ left: 20, right: 20, top: 48 })
        .alignItems(VerticalAlign.Center)

        // Main Area: Stats + Car
        Row() {
          // Stats Column
          Column({ space: 0 }) {
            Text('CAR STATS')
              .fontSize(11)
              .fontColor('#21d4fd')
              .letterSpacing(4)
              .margin({ bottom: 20 })
              .alignSelf(ItemAlign.Start)

            // ✅ FIX: Calling the new StatRow Component here instead of the old @Builder
            StatRow({ label: 'TURBO', displayValue: this.displayTurbo, barValue: this.barTurbo, color: '#21d4fd' })
            StatRow({ label: 'GRIP', displayValue: this.displayGrip, barValue: this.barGrip, color: '#b721ff' })
            StatRow({ label: 'BRAKES', displayValue: this.displayBrakes, barValue: this.barBrakes, color: '#21d4fd' })
            StatRow({ label: 'ENGINE', displayValue: this.displayEngine, barValue: this.barEngine, color: '#b721ff' })

            Button('▶  PLAY NOW')
              .width('100%')
              .height(50)
              .fontSize(15)
              .fontWeight(FontWeight.Bold)
              .backgroundColor('#21d4fd')
              .fontColor('#000000')
              .borderRadius(25)
              .shadow({ radius: 20, color: '#21d4fd66', offsetX: 0, offsetY: 0 })
              .margin({ top: 12 })
              .onClick(() => this.navigateTo('pages/RacePage'))
          }
          .width('45%')
          .padding({ left: 20, right: 16 })
          .alignItems(HorizontalAlign.Start)

          // Car Display Column
          Column({ space: 0 }) {
            Text(this.cars[this.selectedCarIndex].icon)
              .fontSize(130)
              .shadow({ radius: 40, color: '#21d4fd', offsetX: 0, offsetY: 0 })
              .scale({ x: this.carScale, y: this.carScale })
              .animation({ duration: 200, curve: Curve.EaseOut })

            Text(this.cars[this.selectedCarIndex].name)
              .fontSize(20)
              .fontWeight(FontWeight.Bold)
              .fontColor('#ffffff')
              .letterSpacing(5)
              .margin({ top: 16 })
              .shadow({ radius: 10, color: '#21d4fd44', offsetX: 0, offsetY: 0 })

            Row({ space: 6 }) {
              Text('⚡')
                .fontSize(11)
              Text(this.selectedCarIndex === 5 ? 'S+  CLASS' : 'S  CLASS')
                .fontSize(10)
                .fontColor('#21d4fd')
                .fontWeight(FontWeight.Bold)
                .letterSpacing(2)
            }
            .padding({ left: 12, right: 12, top: 5, bottom: 5 })
            .backgroundColor('#21d4fd15')
            .borderRadius(20)
            .border({ width: 1, color: '#21d4fd44' })
            .margin({ top: 8 })
          }
          .width('55%')
          .alignItems(HorizontalAlign.Center)
          .justifyContent(FlexAlign.Center)
        }
        .width('100%')
        .layoutWeight(1)
        .alignItems(VerticalAlign.Center)

        // Car Selection Bar
        Column() {
          Text(this.cars[this.selectedCarIndex].name)
            .fontSize(10)
            .fontColor('#21d4fd')
            .letterSpacing(3)
            .margin({ bottom: 10 })

          Scroll() {
            Row({ space: 10 }) {
              ForEach(this.cars, (car: CarData, index: number) => {
                Column({ space: 4 }) {
                  Text(car.icon)
                    .fontSize(28)
                    .opacity(this.selectedCarIndex === index ? 1.0 : 0.45)
                    .scale({
                      x: this.selectedCarIndex === index ? 1.15 : 1.0,
                      y: this.selectedCarIndex === index ? 1.15 : 1.0
                    })
                    .animation({ duration: 200, curve: Curve.EaseOut })

                  Text(car.name)
                    .fontSize(9)
                    .fontWeight(FontWeight.Bold)
                    .fontColor(this.selectedCarIndex === index ? '#21d4fd' : '#ffffff44')
                    .letterSpacing(1)
                    .animation({ duration: 200, curve: Curve.EaseOut })
                }
                .width(68)
                .height(70)
                .justifyContent(FlexAlign.Center)
                .alignItems(HorizontalAlign.Center)
                .backgroundColor(this.selectedCarIndex === index ? '#21d4fd18' : '#ffffff05')
                .borderRadius(14)
                .border({
                  width: this.selectedCarIndex === index ? 1.5 : 0,
                  color: this.selectedCarIndex === index ? '#21d4fd88' : 'transparent'
                })
                .shadow(
                  this.selectedCarIndex === index ?
                    { radius: 12, color: '#21d4fd33', offsetX: 0, offsetY: 0 } :
                    { radius: 0, color: 'transparent', offsetX: 0, offsetY: 0 }
                )
                .animation({ duration: 200, curve: Curve.EaseOut })
                .onClick(() => this.selectCar(index))
              }, (car: CarData, index: number) => index.toString())
            }
            .padding({ left: 16, right: 16 })
          }
          .scrollable(ScrollDirection.Horizontal)
          .scrollBar(BarState.Off)
          .height(78)
        }
        .width('100%')
        .alignItems(HorizontalAlign.Center)
        .margin({ bottom: 32 })
      }
      .width('100%')
      .height('100%')
      .opacity(this.logoOpacity)

      // Slide-in Menu Overlay
      if (this.isMenuOpen) {
        Column()
          .width('100%')
          .height('100%')
          .backgroundColor('#000000bb')
          .onClick(() => this.toggleMenu())

        Column() {
          Row() {
            Text('MENU')
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor('#21d4fd')
              .letterSpacing(4)

            Blank()

            Button('✕')
              .width(36)
              .height(36)
              .backgroundColor('#ffffff0a')
              .borderRadius(18)
              .fontSize(16)
              .fontColor('#21d4fd')
              .border({ width: 1, color: '#21d4fd33' })
              .onClick(() => this.toggleMenu())
          }
          .width('100%')
          .padding(20)
          .border({ width: { bottom: 1 }, color: '#21d4fd22' })

          Column({ space: 10 }) {
            ForEach(this.menuItems, (item: MenuItem, index: number) => {
              Button() {
                Row() {
                  Text(item.icon)
                    .fontSize(18)
                    .margin({ right: 14 })
                  Text(item.name)
                    .fontSize(14)
                    .fontWeight(FontWeight.Bold)
                    .fontColor('#ffffff')
                    .letterSpacing(2)
                    .layoutWeight(1)
                  Text('›')
                    .fontSize(18)
                    .fontColor(index % 2 === 0 ? '#21d4fd' : '#b721ff')
                }
                .width('100%')
                .padding({ left: 16, right: 16 })
              }
              .width('100%')
              .height(54)
              .backgroundColor('#000000')
              .borderRadius(12)
              .border({
                width: 1,
                color: index % 2 === 0 ? '#21d4fd22' : '#b721ff22'
              })
              .onClick(() => this.navigateTo(item.url))
            }, (item: MenuItem, index: number) => index.toString())
          }
          .width('100%')
          .padding(16)

          Blank()

          Text('Race to the Finish  •  v1.0.0')
            .fontSize(10)
            .fontColor('#ffffff22')
            .letterSpacing(1)
            .margin({ bottom: 32 })
        }
        .width('72%')
        .height('100%')
        .backgroundColor('#08081a')
        .border({ width: { right: 1 }, color: '#21d4fd22' })
        .shadow({ radius: 30, color: '#21d4fd33', offsetX: 10, offsetY: 0 })
        .position({ x: 0, y: 0 })
        .alignItems(HorizontalAlign.Center)
        .transition(TransitionEffect.translate({ x: -100 }).animation({
          duration: 250,
          curve: Curve.EaseOut
        }))
      }
    }
    .width('100%')
    .height('100%')
  }
}