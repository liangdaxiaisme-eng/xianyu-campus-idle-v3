// pages/MyPage.ets
import { Colors, Radius, Fonts, Shadow } from '../common/DesignSystem'
import { global } from '../common/AppStorage'
import { Http } from '../common/ApiService'
import { router } from '@kit.ArkUI'
import { promptAction } from '@kit.ArkUI'

interface MenuItem {
  icon: string
  label: string
  desc: string
  url: string
}

@Entry
@Component
struct MyPage {
  @State nickname: string = '游客'
  @State avatar: string = '👤'
  @State isLoggedIn: boolean = false
  @State publishedCount: number = 0
  @State soldCount: number = 0
  @State boughtCount: number = 0
  @State unreadCount: number = 0

  aboutToAppear(): void {
    global.on('loginChange', (): void => {
      this.isLoggedIn = global.isLoggedIn
      this.updateUserInfo()
    })
    global.on('userChange', (): void => {
      this.updateUserInfo()
    })
    global.on('unreadChange', (): void => {
      this.unreadCount = global.unreadCount
    })
    this.isLoggedIn = global.isLoggedIn
    this.updateUserInfo()
  }

  updateUserInfo(): void {
    if (global.currentUser) {
      this.nickname = global.currentUser.nickname || global.currentUser.username
      this.publishedCount = global.currentUser.publishedCount || 0
      this.soldCount = global.currentUser.soldCount || 0
      this.boughtCount = global.currentUser.boughtCount || 0
    }
    this.unreadCount = global.unreadCount
  }

  doLogout(): void {
    global.logout()
    Http.setToken('')
    promptAction.showToast({ message: '已退出登录' })
    router.pushUrl({ url: 'pages/LoginPage' })
  }

  @Builder
  profileHeader() {
    Column() {
      Row() {
        Blank()
        Text('⚙')
          .fontSize(20).fontColor('#999999')
          .onClick((): void => {
            if (this.isLoggedIn) {
              router.pushUrl({ url: 'pages/ProfileEditPage' })
            } else {
              router.pushUrl({ url: 'pages/LoginPage' })
            }
          })
      }
      .width('100%').padding({ right: 20, top: 16 })

      Row() {
        Column() {
          Text(this.avatar).fontSize(32)
        }
        .width(68).height(68).borderRadius(34)
        .backgroundColor('#E8ECF1').justifyContent(FlexAlign.Center)

        Column() {
          Text(this.isLoggedIn ? this.nickname : '点击登录')
            .fontSize(20).fontWeight(FontWeight.Bold).fontColor('#1A1A1A')
          if (this.isLoggedIn && global.currentUser) {
            Text(global.currentUser.campus || '未知校区')
              .fontSize(12).fontColor('#999999').margin({ top: 4 })
          } else {
            Text('登录后享受更多功能')
              .fontSize(12).fontColor('#BBBBBB').margin({ top: 4 })
          }
        }
        .alignItems(HorizontalAlign.Start).margin({ left: 16 })
      }
      .width('100%').padding({ left: 24, right: 24, top: 12, bottom: 20 })
      .onClick((): void => {
        if (!this.isLoggedIn) {
          router.pushUrl({ url: 'pages/LoginPage' })
        } else {
          router.pushUrl({ url: 'pages/ProfileEditPage' })
        }
      })

      if (this.isLoggedIn) {
        Row() {
          Column() {
            Text(`${this.publishedCount}`)
              .fontSize(20).fontWeight(FontWeight.Bold).fontColor('#1A1A1A')
            Text('发布').fontSize(11).fontColor('#999999').margin({ top: 4 })
          }
          .layoutWeight(1).alignItems(HorizontalAlign.Center)
          .onClick((): void => { router.pushUrl({ url: 'pages/MyProductsPage' }) })

          Column().width(1).height(24).backgroundColor('#E8ECF1')

          Column() {
            Text(`${this.soldCount}`)
              .fontSize(20).fontWeight(FontWeight.Bold).fontColor('#1A1A1A')
            Text('已售').fontSize(11).fontColor('#999999').margin({ top: 4 })
          }
          .layoutWeight(1).alignItems(HorizontalAlign.Center)

          Column().width(1).height(24).backgroundColor('#E8ECF1')

          Column() {
            Text(`${this.boughtCount}`)
              .fontSize(20).fontWeight(FontWeight.Bold).fontColor('#1A1A1A')
            Text('已购').fontSize(11).fontColor('#999999').margin({ top: 4 })
          }
          .layoutWeight(1).alignItems(HorizontalAlign.Center)
        }
        .width('100%').padding({ top: 16, bottom: 16 })
        .backgroundColor('#F0F2F5').borderRadius(12)
        .margin({ left: 20, right: 20 })
      }
    }
    .width('100%').padding({ bottom: 16 })
    .backgroundColor('#F5F7FA')
  }

  @Builder
  menuCard(items: MenuItem[]) {
    Column() {
      ForEach(items, (item: MenuItem, idx: number) => {
        Row() {
          Column() {
            Text(item.icon).fontSize(18)
          }
          .width(36).height(36).borderRadius(10)
          .backgroundColor('#F0F2F5').justifyContent(FlexAlign.Center)

          Column() {
            Text(item.label)
              .fontSize(15).fontWeight(FontWeight.Medium).fontColor('#1A1A1A')
            Text(item.desc)
              .fontSize(11).fontColor('#999999').margin({ top: 2 })
          }
          .alignItems(HorizontalAlign.Start).layoutWeight(1).margin({ left: 12 })

          if (item.label === '消息通知' && this.unreadCount > 0) {
            Text(`${this.unreadCount}`)
              .fontSize(10).fontColor('#FFFFFF')
              .backgroundColor('#FF4757').borderRadius(10)
              .padding({ left: 6, right: 6, top: 2, bottom: 2 })
              .margin({ right: 4 })
          }

          if (item.label === '管理后台') {
            Text('ADMIN')
              .fontSize(9).fontColor('#3498DB').backgroundColor('#EBF5FB')
              .padding({ left: 6, right: 6, top: 2, bottom: 2 })
              .borderRadius(4).margin({ right: 4 })
          }

          Text('›').fontSize(18).fontColor('#CCCCCC')
        }
        .width('100%').padding({ left: 16, right: 16, top: 14, bottom: 14 })
        .onClick((): void => {
          if (item.url.length > 0) {
            router.pushUrl({ url: item.url })
          }
        })

        if (idx < items.length - 1) {
          Divider().color('#F0F2F5').height(0.5).margin({ left: 64 })
        }
      })
    }
    .width('100%').margin({ left: 16, right: 16, bottom: 12 })
    .borderRadius(12).backgroundColor('#FFFFFF')
    .shadow({ radius: 4, color: '#0D000000', offsetX: 0, offsetY: 1 })
  }

  build() {
    Column() {
      Scroll() {
        Column() {
          this.profileHeader()

          this.menuCard([
            { icon: '📦', label: '我的发布', desc: '管理你发布的闲置商品', url: 'pages/MyProductsPage' } as MenuItem,
            { icon: '📋', label: '我的订单', desc: '查看买入和卖出的订单', url: 'pages/OrderDetailPage' } as MenuItem,
            { icon: '❤️', label: '我的收藏', desc: '收藏的心仪好物', url: 'pages/FavoritesPage' } as MenuItem,
          ])

          if (this.isLoggedIn) {
            this.menuCard([
              { icon: '🔔', label: '消息通知', desc: '查看系统通知和订单消息', url: 'pages/NotificationsPage' } as MenuItem,
              { icon: '💬', label: '聊天消息', desc: '与卖家买家沟通', url: 'pages/MessagesPage' } as MenuItem,
            ])
          }

          if (this.isLoggedIn && global.currentUser && global.currentUser.role === 1) {
            this.menuCard([
              { icon: '🛡️', label: '管理后台', desc: '用户、商品、订单管理', url: 'pages/AdminDashboard' } as MenuItem,
            ])
          }

          this.menuCard([
            { icon: '📖', label: '使用帮助', desc: '常见问题与操作指南', url: 'pages/WebViewPage' } as MenuItem,
            { icon: '📝', label: '意见反馈', desc: '帮助我们改进', url: 'pages/MessagesPage' } as MenuItem,
          ])

          if (this.isLoggedIn) {
            Button('退出登录')
              .width('88%').height(46)
              .type(ButtonType.Capsule)
              .backgroundColor('#FFFFFF')
              .fontColor('#E74C3C')
              .fontSize(15).fontWeight(FontWeight.Medium)
              .margin({ top: 12, bottom: 40 })
              .shadow({ radius: 4, color: '#0D000000', offsetX: 0, offsetY: 1 })
              .onClick((): void => { this.doLogout() })
          }
        }
        .padding({ bottom: 20 })
      }
      .layoutWeight(1).scrollBar(BarState.Off)
    }
    .width('100%').height('100%').backgroundColor('#F5F7FA')
  }
}
