// common/CommonWidgets.ets
import { Colors, Radius, Fonts, Shadow } from './DesignSystem'

@Component
export struct NavBar {
  @Prop title: string = ''
  @Prop showBack: boolean = true
  @Prop rightText: string = ''
  onBack: () => void = (): void => {}
  onRight: () => void = (): void => {}

  build() {
    Row() {
      if (this.showBack) {
        Row() {
          Text('←')
            .fontSize(Fonts.xl)
            .fontColor(Colors.textPrimary)
            .fontWeight(FontWeight.Bold)
        }
        .width(40).height(40).borderRadius(Radius.full)
        .backgroundColor(Colors.bgHover)
        .justifyContent(FlexAlign.Center)
        .onClick((): void => { this.onBack() })
      }
      Text(this.title)
        .fontSize(Fonts.lg)
        .fontWeight(FontWeight.Bold)
        .fontColor(Colors.textPrimary)
        .layoutWeight(1)
        .textAlign(TextAlign.Center)
      if (this.rightText.length > 0) {
        Text(this.rightText)
          .fontSize(Fonts.base)
          .fontColor(Colors.primary)
          .onClick((): void => { this.onRight() })
      } else {
        Blank().width(40)
      }
    }
    .width('100%')
    .height(56)
    .padding({ left: 16, right: 16 })
    .backgroundColor(Colors.bgCard)
  }
}

@Component
export struct PrimaryButton {
  @Prop text: string = ''
  @Prop isEnabled: boolean = true
  @Prop isLoading: boolean = false
  @Prop fullWidth: boolean = true
  onBtnClick: () => void = (): void => {}

  build() {
    Button(this.isLoading ? '' : this.text)
      .type(ButtonType.Capsule)
      .height(50)
      .width(this.fullWidth ? '100%' : 'auto')
      .backgroundColor(this.isEnabled ? Colors.primary : Colors.textMuted)
      .fontColor(Colors.textWhite)
      .fontSize(Fonts.md)
      .fontWeight(FontWeight.Bold)
      .enabled(this.isEnabled && !this.isLoading)
      .opacity(this.isEnabled ? 1.0 : 0.5)
      .onClick((): void => { this.onBtnClick() })
      .animation({ duration: 200 })
  }
}

@Component
export struct SearchBar {
  @Prop placeholder: string = '搜索你想要的宝贝...'
  @Prop value: string = ''
  onChange: (v: string) => void = (_v: string): void => {}
  onSubmit: () => void = (): void => {}

  build() {
    Row() {
      Text('🔍').fontSize(16).margin({ right: 8 })
      TextInput({ placeholder: this.placeholder, text: this.value })
        .layoutWeight(1)
        .height(24)
        .backgroundColor('transparent')
        .fontSize(Fonts.base)
        .padding(0)
        .border({ width: 0 })
        .onChange((v: string): void => { this.onChange(v) })
        .onSubmit((): void => { this.onSubmit() })
    }
    .width('100%')
    .height(44)
    .padding({ left: 14, right: 14 })
    .borderRadius(Radius.xl)
    .backgroundColor(Colors.bgHover)
    .border({ width: 1, color: Colors.divider })
  }
}

@Component
export struct EmptyState {
  @Prop icon: string = '📦'
  @Prop title: string = '暂无数据'
  @Prop subtitle: string = ''

  build() {
    Column() {
      Text(this.icon).fontSize(56).margin({ bottom: 16 })
      Text(this.title)
        .fontSize(Fonts.md)
        .fontColor(Colors.textSecondary)
        .fontWeight(FontWeight.Medium)
      if (this.subtitle.length > 0) {
        Text(this.subtitle)
          .fontSize(Fonts.sm)
          .fontColor(Colors.textMuted)
          .margin({ top: 6 })
      }
    }
    .width('100%')
    .height(300)
    .justifyContent(FlexAlign.Center)
  }
}

@Component
export struct Tag {
  @Prop text: string = ''
  @Prop color: string = Colors.primary
  @Prop bgColor: string = Colors.primaryLight
  @Prop fontSize: number = Fonts.xs

  build() {
    Text(this.text)
      .fontSize(this.fontSize)
      .fontColor(this.color)
      .backgroundColor(this.bgColor)
      .borderRadius(Radius.xs)
      .padding({ left: 8, right: 8, top: 3, bottom: 3 })
  }
}

@Component
export struct StatusBadge {
  @Prop text: string = ''
  @Prop color: string = Colors.success

  build() {
    Row() {
      Circle({ width: 6, height: 6 }).fill(this.color).margin({ right: 4 })
      Text(this.text)
        .fontSize(Fonts.xs)
        .fontColor(this.color)
        .fontWeight(FontWeight.Medium)
    }
    .padding({ left: 8, right: 10, top: 4, bottom: 4 })
    .borderRadius(Radius.full)
    .backgroundColor(`${this.color}15`)
  }
}

@Component
export struct StatCard {
  @Prop label: string = ''
  @Prop value: string = '0'
  @Prop icon: string = ''
  @Prop color: string = Colors.primary

  build() {
    Column() {
      Text(this.icon).fontSize(24)
      Text(this.value)
        .fontSize(Fonts.xl)
        .fontWeight(FontWeight.Bold)
        .fontColor(this.color)
        .margin({ top: 6 })
      Text(this.label)
        .fontSize(Fonts.xs)
        .fontColor(Colors.textMuted)
        .margin({ top: 4 })
    }
    .layoutWeight(1)
    .padding({ top: 14, bottom: 14 })
    .borderRadius(Radius.lg)
    .backgroundColor(Colors.bgCard)
    .shadow(Shadow.card)
    .alignItems(HorizontalAlign.Center)
  }
}

@Component
export struct PriceDisplay {
  @Prop price: number = 0
  @Prop originalPrice: number = 0
  @Prop large: boolean = false

  build() {
    Row({ space: 6 }) {
      Text('¥')
        .fontSize(this.large ? Fonts.md : Fonts.sm)
        .fontColor(Colors.error)
        .fontWeight(FontWeight.Bold)
      Text(`${this.price}`)
        .fontSize(this.large ? Fonts.xxl : Fonts.lg)
        .fontColor(Colors.error)
        .fontWeight(FontWeight.Bold)
      if (this.originalPrice > 0) {
        Text(`¥${this.originalPrice}`)
          .fontSize(Fonts.xs)
          .fontColor(Colors.textMuted)
          .decoration({ type: TextDecorationType.LineThrough })
          .margin({ left: 4 })
      }
    }
  }
}
