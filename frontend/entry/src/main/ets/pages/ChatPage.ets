// pages/ChatPage.ets
import { Colors, Radius, Fonts } from '../common/DesignSystem'
import { NavBar, EmptyState } from '../common/CommonWidgets'
import { Http, ChatApi, ChatMessage } from '../common/ApiService'
import { global } from '../common/AppStorage'
import { router } from '@kit.ArkUI'

@Entry
@Component
struct ChatPage {
  @State messages: ChatMessage[] = []
  @State inputText: string = ''
  @State loading: boolean = false
  @State hasMore: boolean = true
  @State page: number = 1

  private otherUserId: number = 0
  private otherUserName: string = ''
  private scroller: Scroller = new Scroller()
  private refreshTimer: number = -1

  aboutToAppear(): void {
    const params: Record<string, string> = router.getParams() as Record<string, string>
    if (params !== undefined) {
      const uidStr: string | undefined = params['userId']
      const nameStr: string | undefined = params['userName']
      if (uidStr !== undefined) {
        this.otherUserId = parseInt(uidStr)
      }
      if (nameStr !== undefined) {
        this.otherUserName = nameStr
      }
    }

    if (this.otherUserId > 0 && global.isLoggedIn) {
      this.loadMessages()
      // 定时刷新消息（模拟实时）
      this.refreshTimer = setInterval(() => {
        this.refreshMessages()
      }, 3000)
    }
  }

  aboutToDisappear(): void {
    if (this.refreshTimer >= 0) {
      clearInterval(this.refreshTimer)
    }
  }

  async loadMessages(): Promise<void> {
    if (this.otherUserId === 0) return
    this.loading = true
    const res = await ChatApi.getMessages(this.otherUserId, 1)
    this.loading = false
    if (res.code === 200) {
      this.messages = res.data.list.reverse() // API返回倒序，需要翻转
      this.hasMore = res.data.hasMore
      this.page = 1
      // 滚动到底部
      setTimeout(() => {
        this.scroller.scrollEdge(Edge.Bottom)
      }, 100)
    }
  }

  async refreshMessages(): Promise<void> {
    if (this.otherUserId === 0 || !global.isLoggedIn) return
    const res = await ChatApi.getMessages(this.otherUserId, 1)
    if (res.code === 200) {
      const newMessages = res.data.list.reverse()
      if (newMessages.length > this.messages.length) {
        this.messages = newMessages
        setTimeout(() => {
          this.scroller.scrollEdge(Edge.Bottom)
        }, 50)
      }
    }
  }

  async loadMoreMessages(): Promise<void> {
    if (!this.hasMore || this.loading) return
    this.page++
    const res = await ChatApi.getMessages(this.otherUserId, this.page)
    if (res.code === 200) {
      const olderMessages = res.data.list.reverse()
      this.messages = [...olderMessages, ...this.messages]
      this.hasMore = res.data.hasMore
    }
  }

  async sendMessage(): Promise<void> {
    if (this.inputText.length === 0 || !global.isLoggedIn) return

    const content = this.inputText
    this.inputText = ''

    // 先添加到本地列表（乐观更新）
    const tempMsg: ChatMessage = {
      id: Date.now(),
      senderId: global.currentUser?.id ?? 0,
      receiverId: this.otherUserId,
      content: content,
      msgType: 'TEXT',
      productId: 0,
      isRead: false,
      createdAt: new Date().toISOString(),
      senderName: global.currentUser?.nickname ?? '',
      senderAvatar: global.currentUser?.avatar ?? ''
    }
    this.messages.push(tempMsg)

    // 滚动到底部
    setTimeout(() => {
      this.scroller.scrollEdge(Edge.Bottom)
    }, 50)

    // 发送到服务器
    const msgBody: SendMessageBody = {
      receiverId: this.otherUserId,
      content: content,
      msgType: 'TEXT'
    }
    const res = await Http.post<Object>('/chat/messages', msgBody)

    if (res.code !== 200) {
      // 发送失败，移除临时消息
      this.messages = this.messages.filter((m: ChatMessage) => m.id !== tempMsg.id)
    }
  }

  @Builder
  chatBubble(msg: ChatMessage, isMine: boolean) {
    Row() {
      if (isMine) { Blank() }

      if (!isMine) {
        Text(msg.senderAvatar.length > 0 ? msg.senderAvatar : '👤')
          .fontSize(16).width(32).height(32).borderRadius(Radius.full)
          .backgroundColor(Colors.bgHover).textAlign(TextAlign.Center)
          .margin({ right: 8 })
      }

      Column() {
        if (msg.msgType === 'PRODUCT' && msg.productId > 0) {
          // 商品分享消息
          Row() {
            Text('📦').fontSize(14).margin({ right: 6 })
            Text('[商品分享]')
              .fontSize(Fonts.sm).fontColor(isMine ? '#FFFFFF' : Colors.primary)
          }
          .padding({ left: 12, right: 12, top: 8, bottom: 8 })
          .backgroundColor(isMine ? Colors.primary : Colors.primaryLight)
          .borderRadius(Radius.lg)
          .onClick((): void => {
            router.pushUrl({
              url: 'pages/ProductDetailPage',
              params: { productId: `${msg.productId}` }
            })
          })
        } else {
          Text(msg.content)
            .fontSize(Fonts.base)
            .fontColor(isMine ? '#FFFFFF' : Colors.textPrimary)
            .padding({ left: 14, right: 14, top: 10, bottom: 10 })
            .backgroundColor(isMine ? Colors.primary : Colors.bgHover)
            .borderRadius(Radius.lg)
            .constraintSize({ maxWidth: '75%' })
        }

        Row({ space: 4 }) {
          Text(msg.createdAt.length > 16 ? msg.createdAt.substring(11, 16) : '')
            .fontSize(Fonts.xs).fontColor(Colors.textMuted)
          if (isMine) {
            Text(msg.isRead ? '已读' : '未读')
              .fontSize(Fonts.xs).fontColor(msg.isRead ? Colors.accent : Colors.textMuted)
          }
        }
        .margin({ top: 4 })
        .alignSelf(isMine ? ItemAlign.End : ItemAlign.Start)
      }
      .alignItems(isMine ? HorizontalAlign.End : HorizontalAlign.Start)

      if (isMine) {
        Text(global.currentUser?.avatar ?? '👤')
          .fontSize(16).width(32).height(32).borderRadius(Radius.full)
          .backgroundColor(Colors.bgHover).textAlign(TextAlign.Center)
          .margin({ left: 8 })
      }
      if (!isMine) { Blank() }
    }
    .width('100%').padding({ left: 12, right: 12, top: 6, bottom: 6 })
  }

  build() {
    Column() {
      NavBar({ title: this.otherUserName.length > 0 ? this.otherUserName : '聊天', showBack: true, onBack: (): void => { router.back() } })

      if (this.otherUserId === 0) {
        EmptyState({ icon: '💬', title: '选择联系人开始聊天', subtitle: '' })
      } else if (!global.isLoggedIn) {
        EmptyState({ icon: '🔒', title: '请先登录', subtitle: '登录后即可聊天' })
      } else {
        // 加载更多按钮
        if (this.hasMore && this.messages.length > 0) {
          Row() {
            Text('加载更多历史消息')
              .fontSize(Fonts.sm).fontColor(Colors.primary)
          }
          .width('100%').height(40).justifyContent(FlexAlign.Center)
          .onClick((): void => { this.loadMoreMessages() })
        }

        List({ scroller: this.scroller }) {
          ForEach(this.messages, (msg: ChatMessage) => {
            ListItem() {
              this.chatBubble(msg, global.currentUser !== null && msg.senderId === global.currentUser.id)
            }
          })
        }
        .layoutWeight(1).scrollBar(BarState.Off)
        .padding({ top: 8, bottom: 8 })

        // 快捷操作
        Row({ space: 16 }) {
          Text('📷').fontSize(20)
            .onClick((): void => {
              // TODO: 发送图片
            })
          Text('📦').fontSize(20)
            .onClick((): void => {
              // TODO: 分享商品
            })
        }
        .width('100%').padding({ left: 16, right: 16, top: 8 })
        .backgroundColor('#FFFFFF')

        // 输入区域
        Row() {
          TextInput({ placeholder: '输入消息...', text: this.inputText })
            .layoutWeight(1).height(40)
            .fontSize(Fonts.base).backgroundColor(Colors.bgHover)
            .borderRadius(Radius.full).padding({ left: 16, right: 16 })
            .border({ width: 0 })
            .onChange((v: string): void => { this.inputText = v })
            .onSubmit((): void => { this.sendMessage() })

          Button('发送')
            .height(40).type(ButtonType.Capsule)
            .backgroundColor(this.inputText.length > 0 ? Colors.primary : Colors.textMuted)
            .fontColor('#FFFFFF').fontSize(Fonts.sm).fontWeight(FontWeight.Bold)
            .enabled(this.inputText.length > 0)
            .margin({ left: 8 })
            .onClick((): void => { this.sendMessage() })
        }
        .width('100%').padding({ left: 12, right: 12, top: 8, bottom: 12 })
        .backgroundColor('#FFFFFF')
        .border({ width: { top: 0.5 }, color: Colors.divider })
      }
    }
    .width('100%').height('100%').backgroundColor(Colors.bgPrimary)
  }
}

interface SendMessageBody {
  receiverId: number
  content: string
  msgType: string
}
