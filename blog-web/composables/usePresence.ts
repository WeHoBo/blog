/**
 * 实时在线人数（2026-12-21）。
 *
 * 规则很简单：**只要打开网页就记**——插件在应用启动时调一次 start()，
 * 访客身份存在 localStorage（匿名随机标识，不关联账号），每 30 秒打一次心跳；
 * 后端 90 秒内见过的心跳算在线，心跳响应里直接带回最新人数，不用再单独轮询。
 *
 * 首页 HTML 走 routeRules 缓存（20s SWR），人数必须由浏览器挂载后自己取，不能 SSR 渲染。
 * 接口失败时保留上一次的数字，不弹错、不阻塞页面——它只是横幅上的一行小字。
 */
const HEARTBEAT_MS = 30_000
const STORAGE_KEY = 'boguan.presence.id'
const ID_PATTERN = /^[A-Za-z0-9_-]{8,64}$/

/** 模块级定时器：同一个标签页里只跑一份心跳（Header/首页/任何组件重复调 start 都不会叠加） */
let timer: ReturnType<typeof setInterval> | undefined
let onVisible: (() => void) | undefined

function newId() {
  const c = globalThis.crypto
  if (c?.randomUUID) return c.randomUUID()
  return 'v' + Date.now().toString(36) + Math.random().toString(36).slice(2, 12)
}

function visitorId() {
  try {
    let id = localStorage.getItem(STORAGE_KEY)
    if (!id || !ID_PATTERN.test(id)) {
      id = newId()
      localStorage.setItem(STORAGE_KEY, id)
    }
    return id
  } catch {
    // 隐私模式禁用 localStorage：退回临时标识，本次访问仍会计入在线
    return newId()
  }
}

export const usePresence = () => {
  const online = useState<number>('presence:online', () => 0)
  const ready = useState<boolean>('presence:ready', () => false)
  const api = useApi()

  async function ping() {
    if (!import.meta.client) return
    try {
      const res = await api.post<{ code: number; data?: { online?: number } }>('/presence/ping', { id: visitorId() })
      if (res?.code === 200 && typeof res.data?.online === 'number') {
        online.value = res.data.online
        ready.value = true
      }
    } catch {
      // 静默失败：人数只是展示信息
    }
  }

  function start() {
    if (!import.meta.client || timer) return
    ping()
    timer = setInterval(ping, HEARTBEAT_MS)
    // 后台标签页计时器会被浏览器节流：切回前台立刻补一次心跳
    onVisible = () => { if (document.visibilityState === 'visible') ping() }
    document.addEventListener('visibilitychange', onVisible)
  }

  function stop() {
    if (timer) clearInterval(timer)
    timer = undefined
    if (onVisible) document.removeEventListener('visibilitychange', onVisible)
    onVisible = undefined
  }

  return { online, ready, ping, start, stop }
}
