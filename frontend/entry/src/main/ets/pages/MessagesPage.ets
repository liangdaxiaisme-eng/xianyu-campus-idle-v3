// pages/MessagesPage.ets
import { Colors, Radius, Fonts, Shadow } from '../common/DesignSystem'
import { NavBar, EmptyState } from '../common/CommonWidgets'
import { Http, ChatApi, Conversation as ChatConversation, Notification } from '../common/ApiService'
import { global } from '../common/AppStorage'
import { router } from '@kit.ArkUI'

@Entry
@Component
struct MessagesPage {
  @State conversations: ChatConversation[] = []
  @State notifications: Notification[] = []
  @State loading: boolean = false
  @State currentTab: number = 0
  @State totalUnread: number = 0

  private refreshTimer: number = -1

  aboutToAppear(): void {
    this.loadData()
    this.refreshTimer = setInterval(() => {
      this.loadConversations()
    }, 5000)
  }

  aboutToDisappear(): void {
    if (this.refreshTimer >= 0) {
      clearInterval(this.refreshTimer)
    }
  }

  async loadData(): Promise<void> {
    if (!global.isLoggedIn) return
    this.loading = true
    await Promise.all([this.loadConversations(), this.loadNotifications()])
    this.loading = false
  }

  async loadConversations(): Promise<void> {
    if (!global.isLoggedIn) return
    const res = await ChatApi.getConversations()
    if (res.code === 200) {
      this.conversations = res.data.conversations
      this.totalUnread = res.data.totalUnread
    }
  }

  async loadNotifications(): Promise<void> {
    if (!global.isLoggedIn) return
    const res = await Http.get<Notification[]>('/notifications')
    if (res.code === 200) {
      this.notifications = res.data
      let unread: number = 0
      for (let i: number = 0; i < this.notifications.length; i++) {
        if (this.notifications[i].is_read === 0) {
          unread++
        }
      }
      global.unreadCount = unread
    }
  }

  async readAllNotifications(): Promise<void> {
    await Http.post<Object>('/notifications/read-all')
    global.unreadCount = 0
    this.loadNotifications()
  }

  formatTime(timeStr: string): string {
    if (!timeStr || timeStr.length < 16) return ''
    const now = new Date()
    const msgDate = new Date(timeStr)
    const today = new Date(now.getFullYear(), now.getMonth(), now.getDate())
    const yesterday = new Date(today.getTime() - 86400000)

    if (msgDate >= today) {
      return timeStr.substring(11, 16)
    } else if (msgDate >= yesterday) {
      return '昨天'
    } else if (now.getTime() - msgDate.getTime() < 7 * 86400000) {
      const days = ['周日', '周一', '周二', '周三', '周四', '周五', '周六']
      return days[msgDate.getDay()]
    } else {
      return timeStr.substring(5, 10)
    }
  }

  getNotifIcon(type: string): string {
    if (type === 'order') return '📦'
    if (type === 'product') return '🛍️'
    if (type === 'system') return '🔔'
    return '📢'
  }

  @Builder
  convItem(conv: ChatConversation) {
    Row() {
      // 头像
      Stack({ alignContent: Alignment.BottomEnd }) {
        Text(conv.userAvatar && conv.userAvatar.length > 0 ? conv.userAvatar : '👤')
          .fontSize(28)
          .width(52).height(52).borderRadius(Radius.full)
          .backgroundColor(Colors.bgHover)
          .textAlign(TextAlign.Center)
        if (conv.unreadCount > 0) {
          Text(`${conv.unreadCount > 99 ? '99+' : conv.unreadCount}`)
            .fontSize(10).fontColor('#FFFFFF')
            .constraintSize({ minWidth: 18 }).height(18).borderRadius(9)
            .backgroundColor(Colors.error).textAlign(TextAlign.Center)
            .padding({ left: 4, right: 4 })
        }
      }
      .width(52).height(52)

      // 信息
      Column() {
        Row() {
          Text(conv.userName || '匿名用户')
            .fontSize(Fonts.base).fontWeight(FontWeight.Medium)
            .fontColor(Colors.textPrimary).maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
          Blank()
          Text(this.formatTime(conv.lastTime))
            .fontSize(Fonts.xs).fontColor(Colors.textMuted)
        }.width('100%')

        Row() {
          if (conv.lastMessageType === 'IMAGE') {
            Text('[图片]').fontSize(Fonts.sm).fontColor(Colors.textMuted)
          } else if (conv.lastMessageType === 'PRODUCT') {
            Text('[商品分享]').fontSize(Fonts.sm).fontColor(Colors.textMuted)
          } else {
            Text(conv.lastMessage || '')
              .fontSize(Fonts.sm).fontColor(Colors.textMuted)
              .maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
          }
        }
        .width('100%').margin({ top: 4 })
      }
      .layoutWeight(1).margin({ left: 12 }).alignItems(HorizontalAlign.Start)
    }
    .width('100%').padding({ left: 16, right: 16, top: 12, bottom: 12 })
    .backgroundColor(Colors.bgCard)
    .onClick((): void => {
      router.pushUrl({
        url: 'pages/ChatPage',
        params: { userId: `${conv.userId}`, userName: conv.userName }
      })
    })
  }

  @Builder
  notifItem(notif: Notification) {
    Row() {
      if (notif.is_read === 0) {
        Circle({ width: 8, height: 8 }).fill(Colors.primary).margin({ right: 10 })
      } else {
        Blank().width(18)
      }
      Column() {
        Row() {
          Text(this.getNotifIcon(notif.type)).fontSize(16).margin({ right: 6 })
          Text(notif.title)
            .fontSize(Fonts.base).fontWeight(FontWeight.Medium)
            .fontColor(Colors.textPrimary)
          Blank()
          Text(this.formatTime(notif.created_at))
            .fontSize(Fonts.xs).fontColor(Colors.textMuted)
        }.width('100%')

        Text(notif.content)
          .fontSize(Fonts.sm).fontColor(Colors.textSecondary)
          .margin({ top: 6 }).maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
      }
      .layoutWeight(1).alignItems(HorizontalAlign.Start)
    }
    .width('100%').padding({ left: 16, right: 16, top: 12, bottom: 12 })
    .backgroundColor(notif.is_read === 0 ? '#FFF8F0' : Colors.bgCard)
    .borderRadius(Radius.md)
    .margin({ bottom: 8 })
  }

  build() {
    Column() {
      // 顶部导航
      Row() {
        Row() {
          Text('←').fontSize(Fonts.xl).fontColor(Colors.textPrimary).fontWeight(FontWeight.Bold)
        }
        .width(40).height(40).borderRadius(Radius.full)
        .backgroundColor(Colors.bgHover).justifyContent(FlexAlign.Center)
        .onClick((): void => { router.back() })

        Text('消息中心')
          .fontSize(Fonts.lg).fontWeight(FontWeight.Bold)
          .fontColor(Colors.textPrimary).layoutWeight(1).textAlign(TextAlign.Center)

        if (this.currentTab === 1 && this.notifications.length > 0) {
          Text('全部已读')
            .fontSize(Fonts.sm).fontColor(Colors.primary)
            .onClick((): void => { this.readAllNotifications() })
        } else {
          Blank().width(40)
        }
      }
      .width('100%').height(56).padding({ left: 16, right: 16 }).backgroundColor(Colors.bgCard)

      // Tab 切换
      Row() {
        Row() {
          Text('聊天')
            .fontSize(Fonts.base).fontWeight(this.currentTab === 0 ? FontWeight.Bold : FontWeight.Normal)
            .fontColor(this.currentTab === 0 ? Colors.primary : Colors.textMuted)
          if (this.totalUnread > 0) {
            Text(`(${this.totalUnread})`)
              .fontSize(Fonts.xs).fontColor(Colors.error).margin({ left: 4 })
          }
        }
        .padding({ bottom: 8 })
        .border(this.currentTab === 0 ?
          { width: { bottom: 2 }, color: Colors.primary } :
          { width: { bottom: 0 } })
        .onClick((): void => { this.currentTab = 0 })

        Blank()

        Row() {
          Text('通知')
            .fontSize(Fonts.base).fontWeight(this.currentTab === 1 ? FontWeight.Bold : FontWeight.Normal)
            .fontColor(this.currentTab === 1 ? Colors.primary : Colors.textMuted)
          if (global.unreadCount > 0) {
            Text(`(${global.unreadCount})`)
              .fontSize(Fonts.xs).fontColor(Colors.error).margin({ left: 4 })
          }
        }
        .padding({ bottom: 8 })
        .border(this.currentTab === 1 ?
          { width: { bottom: 2 }, color: Colors.primary } :
          { width: { bottom: 0 } })
        .onClick((): void => { this.currentTab = 1 })
      }
      .width('100%').padding({ left: 24, right: 24 })
      .backgroundColor(Colors.bgCard)
      .border({ width: { bottom: 0.5 }, color: Colors.divider })

      // 内容区
      if (!global.isLoggedIn) {
        EmptyState({ icon: '🔒', title: '登录后查看消息', subtitle: '' })
      } else if (this.loading) {
        Column() {
          LoadingProgress().width(36).height(36).color(Colors.primary)
          Text('加载中...').fontSize(Fonts.base).fontColor(Colors.textMuted).margin({ top: 8 })
        }.width('100%').height('100%').justifyContent(FlexAlign.Center)
      } else if (this.currentTab === 0) {
        // 聊天列表
        if (this.conversations.length === 0) {
          EmptyState({ icon: '💬', title: '暂无聊天', subtitle: '去商品详情页联系卖家吧' })
        } else {
          List() {
            ForEach(this.conversations, (conv: ChatConversation) => {
              ListItem() { this.convItem(conv) }
            })
          }
          .layoutWeight(1)
          .divider({ strokeWidth: 0.5, color: Colors.divider, startMargin: 80 })
          .padding({ top: 8 })
        }
      } else {
        // 通知列表
        if (this.notifications.length === 0) {
          EmptyState({ icon: '🔔', title: '暂无通知', subtitle: '' })
        } else {
          List() {
            ForEach(this.notifications, (notif: Notification) => {
              ListItem() { this.notifItem(notif) }
            })
          }
          .layoutWeight(1)
          .padding({ left: 16, right: 16, top: 12 })
          .divider(undefined)
        }
      }
    }
    .width('100%').height('100%').backgroundColor(Colors.bgPrimary)
  }
}
