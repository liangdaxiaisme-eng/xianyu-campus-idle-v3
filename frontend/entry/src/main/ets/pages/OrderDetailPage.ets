// pages/OrderDetailPage.ets
import { Colors, Radius, Fonts, Shadow } from '../common/DesignSystem'
import { NavBar, EmptyState, StatusBadge, PriceDisplay, PrimaryButton } from '../common/CommonWidgets'
import { Http, ReviewApi, Order, ApiRes, ReviewCreateResult } from '../common/ApiService'
import { global } from '../common/AppStorage'
import { router } from '@kit.ArkUI'
import { promptAction } from '@kit.ArkUI'

// 订单状态枚举
const OrderStatusPending: number = 0
const OrderStatusOfflineDeal: number = 1
const OrderStatusSellerDone: number = 2
const OrderStatusBuyerConfirmed: number = 3
const OrderStatusCancelled: number = 4

function getOrderStatusLabel(status: number): string {
  if (status === OrderStatusPending) return '待卖家确认'
  if (status === OrderStatusOfflineDeal) return '线下交易中'
  if (status === OrderStatusSellerDone) return '交易完成'
  if (status === OrderStatusBuyerConfirmed) return '已确认收货'
  if (status === OrderStatusCancelled) return '已取消'
  return '未知'
}

function getOrderStatusColor(status: number): string {
  if (status === OrderStatusPending) return Colors.warning
  if (status === OrderStatusOfflineDeal) return Colors.info
  if (status === OrderStatusSellerDone) return Colors.accent
  if (status === OrderStatusBuyerConfirmed) return Colors.success
  if (status === OrderStatusCancelled) return Colors.textMuted
  return Colors.textMuted
}

@Entry
@Component
struct OrderDetailPage {
  @State order: Order | null = null
  @State loading: boolean = true
  @State isBuyer: boolean = false
  @State isSeller: boolean = false
  @State showReviewDialog: boolean = false
  @State reviewRating: number = 5
  @State reviewContent: string = ''
  @State reviewType: string = 'BUYER_TO_SELLER'
  @State buyerReviewed: boolean = false
  @State sellerReviewed: boolean = false

  private orderId: number = 0

  aboutToAppear(): void {
    const params: Record<string, string> = router.getParams() as Record<string, string>
    if (params !== undefined) {
      const idStr: string | undefined = params['orderId']
      if (idStr !== undefined) {
        this.orderId = parseInt(idStr)
        this.loadOrder()
        this.loadReviewStatus()
      }
    }
  }

  async loadOrder(): Promise<void> {
    this.loading = true
    const res = await Http.get<Order>(`/orders/${this.orderId}`)
    this.loading = false
    if (res.code === 200) {
      this.order = res.data
      const userId = global.currentUser?.id ?? 0
      this.isBuyer = this.order.buyer_id === userId
      this.isSeller = this.order.seller_id === userId
    }
  }

  async loadReviewStatus(): Promise<void> {
    const res = await ReviewApi.getOrderReviewStatus(this.orderId)
    if (res.code === 200) {
      this.buyerReviewed = res.data.buyerReviewed
      this.sellerReviewed = res.data.sellerReviewed
    }
  }

  async sellerConfirm(): Promise<void> {
    const res = await Http.put<Object>(`/orders/${this.orderId}/seller-confirm`)
    if (res.code === 200) {
      promptAction.showToast({ message: '已确认，请线下交易' })
      this.loadOrder()
    } else {
      promptAction.showToast({ message: res.message || '操作失败' })
    }
  }

  async sellerCancel(): Promise<void> {
    AlertDialog.show({
      title: '确认取消',
      message: '确定要取消订单吗？商品将恢复在售状态。',
      primaryButton: { value: '取消', action: (): void => {} },
      secondaryButton: {
        value: '确定取消',
        fontColor: Colors.error,
        action: async (): Promise<void> => {
          const res = await Http.put<Object>(`/orders/${this.orderId}/seller-cancel`)
          if (res.code === 200) {
            promptAction.showToast({ message: '已取消订单' })
            this.loadOrder()
          } else {
            promptAction.showToast({ message: res.message || '操作失败' })
          }
        }
      }
    })
  }

  async sellerRelease(sold: boolean): Promise<void> {
    const res = await Http.put<Object>(`/orders/${this.orderId}/seller-release?sold=${sold}`)
    if (res.code === 200) {
      promptAction.showToast({ message: sold ? '已标记为已售' : '已解除锁定' })
      this.loadOrder()
    } else {
      promptAction.showToast({ message: res.message || '操作失败' })
    }
  }

  async buyerConfirm(): Promise<void> {
    AlertDialog.show({
      title: '确认收货',
      message: '确定已收到商品吗？',
      primaryButton: { value: '取消', action: (): void => {} },
      secondaryButton: {
        value: '确认收货',
        fontColor: Colors.success,
        action: async (): Promise<void> => {
          const res = await Http.put<Object>(`/orders/${this.orderId}/buyer-confirm`)
          if (res.code === 200) {
            promptAction.showToast({ message: '交易完成' })
            this.loadOrder()
          } else {
            promptAction.showToast({ message: res.message || '操作失败' })
          }
        }
      }
    })
  }

  async buyerCancel(): Promise<void> {
    AlertDialog.show({
      title: '取消订单',
      message: '确定要取消订单吗？',
      primaryButton: { value: '取消', action: (): void => {} },
      secondaryButton: {
        value: '确定取消',
        fontColor: Colors.error,
        action: async (): Promise<void> => {
          const res = await Http.put<Object>(`/orders/${this.orderId}/buyer-cancel`)
          if (res.code === 200) {
            promptAction.showToast({ message: '已取消订单' })
            this.loadOrder()
          } else {
            promptAction.showToast({ message: res.message || '操作失败' })
          }
        }
      }
    })
  }

  openReviewDialog(type: string): void {
    this.reviewType = type
    this.reviewRating = 5
    this.reviewContent = ''
    this.showReviewDialog = true
  }

  async submitReview(): Promise<void> {
    let res: ApiRes<ReviewCreateResult>
    if (this.reviewType === 'BUYER_TO_SELLER') {
      res = await ReviewApi.createReview(this.orderId, this.reviewRating, this.reviewContent, '[]')
    } else {
      res = await ReviewApi.createSellerReview(this.orderId, this.reviewRating, this.reviewContent, '[]')
    }

    if (res.code === 200) {
      promptAction.showToast({ message: '评价成功' })
      this.showReviewDialog = false
      this.loadReviewStatus()
    } else {
      promptAction.showToast({ message: res.message.length > 0 ? res.message : '评价失败' })
    }
  }

  canReview(): boolean {
    if (this.order === null) return false
    return this.order.status === OrderStatusSellerDone ||
           this.order.status === OrderStatusBuyerConfirmed
  }

  @Builder
  infoRow(label: string, value: string) {
    Row() {
      Text(label).fontSize(Fonts.base).fontColor(Colors.textSecondary).width(80)
      Text(value).fontSize(Fonts.base).fontColor(Colors.textPrimary).fontWeight(FontWeight.Medium)
    }.width('100%').padding({ top: 8, bottom: 8 })
  }

  @Builder
  reviewDialog() {
    Column() {
      Column() {
        Text(this.reviewType === 'BUYER_TO_SELLER' ? '评价卖家' : '评价买家')
          .fontSize(Fonts.lg).fontWeight(FontWeight.Bold).fontColor(Colors.textPrimary)
          .margin({ bottom: 20 })

        // 评分
        Column() {
          Text('评分').fontSize(Fonts.base).fontColor(Colors.textSecondary).margin({ bottom: 8 })
          Row({ space: 8 }) {
            ForEach([1, 2, 3, 4, 5], (_: number, i: number) => {
              Text(i < this.reviewRating ? '⭐' : '☆')
                .fontSize(32)
                .onClick((): void => { this.reviewRating = i + 1 })
            })
          }
        }.width('100%').margin({ bottom: 20 })

        // 评价内容
        TextArea({ placeholder: '写下你的评价...', text: this.reviewContent })
          .width('100%').height(120).fontSize(Fonts.base)
          .backgroundColor(Colors.bgPrimary).borderRadius(Radius.md)
          .padding(12).border({ width: 0 })
          .onChange((v: string): void => { this.reviewContent = v })

        // 提交按钮
        Row() {
          Button('取消')
            .layoutWeight(1).height(44).type(ButtonType.Capsule)
            .backgroundColor(Colors.bgHover).fontColor(Colors.textSecondary)
            .margin({ right: 8 })
            .onClick((): void => { this.showReviewDialog = false })

          Button('提交评价')
            .layoutWeight(1).height(44).type(ButtonType.Capsule)
            .backgroundColor(Colors.primary).fontColor('#FFFFFF')
            .fontWeight(FontWeight.Bold)
            .onClick((): void => { this.submitReview() })
        }
        .width('100%').margin({ top: 20 })
      }
      .width('90%').padding(24).borderRadius(Radius.xl)
      .backgroundColor(Colors.bgCard)
    }
    .width('100%').height('100%')
    .backgroundColor('#00000066')
    .justifyContent(FlexAlign.Center)
    .position({ x: 0, y: 0 })
  }

  build() {
    Column() {
      NavBar({ title: '订单详情', showBack: true })

      if (this.loading) {
        Column() {
          Text('加载中...').fontSize(Fonts.base).fontColor(Colors.textMuted)
        }.width('100%').height('100%').justifyContent(FlexAlign.Center)
      } else if (this.order === null) {
        EmptyState({ icon: '❌', title: '订单不存在', subtitle: '' })
      } else {
        Scroll() {
          Column() {
            // 状态卡片
            Column() {
              StatusBadge({
                text: getOrderStatusLabel(this.order.status),
                color: getOrderStatusColor(this.order.status)
              })
              Text(this.order.order_no)
                .fontSize(Fonts.sm).fontColor(Colors.textMuted).margin({ top: 8 })
            }
            .width('100%').padding(24).borderRadius(Radius.xl)
            .backgroundColor(Colors.bgCard).shadow(Shadow.card).margin({ bottom: 16 })

            // 商品信息
            Column() {
              Text('商品信息')
                .fontSize(Fonts.md).fontWeight(FontWeight.Bold)
                .fontColor(Colors.textPrimary).margin({ bottom: 12 })
              Row() {
                Column()
                  .width(80).height(80).borderRadius(Radius.md)
                  .backgroundColor('#F0F0F5')
                Column() {
                  Text(this.order.product_title)
                    .fontSize(Fonts.base).fontWeight(FontWeight.Medium)
                    .fontColor(Colors.textPrimary).maxLines(2)
                  PriceDisplay({ price: this.order.product_price })
                }
                .layoutWeight(1).margin({ left: 12 }).alignItems(HorizontalAlign.Start)
              }
              .onClick((): void => {
                router.pushUrl({
                  url: 'pages/ProductDetailPage',
                  params: { productId: `${this.order!.product_id}` }
                })
              })
            }
            .width('100%').padding(20).borderRadius(Radius.xl)
            .backgroundColor(Colors.bgCard).shadow(Shadow.card).margin({ bottom: 16 })

            // 订单信息
            Column() {
              Text('订单信息')
                .fontSize(Fonts.md).fontWeight(FontWeight.Bold)
                .fontColor(Colors.textPrimary).margin({ bottom: 8 })
              this.infoRow('买家', this.order.buyer_name)
              this.infoRow('卖家', this.order.seller_name)
              this.infoRow('下单时间', this.order.created_at.length > 16 ? this.order.created_at.substring(0, 16) : this.order.created_at)
              if (this.order.remark.length > 0) {
                this.infoRow('备注', this.order.remark)
              }
            }
            .width('100%').padding(20).borderRadius(Radius.xl)
            .backgroundColor(Colors.bgCard).shadow(Shadow.card).margin({ bottom: 16 })

            // 评价区域
            if (this.canReview()) {
              Column() {
                Row() {
                  Text('评价')
                    .fontSize(Fonts.md).fontWeight(FontWeight.Bold)
                    .fontColor(Colors.textPrimary)
                  Blank()
                }.width('100%').margin({ bottom: 12 })

                if (this.isBuyer && !this.buyerReviewed) {
                  Button('评价卖家')
                    .width('100%').height(40).type(ButtonType.Capsule)
                    .backgroundColor(Colors.primaryLight).fontColor(Colors.primary)
                    .fontSize(Fonts.base)
                    .onClick((): void => { this.openReviewDialog('BUYER_TO_SELLER') })
                } else if (this.isBuyer && this.buyerReviewed) {
                  Text('✅ 已评价卖家')
                    .fontSize(Fonts.sm).fontColor(Colors.accent)
                }

                if (this.isSeller && !this.sellerReviewed) {
                  Button('评价买家')
                    .width('100%').height(40).type(ButtonType.Capsule)
                    .backgroundColor(Colors.accent + '20').fontColor(Colors.accent)
                    .fontSize(Fonts.base)
                    .margin({ top: 8 })
                    .onClick((): void => { this.openReviewDialog('SELLER_TO_BUYER') })
                } else if (this.isSeller && this.sellerReviewed) {
                  Text('✅ 已评价买家')
                    .fontSize(Fonts.sm).fontColor(Colors.accent)
                    .margin({ top: 8 })
                }
              }
              .width('100%').padding(20).borderRadius(Radius.xl)
              .backgroundColor(Colors.bgCard).shadow(Shadow.card).margin({ bottom: 16 })
            }
          }
          .padding({ left: 16, right: 16, top: 8, bottom: 40 })
        }.layoutWeight(1).scrollBar(BarState.Off)

        // 操作按钮
        Column() {
          // 卖家操作
          if (this.isSeller && this.order.status === OrderStatusPending) {
            Row() {
              Button('取消订单')
                .layoutWeight(1).height(44).type(ButtonType.Capsule)
                .backgroundColor(Colors.bgHover).fontColor(Colors.textSecondary)
                .fontSize(Fonts.base).margin({ right: 8 })
                .onClick((): void => { this.sellerCancel() })
              Button('确认交易')
                .layoutWeight(1).height(44).type(ButtonType.Capsule)
                .backgroundColor(Colors.accent).fontColor('#FFFFFF')
                .fontSize(Fonts.base).fontWeight(FontWeight.Bold)
                .onClick((): void => { this.sellerConfirm() })
            }
          }

          if (this.isSeller && this.order.status === OrderStatusOfflineDeal) {
            Row() {
              Button('解除锁定')
                .layoutWeight(1).height(44).type(ButtonType.Capsule)
                .backgroundColor(Colors.bgHover).fontColor(Colors.textSecondary)
                .fontSize(Fonts.base).margin({ right: 8 })
                .onClick((): void => { this.sellerRelease(false) })
              Button('标记已售')
                .layoutWeight(1).height(44).type(ButtonType.Capsule)
                .backgroundColor(Colors.accent).fontColor('#FFFFFF')
                .fontSize(Fonts.base).fontWeight(FontWeight.Bold)
                .onClick((): void => { this.sellerRelease(true) })
            }
          }

          // 买家操作
          if (this.isBuyer && this.order.status === OrderStatusPending) {
            Button('取消订单')
              .width('100%').height(44).type(ButtonType.Capsule)
              .backgroundColor(Colors.bgHover).fontColor(Colors.textSecondary)
              .fontSize(Fonts.base)
              .onClick((): void => { this.buyerCancel() })
          }

          if (this.isBuyer && (this.order.status === OrderStatusOfflineDeal || this.order.status === OrderStatusSellerDone)) {
            Button('确认收货')
              .width('100%').height(44).type(ButtonType.Capsule)
              .backgroundColor(Colors.primary).fontColor('#FFFFFF')
              .fontSize(Fonts.base).fontWeight(FontWeight.Bold)
              .onClick((): void => { this.buyerConfirm() })
          }

          // 联系对方
          Row() {
            Text('💬')
              .fontSize(18).margin({ right: 6 })
            Text(this.isBuyer ? '联系卖家' : '联系买家')
              .fontSize(Fonts.base).fontColor(Colors.primary)
          }
          .margin({ top: 12 })
          .onClick((): void => {
            const otherId = this.isBuyer ? this.order!.seller_id : this.order!.buyer_id
            const otherName = this.isBuyer ? this.order!.seller_name : this.order!.buyer_name
            router.pushUrl({
              url: 'pages/ChatPage',
              params: { userId: `${otherId}`, userName: otherName }
            })
          })
        }
        .width('100%').padding(16).backgroundColor('#FFFFFF')
        .border({ width: { top: 0.5 }, color: Colors.divider })

        // 评价弹窗
        if (this.showReviewDialog) {
          this.reviewDialog()
        }
      }
    }
    .width('100%').height('100%').backgroundColor(Colors.bgPrimary)
  }
}
