// pages/PublishPage.ets
import { Colors, Radius, Fonts, Shadow } from '../common/DesignSystem'
import { NavBar, PrimaryButton } from '../common/CommonWidgets'
import { Http, ProductApi, ProductRequest, Product, ApiRes, ProductUpdateResult } from '../common/ApiService'
import { global } from '../common/AppStorage'
import { router } from '@kit.ArkUI'
import { promptAction } from '@kit.ArkUI'
import { picker } from '@kit.CoreFileKit'
import { photoAccessHelper } from '@kit.MediaLibraryKit'

@Entry
@Component
struct PublishPage {
  @State title: string = ''
  @State desc: string = ''
  @State category: string = ''
  @State price: string = ''
  @State originalPrice: string = ''
  @State quality: string = ''
  @State images: string[] = []
  @State loading: boolean = false
  @State uploading: boolean = false
  @State errorMsg: string = ''

  @State isEditMode: boolean = false
  @State editProductId: number = 0

  private categoryList: string[] = ['教材书籍', '数码电子', '生活用品', '服饰鞋包', '美妆护肤', '运动户外', '食品饮料', '其他']
  private qualityList: string[] = ['全新', '几乎全新', '轻微使用痕迹', '明显使用痕迹', '功能正常有瑕疵']
  private readonly maxImages: number = 9

  aboutToAppear(): void {
    const params: Record<string, string> = router.getParams() as Record<string, string>
    if (params !== undefined) {
      const editId: string | undefined = params['editProductId']
      if (editId !== undefined) {
        this.isEditMode = true
        this.editProductId = parseInt(editId)
        this.loadProductForEdit()
      }
    }
  }

  async loadProductForEdit(): Promise<void> {
    const res = await Http.get<Product>(`/products/${this.editProductId}`)
    if (res.code === 200) {
      const product = res.data
      this.title = product.title
      this.desc = product.description
      this.category = product.category
      this.price = product.price.toString()
      this.originalPrice = product.original_price > 0 ? product.original_price.toString() : ''
      this.quality = product.quality
      this.images = product.images || []
    }
  }

  async pickImage(): Promise<void> {
    if (this.images.length >= this.maxImages) {
      promptAction.showToast({ message: `最多上传${this.maxImages}张图片` })
      return
    }

    try {
      const photoPicker = new picker.PhotoViewPicker()
      const result = await photoPicker.select({
        maxSelectNumber: this.maxImages - this.images.length,
        MIMEType: picker.PhotoViewMIMETypes.IMAGE_TYPE
      })

      if (result && result.photoUris && result.photoUris.length > 0) {
        this.uploading = true
        for (const uri of result.photoUris) {
          try {
            const res = await Http.uploadImage(uri)
            if (res.code === 200 && res.data && res.data.url) {
              let finalUrl = res.data.url;
              if (finalUrl.includes('localhost')) {
                finalUrl = finalUrl.replace('localhost', '10.0.2.2');
              }
              this.images.push(finalUrl)
            } else {
              promptAction.showToast({ message: `上传失败: ${res.message || '未知错误'}` })
            }
          } catch (e) {
            promptAction.showToast({ message: '图片上传出错' })
          }
        }
        this.uploading = false
      }
    } catch (err) {
      console.error('选择图片失败:', JSON.stringify(err))
      promptAction.showToast({ message: '选择图片失败' })
    }
  }

  removeImage(index: number): void {
    this.images.splice(index, 1)
  }

  async doPublish(): Promise<void> {
    if (!global.isLoggedIn) {
      router.pushUrl({ url: 'pages/LoginPage' })
      return
    }

    if (this.title.length === 0) {
      this.errorMsg = '请输入商品标题'
      return
    }
    if (this.category.length === 0) {
      this.errorMsg = '请选择商品分类'
      return
    }
    if (this.price.length === 0 || parseFloat(this.price) <= 0) {
      this.errorMsg = '请输入有效的价格'
      return
    }

    this.loading = true
    this.errorMsg = ''

    const productBody: ProductRequest = {
      title: this.title,
      description: this.desc,
      category: this.category,
      price: parseFloat(this.price),
      originalPrice: this.originalPrice.length > 0 ? parseFloat(this.originalPrice) : 0,
      quality: this.quality,
      images: this.images
    }

    let res: ApiRes<ProductUpdateResult>
    if (this.isEditMode) {
      res = await ProductApi.update(this.editProductId, productBody)
    } else {
      res = await Http.post<ProductUpdateResult>('/products', productBody)
    }

    this.loading = false

    if (res.code === 200) {
      promptAction.showToast({ message: this.isEditMode ? '修改成功' : '发布成功' })
      router.back()
    } else {
      this.errorMsg = res.message
    }
  }

  @Builder
  imageGrid() {
    Column() {
      Row() {
        Text('商品图片')
          .fontSize(Fonts.md).fontWeight(FontWeight.Bold).fontColor(Colors.textPrimary)
        Blank()
        Text(`${this.images.length}/${this.maxImages}`)
          .fontSize(Fonts.sm).fontColor(Colors.textMuted)
      }.width('100%').margin({ bottom: 12 })

      Flex({ wrap: FlexWrap.Wrap }) {
        ForEach(this.images, (img: string, idx: number) => {
          Stack({ alignContent: Alignment.TopEnd }) {
            if (img.startsWith('http')) {
              Image(img)
                .width(100).height(100)
                .objectFit(ImageFit.Cover)
                .borderRadius(Radius.md)
            } else {
              Column() {
                Text('🖼').fontSize(24)
              }
              .width(100).height(100)
              .borderRadius(Radius.md)
              .backgroundColor(Colors.bgHover)
              .justifyContent(FlexAlign.Center)
            }

            Text('✕')
              .fontSize(12).fontColor('#FFFFFF')
              .width(20).height(20).borderRadius(10)
              .backgroundColor('#00000066')
              .textAlign(TextAlign.Center)
              .margin(4)
              .onClick((): void => { this.removeImage(idx) })
          }
          .width(100).height(100)
          .margin({ right: 8, bottom: 8 })
        })

        if (this.images.length < this.maxImages) {
          Column() {
            if (this.uploading) {
              LoadingProgress()
                .width(30).height(30)
                .color(Colors.primary)
            } else {
              Text('📷').fontSize(28)
              Text('添加图片')
                .fontSize(Fonts.xs).fontColor(Colors.textMuted).margin({ top: 4 })
            }
          }
          .width(100).height(100).borderRadius(Radius.md)
          .backgroundColor(Colors.bgPrimary)
          .border({ width: 1.5, color: Colors.divider, style: BorderStyle.Dashed })
          .justifyContent(FlexAlign.Center)
          .onClick((): void => { this.pickImage() })
        }
      }
    }
    .width('100%').padding(20).borderRadius(Radius.xl)
    .backgroundColor(Colors.bgCard).shadow(Shadow.card).margin({ bottom: 16 })
  }

  build() {
    Column() {
      Row() {
        Row() {
          Text('←')
            .fontSize(Fonts.xl)
            .fontColor(Colors.textPrimary)
            .fontWeight(FontWeight.Bold)
        }
        .width(40).height(40).borderRadius(Radius.full)
        .backgroundColor(Colors.bgHover)
        .justifyContent(FlexAlign.Center)
        .onClick((): void => { router.back() })

        Text(this.isEditMode ? '编辑商品' : '发布闲置')
          .fontSize(Fonts.lg)
          .fontWeight(FontWeight.Bold)
          .fontColor(Colors.textPrimary)
          .layoutWeight(1)
          .textAlign(TextAlign.Center)

        Blank().width(40)
      }
      .width('100%')
      .height(56)
      .padding({ left: 16, right: 16 })
      .backgroundColor(Colors.bgCard)

      if (this.errorMsg.length > 0) {
        Row() {
          Text('⚠️').fontSize(14).margin({ right: 6 })
          Text(this.errorMsg)
            .fontSize(Fonts.sm).fontColor(Colors.error)
        }
        .width('100%')
        .padding({ left: 20, right: 20, top: 8, bottom: 4 })
        .backgroundColor('#FFF0F0')
      }

      Scroll() {
        Column() {
          this.imageGrid()

          Column() {
            Text('基本信息')
              .fontSize(Fonts.md).fontWeight(FontWeight.Bold).fontColor(Colors.textPrimary)
              .margin({ bottom: 12 })

            TextInput({ placeholder: '给宝贝起个标题吧', text: this.title })
              .width('100%').height(44).fontSize(Fonts.base)
              .backgroundColor(Colors.bgPrimary).borderRadius(Radius.md)
              .padding({ left: 12, right: 12 }).border({ width: 0 })
              .onChange((v: string): void => { this.title = v })

            TextArea({ placeholder: '详细描述一下你的宝贝，包括成色、购买时间、使用情况等...', text: this.desc })
              .width('100%').height(120).fontSize(Fonts.base).margin({ top: 12 })
              .backgroundColor(Colors.bgPrimary).borderRadius(Radius.md)
              .padding(12).border({ width: 0 })
              .onChange((v: string): void => { this.desc = v })
          }
          .width('100%').padding(20).borderRadius(Radius.xl)
          .backgroundColor(Colors.bgCard).shadow(Shadow.card).margin({ bottom: 16 })

          Column() {
            Text('商品分类')
              .fontSize(Fonts.md).fontWeight(FontWeight.Bold).fontColor(Colors.textPrimary)
              .margin({ bottom: 12 })
            Flex({ wrap: FlexWrap.Wrap }) {
              ForEach(this.categoryList, (cat: string) => {
                Text(cat)
                  .fontSize(Fonts.sm).fontColor(this.category === cat ? '#FFFFFF' : Colors.textSecondary)
                  .backgroundColor(this.category === cat ? Colors.primary : Colors.bgPrimary)
                  .borderRadius(Radius.md)
                  .padding({ left: 16, right: 16, top: 8, bottom: 8 })
                  .margin({ right: 8, bottom: 8 })
                  .onClick((): void => { this.category = cat })
              })
            }
          }
          .width('100%').padding(20).borderRadius(Radius.xl)
          .backgroundColor(Colors.bgCard).shadow(Shadow.card).margin({ bottom: 16 })

          Column() {
            Text('成色')
              .fontSize(Fonts.md).fontWeight(FontWeight.Bold).fontColor(Colors.textPrimary)
              .margin({ bottom: 12 })
            Flex({ wrap: FlexWrap.Wrap }) {
              ForEach(this.qualityList, (q: string) => {
                Text(q)
                  .fontSize(Fonts.sm).fontColor(this.quality === q ? '#FFFFFF' : Colors.textSecondary)
                  .backgroundColor(this.quality === q ? Colors.accent : Colors.bgPrimary)
                  .borderRadius(Radius.md)
                  .padding({ left: 16, right: 16, top: 8, bottom: 8 })
                  .margin({ right: 8, bottom: 8 })
                  .onClick((): void => { this.quality = q })
              })
            }
          }
          .width('100%').padding(20).borderRadius(Radius.xl)
          .backgroundColor(Colors.bgCard).shadow(Shadow.card).margin({ bottom: 16 })

          Column() {
            Text('价格')
              .fontSize(Fonts.md).fontWeight(FontWeight.Bold).fontColor(Colors.textPrimary)
              .margin({ bottom: 12 })
            Row() {
              Text('¥').fontSize(Fonts.xl).fontColor(Colors.error).margin({ right: 8 })
              TextInput({ placeholder: '0.00', text: this.price })
                .type(InputType.Number).fontSize(Fonts.xl).fontWeight(FontWeight.Bold)
                .layoutWeight(1).height(50).backgroundColor('transparent')
                .border({ width: 0 }).fontColor(Colors.error).padding(0)
                .onChange((v: string): void => { this.price = v })
            }.width('100%').padding(16).borderRadius(Radius.lg).backgroundColor(Colors.bgPrimary)

            TextInput({ placeholder: '原价（选填）', text: this.originalPrice })
              .type(InputType.Number).width('100%').height(44).fontSize(Fonts.base)
              .backgroundColor(Colors.bgPrimary).borderRadius(Radius.md)
              .padding({ left: 12, right: 12 }).border({ width: 0 }).margin({ top: 8 })
              .onChange((v: string): void => { this.originalPrice = v })
          }
          .width('100%').padding(20).borderRadius(Radius.xl)
          .backgroundColor(Colors.bgCard).shadow(Shadow.card).margin({ bottom: 16 })

          PrimaryButton({
            text: this.loading ? (this.isEditMode ? '保存中...' : '发布中...') : (this.isEditMode ? '保存修改' : '立即发布'),
            isLoading: this.loading,
            onBtnClick: (): void => { this.doPublish() }
          }).margin({ bottom: 40 })

          Text('发布即表示同意《平台交易规则》')
            .fontSize(Fonts.xs).fontColor(Colors.textMuted)
            .margin({ top: -28, bottom: 40 })
        }
        .padding({ left: 16, right: 16, top: 16 })
      }
      .layoutWeight(1).scrollBar(BarState.Off)
    }
    .width('100%').height('100%').backgroundColor(Colors.bgPrimary)
  }
}