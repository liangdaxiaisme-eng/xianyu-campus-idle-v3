// pages/MyProductsPage.ets
import { Colors, Radius, Fonts, Shadow } from '../common/DesignSystem'
import { NavBar, EmptyState, PriceDisplay, Tag } from '../common/CommonWidgets'
import { Http, ProductApi, Product, PageResult } from '../common/ApiService'
import { global } from '../common/AppStorage'
import { router } from '@kit.ArkUI'
import { promptAction } from '@kit.ArkUI'

@Entry
@Component
struct MyProductsPage {
  @State products: Product[] = []
  @State loading: boolean = false
  @State currentFilter: string = 'all'

  aboutToAppear(): void {
    this.loadMyProducts()
  }

  async loadMyProducts(): Promise<void> {
    if (!global.isLoggedIn) return
    this.loading = true
    const res = await Http.get<PageResult<Product>>('/products/my?page=1&size=50')
    this.loading = false
    if (res.code === 200) {
      this.products = res.data.list
    }
  }

  getFilteredProducts(): Product[] {
    if (this.currentFilter === 'all') return this.products
    let targetStatus: number = -1
    if (this.currentFilter === 'selling') targetStatus = 1
    else if (this.currentFilter === 'locked') targetStatus = 2
    else if (this.currentFilter === 'sold') targetStatus = 3
    else if (this.currentFilter === 'offline') targetStatus = 0
    return this.products.filter((p: Product) => p.status === targetStatus)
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
    if (status === 1) return Colors.accent
    if (status === 2) return Colors.warning
    if (status === 3) return Colors.info
    return Colors.textMuted
  }

  handleAction(item: Product, actionIndex: number): void {
    if (item.status === 1) {
      if (actionIndex === 0) {
        router.pushUrl({
          url: 'pages/PublishPage',
          params: { editProductId: `${item.id}` }
        })
      } else if (actionIndex === 1) {
        this.offlineProduct(item.id)
      }
    } else if (item.status === 0) {
      if (actionIndex === 0) {
        this.onlineProduct(item.id)
      } else if (actionIndex === 1) {
        this.deleteProduct(item.id)
      }
    }
  }

  async offlineProduct(id: number): Promise<void> {
    const res = await ProductApi.offline(id)
    if (res.code === 200) {
      promptAction.showToast({ message: '已下架' })
      this.loadMyProducts()
    } else {
      promptAction.showToast({ message: res.message })
    }
  }

  async onlineProduct(id: number): Promise<void> {
    const res = await ProductApi.online(id)
    if (res.code === 200) {
      promptAction.showToast({ message: '已重新上架' })
      this.loadMyProducts()
    } else {
      promptAction.showToast({ message: res.message })
    }
  }

  async deleteProduct(id: number): Promise<void> {
    AlertDialog.show({
      title: '确认删除',
      message: '删除后无法恢复，确定要删除吗？',
      primaryButton: {
        value: '取消',
        action: (): void => {}
      },
      secondaryButton: {
        value: '删除',
        fontColor: Colors.error,
        action: async (): Promise<void> => {
          const res = await ProductApi.delete(id)
          if (res.code === 200) {
            promptAction.showToast({ message: '已删除' })
            this.loadMyProducts()
          } else {
            promptAction.showToast({ message: res.message })
          }
        }
      }
    })
  }

  showProductActions(item: Product): void {
    if (item.status === 1) {
      AlertDialog.show({
        title: '商品操作',
        message: '选择操作',
        primaryButton: {
          value: '编辑',
          action: (): void => { this.handleAction(item, 0) }
        },
        secondaryButton: {
          value: '下架',
          fontColor: Colors.warning,
          action: (): void => { this.handleAction(item, 1) }
        }
      })
    } else if (item.status === 0) {
      AlertDialog.show({
        title: '商品操作',
        message: '选择操作',
        primaryButton: {
          value: '上架',
          action: (): void => { this.handleAction(item, 0) }
        },
        secondaryButton: {
          value: '删除',
          fontColor: Colors.error,
          action: (): void => { this.handleAction(item, 1) }
        }
      })
    }
  }

  @Builder
  filterTabs() {
    Row({ space: 12 }) {
      ForEach([
        { key: 'all', label: '全部' },
        { key: 'selling', label: '在售' },
        { key: 'locked', label: '锁定' },
        { key: 'sold', label: '已售' },
        { key: 'offline', label: '下架' }
      ], (tab: FilterTab) => {
        Text(tab.label)
          .fontSize(Fonts.sm)
          .fontColor(this.currentFilter === tab.key ? '#FFFFFF' : Colors.textSecondary)
          .backgroundColor(this.currentFilter === tab.key ? Colors.primary : Colors.bgHover)
          .borderRadius(Radius.full)
          .padding({ left: 14, right: 14, top: 6, bottom: 6 })
          .onClick((): void => { this.currentFilter = tab.key })
      })
    }
    .width('100%').padding({ left: 16, right: 16, top: 12, bottom: 12 })
  }

  @Builder
  productRow(item: Product) {
    Row() {
      if (item.images.length > 0 && item.images[0].length > 0) {
        Image(item.images[0])
          .width(80).height(80)
          .objectFit(ImageFit.Cover)
          .borderRadius(Radius.md)
      } else {
        Column()
          .width(80).height(80).borderRadius(Radius.md)
          .backgroundColor('#F0F0F5')
      }

      Column() {
        Text(item.title)
          .fontSize(Fonts.base).fontWeight(FontWeight.Medium)
          .fontColor(Colors.textPrimary).maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })

        Row() {
          PriceDisplay({ price: item.price, originalPrice: item.original_price })
          Blank()
          Tag({
            text: this.getStatusLabel(item.status),
            color: this.getStatusColor(item.status),
            bgColor: `${this.getStatusColor(item.status)}15`
          })
        }.width('100%').margin({ top: 6 })

        Row() {
          Text(`${item.view_count}浏览`)
            .fontSize(Fonts.xs).fontColor(Colors.textMuted)
          Text(`·${item.created_at.substring(5, 10)}`)
            .fontSize(Fonts.xs).fontColor(Colors.textMuted)
        }.margin({ top: 4 })
      }
      .layoutWeight(1).margin({ left: 12 }).alignItems(HorizontalAlign.Start)

      Column() {
        if (item.status === 1) {
          Text('管理')
            .fontSize(Fonts.xs).fontColor(Colors.primary)
            .padding({ left: 10, right: 10, top: 4, bottom: 4 })
            .borderRadius(Radius.sm).backgroundColor(Colors.primaryLight)
        } else if (item.status === 0) {
          Text('操作')
            .fontSize(Fonts.xs).fontColor(Colors.warning)
            .padding({ left: 10, right: 10, top: 4, bottom: 4 })
            .borderRadius(Radius.sm).backgroundColor('#FFF3E0')
        }
      }
    }
    .width('100%').padding(16).borderRadius(Radius.xl)
    .backgroundColor(Colors.bgCard).shadow(Shadow.card).margin({ bottom: 12 })
    .onClick((): void => { this.showProductActions(item) })
  }

  build() {
    Column() {
      NavBar({ title: '我的发布', showBack: true })

      if (!global.isLoggedIn) {
        EmptyState({ icon: '🔒', title: '请先登录', subtitle: '' })
      } else {
        this.filterTabs()

        if (this.getFilteredProducts().length === 0 && !this.loading) {
          EmptyState({
            icon: '📦',
            title: this.currentFilter === 'all' ? '还没有发布过商品' : '没有该状态的商品',
            subtitle: this.currentFilter === 'all' ? '去发布你的第一件闲置吧' : ''
          })
        } else {
          List() {
            ForEach(this.getFilteredProducts(), (item: Product) => {
              ListItem() { this.productRow(item) }
            })
          }
          .layoutWeight(1).padding({ left: 16, right: 16, top: 12 })
          .scrollBar(BarState.Off).divider(undefined)
        }
      }
    }
    .width('100%').height('100%').backgroundColor(Colors.bgPrimary)
  }
}

interface FilterTab {
  key: string
  label: string
}
