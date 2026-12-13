<script setup lang="ts">
import { computed, onBeforeUnmount, onMounted, ref, watch } from 'vue'
import { useRouter } from 'vue-router'
import EraScreen from '../components/EraScreen.vue'
import FloorPlan from '../components/FloorPlan.vue'
import { FIRST, LAST } from '../data'
import { ERAS, eraOf } from '../lib/eras'
import { stopsFor } from '../lib/stops'
import room2011 from '../assets/room2011.js'

// Variant: the museum. Each year is a room. The screen edges are doorways to
// the rooms on either side, a floor plan jumps anywhere, and numbered stops
// pinned on the old screen open their wall labels.
const props = defineProps<{ year: string }>()
const router = useRouter()
const y = computed(() => Number(props.year))
const era = computed(() => eraOf(y.value))
const wing = computed(() => String.fromCharCode(65 + ERAS.indexOf(era.value)))
const stops = computed(() => stopsFor(y.value))
const open = ref<number | null>(null)
// Leaning towards a door: the room shifts a few pixels away, as if you stepped.
const lean = ref(0)

// Walking: the room you leave slides away while the next slides in.
const out = ref<{ year: number; dir: number } | null>(null)
const dir = ref(1)
const sign = ref<string | null>(null) // the wing sign when you cross into a new wing
let signTimer: ReturnType<typeof setTimeout> | undefined
function go(to: number) {
  lean.value = 0
  if (out.value || to === y.value || to < FIRST || to > LAST) return
  dir.value = to > y.value ? 1 : -1
  out.value = { year: y.value, dir: dir.value }
  open.value = null
  const crossing = eraOf(to) !== era.value
  router.replace(`/room/${to}`)
  setTimeout(() => (out.value = null), 520)
  if (crossing) {
    clearTimeout(signTimer)
    const e = eraOf(to)
    sign.value = `Wing ${String.fromCharCode(65 + ERAS.indexOf(e))} · ${e.name}`
    signTimer = setTimeout(() => (sign.value = null), 1800)
  }
}
watch(y, () => (open.value = null))

function key(e: KeyboardEvent) {
  if ((e.target as HTMLElement)?.closest('input,textarea')) return
  if (e.key === 'ArrowRight') go(y.value + 1)
  if (e.key === 'ArrowLeft') go(y.value - 1)
  if (e.key === 'Escape') open.value !== null ? (open.value = null) : router.push('/ideas')
  if (/^[1-9]$/.test(e.key) && Number(e.key) <= stops.value.length) open.value = Number(e.key) - 1
}
onMounted(() => window.addEventListener('keydown', key))
onBeforeUnmount(() => { window.removeEventListener('keydown', key); clearTimeout(signTimer) })
</script>

<template>
  <div class="fixed inset-0 overflow-hidden bg-[#dddddd] font-[Inter,system-ui,sans-serif]">
    <!-- The room. -->
    <div :key="y" class="absolute inset-0 motion-reduce:!animate-none" :class="out ? '[animation:museum-walk-in_520ms_cubic-bezier(.77,0,.175,1)_both]' : ''" :style="{ '--d': dir }">
     <div class="absolute inset-0 transition-transform duration-500 [transition-timing-function:cubic-bezier(.23,1,.32,1)] motion-reduce:transition-none" :style="{ transform: `translateX(${lean * -10}px)` }">
      <img v-if="y === 2011" :src="room2011" alt="The 2011 WebNotes login screen, as the running build serves it" class="h-full w-full object-cover object-top" draggable="false" />
      <EraScreen v-else :era="era" :year="y" class="h-full w-full" />

      <!-- Exhibit stops pinned onto the screen. -->
      <template v-for="(s, i) in stops" :key="i">
        <button type="button" :aria-label="`Stop ${i + 1}: ${s.title}`" :aria-expanded="open === i"
          class="absolute z-10 grid size-7 -translate-x-1/2 -translate-y-1/2 place-items-center [animation:museum-stop_320ms_cubic-bezier(.23,1,.32,1)_both] motion-reduce:[animation:none] rounded-full bg-[#111] text-[12px] font-bold text-white shadow-[0_0_0_3px_rgba(255,255,255,.9),0_4px_12px_rgba(0,0,0,.3)] outline-none transition-transform duration-150 ease-out focus-visible:ring-4 focus-visible:ring-black/30 active:scale-[0.92] [@media(hover:hover)]:hover:scale-110"
          :style="{ left: s.x + '%', top: s.y + '%', animationDelay: 380 + i * 90 + 'ms' }" @click="open = open === i ? null : i"><span class="pointer-events-none absolute inset-0 rounded-full ring-2 ring-[#111] [animation:museum-ping_900ms_cubic-bezier(.23,1,.32,1)_both] motion-reduce:hidden" :style="{ animationDelay: 520 + i * 90 + 'ms' }" aria-hidden="true" />{{ i + 1 }}</button>
        <div v-if="open === i" role="dialog" :aria-label="s.title"
          class="absolute z-20 w-[300px] origin-top-left rounded-[4px] bg-white p-4 text-[#111] shadow-[0_12px_40px_rgba(0,0,0,.25)] [animation:museum-label_180ms_cubic-bezier(.23,1,.32,1)_both]"
          :style="{ left: `min(${s.x}% + 20px, 100% - 316px)`, top: s.y + 3 + '%' }">
          <p class="text-[11px] font-semibold uppercase tracking-[.12em] text-black/50">Stop {{ i + 1 }} of {{ stops.length }}</p>
          <p class="mt-1 text-[17px] font-semibold leading-tight">{{ s.title }}</p>
          <p class="mt-2 text-[14px] leading-[1.5] text-black/75">{{ s.body }}</p>
          <div class="mt-3 flex justify-between text-[12px]">
            <button type="button" class="font-medium text-black/50 hover:text-black" @click="open = null">Close</button>
            <button v-if="i < stops.length - 1" type="button" class="font-semibold hover:underline" @click="open = i + 1">Next stop →</button>
            <button v-else-if="y < LAST" type="button" class="font-semibold hover:underline" @click="go(y + 1)">On to {{ y + 1 }} →</button>
          </div>
        </div>
      </template>
     </div>
    </div>

    <!-- The room being left. -->
    <div v-if="out" :key="'out' + out.year" class="pointer-events-none absolute inset-0 z-20 [animation:museum-walk-out_520ms_cubic-bezier(.77,0,.175,1)_both]" :style="{ '--d': out.dir }">
      <img v-if="out.year === 2011" :src="room2011" alt="" class="h-full w-full object-cover object-top" />
      <EraScreen v-else :era="eraOf(out.year)" :year="out.year" class="h-full w-full" />
    </div>

    <!-- Doorways: the edges of the room. -->
    <button v-for="d in [-1, 1]" v-show="d < 0 ? y > FIRST : y < LAST" :key="d" type="button"
      :aria-label="`Walk to ${y + d}`"
      class="group absolute top-0 z-30 flex h-full w-16 items-center outline-none sm:w-24"
      :class="d < 0 ? 'left-0 justify-start' : 'right-0 justify-end'" @click="go(y + d)"
      @pointerenter="lean = d" @pointerleave="lean = 0" @focus="lean = d" @blur="lean = 0">
      <span class="flex h-[44%] min-h-[220px] w-11 flex-col items-center justify-between bg-[#111] py-4 text-white shadow-[0_8px_30px_rgba(0,0,0,.3)] transition-transform duration-300 [transition-timing-function:cubic-bezier(.23,1,.32,1)] group-focus-visible:translate-x-0"
        :class="d < 0 ? 'rounded-r-[4px] -translate-x-8 [@media(hover:hover)]:group-hover:translate-x-0' : 'rounded-l-[4px] translate-x-8 [@media(hover:hover)]:group-hover:translate-x-0'">
        <span :class="d < 0 ? 'lucide-arrow-left' : 'lucide-arrow-right'" class="size-4" aria-hidden="true" />
        <span class="font-mono text-[13px] font-semibold [writing-mode:vertical-rl]" :class="d < 0 ? 'rotate-180' : ''">Room {{ y + d }}</span>
        <span class="text-[10px] text-white/50">{{ d < 0 ? '←' : '→' }}</span>
      </span>
    </button>

    <!-- Wing sign, shown when you cross into a new era. -->
    <div v-if="sign" class="pointer-events-none absolute left-1/2 top-[38%] z-40 -translate-x-1/2 bg-[#111] px-6 py-4 text-white shadow-2xl [animation:museum-sign_1800ms_cubic-bezier(.23,1,.32,1)_both]">
      <p class="whitespace-nowrap text-[28px] font-semibold tracking-[-0.02em]">{{ sign }}</p>
    </div>

    <!-- Wayfinding. -->
    <div class="absolute bottom-4 left-4 z-30 sm:bottom-6 sm:left-6">
      <FloorPlan :year="y" @go="go" />
    </div>
    <button type="button" class="absolute bottom-4 right-4 z-30 rounded-[4px] bg-[#111] px-3 py-1.5 text-[12px] font-semibold text-white shadow-lg outline-none transition-transform duration-150 ease-out focus-visible:ring-2 focus-visible:ring-black/30 active:scale-[0.96] sm:bottom-6 sm:right-6"
      @click="router.push('/ideas')">Exit · Esc</button>
  </div>
</template>
