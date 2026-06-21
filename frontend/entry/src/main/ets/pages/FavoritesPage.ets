// pages/FavoritesPage.ets
import { Colors, Radius, Fonts, Shadow } from '../common/DesignSystem'
import { NavBar, EmptyState, PriceDisplay, Tag } from '../common/CommonWidgets'
import { Http } from '../common/ApiService'
import { Product, PageResult } from '../common/Models'
import { global } from '../common/AppStorage'
import { router } from '@kit.ArkUI'

@Entry
@Component
struct FavoritesPage {
  @State products: Product[] = []
  @State loading: boolean = true
  @State removingId: number = -1
  @State animateIn: boolean = false

  aboutToAppear(): void {
    this.loadFavorites()
  }

  async loadFavorites(): Promise<void> {
    if (!global.isLoggedIn) { this.loading = false; return }
    this.loading = true
    const res = await Http.get<PageResult<Product>>('/products/favorites?page=1&size=50')
    this.loading = false
    if (res.code === 200) {
      this.products = res.data.list
      setTimeout((): void => { this.animateIn = true }, 80)
    }
  }

  async removeFavorite(item: Product): Promise<void> {
    this.removingId = item.id
    const body: Record<string, Object> = {}
    const res = await Http.post<Record<string, Object>>(`/products/${item.id}/unfavorite`, body)
    if (res.code === 200) {
      this.products = this.products.filter((p: Product): boolean => p.id !== item.id)
    }
    this.removingId = -1
  }

  getCategoryEmoji(category: string): string {
    const map: Record<string, string> = {
      '教材书籍': '📚', '数码电子': '📱', '生活用品': '🏠',
      '服饰鞋包': '👗', '美妆护肤': '💄', '运动户外': '⚽',
      '食品饮料': '🍪', '其他': '📎'
    }
    return map[category] || '📦'
  }

  getQualityLabel(q: string): string {
    const map: Record<string, string> = {
      '全新': '全新', '九成新': '95新', '八成新': '9成新',
      '七成新': '8成新', '六成新及以下': '7成新'
    }
    return map[q] || q || '95新'
  }

  @Builder
  skeletonCard() {
    Column() {
      Row() {
        Column()
          .width(88).height(88).borderRadius(Radius.lg)
          .backgroundColor('#EBEBF0')
        Column() {
          Column().width('70%').height(14).borderRadius(7).backgroundColor('#EBEBF0').margin({ bottom: 10 })
          Column().width('40%').height(18).borderRadius(9).backgroundColor('#EBEBF0').margin({ bottom: 10 })
          Column().width('50%').height(12).borderRadius(6).backgroundColor('#EBEBF0')
        }
        .layoutWeight(1).margin({ left: 14 }).alignItems(HorizontalAlign.Start)
      }
      .width('100%')
    }
    .width('100%').padding(14).borderRadius(Radius.xl)
    .backgroundColor(Colors.bgCard)
    .margin({ bottom: 12 })
  }

  @Builder
  favCard(item: Product, index: number) {
    Row() {
      // 左侧缩略图
      Stack({ alignContent: Alignment.BottomEnd }) {
        Column() {
          Text(this.getCategoryEmoji(item.category || ''))
            .fontSize(30)
        }
        .width(88).height(88)
        .borderRadius(Radius.lg)
        .backgroundColor('#F4F2FF')
        .justifyContent(FlexAlign.Center)

        // 质量标签
        Text(this.getQualityLabel(item.quality || ''))
          .fontSize(9)
          .fontColor('#FFFFFF')
          .backgroundColor('#8B5CF6')
          .borderRadius({ topLeft: Radius.sm, bottomRight: Radius.lg })
          .padding({ left: 6, right: 6, top: 2, bottom: 2 })
      }

      // 右侧信息
      Column() {
        // 标题行
        Text(item.title)
          .fontSize(15).fontWeight(FontWeight.Medium)
          .fontColor(Colors.textPrimary)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .margin({ bottom: 4 })

        // 描述
        Text(item.description || '卖家很懒，暂无描述~')
          .fontSize(12).fontColor(Colors.textMuted)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .margin({ bottom: 8 })

        // 价格行
        Row() {
          Text('¥')
            .fontSize(12).fontColor('#E74C3C')
            .fontWeight(FontWeight.Bold)
            .margin({ right: 1 })
          Text(`${item.price}`)
            .fontSize(20).fontWeight(FontWeight.Bold)
            .fontColor('#E74C3C')
          if (item.original_price > 0) {
            Text(`¥${item.original_price}`)
              .fontSize(11).fontColor(Colors.textMuted)
              .decoration({ type: TextDecorationType.LineThrough })
              .margin({ left: 6 })
          }
        }
        .margin({ bottom: 6 })

        // 底部信息行
        Row() {
          // 卖家
          Row() {
            Text(item.seller_name?.charAt(0) || '匿')
              .fontSize(9).fontColor('#FFFFFF')
              .width(18).height(18)
              .borderRadius(9)
              .backgroundColor('#C4B5FD')
              .textAlign(TextAlign.Center)
            Text(item.seller_name || '匿名')
              .fontSize(11).fontColor(Colors.textMuted)
              .margin({ left: 4 })
          }

          Blank()

          // 浏览量
          Row() {
            Text('👀').fontSize(10)
            Text(`${item.view_count}`)
              .fontSize(11).fontColor(Colors.textMuted)
              .margin({ left: 2 })
          }
        }
        .width('100%')
      }
      .layoutWeight(1).margin({ left: 12 }).alignItems(HorizontalAlign.Start)
    }
    .width('100%').padding(14).borderRadius(Radius.xl)
    .backgroundColor(Colors.bgCard)
    .shadow({ radius: 8, color: '#0C000000', offsetX: 0, offsetY: 2 })
    .margin({ bottom: 12 })
    .opacity(this.animateIn ? 1 : 0)
    .translate({ y: this.animateIn ? 0 : 30 })
    .animation({ duration: 400, delay: index * 60, curve: Curve.EaseOut })
    .onClick((): void => {
      router.pushUrl({ url: 'pages/ProductDetailPage', params: { productId: `${item.id}` } })
    })
    .gesture(
      LongPressGesture({ repeat: false })
        .onAction(() => {
          this.removeFavorite(item)
        })
    )
  }

  @Builder
  statBar() {
    Row() {
      Row() {
        Text('❤️').fontSize(14)
        Text(` ${this.products.length} `)
          .fontSize(14).fontWeight(FontWeight.Bold).fontColor(Colors.textPrimary)
        Text('件宝贝已收藏')
          .fontSize(13).fontColor(Colors.textMuted)
      }

      Blank()

      if (this.products.length > 0) {
        Text('长按可取消收藏')
          .fontSize(11).fontColor(Colors.textMuted)
          .padding({ left: 8, right: 8, top: 4, bottom: 4 })
          .borderRadius(10)
          .backgroundColor('#F5F3FF')
      }
    }
    .width('100%')
    .padding({ left: 20, right: 20, top: 12, bottom: 12 })
  }

  build() {
    Column() {
      NavBar({ title: '我的收藏', showBack: true })

      if (!global.isLoggedIn) {
        Column() {
          Text('🔒').fontSize(56)
            .margin({ bottom: 16 })
          Text('请先登录')
            .fontSize(18).fontWeight(FontWeight.Medium)
            .fontColor(Colors.textPrimary)
            .margin({ bottom: 8 })
          Text('登录后可查看你收藏的心仪好物')
            .fontSize(13).fontColor(Colors.textMuted)
            .margin({ bottom: 24 })
          Button('去登录')
            .width(160).height(44)
            .fontSize(15)
            .borderRadius(22)
            .backgroundColor('#8B5CF6')
            .onClick((): void => { router.pushUrl({ url: 'pages/LoginPage' }) })
        }
        .layoutWeight(1).justifyContent(FlexAlign.Center)
      } else if (this.loading) {
        Column() {
          ForEach([1, 2, 3], () => {
            this.skeletonCard()
          })
        }
        .width('100%').padding({ left: 16, right: 16, top: 16 })
      } else if (this.products.length === 0) {
        Column() {
          Stack({ alignContent: Alignment.Bottom }) {
            Text('⭐')
              .fontSize(72)
              .opacity(0.15)
              .translate({ y: -30 })
          }
          .width(120).height(90)

          Text('还没有收藏商品')
            .fontSize(18).fontWeight(FontWeight.Medium)
            .fontColor(Colors.textPrimary)
            .margin({ bottom: 8 })
          Text('去首页逛逛，发现好物就收藏吧')
            .fontSize(13).fontColor(Colors.textMuted)
            .margin({ bottom: 28 })

          Button('去首页看看')
            .width(160).height(44)
            .fontSize(15)
            .borderRadius(22)
            .backgroundColor('#8B5CF6')
            .shadow({ radius: 12, color: '#338B5CF6', offsetY: 4 })
            .onClick((): void => { router.back() })
        }
        .layoutWeight(1).justifyContent(FlexAlign.Center)
      } else {
        this.statBar()

        List() {
          ForEach(this.products, (item: Product, index: number) => {
            ListItem() { this.favCard(item, index) }
          })
          // 底部占位
          ListItem() {
            Column().width('100%').height(30)
          }
        }
        .layoutWeight(1)
        .padding({ left: 16, right: 16 })
        .scrollBar(BarState.Off)
        .divider(undefined)
      }
    }
    .width('100%').height('100%').backgroundColor(Colors.bgPrimary)
  }
}