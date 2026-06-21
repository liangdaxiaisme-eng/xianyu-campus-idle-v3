// pages/ProductDetailPage.ets
import { Colors, Radius, Fonts, Shadow } from '../common/DesignSystem'
import { NavBar, Tag, StatusBadge, PriceDisplay, PrimaryButton } from '../common/CommonWidgets'
import { Http, ProductApi, ReviewApi, Product, Review } from '../common/ApiService'
import { global } from '../common/AppStorage'
import { router } from '@kit.ArkUI'
import { promptAction } from '@kit.ArkUI'

interface OrderRequest {
  productId: number
}

@Entry
@Component
struct ProductDetailPage {
  @State product: Product | null = null
  @State loading: boolean = true
  @State isFavorite: boolean = false
  @State favoriteCount: number = 0
  @State reviews: Review[] = []
  @State averageRating: number = 0
  @State currentImageIndex: number = 0

  private productId: number = 0
  private imageTimer: number = -1

  aboutToAppear(): void {
    const params: Record<string, string> = router.getParams() as Record<string, string>
    if (params !== undefined) {
      const idStr: string | undefined = params['productId']
      if (idStr !== undefined) {
        this.productId = parseInt(idStr)
        this.loadProduct()
        this.loadReviews()
      }
    }
  }

  aboutToDisappear(): void {
    if (this.imageTimer >= 0) {
      clearInterval(this.imageTimer)
    }
  }

  async loadProduct(): Promise<void> {
    this.loading = true
    const res = await Http.get<Product>(`/products/${this.productId}`)
    this.loading = false
    if (res.code === 200) {
      this.product = res.data
      this.isFavorite = res.data.isFavorited ?? false
      this.favoriteCount = res.data.favorite_count ?? 0

      if (this.product.images && this.product.images.length > 1) {
        this.imageTimer = setInterval(() => {
          if (this.product && this.product.images) {
            this.currentImageIndex = (this.currentImageIndex + 1) % this.product.images.length
          }
        }, 3000)
      }
    }
  }

  async loadReviews(): Promise<void> {
    const res = await ReviewApi.getProductReviews(this.productId, 1)
    if (res.code === 200) {
      this.reviews = res.data.list.slice(0, 3)
      this.averageRating = res.data.total > 0
        ? this.reviews.reduce((sum, r) => sum + r.rating, 0) / this.reviews.length
        : 0
    }
  }

  async toggleFavorite(): Promise<void> {
    if (!global.isLoggedIn) {
      router.pushUrl({ url: 'pages/LoginPage' })
      return
    }
    const res = await ProductApi.toggleFavorite(this.productId)
    if (res.code === 200) {
      this.isFavorite = res.data.isFavorited
      this.favoriteCount += this.isFavorite ? 1 : -1
    }
  }

  async buyProduct(): Promise<void> {
    if (!global.isLoggedIn) {
      router.pushUrl({ url: 'pages/LoginPage' })
      return
    }
    const orderBody: OrderRequest = { productId: this.productId }
    const res = await Http.post<Object>('/orders', orderBody)
    if (res.code === 200) {
      promptAction.showToast({ message: '下单成功！' })
      this.loadProduct()
    } else {
      promptAction.showToast({ message: res.message || '下单失败' })
    }
  }

  getStatusLabel(status: number): string {
    if (status === 0) return '已下架'
    if (status === 1) return '在售'
    if (status === 2) return '已锁定'
    if (status === 3) return '已售出'
    return '未知'
  }

  getStatusColor(status: number): string {
    if (status === 0) return Colors.textMuted
    if (status === 1) return Colors.success
    if (status === 2) return Colors.warning
    if (status === 3) return Colors.info
    return Colors.textMuted
  }

  getCategoryEmoji(category: string): string {
    const map: Record<string, string> = {
      '教材书籍': '📚', '数码电子': '📱', '生活用品': '🏠',
      '服饰鞋包': '👗', '美妆护肤': '💄', '运动户外': '⚽',
      '食品饮料': '🍜', '其他': '📦'
    }
    return map[category] || '📦'
  }

  @Builder
  imageCarousel() {
    Stack({ alignContent: Alignment.Bottom }) {
      if (this.product && this.product.images && this.product.images.length > 0 && this.product.images[0].length > 0) {
        Image(this.product.images[this.currentImageIndex])
          .width('100%').height(320)
          .objectFit(ImageFit.Cover)
      } else {
        Column() {
          Text(this.product ? this.getCategoryEmoji(this.product.category) : '📷')
            .fontSize(72).opacity(0.3)
          Text('暂无图片').fontSize(Fonts.sm).fontColor(Colors.textMuted)
        }
        .width('100%').height(320)
        .backgroundColor('#F0F0F5')
        .justifyContent(FlexAlign.Center)
      }

      // 图片指示器
      if (this.product && this.product.images && this.product.images.length > 1) {
        Row({ space: 6 }) {
          ForEach(this.product.images, (_: string, index: number) => {
            Circle({ width: this.currentImageIndex === index ? 16 : 6, height: 6 })
              .fill(this.currentImageIndex === index ? Colors.primary : '#FFFFFF80')
              .animation({ duration: 300 })
          })
        }
        .padding({ left: 16, right: 16, bottom: 12 })
      }

      // 图片数量
      if (this.product && this.product.images && this.product.images.length > 0) {
        Text(`${this.currentImageIndex + 1}/${this.product.images.length}`)
          .fontSize(Fonts.xs).fontColor('#FFFFFF')
          .backgroundColor('#00000050').borderRadius(Radius.full)
          .padding({ left: 8, right: 8, top: 2, bottom: 2 })
          .position({ x: 12, y: 12 })
      }
    }
    .width('100%').height(320)
  }

  @Builder
  reviewItem(review: Review) {
    Column() {
      Row() {
        Text(review.reviewerAvatar && review.reviewerAvatar.length > 0 ? review.reviewerAvatar : '👤')
          .fontSize(20).width(36).height(36).borderRadius(Radius.full)
          .backgroundColor(Colors.bgHover).textAlign(TextAlign.Center)
        Column() {
          Text(review.reviewerName || '匿名用户')
            .fontSize(Fonts.sm).fontWeight(FontWeight.Medium).fontColor(Colors.textPrimary)
          Row({ space: 2 }) {
            ForEach([1, 2, 3, 4, 5], (_: number, i: number) => {
              Text(i < review.rating ? '⭐' : '☆').fontSize(12)
            })
          }.margin({ top: 2 })
        }.alignItems(HorizontalAlign.Start).margin({ left: 8 })
        Blank()
        Text(review.createdAt ? review.createdAt.substring(0, 10) : '')
          .fontSize(Fonts.xs).fontColor(Colors.textMuted)
      }.width('100%')

      if (review.content && review.content.length > 0) {
        Text(review.content)
          .fontSize(Fonts.sm).fontColor(Colors.textSecondary)
          .margin({ top: 8 }).maxLines(3)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
      }
    }
    .width('100%').padding(12)
    .backgroundColor(Colors.bgPrimary).borderRadius(Radius.md)
    .margin({ bottom: 8 })
  }

  build() {
    Column() {
      NavBar({ title: '', showBack: true })

      if (this.loading) {
        Column() {
          LoadingProgress().width(36).height(36).color(Colors.primary)
          Text('加载中...').fontSize(Fonts.base).fontColor(Colors.textMuted).margin({ top: 8 })
        }.width('100%').height('100%').justifyContent(FlexAlign.Center)
      } else if (this.product !== null) {
        Scroll() {
          Column() {
            // 图片轮播
            this.imageCarousel()

            // 价格与标题
            Column() {
              Row() {
                PriceDisplay({
                  price: this.product.price,
                  originalPrice: this.product.original_price,
                  large: true
                })
                Blank()
                StatusBadge({ text: this.getStatusLabel(this.product.status), color: this.getStatusColor(this.product.status) })
              }.width('100%')

              Text(this.product.title)
                .fontSize(Fonts.xl).fontWeight(FontWeight.Bold)
                .fontColor(Colors.textPrimary).margin({ top: 12 })

              Row({ space: 6 }) {
                Tag({ text: this.product.category, color: Colors.info, bgColor: Colors.infoBg })
                if (this.product.quality && this.product.quality.length > 0) {
                  Tag({ text: this.product.quality, color: Colors.accent, bgColor: '#E8F8F0' })
                }
                Tag({ text: `浏览 ${this.product.view_count}`, color: Colors.textMuted, bgColor: Colors.bgHover })
                Tag({ text: `收藏 ${this.favoriteCount}`, color: Colors.error, bgColor: '#FFF0F0' })
              }.margin({ top: 12 })
            }
            .width('100%').padding(20).borderRadius(Radius.xl)
            .backgroundColor(Colors.bgCard).shadow(Shadow.card).margin({ bottom: 16 })

            // 商品描述
            if (this.product.description && this.product.description.length > 0) {
              Column() {
                Text('商品描述')
                  .fontSize(Fonts.md).fontWeight(FontWeight.Bold).fontColor(Colors.textPrimary).margin({ bottom: 8 })
                Text(this.product.description)
                  .fontSize(Fonts.base).fontColor(Colors.textSecondary).lineHeight(24)
              }
              .width('100%').padding(20).borderRadius(Radius.xl)
              .backgroundColor(Colors.bgCard).shadow(Shadow.card)
              .alignItems(HorizontalAlign.Start).margin({ bottom: 16 })
            }

            // 商品信息卡片
            Column() {
              Text('商品信息')
                .fontSize(Fonts.md).fontWeight(FontWeight.Bold)
                .fontColor(Colors.textPrimary).margin({ bottom: 12 }).alignSelf(ItemAlign.Start)

              Row() {
                Text('分类').fontSize(Fonts.sm).fontColor(Colors.textMuted).width(70)
                Text(this.product.category || '未分类').fontSize(Fonts.sm).fontColor(Colors.textPrimary)
              }.width('100%').padding({ bottom: 8 })

              Row() {
                Text('成色').fontSize(Fonts.sm).fontColor(Colors.textMuted).width(70)
                Text(this.product.quality || '未知').fontSize(Fonts.sm).fontColor(Colors.textPrimary)
              }.width('100%').padding({ bottom: 8 })

              Row() {
                Text('发布时间').fontSize(Fonts.sm).fontColor(Colors.textMuted).width(70)
                Text(this.product.created_at ? this.product.created_at.substring(0, 16) : '').fontSize(Fonts.sm).fontColor(Colors.textPrimary)
              }.width('100%').padding({ bottom: 8 })

              Row() {
                Text('浏览量').fontSize(Fonts.sm).fontColor(Colors.textMuted).width(70)
                Text(`${this.product.view_count} 次`).fontSize(Fonts.sm).fontColor(Colors.textPrimary)
              }.width('100%')
            }
            .width('100%').padding(20).borderRadius(Radius.xl)
            .backgroundColor(Colors.bgCard).shadow(Shadow.card).margin({ bottom: 16 })

            // 卖家信息
            Column() {
              Text('卖家信息')
                .fontSize(Fonts.md).fontWeight(FontWeight.Bold)
                .fontColor(Colors.textPrimary).margin({ bottom: 12 }).alignSelf(ItemAlign.Start)
              Row() {
                Text(this.product.seller_avatar && this.product.seller_avatar.length > 0 ? this.product.seller_avatar : '👤')
                  .fontSize(24).width(50).height(50).borderRadius(Radius.full)
                  .backgroundColor(Colors.bgHover).textAlign(TextAlign.Center)
                Column() {
                  Text(this.product.seller_name || '匿名用户')
                    .fontSize(Fonts.base).fontWeight(FontWeight.Medium).fontColor(Colors.textPrimary)
                  Text(this.product.seller_campus || '未知校区')
                    .fontSize(Fonts.sm).fontColor(Colors.textMuted).margin({ top: 4 })
                  if (this.product.seller_phone && this.product.seller_phone.length > 0) {
                    Text(`📱 ${this.product.seller_phone}`)
                      .fontSize(Fonts.sm).fontColor(Colors.textSecondary).margin({ top: 2 })
                  }
                }.alignItems(HorizontalAlign.Start).margin({ left: 12 })
                Blank()
                Text('联系卖家')
                  .fontSize(Fonts.sm).fontColor(Colors.primary)
                  .backgroundColor(Colors.primaryLight).borderRadius(Radius.md)
                  .padding({ left: 12, right: 12, top: 6, bottom: 6 })
                  .onClick((): void => {
                    if (this.product) {
                      router.pushUrl({
                        url: 'pages/ChatPage',
                        params: { userId: `${this.product.seller_id}`, userName: this.product.seller_name }
                      })
                    }
                  })
              }.width('100%')
            }
            .width('100%').padding(20).borderRadius(Radius.xl)
            .backgroundColor(Colors.bgCard).shadow(Shadow.card).margin({ bottom: 16 })

            // 评价区域
            Column() {
              Row() {
                Text('商品评价')
                  .fontSize(Fonts.md).fontWeight(FontWeight.Bold).fontColor(Colors.textPrimary)
                Blank()
                if (this.reviews.length > 0) {
                  Row({ space: 4 }) {
                    Text('⭐').fontSize(14)
                    Text(`${this.averageRating.toFixed(1)}`)
                      .fontSize(Fonts.sm).fontColor(Colors.warning)
                    Text(`(${this.reviews.length}条)`)
                      .fontSize(Fonts.xs).fontColor(Colors.textMuted)
                  }
                }
              }.width('100%').margin({ bottom: 12 })

              if (this.reviews.length === 0) {
                Text('暂无评价')
                  .fontSize(Fonts.sm).fontColor(Colors.textMuted)
                  .padding({ top: 20, bottom: 20 })
              } else {
                ForEach(this.reviews, (review: Review) => {
                  this.reviewItem(review)
                })
              }
            }
            .width('100%').padding(20).borderRadius(Radius.xl)
            .backgroundColor(Colors.bgCard).shadow(Shadow.card).margin({ bottom: 100 })
          }
          .padding({ left: 16, right: 16, top: 8, bottom: 40 })
        }.layoutWeight(1).scrollBar(BarState.Off)

        // 底部操作栏
        Row() {
          Column() {
            Text(this.isFavorite ? '❤️' : '🤍').fontSize(20)
            Text(this.isFavorite ? '已收藏' : '收藏')
              .fontSize(10).fontColor(Colors.textMuted).margin({ top: 2 })
          }
          .width(50)
          .onClick((): void => { this.toggleFavorite() })

          Row() {
            Text('💬').fontSize(18).margin({ right: 6 })
            Text('咨询')
              .fontSize(Fonts.base).fontColor(Colors.textPrimary)
          }
          .height(44).padding({ left: 16, right: 16 })
          .borderRadius(Radius.full).backgroundColor(Colors.bgHover)
          .onClick((): void => {
            if (this.product) {
              router.pushUrl({
                url: 'pages/ChatPage',
                params: { userId: `${this.product.seller_id}`, userName: this.product.seller_name }
              })
            }
          })

          Blank()

          if (this.product.status === 1) {
            Button('立即购买')
              .height(44).type(ButtonType.Capsule)
              .backgroundColor(Colors.primary).fontColor('#FFFFFF')
              .fontSize(Fonts.base).fontWeight(FontWeight.Bold)
              .shadow({ radius: 8, color: '#40FF6B35', offsetX: 0, offsetY: 2 })
              .onClick((): void => { this.buyProduct() })
          } else if (this.product.status === 2) {
            Button('已被锁定')
              .height(44).type(ButtonType.Capsule)
              .backgroundColor(Colors.textMuted).fontColor('#FFFFFF')
              .fontSize(Fonts.base).enabled(false)
          } else if (this.product.status === 3) {
            Button('已售出')
              .height(44).type(ButtonType.Capsule)
              .backgroundColor(Colors.textMuted).fontColor('#FFFFFF')
              .fontSize(Fonts.base).enabled(false)
          }
        }
        .width('100%').height(72)
        .padding({ left: 20, right: 20 })
        .backgroundColor('#FFFFFF')
        .border({ width: { top: 0.5 }, color: Colors.divider })
        .alignItems(VerticalAlign.Center)
      }
    }
    .width('100%').height('100%').backgroundColor(Colors.bgPrimary)
  }
}
