// pages/MainFrame.ets
import { Colors, Radius, Fonts, Shadow } from '../common/DesignSystem'
import { global } from '../common/AppStorage'
import { router } from '@kit.ArkUI'
import { promptAction } from '@kit.ArkUI'
import { Http } from '../common/ApiService'
import { Product } from '../common/Models'

interface ProductListResponse {
  list: Product[]
  total: number
  page: number
  size: number
  totalPages: number
}

@Entry
@Component
struct MainFrame {
  @State currentTab: number = 0
  @State unreadBadge: number = 0
  @State products: Product[] = []
  @State loading: boolean = true
  @State searchKeyword: string = ''
  @State selectedCategory: string = '全部'

  private categoryList: string[] = ['全部', '教材书籍', '数码电子', '生活用品', '服饰鞋包', '美妆护肤', '运动户外', '食品饮料', '其他']

  aboutToAppear(): void {
    global.on('unreadChange', (): void => {
      this.unreadBadge = global.unreadCount
    })
    this.loadProducts()
  }

  async loadProducts(): Promise<void> {
    this.loading = true
    let url: string = `/products?page=1&size=50`
    if (this.searchKeyword.length > 0) {
      url += `&keyword=${encodeURIComponent(this.searchKeyword)}`
    }
    if (this.selectedCategory !== '全部') {
      url += `&category=${encodeURIComponent(this.selectedCategory)}`
    }
    const res = await Http.get<ProductListResponse>(url)
    this.loading = false
    if (res.code === 200 && res.data !== null) {
      this.products = res.data.list
    }
  }

  @Builder
  tabItem(idx: number, icon: string, label: string, badge: number) {
    Column() {
      Stack({ alignContent: Alignment.TopEnd }) {
        Text(icon)
          .fontSize(24)
          .opacity(this.currentTab === idx ? 1.0 : 0.4)
        if (badge > 0) {
          Text(badge > 99 ? '99+' : `${badge}`)
            .fontSize(9).fontColor('#FFFFFF')
            .backgroundColor(Colors.error).borderRadius(99)
            .padding({ left: 4, right: 4, top: 1, bottom: 1 })
            .translate({ x: 8, y: -6 })
        }
      }.height(28)

      Text(label)
        .fontSize(11)
        .fontColor(this.currentTab === idx ? '#1A1A1A' : Colors.textMuted)
        .fontWeight(this.currentTab === idx ? FontWeight.Bold : FontWeight.Normal)
        .margin({ top: 2 })
    }
    .layoutWeight(1).alignItems(HorizontalAlign.Center)
    .onClick((): void => {
      if (idx === 2) {
        // 消息tab直接跳转
        router.pushUrl({ url: 'pages/MessagesPage' })
      } else {
        this.currentTab = idx
      }
    })
  }

  @Builder
  productCard(product: Product) {
    Column() {
      // 图片
      Stack({ alignContent: Alignment.BottomStart }) {
        if (product.images && product.images.length > 0 && product.images[0].length > 0) {
          Image(product.images[0])
            .width('100%').height(180)
            .objectFit(ImageFit.Cover)
            .borderRadius({ topLeft: 12, topRight: 12 })
        } else {
          Column() {
            Text('📷').fontSize(40).opacity(0.3)
          }
          .width('100%').height(180)
          .backgroundColor('#F0F0F5')
          .borderRadius({ topLeft: 12, topRight: 12 })
          .justifyContent(FlexAlign.Center)
        }
        // 浏览量
        Row() {
          Text('👀').fontSize(10)
          Text(`${product.view_count}`).fontSize(10).fontColor('#FFFFFF')
        }
        .padding({ left: 6, right: 8, top: 2, bottom: 2 })
        .backgroundColor('#00000050').borderRadius(Radius.full)
        .margin({ left: 8, bottom: 8 })
      }

      // 信息
      Column() {
        Text(product.title)
          .fontSize(14).fontWeight(FontWeight.Medium)
          .fontColor(Colors.textPrimary)
          .maxLines(2).textOverflow({ overflow: TextOverflow.Ellipsis })

        if (product.quality && product.quality.length > 0) {
          Text(product.quality)
            .fontSize(10).fontColor(Colors.accent)
            .backgroundColor('#E8F8F0').borderRadius(4)
            .padding({ left: 6, right: 6, top: 2, bottom: 2 })
            .margin({ top: 6 })
        }

        Row() {
          Text('¥').fontSize(12).fontColor(Colors.error).fontWeight(FontWeight.Bold)
          Text(`${product.price}`).fontSize(18).fontWeight(FontWeight.Bold).fontColor(Colors.error)
          if (product.original_price > 0) {
            Text(`¥${product.original_price}`)
              .fontSize(10).fontColor(Colors.textMuted)
              .decoration({ type: TextDecorationType.LineThrough })
              .margin({ left: 4 })
          }
        }.width('100%').margin({ top: 8 })

        Row() {
          Text(product.seller_name || '匿名').fontSize(10).fontColor(Colors.textMuted)
          Blank()
          Text(product.created_at && product.created_at.length > 10 ? product.created_at.substring(5, 10) : '')
            .fontSize(10).fontColor(Colors.textMuted)
        }.width('100%').margin({ top: 6 })
      }
      .padding({ left: 10, right: 10, top: 10, bottom: 10 })
    }
    .width('100%') // 强制占满 GridItem 单元格
    .backgroundColor(Colors.bgCard)
    .borderRadius(12)
    .shadow({ radius: 6, color: '#0A000000', offsetX: 0, offsetY: 2 })
    .onClick((): void => {
      router.pushUrl({ url: 'pages/ProductDetailPage', params: { productId: product.id.toString() } })
    })
  }

  @Builder
  homePage() {
    Column() {
      // 顶部
      Row() {
        Column() {
          Text('校园闲置集').fontSize(20).fontWeight(FontWeight.Bold).fontColor(Colors.primary)
          Text('发现身边的闲置好物').fontSize(11).fontColor(Colors.textMuted)
        }.alignItems(HorizontalAlign.Start)
        Blank()
        if (global.isLoggedIn) {
          Row() {
            Text(global.currentUser?.nickname?.charAt(0) || '👤')
              .fontSize(16).fontColor(Colors.primary).fontWeight(FontWeight.Bold)
          }
          .width(36).height(36).borderRadius(18)
          .backgroundColor(Colors.primaryLight).justifyContent(FlexAlign.Center)
          .onClick((): void => { this.currentTab = 3 })
        } else {
          Text('登录').fontSize(14).fontColor(Colors.primary).fontWeight(FontWeight.Bold)
            .onClick((): void => { router.pushUrl({ url: 'pages/LoginPage' }) })
        }
      }.width('100%').padding({ left: 16, right: 16, top: 8, bottom: 8 })

      // 搜索框
      Row() {
        Text('🔍').fontSize(16).margin({ right: 8 })
        TextInput({ placeholder: '搜索你想要的宝贝...', text: this.searchKeyword })
          .layoutWeight(1).height(36).backgroundColor('transparent')
          .fontSize(14).padding(0).border({ width: 0 })
          .onChange((v: string): void => { this.searchKeyword = v })
          .onSubmit((): void => { this.loadProducts() })
      }
      .width('100%').height(44).padding({ left: 14, right: 14 })
      .borderRadius(22).backgroundColor(Colors.bgHover)
      .margin({ left: 16, right: 16, bottom: 10 })

      // 分类标签
      Scroll() {
        Row({ space: 8 }) {
          ForEach(this.categoryList, (cat: string) => {
            Text(cat)
              .fontSize(13)
              .fontColor(this.selectedCategory === cat ? '#FFFFFF' : Colors.textSecondary)
              .backgroundColor(this.selectedCategory === cat ? Colors.primary : Colors.bgHover)
              .borderRadius(16).padding({ left: 14, right: 14, top: 6, bottom: 6 })
              .onClick((): void => {
                this.selectedCategory = cat
                this.loadProducts()
              })
          })
        }
      }
      .scrollable(ScrollDirection.Horizontal)
      .scrollBar(BarState.Off)
      .width('100%').padding({ left: 16, right: 16, bottom: 12 })

      // 商品列表
      if (this.loading) {
        Column() {
          LoadingProgress().width(36).height(36).color(Colors.primary)
          Text('加载中...').fontSize(13).fontColor(Colors.textMuted).margin({ top: 8 })
        }.width('100%').height(200).justifyContent(FlexAlign.Center)
      } else if (this.products.length === 0) {
        Column() {
          Text('📦').fontSize(48)
          Text('暂无商品').fontSize(14).fontColor(Colors.textMuted).margin({ top: 8 })
        }.width('100%').height(200).justifyContent(FlexAlign.Center)
      } else {
        // 直接使用 Grid 引擎接管滚动和双列布局，抛弃你的 Column 死局
        Grid() {
          ForEach(this.products, (product: Product) => {
            GridItem() {
              this.productCard(product)
            }
          }, (product: Product) => product.id?.toString() ?? '')
        }
        .columnsTemplate('1fr 1fr') // 强制双列结构
        .columnsGap(12)
        .rowsGap(12)
        .padding({ left: 16, right: 16, bottom: 96 }) // 底部留出导航栏高度
        .layoutWeight(1) // 接管剩余高度，激活原生滚动
        .scrollBar(BarState.Off)
      }
    }.width('100%').height('100%')
  }

  @Builder
  publishPage() {
    Column() {
      Text('📦').fontSize(56).margin({ bottom: 16 })
      Text('发布你的闲置好物').fontSize(18).fontWeight(FontWeight.Bold).fontColor(Colors.textPrimary).margin({ bottom: 8 })
      Text('让闲置找到新主人').fontSize(14).fontColor(Colors.textMuted).margin({ bottom: 24 })
      Button('去发布')
        .width(200).height(50).type(ButtonType.Capsule)
        .backgroundColor(Colors.primary).fontColor('#FFFFFF')
        .fontSize(16).fontWeight(FontWeight.Bold)
        .onClick((): void => { router.pushUrl({ url: 'pages/PublishPage' }) })
    }.width('100%').height('100%').justifyContent(FlexAlign.Center)
  }

  @Builder
  profilePage() {
    Column() {
      if (global.isLoggedIn) {
        // 顶部个人信息
        Column() {
          Row() {
            Blank()
            Text('⚙')
              .fontSize(20).fontColor('#999999')
              .onClick((): void => { router.pushUrl({ url: 'pages/ProfileEditPage' }) })
          }
          .width('100%').padding({ right: 20, top: 16 })

          Row() {
            Column() {
              Text(global.currentUser?.nickname?.charAt(0) || '👤')
                .fontSize(28).fontColor('#1A1A1A').fontWeight(FontWeight.Bold)
            }
            .width(64).height(64).borderRadius(32)
            .backgroundColor('#E8ECF1').justifyContent(FlexAlign.Center)

            Column() {
              Text(global.currentUser?.nickname || '用户')
                .fontSize(20).fontWeight(FontWeight.Bold).fontColor('#1A1A1A')
              Row() {
                Text('📍').fontSize(10)
                Text(global.currentUser?.campus || '未知校区')
                  .fontSize(12).fontColor('#999999')
              }.margin({ top: 4 })
            }
            .alignItems(HorizontalAlign.Start).margin({ left: 16 })
          }
          .width('100%').padding({ left: 24, right: 24, top: 12, bottom: 20 })

          // 统计卡片
          Row() {
            Column() {
              Text(`${global.currentUser?.publishedCount || 0}`)
                .fontSize(22).fontWeight(FontWeight.Bold).fontColor('#1A1A1A')
              Text('发布').fontSize(11).fontColor('#999999').margin({ top: 4 })
            }.layoutWeight(1).alignItems(HorizontalAlign.Center)
            Column().width(1).height(28).backgroundColor('#E8ECF1')
            Column() {
              Text(`${global.currentUser?.soldCount || 0}`)
                .fontSize(22).fontWeight(FontWeight.Bold).fontColor('#1A1A1A')
              Text('已售').fontSize(11).fontColor('#999999').margin({ top: 4 })
            }.layoutWeight(1).alignItems(HorizontalAlign.Center)
            Column().width(1).height(28).backgroundColor('#E8ECF1')
            Column() {
              Text(`${global.currentUser?.boughtCount || 0}`)
                .fontSize(22).fontWeight(FontWeight.Bold).fontColor('#1A1A1A')
              Text('已购').fontSize(11).fontColor('#999999').margin({ top: 4 })
            }.layoutWeight(1).alignItems(HorizontalAlign.Center)
          }
          .width('100%').padding({ top: 16, bottom: 20 })
          .backgroundColor('#F0F2F5').borderRadius(12)
          .margin({ left: 20, right: 20 })
        }
        .width('100%').padding({ bottom: 24 })
        .backgroundColor('#F5F7FA')

        // 菜单列表
        Scroll() {
          Column() {
            // 交易管理
            Column() {
              Row() {
                Column() {
                  Text('📦').fontSize(18)
                }.width(36).height(36).borderRadius(10).backgroundColor('#F0F2F5').justifyContent(FlexAlign.Center)
                Text('我的发布').fontSize(15).fontWeight(FontWeight.Medium).layoutWeight(1).margin({ left: 12 })
                Text('›').fontSize(18).fontColor('#CBD5E0')
              }.width('100%').padding({ left: 16, right: 16, top: 14, bottom: 14 })
              .onClick((): void => { router.pushUrl({ url: 'pages/MyProductsPage' }) })
              Divider().color('#F0F2F5').height(0.5).margin({ left: 64 })
              Row() {
                Column() {
                  Text('❤️').fontSize(18)
                }.width(36).height(36).borderRadius(10).backgroundColor('#F0F2F5').justifyContent(FlexAlign.Center)
                Text('我的收藏').fontSize(15).fontWeight(FontWeight.Medium).layoutWeight(1).margin({ left: 12 })
                Text('›').fontSize(18).fontColor('#CBD5E0')
              }.width('100%').padding({ left: 16, right: 16, top: 14, bottom: 14 })
              .onClick((): void => { router.pushUrl({ url: 'pages/FavoritesPage' }) })
              Divider().color('#F0F2F5').height(0.5).margin({ left: 64 })
              Row() {
                Column() {
                  Text('🔔').fontSize(18)
                }.width(36).height(36).borderRadius(10).backgroundColor('#F0F2F5').justifyContent(FlexAlign.Center)
                Text('消息通知').fontSize(15).fontWeight(FontWeight.Medium).layoutWeight(1).margin({ left: 12 })
                if (this.unreadBadge > 0) {
                  Text(`${this.unreadBadge}`).fontSize(10).fontColor('#FFFFFF')
                    .backgroundColor('#FF4757').borderRadius(10)
                    .padding({ left: 6, right: 6, top: 2, bottom: 2 })
                    .margin({ right: 4 })
                }
                Text('›').fontSize(18).fontColor('#CBD5E0').margin({ left: 4 })
              }.width('100%').padding({ left: 16, right: 16, top: 14, bottom: 14 })
              .onClick((): void => { router.pushUrl({ url: 'pages/NotificationsPage' }) })
            }
            .width('100%')
            .borderRadius(16).backgroundColor('#FFFFFF')
            .shadow({ radius: 8, color: '#0A000000', offsetX: 0, offsetY: 2 })
            .margin({ left: 16, right: 16, bottom: 12 })

            // 管理后台（仅管理员）
            if (global.currentUser && global.currentUser.role === 1) {
              Column() {
                Row() {
                  Column() {
                    Text('🛡️').fontSize(18)
                  }.width(36).height(36).borderRadius(10).backgroundColor('#EBF5FB').justifyContent(FlexAlign.Center)
                  Text('管理后台').fontSize(15).fontWeight(FontWeight.Medium).layoutWeight(1).margin({ left: 12 })
                  Text('ADMIN').fontSize(9).fontColor('#3498DB').backgroundColor('#EBF5FB')
                    .padding({ left: 6, right: 6, top: 2, bottom: 2 }).borderRadius(4).margin({ right: 4 })
                  Text('›').fontSize(18).fontColor('#CBD5E0')
                }.width('100%').padding({ left: 16, right: 16, top: 14, bottom: 14 })
                .onClick((): void => { router.pushUrl({ url: 'pages/AdminDashboard' }) })
              }
              .width('100%')
              .borderRadius(16).backgroundColor('#FFFFFF')
              .shadow({ radius: 8, color: '#0A000000', offsetX: 0, offsetY: 2 })
              .margin({ left: 16, right: 16, bottom: 12 })
            }

            // 退出登录
            Button('退出登录')
              .width('88%').height(46)
              .type(ButtonType.Capsule)
              .backgroundColor('#FFFFFF')
              .fontColor('#E74C3C')
              .fontSize(15).fontWeight(FontWeight.Medium)
              .margin({ top: 12, bottom: 40 })
              .shadow({ radius: 6, color: '#0A000000', offsetX: 0, offsetY: 2 })
              .onClick((): void => {
                global.logout()
                Http.setToken('')
                promptAction.showToast({ message: '已退出登录' })
                router.pushUrl({ url: 'pages/LoginPage' })
              })
          }.padding({ left: 16, right: 16, top: 12 })
        }.layoutWeight(1).scrollBar(BarState.Off)
      } else {
        // 未登录状态
        Column() {
          Text('👤').fontSize(64).margin({ bottom: 16 })
          Text('请先登录').fontSize(18).fontColor(Colors.textMuted).margin({ bottom: 24 })
          Button('去登录').width(200).height(50).type(ButtonType.Capsule)
            .backgroundColor('#1A1A1A').fontColor('#FFFFFF')
            .fontSize(16).fontWeight(FontWeight.Bold)
            .onClick((): void => { router.pushUrl({ url: 'pages/LoginPage' }) })
        }.width('100%').height('100%').justifyContent(FlexAlign.Center)
      }
    }.width('100%').height('100%')
  }

  build() {
    Stack({ alignContent: Alignment.Bottom }) {
      Column() {
        if (this.currentTab === 0) {
          this.homePage()
        } else if (this.currentTab === 1) {
          this.publishPage()
        } else {
          this.profilePage()
        }
      }
      .width('100%').height('100%').padding({ top: 36 })

      // 底部导航
      Row() {
        this.tabItem(0, '🏠', '首页', 0)
        this.tabItem(1, '✚', '发布', 0)
        this.tabItem(2, '💬', '消息', this.unreadBadge)
        this.tabItem(3, '👤', '我的', 0)
      }
      .width('90%').height(56).padding({ top: 8, bottom: 8 })
      .margin({ bottom: 5 }).borderRadius(28)
      .backgroundColor('#FFFFFF')
      .shadow({ radius: 16, color: '#1A000000', offsetX: 0, offsetY: -3 })
    }
    .width('100%').height('100%').backgroundColor('#F5F7FA')
  }
}