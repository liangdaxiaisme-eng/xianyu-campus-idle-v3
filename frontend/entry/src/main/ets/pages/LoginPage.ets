// pages/LoginPage.ets
import { Colors, Radius, Fonts } from '../common/DesignSystem'
import { PrimaryButton } from '../common/CommonWidgets'
import { Http } from '../common/ApiService'
import { User } from '../common/Models'
import { global } from '../common/AppStorage'
import { router } from '@kit.ArkUI'

interface LoginRequest {
  username: string
  password: string
}

interface LoginResponse {
  token: string
  user: User
}

@Entry
@Component
struct LoginPage {
  @State username: string = ''
  @State password: string = ''
  @State loading: boolean = false
  @State errorMsg: string = ''

  async doLogin(): Promise<void> {
    if (this.username.length === 0 || this.password.length === 0) {
      this.errorMsg = '请填写账号和密码'
      return
    }
    this.loading = true
    this.errorMsg = ''
    const loginBody: LoginRequest = { username: this.username, password: this.password }
    const res = await Http.post<LoginResponse>('/auth/login', loginBody)
    this.loading = false
    if (res.code === 200) {
      Http.setToken(res.data.token)
      AppStorage.setOrCreate<string>('token', res.data.token)
      global.currentUser = res.data.user
      global.isLoggedIn = true
      router.replaceUrl({ url: 'pages/MainFrame' })
    } else {
      this.errorMsg = res.message
    }
  }

  build() {
    Column() {
      Column() {
        Text('←')
          .fontSize(Fonts.xl)
          .fontColor(Colors.textPrimary)
      }
      .width(40).height(40).borderRadius(Radius.full)
      .backgroundColor(Colors.bgHover)
      .justifyContent(FlexAlign.Center)
      .alignSelf(ItemAlign.Start)
      .margin({ top: 12, left: 4 })
      .onClick((): void => { router.back() })

      Text('👋')
        .fontSize(64)
        .margin({ top: 40 })

      Text('欢迎回来')
        .fontSize(Fonts.xxl)
        .fontWeight(FontWeight.Bold)
        .fontColor(Colors.textPrimary)
        .margin({ top: 16 })

      Text('登录你的校园闲置集账号')
        .fontSize(Fonts.base)
        .fontColor(Colors.textSecondary)
        .margin({ top: 8 })

      Column() {
        if (this.errorMsg.length > 0) {
          Row() {
            Text('⚠').fontSize(14).margin({ right: 6 })
            Text(this.errorMsg)
              .fontSize(Fonts.sm)
              .fontColor(Colors.error)
          }
          .width('100%')
          .padding(12)
          .backgroundColor(Colors.errorBg)
          .borderRadius(Radius.md)
          .margin({ bottom: 8 })
        }

        Column() {
          Text('账号').fontSize(Fonts.sm).fontColor(Colors.textMuted).margin({ bottom: 6 })
          TextInput({ placeholder: '请输入用户名', text: this.username })
            .width('100%')
            .height(44)
            .fontSize(Fonts.base)
            .backgroundColor(Colors.bgPrimary)
            .borderRadius(Radius.md)
            .padding({ left: 12, right: 12 })
            .border({ width: 0 })
            .onChange((v: string): void => { this.username = v })
        }.margin({ bottom: 14 })

        Column() {
          Text('密码').fontSize(Fonts.sm).fontColor(Colors.textMuted).margin({ bottom: 6 })
          TextInput({ placeholder: '请输入密码', text: this.password })
            .width('100%')
            .height(44)
            .type(InputType.Password)
            .showPasswordIcon(true)
            .fontSize(Fonts.base)
            .backgroundColor(Colors.bgPrimary)
            .borderRadius(Radius.md)
            .padding({ left: 12, right: 12 })
            .border({ width: 0 })
            .onChange((v: string): void => { this.password = v })
        }.margin({ bottom: 24 })

        PrimaryButton({
          text: '登  录',
          isLoading: this.loading,
          isEnabled: this.username.length > 0 && this.password.length > 0,
          onBtnClick: (): void => { this.doLogin() }
        })
      }
      .width('100%')
      .padding({ left: 28, right: 28, top: 30 })

      Blank()

      Row() {
        Text('还没有账号？').fontSize(Fonts.base).fontColor(Colors.textMuted)
        Text('立即注册')
          .fontSize(Fonts.base)
          .fontColor(Colors.primary)
          .fontWeight(FontWeight.Bold)
          .margin({ left: 4 })
          .onClick((): void => {
            router.replaceUrl({ url: 'pages/RegisterPage' })
          })
      }
      .margin({ bottom: 40 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Colors.bgCard)
  }
}