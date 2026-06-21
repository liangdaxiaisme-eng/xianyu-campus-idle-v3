// pages/AdminProductList.ets
import { Colors, Radius, Fonts, Shadow } from '../common/DesignSystem'
import { NavBar } from '../common/CommonWidgets'
import { Http } from '../common/ApiService'
import { promptAction } from '@kit.ArkUI'

interface ProductItem {
  id: number
  title: string
  price: number
  category: string
  status: number
  view_count: number
  seller_name: string
  created_at: string
}

@Entry
@Component
struct AdminProductListPage {
  @State products: ProductItem[] = []
  @State loading: boolean = true

  aboutToAppear(): void {
    this.loadProducts()
  }

  async loadProducts(): Promise<void> {
    this.loading = true
    const res = await Http.get<ProductItem[]>('/admin/products')
    this.loading = false
    if (res.code === 200) {
      this.products = res.data
    }
  }

  async toggleProduct(product: ProductItem): Promise<void> {
    const action = product.status === 1 ? 'offline' : 'online'
    const res = await Http.put<Object>(`/admin/products/${product.id}/${action}`)
    if (res.code === 200) {
      product.status = product.status === 1 ? 0 : 1
      promptAction.showToast({ message: action === 'offline' ? '已下架' : '已上架' })
    }
  }

  async deleteProduct(product: ProductItem): Promise<void> {
    const res = await Http.del<Object>(`/admin/products/${product.id}`)
    if (res.code === 200) {
      const idx = this.products.indexOf(product)
      if (idx >= 0) {
        this.products.splice(idx, 1)
      }
      promptAction.showToast({ message: '已删除' })
    }
  }

  @Builder
  productCard(product: ProductItem) {
    Row() {
      Column() {
        Text(product.title)
          .fontSize(Fonts.base).fontWeight(FontWeight.Medium).fontColor(Colors.textPrimary)
          .maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
        Row({ space: 8 }) {
          Text(`¥${product.price}`).fontSize(13).fontColor(Colors.error).fontWeight(FontWeight.Bold)
          Text(product.category).fontSize(10).fontColor(Colors.textMuted)
            .backgroundColor(Colors.bgHover).padding({ left: 6, right: 6, top: 2, bottom: 2 }).borderRadius(4)
          Text(`${product.view_count}浏览`).fontSize(10).fontColor(Colors.textMuted)
        }.margin({ top: 6 })
        Text(`卖家: ${product.seller_name || '未知'}`).fontSize(10).fontColor(Colors.textMuted).margin({ top: 4 })
      }
      .alignItems(HorizontalAlign.Start).layoutWeight(1)

      Column({ space: 6 }) {
        Text(product.status === 1 ? '在售' : product.status === 0 ? '下架' : '已售')
          .fontSize(10)
          .fontColor(product.status === 1 ? '#52C41A' : product.status === 0 ? Colors.textMuted : '#FA8C16')
        Text(product.status === 1 ? '下架' : '上架')
          .fontSize(10).fontColor(Colors.primary)
          .onClick((): void => { this.toggleProduct(product) })
        Text('删除')
          .fontSize(10).fontColor(Colors.error)
          .onClick((): void => { this.deleteProduct(product) })
      }.alignItems(HorizontalAlign.Center)
    }
    .width('100%').padding(16).borderRadius(Radius.lg)
    .backgroundColor(Colors.bgCard).shadow(Shadow.card)
    .margin({ bottom: 10 })
  }

  build() {
    Column() {
      NavBar({ title: '商品管理', showBack: true, rightText: '刷新',
        onRight: (): void => { this.loadProducts() }
      })

      if (this.loading) {
        Column() {
          LoadingProgress().width(36).height(36).color(Colors.primary)
        }.width('100%').layoutWeight(1).justifyContent(FlexAlign.Center)
      } else {
        List() {
          ForEach(this.products, (product: ProductItem) => {
            ListItem() { this.productCard(product) }
          })
        }
        .layoutWeight(1).padding({ left: 16, right: 16, top: 12 })
        .scrollBar(BarState.Off)
      }
    }
    .width('100%').height('100%').backgroundColor(Colors.bgPrimary)
  }
}
