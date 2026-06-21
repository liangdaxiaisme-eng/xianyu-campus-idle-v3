// common/Models.ets

export interface User {
  id: number
  username: string
  nickname: string
  phone: string
  campus: string
  avatar: string
  role: number
  publishedCount: number
  soldCount: number
  boughtCount: number
}

export interface Product {
  id: number
  seller_id: number
  title: string
  description: string
  category: string
  price: number
  original_price: number
  images: string[]
  quality: string
  status: number
  buyer_id: number
  view_count: number
  seller_name: string
  seller_avatar: string
  seller_phone: string
  seller_campus: string
  created_at: string
  favorite_count: number
  isFavorited?: boolean
}

export interface ProductRequest {
  title: string
  description?: string
  category: string
  price: number
  originalPrice?: number
  quality?: string
  images?: string[]
}

export interface Order {
  id: number
  order_no: string
  product_id: number
  product_title: string
  product_price: number
  product_image: string
  buyer_id: number
  seller_id: number
  buyer_name: string
  seller_name: string
  status: number
  remark: string
  created_at: string
}

export interface Notification {
  id: number
  title: string
  content: string
  type: string
  is_read: number
  created_at: string
}

export interface PageResult<T> {
  list: T[]
  total: number
  page: number
  size: number
  totalPages: number
}

export interface Dashboard {
  totalUsers: number
  totalProducts: number
  totalOrders: number
  completedOrders: number
}

export interface Category {
  name: string
  icon: string
}

export interface ChatMessage {
  id: number
  senderId: number
  receiverId: number
  content: string
  msgType: string
  productId?: number
  isRead: boolean
  createdAt: string
  senderName?: string
  senderAvatar?: string
}

export interface Conversation {
  userId: number
  userName: string
  userAvatar: string
  userCampus: string
  lastMessage: string
  lastMessageType: string
  lastTime: string
  unreadCount: number
}

export interface Review {
  id: number
  orderId: number
  productId: number
  reviewerId: number
  revieweeId: number
  rating: number
  content: string
  tags: string
  reviewType: string
  createdAt: string
  reviewerName: string
  reviewerAvatar: string
}

export interface SearchHistoryItem {
  id: number
  keyword: string
  category: string
  resultCount: number
  createdAt: string
}

export interface ReviewStats {
  averageRating: number
  goodRate: number
  total: number
}
