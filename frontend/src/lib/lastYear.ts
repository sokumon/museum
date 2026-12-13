import { watch, type Ref } from 'vue'
import { FIRST, LAST } from '../data'

// The year the visitor was last in, for this browser session. The home page
// opens on it instead of rolling from today, so coming back feels like
// stepping out of the room you were just in.
const KEY = 'museum:last-year'

export function lastYear(): number | null {
  const y = Number(sessionStorage.getItem(KEY))
  return y >= FIRST && y <= LAST ? y : null
}

export function rememberYear(year: Ref<number>) {
  watch(year, (y) => sessionStorage.setItem(KEY, String(y)), { immediate: true })
}
