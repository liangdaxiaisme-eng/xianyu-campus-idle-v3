// pages/RegisterPage.ets
import { Colors, Radius, Fonts } from '../common/DesignSystem'
import { PrimaryButton } from '../common/CommonWidgets'
import { Http } from '../common/ApiService'
import { router } from '@kit.ArkUI'

interface RegisterRequest {
  username: string
  password: string
  nickname: string
  phone: string
  campus: string
}

@Entry
@Component
struct RegisterPage {
  @State username: string = ''
  @State password: string = ''
  @State confirmPwd: string = ''
  @State nickname: string = ''
  @State phone: string = ''
  @State campus: string = ''
  @State showPwd: boolean = false
  @State loading: boolean = false
  @State errorMsg: string = ''

  private campusList: string[] = ['主校区', '南校区', '北校区', '东校区', '研究生院']

  async doRegister(): Promise<void> {
    if (this.username.length === 0 || this.password.length === 0 || this.nickname.length === 0) {
      this.errorMsg = '请填写完整信息'
      return
    }
    if (this.password !== this.confirmPwd) {
      this.errorMsg = '两次密码不一致'
      return
    }
    if (this.password.length < 6) {
      this.errorMsg = '密码至少6位'
      return
    }
    this.loading = true
    this.errorMsg = ''
    const registerBody: RegisterRequest = {
      username: this.username,
      password: this.password,
      nickname: this.nickname,
      phone: this.phone,
      campus: this.campus.length > 0 ? this.campus : this.campusList[0]
    }
    const res = await Http.post<Object>('/auth/register', registerBody)
    this.loading = false
    if (res.code === 200) {
      router.replaceUrl({ url: 'pages/LoginPage' })
    } else {
      this.errorMsg = res.message
    }
  }

  @Builder
  formField(label: string, placeholder: string, value: string,
            onChange: (v: string) => void, isPwd: boolean = false) {
    Column() {
      Text(label).fontSize(Fonts.sm).fontColor(Colors.textMuted).margin({ bottom: 6 })
      if (isPwd) {
        Row() {
          TextInput({ placeholder: placeholder, text: value })
            .layoutWeight(1)
            .type(this.showPwd ? InputType.Normal : InputType.Password)
            .fontSize(Fonts.base)
            .backgroundColor('transparent')
            .padding(0)
            .border({ width: 0 })
            .onChange((v: string): void => { onChange(v) })
          Text(this.showPwd ? '🙈' : '👁')
            .fontSize(18)
            .onClick((): void => { this.showPwd = !this.showPwd })
        }
        .width('100%').height(44)
        .padding({ left: 12, right: 12 })
        .backgroundColor(Colors.bgPrimary).borderRadius(Radius.md)
      } else {
        TextInput({ placeholder: placeholder, text: value })
          .width('100%').height(44)
          .fontSize(Fonts.base)
          .backgroundColor(Colors.bgPrimary)
          .borderRadius(Radius.md)
          .padding({ left: 12, right: 12 })
          .border({ width: 0 })
          .onChange((v: string): void => { onChange(v) })
      }
    }.margin({ bottom: 12 })
  }

  build() {
    Column() {
      Row() {
        Text('←').fontSize(Fonts.xl).fontColor(Colors.textPrimary)
      }
      .width(40).height(40).borderRadius(Radius.full)
      .backgroundColor(Colors.bgHover)
      .justifyContent(FlexAlign.Center)
      .alignSelf(ItemAlign.Start)
      .margin({ top: 12, left: 4 })
      .onClick((): void => { router.back() })

      Text('注册新账号')
        .fontSize(Fonts.xxl)
        .fontWeight(FontWeight.Bold)
        .fontColor(Colors.textPrimary)
        .margin({ top: 24 })
        .alignSelf(ItemAlign.Start)
        .margin({ left: 4 })

      Text('加入校园闲置集，开始你的二手交易之旅')
        .fontSize(Fonts.base)
        .fontColor(Colors.textSecondary)
        .margin({ top: 6, left: 4 })
        .alignSelf(ItemAlign.Start)

      Column() {
        if (this.errorMsg.length > 0) {
          Row() {
            Text('⚠').fontSize(14).margin({ right: 6 })
            Text(this.errorMsg).fontSize(Fonts.sm).fontColor(Colors.error)
          }
          .width('100%').padding(12)
          .backgroundColor(Colors.errorBg).borderRadius(Radius.md)
          .margin({ bottom: 8 })
        }

        this.formField('用户名 *', '请输入用户名', this.username,
          (v: string): void => { this.username = v })
        this.formField('昵称 *', '给自己起个名字吧', this.nickname,
          (v: string): void => { this.nickname = v })
        this.formField('手机号', '选填，方便线下交易', this.phone,
          (v: string): void => { this.phone = v })
        this.formField('所在校区', '如：主校区', this.campus,
          (v: string): void => { this.campus = v })
        this.formField('密码 *', '至少6位', this.password,
          (v: string): void => { this.password = v }, true)
        this.formField('确认密码 *', '再次输入密码', this.confirmPwd,
          (v: string): void => { this.confirmPwd = v }, true)

        PrimaryButton({
          text: '注  册',
          isLoading: this.loading,
          isEnabled: this.username.length > 0 && this.password.length > 0 && this.nickname.length > 0,
          onBtnClick: (): void => { this.doRegister() }
        }).margin({ top: 8 })
      }
      .width('100%').padding({ left: 28, right: 28, top: 24 })

      Blank()

      Row() {
        Text('已有账号？').fontSize(Fonts.base).fontColor(Colors.textMuted)
        Text('去登录')
          .fontSize(Fonts.base).fontColor(Colors.primary)
          .fontWeight(FontWeight.Bold).margin({ left: 4 })
          .onClick((): void => { router.replaceUrl({ url: 'pages/LoginPage' }) })
      }.margin({ bottom: 40 })
    }
    .width('100%').height('100%')
    .backgroundColor(Colors.bgCard)
  }
}