// pages/AdminDashboard.ets
import { Colors, Radius, Fonts, Shadow } from '../common/DesignSystem'
import { NavBar } from '../common/CommonWidgets'
import { Http } from '../common/ApiService'
import { router } from '@kit.ArkUI'

interface DashboardData {
  totalUsers: number
  totalProducts: number
  totalOrders: number
  activeProducts: number
  pendingOrders: number
}

@Entry
@Component
struct AdminDashboardPage {
  @State data: DashboardData = { totalUsers: 0, totalProducts: 0, totalOrders: 0, activeProducts: 0, pendingOrders: 0 }
  @State loading: boolean = true

  aboutToAppear(): void {
    this.loadData()
  }

  async loadData(): Promise<void> {
    this.loading = true
    const res = await Http.get<DashboardData>('/admin/dashboard')
    this.loading = false
    if (res.code === 200) {
      this.data = res.data
    }
  }

  @Builder
  statCard(icon: string, label: string, value: number, color: string) {
    Column() {
      Text(icon).fontSize(28)
      Text(`${value}`)
        .fontSize(28).fontWeight(FontWeight.Bold).fontColor(color)
        .margin({ top: 8 })
      Text(label)
        .fontSize(12).fontColor(Colors.textMuted)
        .margin({ top: 4 })
    }
    .layoutWeight(1)
    .padding(16)
    .borderRadius(Radius.lg)
    .backgroundColor(Colors.bgCard)
    .shadow(Shadow.card)
    .alignItems(HorizontalAlign.Center)
  }

  @Builder
  menuItem(icon: string, label: string, desc: string, url: string) {
    Row() {
      Text(icon).fontSize(24).width(40)
      Column() {
        Text(label).fontSize(Fonts.base).fontWeight(FontWeight.Medium).fontColor(Colors.textPrimary)
        Text(desc).fontSize(Fonts.xs).fontColor(Colors.textMuted).margin({ top: 2 })
      }.alignItems(HorizontalAlign.Start).layoutWeight(1).margin({ left: 8 })
      Text('›').fontSize(Fonts.xl).fontColor(Colors.textMuted)
    }
    .width('100%').padding({ top: 16, bottom: 16 })
    .onClick((): void => { router.pushUrl({ url }) })
  }

  build() {
    Column() {
      NavBar({ title: '管理后台', showBack: true })

      if (this.loading) {
        Column() {
          LoadingProgress().width(36).height(36).color(Colors.primary)
          Text('加载中...').fontSize(13).fontColor(Colors.textMuted).margin({ top: 8 })
        }.width('100%').layoutWeight(1).justifyContent(FlexAlign.Center)
      } else {
        Scroll() {
          Column() {
            // 统计卡片
            Row({ space: 10 }) {
              this.statCard('👥', '用户', this.data.totalUsers, '#4A90D9')
              this.statCard('📦', '商品', this.data.totalProducts, '#52C41A')
              this.statCard('📋', '订单', this.data.totalOrders, '#FA8C16')
            }.width('100%').padding({ left: 16, right: 16, top: 12 })

            Row({ space: 10 }) {
              this.statCard('✅', '在售', this.data.activeProducts, '#13C2C2')
              this.statCard('⏳', '待确认', this.data.pendingOrders, '#EB2F96')
              Column().layoutWeight(1)
            }.width('100%').padding({ left: 16, right: 16, top: 10 })

            // 管理菜单
            Column() {
              this.menuItem('👥', '用户管理', '查看和管理所有用户', 'pages/AdminUserList')
              Divider().color(Colors.divider).height(0.5)
              this.menuItem('📦', '商品管理', '上架下架删除商品', 'pages/AdminProductList')
              Divider().color(Colors.divider).height(0.5)
              this.menuItem('📋', '订单管理', '查看所有订单', 'pages/AdminOrderList')
            }
            .width('100%').padding({ left: 16, right: 16 })
            .borderRadius(Radius.xl).backgroundColor(Colors.bgCard)
            .shadow(Shadow.card).margin({ top: 16 })
          }
          .padding({ bottom: 40 })
        }
        .layoutWeight(1).scrollBar(BarState.Off)
      }
    }
    .width('100%').height('100%').backgroundColor(Colors.bgPrimary)
  }
}
