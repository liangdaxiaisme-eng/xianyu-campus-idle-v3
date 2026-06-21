// pages/WebViewPage.ets
import { NavBar } from '../common/CommonWidgets'
import { Colors } from '../common/DesignSystem'
import { router } from '@kit.ArkUI'
import { webview } from '@kit.ArkWeb'

@Entry
@Component
struct WebViewPage {
  @State url: string = 'https://m.baidu.com'
  @State title: string = ''

  aboutToAppear(): void {
    const params: Record<string, string> = router.getParams() as Record<string, string>
    if (params !== undefined) {
      const urlParam: string | undefined = params['url']
      const titleParam: string | undefined = params['title']
      if (urlParam !== undefined && urlParam.length > 0) {
        this.url = urlParam
      }
      if (titleParam !== undefined && titleParam.length > 0) {
        this.title = titleParam
      }
    }
  }

  build() {
    Column() {
      NavBar({ title: this.title.length > 0 ? this.title : '详情', showBack: true })
      Web({ src: this.url, controller: new webview.WebviewController() })
        .width('100%').layoutWeight(1)
    }
    .width('100%').height('100%').backgroundColor(Colors.bgPrimary)
  }
}