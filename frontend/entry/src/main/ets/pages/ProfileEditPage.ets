// pages/ProfileEditPage.ets
import { Colors, Radius, Fonts } from '../common/DesignSystem'
import { NavBar, PrimaryButton } from '../common/CommonWidgets'
import { Http } from '../common/ApiService'
import { User } from '../common/Models'
import { global } from '../common/AppStorage'
import { router, promptAction } from '@kit.ArkUI'
import { picker } from '@kit.CoreFileKit'

interface ProfileRequest {
  nickname: string
  phone: string
  campus: string
}

@Entry
@Component
struct ProfileEditPage {
  @State nickname: string = ''
  @State phone: string = ''
  @State campus: string = ''
  @State loading: boolean = false
  @State successMsg: string = ''
  @State avatarUrl: string = ''
  @State avatarUri: string = ''

  aboutToAppear(): void {
    if (global.currentUser !== null) {
      this.nickname = global.currentUser.nickname
      this.phone = global.currentUser.phone
      this.campus = global.currentUser.campus
    }
  }

  async saveProfile(): Promise<void> {
    this.loading = true
    this.successMsg = ''
    const profileBody: ProfileRequest = {
      nickname: this.nickname,
      phone: this.phone,
      campus: this.campus
    }
    const res = await Http.put<User>('/user/profile', profileBody)
    this.loading = false
    if (res.code === 200) {
      global.currentUser = res.data
      this.successMsg = '保存成功'
    }
  }

  async pickAvatar(): Promise<void> {
    try {
      const photoPicker = new picker.PhotoViewPicker()
      const result = await photoPicker.select({
        maxSelectNumber: 1,
        MIMEType: picker.PhotoViewMIMETypes.IMAGE_TYPE
      })

      if (result && result.photoUris && result.photoUris.length > 0) {
        const uri: string = result.photoUris[0]
        this.avatarUri = uri
        this.avatarUrl = uri

        const uploadRes = await Http.uploadImage(uri)
        if (uploadRes.code === 200 && uploadRes.data && uploadRes.data.url) {
          const imgUrl: string = uploadRes.data.url
          this.avatarUrl = imgUrl
          if (global.currentUser) {
            global.currentUser.avatar = imgUrl
          }
        }
      }
    } catch (err) {
      // 用户取消选择，忽略
    }
  }

  @Builder
  editField(label: string, value: string, onChange: (v: string) => void) {
    Column() {
      Text(label).fontSize(Fonts.sm).fontColor(Colors.textMuted).margin({ bottom: 6 })
      TextInput({ placeholder: `请输入${label}`, text: value })
        .width('100%').height(44).fontSize(Fonts.base)
        .backgroundColor(Colors.bgPrimary).borderRadius(Radius.md)
        .padding({ left: 12, right: 12 }).border({ width: 0 })
        .onChange((v: string): void => { onChange(v) })
    }.margin({ bottom: 14 })
  }

  build() {
    Column() {
      NavBar({ title: '编辑资料', showBack: true, onBack: (): void => { router.back() } })

      if (this.successMsg.length > 0) {
        Text(this.successMsg)
          .fontSize(Fonts.sm).fontColor(Colors.success)
          .padding(12).width('100%').textAlign(TextAlign.Center)
          .backgroundColor(Colors.successBg)
      }

      Column() {
        Column() {
          if (this.avatarUrl.length > 0) {
            Image(this.avatarUrl)
              .width(88).height(88).borderRadius(Radius.full)
              .objectFit(ImageFit.Cover)
          } else {
            Text('👤').fontSize(40).fontColor(Colors.textMuted)
          }
        }
        .width(88).height(88).borderRadius(Radius.full)
        .backgroundColor(Colors.bgHover)
        .onClick((): void => { this.pickAvatar() })

        Text(this.avatarUrl.length > 0 ? '点击更换头像' : '点击选择头像')
          .fontSize(Fonts.sm).fontColor(Colors.primary).margin({ top: 8 })

        this.editField('昵称', this.nickname, (v: string): void => { this.nickname = v })
        this.editField('手机号', this.phone, (v: string): void => { this.phone = v })
        this.editField('所在校区', this.campus, (v: string): void => { this.campus = v })

        PrimaryButton({
          text: this.loading ? '保存中...' : '保存修改',
          isLoading: this.loading,
          onBtnClick: (): void => { this.saveProfile() }
        }).margin({ top: 16 })
      }
      .width('100%').padding(24).alignItems(HorizontalAlign.Center)
    }
    .width('100%').height('100%').backgroundColor(Colors.bgCard)
  }
}
