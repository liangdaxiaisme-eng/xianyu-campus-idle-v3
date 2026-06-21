// pages/AdminOrderList.ets
import { Colors, Radius, Fonts, Shadow } from '../common/DesignSystem'
import { NavBar } from '../common/CommonWidgets'
import { Http } from '../common/ApiService'

interface OrderItem {
  id: number
  order_no: string
  status: number
  product_title: string
  buyer_name: string
  seller_name: string
  created_at: string
}

@Entry
@Component
struct AdminOrderListPage {
  @State orders: OrderItem[] = []
  @State loading: boolean = true

  private statusMap: Record<number, string> = { 0: '待确认', 1: '已确认', 2: '已看货', 3: '已完成', 4: '已取消' }
  private statusColor: Record<number, string> = { 0: '#FA8C16', 1: '#1890FF', 2: '#722ED1', 3: '#52C41A', 4: '#999999' }

  aboutToAppear(): void {
    this.loadOrders()
  }

  async loadOrders(): Promise<void> {
    this.loading = true
    const res = await Http.get<OrderItem[]>('/admin/orders')
    this.loading = false
    if (res.code === 200) {
      this.orders = res.data
    }
  }

  @Builder
  orderCard(order: OrderItem) {
    Row() {
      Column() {
        Row() {
          Text(order.order_no)
            .fontSize(11).fontColor(Colors.textMuted)
          Text(this.statusMap[order.status] || '未知')
            .fontSize(10).fontColor('#FFFFFF')
            .backgroundColor(this.statusColor[order.status] || '#999999')
            .padding({ left: 6, right: 6, top: 2, bottom: 2 })
            .borderRadius(4)
            .margin({ left: 8 })
        }
        Text(order.product_title || '商品已删除')
          .fontSize(Fonts.base).fontWeight(FontWeight.Medium).fontColor(Colors.textPrimary)
          .margin({ top: 6 }).maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
        Row({ space: 12 }) {
          Text(`买家: ${order.buyer_name || '未知'}`).fontSize(10).fontColor(Colors.textMuted)
          Text(`卖家: ${order.seller_name || '未知'}`).fontSize(10).fontColor(Colors.textMuted)
        }.margin({ top: 4 })
      }
      .alignItems(HorizontalAlign.Start).layoutWeight(1)

      Text(order.created_at.length > 10 ? order.created_at.substring(0, 10) : '')
        .fontSize(10).fontColor(Colors.textMuted)
    }
    .width('100%').padding(16).borderRadius(Radius.lg)
    .backgroundColor(Colors.bgCard).shadow(Shadow.card)
    .margin({ bottom: 10 })
  }

  build() {
    Column() {
      NavBar({ title: '订单管理', showBack: true, rightText: '刷新',
        onRight: (): void => { this.loadOrders() }
      })

      if (this.loading) {
        Column() {
          LoadingProgress().width(36).height(36).color(Colors.primary)
        }.width('100%').layoutWeight(1).justifyContent(FlexAlign.Center)
      } else if (this.orders.length === 0) {
        Column() {
          Text('📋').fontSize(48)
          Text('暂无订单').fontSize(14).fontColor(Colors.textMuted).margin({ top: 8 })
        }.width('100%').layoutWeight(1).justifyContent(FlexAlign.Center)
      } else {
        List() {
          ForEach(this.orders, (order: OrderItem) => {
            ListItem() { this.orderCard(order) }
          })
        }
        .layoutWeight(1).padding({ left: 16, right: 16, top: 12 })
        .scrollBar(BarState.Off)
      }
    }
    .width('100%').height('100%').backgroundColor(Colors.bgPrimary)
  }
}
