import { router } from '@kit.ArkUI';

interface CarOption {
  id: string;
  name: string;
  icon: string;
  speed: number;
  handling: number;
  nitro: number;
  locked: boolean;
  color: string;
}

@Entry
@Component
struct GaragePage {
  @State logoOpacity: number = 0;
  @State selectedIndex: number = 0;
  @StorageLink('selectedCar') selectedCar: string = 'ferrari';

  private cars: CarOption[] = [
    {
      id: 'ferrari',
      name: 'FERRARI',
      icon: '🏎',
      speed: 95,
      handling: 80,
      nitro: 85,
      locked: false,
      color: '#ff3333'
    },
    {
      id: 'truck',
      name: 'MILK TRUCK',
      icon: '🚛',
      speed: 60,
      handling: 55,
      nitro: 70,
      locked: false,
      color: '#ffffff'
    },
    {
      id: 'racer_x',
      name: 'RACER X',
      icon: '🚗',
      speed: 100,
      handling: 90,
      nitro: 95,
      locked: true,
      color: '#b721ff'
    },
    {
      id: 'phantom',
      name: 'PHANTOM',
      icon: '🚘',
      speed: 88,
      handling: 92,
      nitro: 78,
      locked: true,
      color: '#21d4fd'
    }
  ];

  aboutToAppear(): void {
    // Set selected index based on stored car
    this.selectedIndex = this.cars.findIndex(c => c.id === this.selectedCar);
    if (this.selectedIndex < 0) this.selectedIndex = 0;

    animateTo({ duration: 600, curve: Curve.EaseOut }, () => {
      this.logoOpacity = 1;
    });
  }

  goBack(): void {
    animateTo({ duration: 300, curve: Curve.EaseIn }, () => {
      this.logoOpacity = 0;
    });
    setTimeout(() => {
      router.back();
    }, 300);
  }

  selectCar(index: number): void {
    if (this.cars[index].locked) return;
    this.selectedIndex = index;
    this.selectedCar = this.cars[index].id;
    AppStorage.setOrCreate('selectedCar', this.cars[index].id);
  }

  @Builder
  StatBar(label: string, value: number, color: string) {
    Column({ space: 4 }) {
      Row() {
        Text(label)
          .fontSize(11)
          .fontColor('#ffffff99')
          .letterSpacing(2)
          .layoutWeight(1)
        Text(`${value}`)
          .fontSize(11)
          .fontColor(color)
          .fontWeight(FontWeight.Bold)
      }
      .width('100%')

      Row() {
        Row()
          .width(`${value}%`)
          .height(4)
          .backgroundColor(color)
          .borderRadius(2)
          .shadow({ radius: 6, color: color, offsetX: 0, offsetY: 0 })
      }
      .width('100%')
      .height(4)
      .backgroundColor('#ffffff15')
      .borderRadius(2)
    }
    .width('100%')
  }

  @Builder
  CarCard(car: CarOption, index: number) {
    Column({ space: 12 }) {
      // Lock overlay
      if (car.locked) {
        Text('🔒')
          .fontSize(28)
          .position({ x: '75%', y: '5%' })
      }

      // Car icon
      Text(car.icon)
        .fontSize(64)
        .opacity(car.locked ? 0.4 : 1.0)

      // Car name
      Text(car.name)
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor(car.locked ? '#ffffff44' : '#ffffff')
        .letterSpacing(3)

      // Stats
      if (!car.locked) {
        Column({ space: 8 }) {
          this.StatBar('SPEED', car.speed, '#21d4fd')
          this.StatBar('HANDLING', car.handling, '#b721ff')
          this.StatBar('NITRO', car.nitro, '#ffaa00')
        }
        .width('100%')
        .padding({ left: 8, right: 8 })
      } else {
        Text('LOCKED')
          .fontSize(13)
          .fontColor('#ffffff44')
          .letterSpacing(4)
          .padding({ top: 8, bottom: 8 })
      }

      // Select button
      Button(
        this.selectedIndex === index ? '✓ SELECTED' :
          car.locked ? 'LOCKED' : 'SELECT'
      )
        .width('100%')
        .height(44)
        .fontSize(13)
        .fontWeight(FontWeight.Bold)
        .backgroundColor(
          this.selectedIndex === index ? '#21d4fd' :
            car.locked ? '#ffffff0a' : '#ffffff15'
        )
        .fontColor(
          this.selectedIndex === index ? '#000000' :
            car.locked ? '#ffffff33' : '#ffffff'
        )
        .borderRadius(10)
        .border({
          width: 1,
          color: this.selectedIndex === index ? '#21d4fd' :
            car.locked ? '#ffffff15' : '#ffffff30'
        })
        .onClick(() => this.selectCar(index))
    }
    .width(200)
    .padding(20)
    .backgroundColor(
      this.selectedIndex === index ? '#21d4fd15' : '#ffffff08'
    )
    .borderRadius(16)
    .border({
      width: this.selectedIndex === index ? 2 : 1,
      color: this.selectedIndex === index ? '#21d4fd' : '#ffffff15'
    })
    .shadow(
      this.selectedIndex === index ?
        { radius: 20, color: '#21d4fd44', offsetX: 0, offsetY: 0 } :
        { radius: 0, color: '#00000000', offsetX: 0, offsetY: 0 }
    )
    .onClick(() => this.selectCar(index))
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

          Text('GARAGE')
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

        // Subtitle
        Text('SELECT YOUR VEHICLE')
          .fontSize(12)
          .fontColor('#b721ff')
          .letterSpacing(4)
          .margin({ top: 20, bottom: 20 })

        // Car grid
        Scroll() {
          Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.Center }) {
            ForEach(this.cars, (car: CarOption, index: number) => {
              this.CarCard(car, index)
            })
          }
          .width('100%')
          .padding(16)
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)

        // Confirm button
        Button('RACE WITH ' + this.cars[this.selectedIndex].name)
          .width('85%')
          .height(56)
          .fontSize(15)
          .fontWeight(FontWeight.Bold)
          .backgroundColor('#21d4fd')
          .fontColor('#000000')
          .borderRadius(12)
          .shadow({ radius: 16, color: '#21d4fd66', offsetX: 0, offsetY: 0 })
          .margin({ bottom: 24 })
          .onClick(() => {
            router.pushUrl({ url: 'pages/RacePage' });
          })
      }
      .width('100%')
      .height('100%')
      .opacity(this.logoOpacity)
    }
    .width('100%')
    .height('100%')
  }
}