// pages/NotificationsPage.ets
import { Colors, Radius, Fonts, Shadow } from '../common/DesignSystem'
import { NavBar, EmptyState, Tag } from '../common/CommonWidgets'
import { Http } from '../common/ApiService'
import { Notification } from '../common/Models'
import { global } from '../common/AppStorage'
import { router } from '@kit.ArkUI'

@Entry
@Component
struct NotificationsPage {
  @State notifications: Notification[] = []
  @State loading: boolean = false

  aboutToAppear(): void {
    this.loadNotifications()
  }

  async loadNotifications(): Promise<void> {
    if (!global.isLoggedIn) return
    this.loading = true
    const res = await Http.get<Notification[]>('/notifications')
    this.loading = false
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

  async readAll(): Promise<void> {
    await Http.post<Object>('/notifications/read-all')
    global.unreadCount = 0
    this.loadNotifications()
  }

  @Builder
  notifCard(item: Notification) {
    Row() {
      if (item.is_read === 0) {
        Circle({ width: 8, height: 8 }).fill(Colors.primary).margin({ right: 10 })
      } else {
        Blank().width(18)
      }
      Column() {
        Row() {
          Text(item.title)
            .fontSize(Fonts.base).fontWeight(FontWeight.Medium)
            .fontColor(Colors.textPrimary)
          Blank()
          if (item.type.length > 0) {
            Tag({ text: item.type, color: Colors.info, bgColor: Colors.infoBg })
          }
        }.width('100%')

        Text(item.content)
          .fontSize(Fonts.sm).fontColor(Colors.textSecondary)
          .margin({ top: 6 }).maxLines(3)
          .textOverflow({ overflow: TextOverflow.Ellipsis })

        Text(item.created_at.length > 16 ? item.created_at.substring(0, 16) : item.created_at)
          .fontSize(Fonts.xs).fontColor(Colors.textMuted).margin({ top: 8 })
      }
      .layoutWeight(1).alignItems(HorizontalAlign.Start)
    }
    .width('100%').padding(16).borderRadius(Radius.xl)
    .backgroundColor(item.is_read === 0 ? Colors.bgPrimary : Colors.bgCard)
    .shadow(Shadow.card).margin({ bottom: 12 })
  }

  build() {
    Column() {
      NavBar({ title: '通知中心', showBack: true, rightText: '全部已读',
        onRight: (): void => { this.readAll() }
      })

      if (!global.isLoggedIn) {
        EmptyState({ icon: '🔒', title: '请先登录', subtitle: '' })
      } else if (this.notifications.length === 0 && !this.loading) {
        EmptyState({ icon: '🔔', title: '暂无通知', subtitle: '' })
      } else {
        List() {
          ForEach(this.notifications, (item: Notification) => {
            ListItem() { this.notifCard(item) }
          })
        }
        .layoutWeight(1).padding({ left: 16, right: 16, top: 12 })
        .scrollBar(BarState.Off).divider(undefined)
      }
    }
    .width('100%').height('100%').backgroundColor(Colors.bgPrimary)
  }
}