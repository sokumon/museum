<script setup lang="ts">
import { computed, onBeforeUnmount, onMounted, ref } from 'vue'
import { RouterLink, useRouter } from 'vue-router'
import Photo from '../components/Photo.vue'
import YearFlip from '../components/YearFlip.vue'
import { YEARS, byYear } from '../data'

// A pile of prints, 2011 on top. Flick the top one away to see the next year;
// it slides to the bottom of the pile. Click a print to step into that year.
const router = useRouter()
const order = ref(YEARS.map((y) => y.year))
const top = computed(() => order.value[0])
const visible = computed(() => order.value.slice(0, 4))

// Each year keeps the same small tilt and nudge, as if dropped by hand.
const tilt = (y: number) => (((y * 7919) % 9) - 4) * 1.1
const nudge = (y: number) => (((y * 104729) % 7) - 3) * 4

const drag = ref({ x: 0, y: 0, active: false })
// On arrival the prints are dealt onto the table, 2011 last so it lands on top.
const dealt = ref(false)
const reduced = typeof window !== 'undefined' && window.matchMedia('(prefers-reduced-motion: reduce)').matches
const intro = ref(!reduced)
onMounted(() => {
  setTimeout(() => (dealt.value = true), reduced ? 0 : 60)
  setTimeout(() => (intro.value = false), 900)
})
// A print brought back from the bottom drops onto the pile from above.
const returning = ref<number | null>(null)
const leaving = ref<{ year: number; x: number; y: number; r: number } | null>(null)
let start = { x: 0, y: 0, t: 0 }
let moved = false

function down(e: PointerEvent) {
  if (leaving.value || drag.value.active) return // one finger at a time
  ;(e.currentTarget as HTMLElement).setPointerCapture(e.pointerId)
  start = { x: e.clientX, y: e.clientY, t: performance.now() }
  moved = false
  drag.value = { x: 0, y: 0, active: true }
}
function move(e: PointerEvent) {
  if (!drag.value.active) return
  const x = e.clientX - start.x, y = e.clientY - start.y
  if (Math.hypot(x, y) > 4) moved = true
  drag.value = { x, y, active: true }
}
function up() {
  if (!drag.value.active) return
  const { x, y } = drag.value
  const dist = Math.hypot(x, y)
  const velocity = dist / (performance.now() - start.t)
  drag.value = { x: 0, y: 0, active: false }
  if (!moved) return router.push(`/inside/${top.value}`)
  if (dist > 140 || velocity > 0.5) fling(x / (dist || 1), y / (dist || 1))
}

// Throw the top print off the table, then slip it under the pile.
function fling(dx = 1, dy = -0.15) {
  if (leaving.value) return
  const year = top.value
  leaving.value = { year, x: dx * 900, y: dy * 900, r: dx * 24 }
  order.value = [...order.value.slice(1), year]
  setTimeout(() => (leaving.value = null), reduced ? 0 : 420)
}
// Bring the last print back on top.
function back() {
  if (leaving.value) return
  const y = order.value[order.value.length - 1]
  order.value = [y, ...order.value.slice(0, -1)]
  returning.value = y
  setTimeout(() => returning.value === y && (returning.value = null), 400)
}
function key(e: KeyboardEvent) {
  if (e.key === 'ArrowRight' || e.key === ' ') { e.preventDefault(); fling() }
  if (e.key === 'ArrowLeft') { e.preventDefault(); back() }
  if (e.key === 'Enter') router.push(`/inside/${top.value}`)
}
onMounted(() => window.addEventListener('keydown', key))
onBeforeUnmount(() => window.removeEventListener('keydown', key))

const pull = computed(() => Math.min(1, Math.hypot(drag.value.x, drag.value.y) / 180))
const style = (y: number, i: number) => {
  const top = i === 0
  const x = top ? drag.value.x : 0
  const yy = top ? drag.value.y : 0
  // Dealing: each print falls in from above with a stagger, the top one last.
  const delay = (visible.value.length - 1 - i) * 70
  if (!dealt.value) return { zIndex: 10 - i, opacity: 0, transform: `translate(${nudge(y)}px, -40px) rotate(${tilt(y) - 6}deg) scale(1.04)` }
  // The print under the top one settles up as the top is pulled away.
  const rise = i === 1 ? pull.value : 0
  const scale = top && drag.value.active ? 1.03 : 1 - (i - rise) * 0.012
  return {
    zIndex: 10 - i,
    transform: `translate(${nudge(y) + x}px, ${(i - rise) * 4 + yy}px) rotate(${tilt(y) * (1 - rise * 0.5) + x / 28}deg) scale(${scale})`,
    transition: drag.value.active && top ? 'none' : `transform 420ms cubic-bezier(.23,1,.32,1) ${intro.value ? delay : 0}ms, opacity 260ms ease-out ${intro.value ? delay : 0}ms`,
    animation: returning.value === y && top && !reduced ? 'museum-drop 380ms cubic-bezier(.23,1,.32,1) both' : undefined,
  }
}
</script>

<template>
  <div class="flex flex-1 flex-col overflow-hidden px-5 sm:px-10">
    <header class="flex items-baseline justify-between pt-6 text-sm">
      <span class="font-semibold text-ink-gray-9">Frappe &amp; ERPNext, every year since 2011 <RouterLink to="/ideas" class="ml-2 font-normal text-ink-gray-5 underline decoration-outline-gray-3 underline-offset-4 hover:text-ink-gray-7">Variants</RouterLink></span>
      <span class="flex items-baseline gap-2 text-ink-gray-5"><YearFlip :year="top" class="text-ink-gray-9" /><span class="font-mono text-xs">{{ YEARS.findIndex((y) => y.year === top) + 1 }} of {{ YEARS.length }}</span></span>
    </header>

    <div class="relative mx-auto my-auto grid w-full max-w-[560px] place-items-center py-16">
      <div class="relative aspect-[560/402] w-full">
        <!-- The print on its way out stays on top until it has left the table. -->
        <Photo v-if="leaving" :key="'out' + leaving.year" :year="leaving.year"
          class="pointer-events-none absolute inset-0 z-20 [animation:museum-fling_420ms_cubic-bezier(.4,0,.6,1)_forwards]"
          :style="{ '--fx': leaving.x + 'px', '--fy': leaving.y + 'px', '--fr': leaving.r + 'deg', '--r0': tilt(leaving.year) + 'deg' }" />
        <Photo v-for="(y, i) in visible" :key="y" :year="y"
          class="absolute inset-0 touch-none"
          :class="i === 0 ? (drag.active ? 'cursor-grabbing !shadow-[0_2px_4px_rgba(0,0,0,.12),0_28px_60px_-12px_rgba(0,0,0,.35)]' : 'cursor-grab') : 'pointer-events-none'"
          :style="style(y, i)"
          @pointerdown="i === 0 && down($event)" @pointermove="i === 0 && move($event)"
          @pointerup="i === 0 && up()" @pointercancel="i === 0 && up()" />
      </div>
    </div>

    <footer class="flex flex-wrap items-center justify-between gap-3 pb-6 text-sm text-ink-gray-5">
      <span>Flick a photo away for the next year. Click one to step inside.</span>
      <span class="hidden font-mono text-xs sm:inline">← → to flip · Enter to step in</span>
    </footer>
  </div>
</template>
