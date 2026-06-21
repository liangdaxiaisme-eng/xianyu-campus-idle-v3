// pages/HomePage.ets
import { Colors, Radius, Fonts, Shadow } from '../common/DesignSystem'
import { Http, SearchApi, Product, Category } from '../common/ApiService'
import { SearchBar, Tag, EmptyState } from '../common/CommonWidgets'
import { router } from '@kit.ArkUI'

@Entry
@Component
struct HomePage {
  @State products: Product[] = []
  @State pairedProducts: Product[][] = []
  @State categories: Category[] = []
  @State selectedCat: string = '全部'
  @State keyword: string = ''
  @State loading: boolean = false
  @State sortMode: string = 'latest'
  @State bannerIndex: number = 0
  @State hotKeywords: string[] = []
  @State showSearchPanel: boolean = false
  @State searchHistory: string[] = []

  private bannerTimer: number = -1

  aboutToAppear(): void {
    this.loadCategories()
    this.loadProducts()
    this.loadHotKeywords()
    this.bannerTimer = setInterval((): void => {
      this.bannerIndex = (this.bannerIndex + 1) % 3
    }, 4000)
  }

  aboutToDisappear(): void {
    if (this.bannerTimer >= 0) {
      clearInterval(this.bannerTimer)
    }
  }

  updatePairedProducts(): void {
    let pairs: Product[][] = []
    for (let i = 0; i < this.products.length; i += 2) {
      if (i + 1 < this.products.length) {
        pairs.push([this.products[i], this.products[i + 1]])
      } else {
        pairs.push([this.products[i]])
      }
    }
    this.pairedProducts = pairs
  }

  async loadCategories(): Promise<void> {
    const res = await Http.get<Category[]>('/products/meta/categories')
    if (res.code === 200) {
      const allCat: Category = { name: '全部', icon: '🔥' }
      this.categories = [allCat, ...res.data]
    }
  }

  async loadProducts(): Promise<void> {
    this.loading = true
    let url: string = '/products?page=1&size=20'
    if (this.selectedCat !== '全部') {
      url += `&category=${this.selectedCat}`
    }
    if (this.keyword.length > 0) {
      url += `&keyword=${this.keyword}`
    }
    if (this.sortMode === 'price_asc') {
      url += '&sort=price_asc'
    } else if (this.sortMode === 'price_desc') {
      url += '&sort=price_desc'
    } else if (this.sortMode === 'hot') {
      url += '&sort=views'
    }

    const res = await Http.get<ProductListResponse>(url)
    this.loading = false
    if (res.code === 200) {
      this.products = res.data.list
      this.updatePairedProducts()
    }
  }

  async loadHotKeywords(): Promise<void> {
    const res = await SearchApi.getHotKeywords()
    if (res.code === 200) {
      this.hotKeywords = res.data.keywords
    }
  }

  async loadRecommendations(): Promise<void> {
    this.loading = true
    const res = await SearchApi.getRecommendations(1)
    this.loading = false
    if (res.code === 200) {
      this.products = res.data.list
      this.updatePairedProducts()
    }
  }

  doSearch(kw: string): void {
    if (kw.length === 0) return
    this.keyword = kw
    this.showSearchPanel = false
    this.loadProducts()
  }

  @Builder
  bannerSlide(emoji: string, title: string, subtitle: string, bg: string) {
    Column() {
      Row() {
        Text(emoji).fontSize(40)
        Column() {
          Text(title)
            .fontSize(Fonts.lg).fontWeight(FontWeight.Bold).fontColor('#FFFFFF')
          Text(subtitle)
            .fontSize(Fonts.sm).fontColor('#FFFFFF90').margin({ top: 4 })
        }.alignItems(HorizontalAlign.Start).margin({ left: 14 })
      }
      Text('去看看 >')
        .fontSize(Fonts.sm).fontColor('#FFFFFF')
        .backgroundColor('#FFFFFF25').borderRadius(Radius.full)
        .padding({ left: 14, right: 14, top: 6, bottom: 6 })
        .margin({ top: 12 })
    }
    .width('100%').height(130).borderRadius(Radius.xl)
    .backgroundColor(bg).shadow(Shadow.medium).padding(20)
    .justifyContent(FlexAlign.Center).alignItems(HorizontalAlign.Start)
  }

  @Builder
  productCard(item: Product) {
    Column() {
      Stack({ alignContent: Alignment.BottomStart }) {
        if (item.images && item.images.length > 0) {
          Image(item.images[0])
            .width('100%').height(180)
            .objectFit(ImageFit.Cover)
            .borderRadius({ topLeft: Radius.lg, topRight: Radius.lg })
        } else {
          Column()
            .width('100%').height(180)
            .borderRadius({ topLeft: Radius.lg, topRight: Radius.lg })
            .backgroundColor('#F0F0F5')
        }
        Row() {
          Text('👀').fontSize(10)
          Text(`${item.view_count}`).fontSize(Fonts.xs).fontColor('#FFFFFF')
        }
        .padding({ left: 6, right: 8, top: 2, bottom: 2 })
        .backgroundColor('#00000040').borderRadius(Radius.full)
        .position({ x: 8, y: 8 })
      }.width('100%').height(180)

      Column() {
        Text(item.title)
          .fontSize(Fonts.base).fontWeight(FontWeight.Medium)
          .fontColor(Colors.textPrimary).maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis }).lineHeight(20)

        Row({ space: 6 }) {
          if (item.quality && item.quality.length > 0) {
            Tag({ text: item.quality, color: Colors.accent, bgColor: '#E8F8F0' })
          }
          if (item.category) {
            Tag({ text: item.category, color: Colors.info, bgColor: Colors.infoBg })
          }
        }.margin({ top: 8 })

        Row() {
          Text('¥').fontSize(Fonts.sm).fontColor(Colors.error).fontWeight(FontWeight.Bold)
          Text(`${item.price}`).fontSize(Fonts.lg).fontColor(Colors.error).fontWeight(FontWeight.Bold)
          if (item.original_price > 0) {
            Text(`¥${item.original_price}`)
              .fontSize(Fonts.xs).fontColor(Colors.textMuted)
              .decoration({ type: TextDecorationType.LineThrough }).margin({ left: 4 })
          }
        }.width('100%').margin({ top: 10 })

        Row() {
          Text(item.seller_name && item.seller_name.length > 0 ? item.seller_name : '匿名')
            .fontSize(Fonts.xs).fontColor(Colors.textMuted)
          Blank()
          Text(item.created_at && item.created_at.length > 10 ? item.created_at.substring(5, 10) : '')
            .fontSize(Fonts.xs).fontColor(Colors.textMuted)
        }.width('100%').margin({ top: 6 })
      }
      .padding({ left: 10, right: 10, top: 10, bottom: 12 })
      .width('100%')
      .alignItems(HorizontalAlign.Start)
    }
    .width('48.5%') // 绝对锁死比例，粉碎计算异常
    .clip(true) // 强制裁切，防止内部资源撑爆导致布局坍塌
    .borderRadius(Radius.lg)
    .backgroundColor(Colors.bgCard).shadow(Shadow.card)
    .onClick((): void => {
      router.pushUrl({
        url: 'pages/ProductDetailPage',
        params: { productId: `${item.id}` }
      })
    })
  }

  @Builder
  searchPanel() {
    Column() {
      Row() {
        TextInput({ placeholder: '搜索教材、数码、生活用品...', text: this.keyword })
          .layoutWeight(1).height(40)
          .fontSize(Fonts.base).backgroundColor(Colors.bgHover)
          .borderRadius(Radius.full).padding({ left: 16, right: 16 })
          .border({ width: 0 })
          .onChange((v: string): void => { this.keyword = v })
          .onSubmit((): void => { this.doSearch(this.keyword) })

        Text('取消')
          .fontSize(Fonts.base).fontColor(Colors.primary)
          .margin({ left: 12 })
          .onClick((): void => { this.showSearchPanel = false })
      }
      .width('100%').padding({ left: 16, right: 16, top: 12 })

      Scroll() {
        Column() {
          if (this.hotKeywords.length > 0) {
            Column() {
              Row() {
                Text('🔥 热门搜索')
                  .fontSize(Fonts.base).fontWeight(FontWeight.Bold).fontColor(Colors.textPrimary)
                Blank()
              }.width('100%').margin({ bottom: 12 })

              Flex({ wrap: FlexWrap.Wrap }) {
                ForEach(this.hotKeywords, (kw: string) => {
                  Text(kw)
                    .fontSize(Fonts.sm).fontColor(Colors.textSecondary)
                    .backgroundColor(Colors.bgHover).borderRadius(Radius.full)
                    .padding({ left: 14, right: 14, top: 6, bottom: 6 })
                    .margin({ right: 8, bottom: 8 })
                    .onClick((): void => { this.doSearch(kw) })
                })
              }.width('100%')
            }
            .width('100%').padding(20)
            .backgroundColor(Colors.bgCard).borderRadius(Radius.xl)
            .margin({ top: 16 })
          }

          if (this.searchHistory.length > 0) {
            Column() {
              Row() {
                Text('🕐 搜索历史')
                  .fontSize(Fonts.base).fontWeight(FontWeight.Bold).fontColor(Colors.textPrimary)
                Blank()
                Text('清空')
                  .fontSize(Fonts.sm).fontColor(Colors.textMuted)
                  .onClick((): void => { this.searchHistory = [] })
              }.width('100%').margin({ bottom: 12 })

              Flex({ wrap: FlexWrap.Wrap }) {
                ForEach(this.searchHistory, (kw: string) => {
                  Text(kw)
                    .fontSize(Fonts.sm).fontColor(Colors.textSecondary)
                    .backgroundColor(Colors.bgHover).borderRadius(Radius.full)
                    .padding({ left: 14, right: 14, top: 6, bottom: 6 })
                    .margin({ right: 8, bottom: 8 })
                    .onClick((): void => { this.doSearch(kw) })
                })
              }.width('100%')
            }
            .width('100%').padding(20)
            .backgroundColor(Colors.bgCard).borderRadius(Radius.xl)
            .margin({ top: 16 })
          }
        }
      }
      .layoutWeight(1).scrollBar(BarState.Off)
    }
    .width('100%').height('100%')
    .backgroundColor(Colors.bgPrimary)
  }

  build() {
    Column() {
      if (this.showSearchPanel) {
        this.searchPanel()
      } else {
        // 顶部悬浮区域（固定高度，不参与滚动）
        Column() {
          Row() {
            Column() {
              Text('校园闲置集')
                .fontSize(Fonts.xl).fontWeight(FontWeight.Bold).fontColor(Colors.textPrimary)
              Text('发现身边的闲置好物')
                .fontSize(Fonts.xs).fontColor(Colors.textMuted).margin({ top: 2 })
            }.alignItems(HorizontalAlign.Start)
            Blank()
            Row() {
              Text('🔔').fontSize(22)
            }
            .width(40).height(40).borderRadius(Radius.full)
            .backgroundColor(Colors.bgHover).justifyContent(FlexAlign.Center)
            .onClick((): void => { router.pushUrl({ url: 'pages/NotificationsPage' }) })
          }
          .width('100%').padding({ left: 20, right: 20, top: 8 })

          SearchBar({
            placeholder: '搜索教材、数码、生活用品...',
            value: this.keyword,
            onChange: (v: string): void => { this.keyword = v },
            onSubmit: (): void => { this.loadProducts() }
          })
            .margin({ left: 16, right: 16, top: 12 })
            .onClick((): void => { this.showSearchPanel = true })
        }
        .backgroundColor(Colors.bgCard).padding({ bottom: 12 })

        // 彻底废弃 Scroll，启用 List 统管全局视图
        List() {
          ListItem() {
            Stack({ alignContent: Alignment.Bottom }) {
              if (this.bannerIndex === 0) {
                this.bannerSlide('📚', '教材回收季', '你的旧课本是别人的宝藏', '#FF6B35')
              } else if (this.bannerIndex === 1) {
                this.bannerSlide('📱', '数码专区', '二手好价 拒绝翻新', '#4ECDC4')
              } else {
                this.bannerSlide('🎯', '开学季活动', '闲置变现 每一件都有价值', '#667EEA')
              }
              Row({ space: 6 }) {
                ForEach([0, 1, 2], (i: number) => {
                  if (this.bannerIndex === i) {
                    Circle({ width: 16, height: 6 }).fill(Colors.primary).animation({ duration: 300 })
                  } else {
                    Circle({ width: 6, height: 6 }).fill('#FFFFFF80')
                  }
                })
              }.margin({ bottom: 10 })
            }.width('100%').height(130)
          }.padding({ left: 16, right: 16, top: 8 })

          ListItem() {
            List({ space: 8 }) {
              ForEach(this.categories, (cat: Category) => {
                ListItem() {
                  Column() {
                    Text(cat.icon).fontSize(20)
                    Text(cat.name)
                      .fontSize(Fonts.xs)
                      .fontColor(this.selectedCat === cat.name ? Colors.primary : Colors.textSecondary)
                      .fontWeight(this.selectedCat === cat.name ? FontWeight.Bold : FontWeight.Normal)
                      .margin({ top: 4 })
                  }
                  .width(56).padding({ top: 8, bottom: 8 }).borderRadius(Radius.lg)
                  .backgroundColor(this.selectedCat === cat.name ? Colors.primaryLight : 'transparent')
                  .alignItems(HorizontalAlign.Center)
                  .onClick((): void => {
                    this.selectedCat = cat.name
                    this.loadProducts()
                  })
                }
              })
            }
            .listDirection(Axis.Horizontal).width('100%').height(72)
          }.padding({ left: 16, right: 16 }).margin({ top: 16 })

          ListItem() {
            Row({ space: 20 }) {
              ForEach([
                { key: 'latest', label: '最新' },
                { key: 'hot', label: '最热' },
                { key: 'price_asc', label: '价格↑' },
                { key: 'price_desc', label: '价格↓' },
                { key: 'recommend', label: '推荐' }
              ], (s: SortOption) => {
                Text(s.label)
                  .fontSize(Fonts.sm)
                  .fontColor(this.sortMode === s.key ? Colors.primary : Colors.textMuted)
                  .fontWeight(this.sortMode === s.key ? FontWeight.Bold : FontWeight.Normal)
                  .onClick((): void => {
                    this.sortMode = s.key
                    if (s.key === 'recommend') {
                      this.loadRecommendations()
                    } else {
                      this.loadProducts()
                    }
                  })
              })
            }
            .width('100%').padding({ left: 16, right: 16, top: 16, bottom: 12 })
          }

          if (this.products.length === 0 && !this.loading) {
            ListItem() {
              EmptyState({ icon: '🔍', title: '暂无商品', subtitle: '换个关键词试试' })
            }
          } else {
            ForEach(this.pairedProducts, (pair: Product[]) => {
              ListItem() {
                Row() {
                  this.productCard(pair[0])
                  if (pair.length > 1) {
                    this.productCard(pair[1])
                  } else {
                    Column().width('48.5%').height(10) // 防坍塌透明占位
                  }
                }
                .width('100%')
                .justifyContent(FlexAlign.SpaceBetween) // 两端对齐，彻底保证并排
                .padding({ bottom: 12 })
              }.padding({ left: 12, right: 12 })
            })
          }

          ListItem() {
            Column().height(30).width('100%') // 底部留白边界
          }
        }
        .layoutWeight(1) // 全局接管高度
        .width('100%')
        .scrollBar(BarState.Off)
        .edgeEffect(EdgeEffect.Spring) // 强制接管回弹手势
      }
    }
    .width('100%').height('100%').backgroundColor(Colors.bgPrimary)
  }
}

interface SortOption {
  key: string
  label: string
}

interface ProductListResponse {
  list: Product[]
  total: number
  page: number
  size: number
  totalPages: number
}