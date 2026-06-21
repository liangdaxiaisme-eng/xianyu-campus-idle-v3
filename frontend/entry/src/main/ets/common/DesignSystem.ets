// common/DesignSystem.ets

export class Colors {
  static readonly primary: string = '#FF6B35'
  static readonly primaryDark: string = '#E85A25'
  static readonly primaryLight: string = '#FFF0E9'
  static readonly accent: string = '#4ECDC4'
  static readonly accentDark: string = '#3DBEB5'
  static readonly success: string = '#2ECC71'
  static readonly successBg: string = '#E8F8F0'
  static readonly warning: string = '#F39C12'
  static readonly warningBg: string = '#FFF8E7'
  static readonly error: string = '#E74C3C'
  static readonly errorBg: string = '#FDEDEB'
  static readonly info: string = '#3498DB'
  static readonly infoBg: string = '#EBF5FB'
  static readonly textPrimary: string = '#1A1A2E'
  static readonly textSecondary: string = '#6B7280'
  static readonly textMuted: string = '#9CA3AF'
  static readonly textWhite: string = '#FFFFFF'
  static readonly bgPrimary: string = '#FAFBFE'
  static readonly bgCard: string = '#FFFFFF'
  static readonly bgHover: string = '#F7F8FC'
  static readonly bgDark: string = '#1A1A2E'
  static readonly bgOverlay: string = '#1A1A2E99'
  static readonly divider: string = '#F0F0F5'
}

export class Fonts {
  static readonly xs: number = 10
  static readonly sm: number = 12
  static readonly base: number = 14
  static readonly md: number = 16
  static readonly lg: number = 18
  static readonly xl: number = 22
  static readonly xxl: number = 28
  static readonly display: number = 34
}

export class Radius {
  static readonly xs: number = 4
  static readonly sm: number = 8
  static readonly md: number = 12
  static readonly lg: number = 16
  static readonly xl: number = 20
  static readonly xxl: number = 24
  static readonly full: number = 999
}

export class Spacing {
  static readonly xs: number = 4
  static readonly sm: number = 8
  static readonly md: number = 12
  static readonly lg: number = 16
  static readonly xl: number = 20
  static readonly xxl: number = 24
  static readonly xxxl: number = 32
}

export class Shadow {
  static readonly small: ShadowOptions = {
    radius: 8, color: '#0D000000', offsetX: 0, offsetY: 2
  }
  static readonly medium: ShadowOptions = {
    radius: 16, color: '#14000000', offsetX: 0, offsetY: 4
  }
  static readonly large: ShadowOptions = {
    radius: 24, color: '#1A000000', offsetX: 0, offsetY: 8
  }
  static readonly card: ShadowOptions = {
    radius: 12, color: '#0A000000', offsetX: 0, offsetY: 2
  }
}

export enum OrderStatus {
  PENDING = 0,
  OFFLINE_DEAL = 1,
  SELLER_DONE = 2,
  BUYER_CONFIRM = 3,
  CANCELLED = 4
}

export function getOrderStatusLabel(status: OrderStatus): string {
  if (status === OrderStatus.PENDING) return '待卖家确认'
  if (status === OrderStatus.OFFLINE_DEAL) return '线下交易中'
  if (status === OrderStatus.SELLER_DONE) return '待买家收货'
  if (status === OrderStatus.BUYER_CONFIRM) return '交易完成'
  if (status === OrderStatus.CANCELLED) return '已取消'
  return '未知'
}

export function getOrderStatusColor(status: OrderStatus): string {
  if (status === OrderStatus.PENDING) return Colors.warning
  if (status === OrderStatus.OFFLINE_DEAL) return Colors.info
  if (status === OrderStatus.SELLER_DONE) return Colors.accent
  if (status === OrderStatus.BUYER_CONFIRM) return Colors.success
  if (status === OrderStatus.CANCELLED) return Colors.textMuted
  return Colors.textMuted
}

export enum ProductStatus {
  OFFLINE = 0,
  ON_SALE = 1,
  LOCKED = 2,
  SOLD = 3
}

export function getProductStatusLabel(status: ProductStatus): string {
  if (status === ProductStatus.OFFLINE) return '已下架'
  if (status === ProductStatus.ON_SALE) return '在售'
  if (status === ProductStatus.LOCKED) return '已锁定'
  if (status === ProductStatus.SOLD) return '已售出'
  return '未知'
}

export function getProductStatusColor(status: ProductStatus): string {
  if (status === ProductStatus.OFFLINE) return Colors.textMuted
  if (status === ProductStatus.ON_SALE) return Colors.success
  if (status === ProductStatus.LOCKED) return Colors.warning
  if (status === ProductStatus.SOLD) return Colors.info
  return Colors.textMuted
}