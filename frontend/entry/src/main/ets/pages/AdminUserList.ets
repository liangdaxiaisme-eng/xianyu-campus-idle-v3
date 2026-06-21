// pages/AdminUserList.ets
import { Colors, Radius, Fonts, Shadow } from '../common/DesignSystem'
import { NavBar } from '../common/CommonWidgets'
import { Http } from '../common/ApiService'
import { promptAction } from '@kit.ArkUI'

interface UserItem {
  id: number
  username: string
  nickname: string
  phone: string
  campus: string
  role: number
  status: number
  created_at: string
}

interface StatusRequest {
  status: number
}

@Entry
@Component
struct AdminUserListPage {
  @State users: UserItem[] = []
  @State loading: boolean = true

  aboutToAppear(): void {
    this.loadUsers()
  }

  async loadUsers(): Promise<void> {
    this.loading = true
    const res = await Http.get<UserItem[]>('/admin/users')
    this.loading = false
    if (res.code === 200) {
      this.users = res.data
    }
  }

  async toggleStatus(user: UserItem): Promise<void> {
    const newStatus: number = user.status === 1 ? 0 : 1
    const body: StatusRequest = { status: newStatus }
    const res = await Http.put<Object>(`/admin/users/${user.id}/status`, body)
    if (res.code === 200) {
      user.status = newStatus
      promptAction.showToast({ message: newStatus === 1 ? '已启用' : '已禁用' })
    }
  }

  @Builder
  userCard(user: UserItem) {
    Row() {
      Column() {
        Text(user.nickname || user.username)
          .fontSize(Fonts.base).fontWeight(FontWeight.Medium).fontColor(Colors.textPrimary)
        Row({ space: 8 }) {
          Text(user.role === 1 ? '管理员' : '普通用户')
            .fontSize(10)
            .fontColor(user.role === 1 ? '#FF4D4F' : Colors.textMuted)
            .backgroundColor(user.role === 1 ? '#FFF0F0' : Colors.bgHover)
            .padding({ left: 6, right: 6, top: 2, bottom: 2 })
            .borderRadius(4)
          if (user.campus.length > 0) {
            Text(user.campus).fontSize(10).fontColor(Colors.textMuted)
          }
        }.margin({ top: 4 })
      }
      .alignItems(HorizontalAlign.Start).layoutWeight(1)

      Column() {
        Text(user.status === 1 ? '正常' : '已禁用')
          .fontSize(11)
          .fontColor(user.status === 1 ? '#52C41A' : Colors.error)
        Text('切换')
          .fontSize(10).fontColor(Colors.primary)
          .margin({ top: 4 })
          .onClick((): void => { this.toggleStatus(user) })
      }.alignItems(HorizontalAlign.Center)
    }
    .width('100%').padding(16).borderRadius(Radius.lg)
    .backgroundColor(Colors.bgCard).shadow(Shadow.card)
    .margin({ bottom: 10 })
  }

  build() {
    Column() {
      NavBar({ title: '用户管理', showBack: true, rightText: '刷新',
        onRight: (): void => { this.loadUsers() }
      })

      if (this.loading) {
        Column() {
          LoadingProgress().width(36).height(36).color(Colors.primary)
        }.width('100%').layoutWeight(1).justifyContent(FlexAlign.Center)
      } else {
        List() {
          ForEach(this.users, (user: UserItem) => {
            ListItem() { this.userCard(user) }
          })
        }
        .layoutWeight(1).padding({ left: 16, right: 16, top: 12 })
        .scrollBar(BarState.Off)
      }
    }
    .width('100%').height('100%').backgroundColor(Colors.bgPrimary)
  }
}
