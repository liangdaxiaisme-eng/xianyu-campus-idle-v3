// common/AppStorage.ets
import { User } from './Models'

type VoidCallback = () => void

export class GlobalState {
  private static instance: GlobalState | null = null

  private _isLoggedIn: boolean = false
  private _currentUser: User | null = null
  private _unreadCount: number = 0
  private _favorites: number[] = []
  private _listeners: Map<string, VoidCallback[]> = new Map()

  private constructor() {}

  static getInstance(): GlobalState {
    if (GlobalState.instance === null) {
      GlobalState.instance = new GlobalState()
    }
    return GlobalState.instance
  }

  get isLoggedIn(): boolean {
    return this._isLoggedIn
  }

  set isLoggedIn(v: boolean) {
    this._isLoggedIn = v
    this.emit('loginChange')
  }

  get currentUser(): User | null {
    return this._currentUser
  }

  set currentUser(u: User | null) {
    this._currentUser = u
    this.emit('userChange')
  }

  get unreadCount(): number {
    return this._unreadCount
  }

  set unreadCount(n: number) {
    this._unreadCount = n
    this.emit('unreadChange')
  }

  get favorites(): number[] {
    return this._favorites
  }

  toggleFavorite(productId: number): void {
    const idx: number = this._favorites.indexOf(productId)
    if (idx >= 0) {
      this._favorites.splice(idx, 1)
    } else {
      this._favorites.push(productId)
    }
    this.emit('favChange')
  }

  isFavorite(productId: number): boolean {
    return this._favorites.indexOf(productId) >= 0
  }

  on(event: string, cb: VoidCallback): void {
    let cbs: VoidCallback[] | undefined = this._listeners.get(event)
    if (cbs === undefined) {
      cbs = []
      this._listeners.set(event, cbs)
    }
    cbs.push(cb)
  }

  emit(event: string): void {
    const cbs: VoidCallback[] | undefined = this._listeners.get(event)
    if (cbs !== undefined) {
      for (let i: number = 0; i < cbs.length; i++) {
        cbs[i]()
      }
    }
  }

  logout(): void {
    this._isLoggedIn = false
    this._currentUser = null
    this._favorites = []
    this._unreadCount = 0
    this.emit('loginChange')
  }
}

export const global: GlobalState = GlobalState.getInstance()