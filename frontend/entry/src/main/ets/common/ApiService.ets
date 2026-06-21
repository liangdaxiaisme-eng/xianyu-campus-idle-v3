// common/ApiService.ets
import { http } from '@kit.NetworkKit'
import { fileIo as fs } from '@kit.CoreFileKit'
import { util } from '@kit.ArkTS'

const BASE_URL: string = 'http://10.0.2.2:8080/api'

export interface ApiRes<T> {
  code: number
  message: string
  data: T
}

export class Http {
  private static token: string = ''

  static setToken(token: string): void {
    Http.token = token
  }

  static getToken(): string {
    return Http.token
  }

  static async get<T>(path: string): Promise<ApiRes<T>> {
    return Http.request<T>('GET', path)
  }

  static async post<T>(path: string, body?: Object): Promise<ApiRes<T>> {
    return Http.request<T>('POST', path, body)
  }

  static async put<T>(path: string, body?: Object): Promise<ApiRes<T>> {
    return Http.request<T>('PUT', path, body)
  }

  static async del<T>(path: string): Promise<ApiRes<T>> {
    return Http.request<T>('DELETE', path)
  }

  static async uploadImage(filePath: string): Promise<ApiRes<UploadResult>> {
    try {
      const file: fs.File = fs.openSync(filePath, fs.OpenMode.READ_ONLY)
      // 必须通过文件句柄 fd 读取，穿透沙盒虚拟路径限制
      const stat: fs.Stat = fs.statSync(file.fd)
      const buffer: ArrayBuffer = new ArrayBuffer(stat.size)
      const readLen: number = fs.readSync(file.fd, buffer)
      fs.closeSync(file)

      if (readLen === 0) {
        return { code: -1, message: '文件读取失败', data: { url: '', fileName: '' } }
      }

      const parts: string[] = filePath.split('/')
      const fileName: string = parts.length > 0 ? parts[parts.length - 1] : 'image.jpg'

      const boundary: string = '----Harmony' + Date.now()
      const encoder: util.TextEncoder = new util.TextEncoder()

      const headerStr: string = `--${boundary}\r\nContent-Disposition: form-data; name="file"; filename="${fileName}"\r\nContent-Type: image/jpeg\r\n\r\n`
      const footerStr: string = `\r\n--${boundary}--\r\n`

      // 【核心修复】：必须使用 .encode() 获取标准的 Uint8Array，绝对禁止使用 .encodeInto()
      const headerBytes: Uint8Array = encoder.encode(headerStr)
      const footerBytes: Uint8Array = encoder.encode(footerStr)
      const fileBytes: Uint8Array = new Uint8Array(buffer, 0, readLen)

      // 此时 length 计算才绝对安全且为数字
      const totalLen: number = headerBytes.length + fileBytes.length + footerBytes.length
      const bodyBuf: ArrayBuffer = new ArrayBuffer(totalLen)
      const bodyView: Uint8Array = new Uint8Array(bodyBuf)

      bodyView.set(headerBytes, 0)
      bodyView.set(fileBytes, headerBytes.length)
      bodyView.set(footerBytes, headerBytes.length + fileBytes.length)

      const req = http.createHttp()
      const options: http.HttpRequestOptions = {
        method: http.RequestMethod.POST,
        header: {
          'Authorization': Http.token.length > 0 ? `Bearer ${Http.token}` : '',
          'Content-Type': `multipart/form-data; boundary=${boundary}`
        },
        extraData: bodyBuf,
        connectTimeout: 30000,
        readTimeout: 30000
      }

      const response = await req.request(`${BASE_URL}/upload/image`, options)
      req.destroy()

      const result: ApiRes<UploadResult> = JSON.parse(response.result as string) as ApiRes<UploadResult>
      return result
    } catch (err) {
      console.error('Upload Error:', JSON.stringify(err))
      return { code: -1, message: '上传失败', data: { url: '', fileName: '' } }
    }
  }

  static async uploadImages(filePaths: string[]): Promise<ApiRes<string[]>> {
    try {
      const boundary: string = '----Harmony' + Date.now()
      const encoder: util.TextEncoder = new util.TextEncoder()
      const parts: Uint8Array[] = []

      for (let i: number = 0; i < filePaths.length; i++) {
        const file: fs.File = fs.openSync(filePaths[i], fs.OpenMode.READ_ONLY)
        const stat: fs.Stat = fs.statSync(file.fd)
        const buffer: ArrayBuffer = new ArrayBuffer(stat.size)
        const readLen: number = fs.readSync(file.fd, buffer)
        fs.closeSync(file)

        const pathParts: string[] = filePaths[i].split('/')
        const fileName: string = pathParts.length > 0 ? pathParts[pathParts.length - 1] : `img_${i}.jpg`

        const headerStr: string = `--${boundary}\r\nContent-Disposition: form-data; name="files"; filename="${fileName}"\r\nContent-Type: image/jpeg\r\n\r\n`

        // 【核心修复】：同步修改批量上传链路
        parts.push(encoder.encode(headerStr))
        parts.push(new Uint8Array(buffer, 0, readLen))
        parts.push(encoder.encode('\r\n'))
      }
      parts.push(encoder.encode(`--${boundary}--\r\n`))

      let totalLen: number = 0
      for (const p of parts) {
        totalLen += p.length
      }
      const bodyBuf: ArrayBuffer = new ArrayBuffer(totalLen)
      const bodyView: Uint8Array = new Uint8Array(bodyBuf)
      let offset: number = 0
      for (const p of parts) {
        bodyView.set(p, offset)
        offset += p.length
      }

      const req = http.createHttp()
      const options: http.HttpRequestOptions = {
        method: http.RequestMethod.POST,
        header: {
          'Authorization': Http.token.length > 0 ? `Bearer ${Http.token}` : '',
          'Content-Type': `multipart/form-data; boundary=${boundary}`
        },
        extraData: bodyBuf,
        connectTimeout: 60000,
        readTimeout: 60000
      }

      const response = await req.request(`${BASE_URL}/upload/images`, options)
      req.destroy()

      const result: ApiRes<string[]> = JSON.parse(response.result as string) as ApiRes<string[]>
      return result
    } catch (err) {
      console.error('Upload Error:', JSON.stringify(err))
      return { code: -1, message: '上传失败', data: [] }
    }
  }

  private static async request<T>(method: string, path: string, body?: Object): Promise<ApiRes<T>> {
    try {
      const headers: Record<string, string> = {
        'Content-Type': 'application/json'
      }
      if (Http.token.length > 0) {
        headers['Authorization'] = `Bearer ${Http.token}`
      }

      const req = http.createHttp()
      const options: http.HttpRequestOptions = {
        method: method === 'GET' ? http.RequestMethod.GET :
          method === 'POST' ? http.RequestMethod.POST :
            method === 'PUT' ? http.RequestMethod.PUT :
              http.RequestMethod.DELETE,
        header: headers,
        extraData: body ? JSON.stringify(body) : undefined,
        connectTimeout: 10000,
        readTimeout: 10000
      }

      const response = await req.request(`${BASE_URL}${path}`, options)
      req.destroy()

      const result: ApiRes<T> = JSON.parse(response.result as string) as ApiRes<T>
      return result
    } catch (err) {
      console.error('HTTP Error:', JSON.stringify(err))
      return { code: -1, message: '网络连接失败', data: '' } as ApiRes<T>
    }
  }
}

export interface UploadResult {
  url: string
  fileName: string
}

export interface Product {
  id: number
  seller_id: number
  title: string
  description: string
  category: string
  price: number
  original_price: number
  quality: string
  status: number
  buyer_id: number
  view_count: number
  created_at: string
  images: string[]
  seller_name: string
  seller_avatar: string
  seller_phone: string
  seller_campus: string
  favorite_count: number
  isFavorited: boolean
}

export interface ProductRequest {
  title: string
  description: string
  category: string
  price: number
  originalPrice: number
  quality: string
  images: string[]
}

export interface PageResult<T> {
  list: T[]
  total: number
  page: number
  size: number
  totalPages: number
}

export interface Category {
  name: string
  icon: string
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

export interface ChatMessage {
  id: number
  senderId: number
  receiverId: number
  content: string
  msgType: string
  productId: number
  isRead: boolean
  createdAt: string
  senderName: string
  senderAvatar: string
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

export class SearchApi {
  static async search(keyword: string, category: string, page: number): Promise<ApiRes<PageResult<Product>>> {
    let url = `/search?keyword=${encodeURIComponent(keyword)}&page=${page}`
    if (category.length > 0) {
      url += `&category=${encodeURIComponent(category)}`
    }
    return Http.get<PageResult<Product>>(url)
  }

  static async getHistory(page: number): Promise<ApiRes<SearchHistoryListResult>> {
    return Http.get(`/search/history?page=${page}`)
  }

  static async clearHistory(): Promise<ApiRes<string>> {
    return Http.del('/search/history')
  }

  static async getHotKeywords(): Promise<ApiRes<HotKeywordsResult>> {
    return Http.get('/search/hot-keywords')
  }

  static async getRecommendations(page: number): Promise<ApiRes<ProductListResult>> {
    return Http.get(`/search/recommend?page=${page}`)
  }
}

export interface SearchHistoryListResult {
  list: SearchHistoryItem[]
}

export interface HotKeywordsResult {
  keywords: string[]
}

export interface ProductListResult {
  list: Product[]
}

export class ChatApi {
  static async getMessages(otherId: number, page: number): Promise<ApiRes<ChatMessageListResult>> {
    return Http.get(`/chat/messages/${otherId}?page=${page}`)
  }

  static async getConversations(): Promise<ApiRes<ConversationListResult>> {
    return Http.get('/chat/conversations')
  }

  static async getUnreadCount(): Promise<ApiRes<UnreadCountResult>> {
    return Http.get('/chat/unread')
  }
}

export interface ChatMessageListResult {
  list: ChatMessage[]
  total: number
  hasMore: boolean
}

export interface ConversationListResult {
  conversations: Conversation[]
  totalUnread: number
}

export interface UnreadCountResult {
  unreadCount: number
}

export class ReviewApi {
  static async createReview(orderId: number, rating: number, content: string, tags: string): Promise<ApiRes<ReviewCreateResult>> {
    const body: ReviewRequestBody = { orderId, rating, content, tags }
    return Http.post('/reviews', body)
  }

  static async createSellerReview(orderId: number, rating: number, content: string, tags: string): Promise<ApiRes<ReviewCreateResult>> {
    const body: ReviewRequestBody = { orderId, rating, content, tags }
    return Http.post('/reviews/seller', body)
  }

  static async getUserReviews(userId: number, page: number): Promise<ApiRes<ReviewListResult>> {
    return Http.get(`/reviews/user/${userId}?page=${page}`)
  }

  static async getProductReviews(productId: number, page: number): Promise<ApiRes<ReviewListResult>> {
    return Http.get(`/reviews/product/${productId}?page=${page}`)
  }

  static async getOrderReviewStatus(orderId: number): Promise<ApiRes<ReviewStatusResult>> {
    return Http.get(`/reviews/order/${orderId}/status`)
  }
}

export interface ReviewRequestBody {
  orderId: number
  rating: number
  content: string
  tags: string
}

export interface ReviewCreateResult {
  id: number
}

export interface ReviewListResult {
  list: Review[]
  total: number
  averageRating: number
  goodRate: number
}

export interface ReviewStatusResult {
  buyerReviewed: boolean
  sellerReviewed: boolean
}

export class ProductApi {
  static async update(id: number, data: ProductRequest): Promise<ApiRes<ProductUpdateResult>> {
    return Http.put(`/products/${id}`, data)
  }

  static async offline(id: number): Promise<ApiRes<string>> {
    return Http.put(`/products/${id}/offline`)
  }

  static async online(id: number): Promise<ApiRes<string>> {
    return Http.put(`/products/${id}/online`)
  }

  static async delete(id: number): Promise<ApiRes<string>> {
    return Http.del(`/products/${id}`)
  }

  static async toggleFavorite(id: number): Promise<ApiRes<FavoriteResult>> {
    return Http.post(`/products/${id}/favorite`)
  }

  static async checkFavorite(id: number): Promise<ApiRes<FavoriteResult>> {
    return Http.get(`/products/${id}/favorite/status`)
  }
}

export interface ProductUpdateResult {
  id: number
}

export interface FavoriteResult {
  isFavorited: boolean
}