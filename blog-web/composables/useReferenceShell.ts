import { isReferenceLayout } from '~/composables/useSkin'

export function useReferenceShell() {
  const { current } = useSkin()
  const reference = computed(() => isReferenceLayout(current.value.layout))
  /** 新主风格「晴岚」：顶部导航（下滚收胶囊）+ 自己的首页组件，不走参考版式那套全量列表 */
  const studio = computed(() => current.value.layout === 'studio')
  /** 左侧竖栏壳只留给参考版式里带竖栏的两套（当前皮肤列表已不含它们，保留判断兼容旧值） */
  const rail = computed(() => current.value.layout === 'platform' || current.value.layout === 'album')
  return { current, reference, studio, rail }
}
