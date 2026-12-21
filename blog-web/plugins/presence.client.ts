/** 实时在线人数：打开任意页面就开始心跳（2026-12-21）。 */
export default defineNuxtPlugin(() => {
  usePresence().start()
})
