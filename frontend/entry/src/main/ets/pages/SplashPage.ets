// pages/SplashPage.ets
import { Colors, Radius, Fonts } from '../common/DesignSystem'
import { Http } from '../common/ApiService'
import { router } from '@kit.ArkUI'


@Entry
@Component
struct SplashPage {
  @State logoScale: number = 0.3
  @State logoOpacity: number = 0
  @State textOpacity: number = 0
  @State showButtons: boolean = false

  aboutToAppear(): void {
    const token: string | undefined = AppStorage.get<string>('token')
    if (token !== undefined && token.length > 0) {
      Http.setToken(token)
      router.replaceUrl({ url: 'pages/MainFrame' })
    } else {
      router.replaceUrl({ url: 'pages/LoginPage' })
    }
  }

  build() {
    Stack() {
      Column()
        .width(200).height(200).borderRadius(100)
        .backgroundColor('#FF6B3520')
        .position({ x: -60, y: -60 })
      Column()
        .width(150).height(150).borderRadius(75)
        .backgroundColor('#4ECDC415')
        .position({ x: 240, y: 500 })

      Column() {
        Column() {
          Text('🔄')
            .fontSize(72)
            .scale({ x: this.logoScale, y: this.logoScale })
            .opacity(this.logoOpacity)
            .animation({ duration: 800, curve: Curve.EaseOut })
          Text('校园闲置集')
            .fontSize(Fonts.display)
            .fontWeight(FontWeight.Bold)
            .fontColor(Colors.textPrimary)
            .opacity(this.textOpacity)
            .margin({ top: 16 })
            .animation({ duration: 600 })
          Text('让每一件闲置 都找到新主人')
            .fontSize(Fonts.base)
            .fontColor(Colors.textSecondary)
            .opacity(this.textOpacity)
            .margin({ top: 8 })
            .animation({ duration: 600, delay: 200 })
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)

        if (this.showButtons) {
          Column() {
            Button('登  录')
              .width('100%')
              .height(52)
              .type(ButtonType.Capsule)
              .backgroundColor(Colors.primary)
              .fontColor('#FFFFFF')
              .fontSize(Fonts.md)
              .fontWeight(FontWeight.Bold)
              .shadow({ radius: 12, color: '#40FF6B35', offsetX: 0, offsetY: 4 })
              .onClick((): void => {
                router.pushUrl({ url: 'pages/LoginPage' })
              })

            Button('注册新账号')
              .width('100%')
              .height(52)
              .type(ButtonType.Capsule)
              .backgroundColor('transparent')
              .fontColor(Colors.primary)
              .fontSize(Fonts.md)
              .fontWeight(FontWeight.Medium)
              .border({ width: 1.5, color: Colors.primary })
              .margin({ top: 12 })
              .onClick((): void => {
                router.pushUrl({ url: 'pages/RegisterPage' })
              })
          }
          .padding({ left: 32, right: 32, bottom: 60 })
          .animation({ duration: 500 })
        }
      }
      .width('100%')
      .height('100%')
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Colors.bgPrimary)
  }
}