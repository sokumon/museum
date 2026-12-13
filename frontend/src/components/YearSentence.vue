<script setup lang="ts">
import { computed, ref } from 'vue'
import { YEARS, FIRST, LAST } from '../data'

// The ruler that finishes the sentence. Its active year sits in the sentence's
// last slot; the years after it run on to the right, fading out. Choosing a
// year slides the ruler until that year lands in the slot. Earlier years slide
// out to the left, under the slot's edge.
const year = defineModel<number>({ required: true })
const emit = defineEmits<{ replay: [] }>()
// While the opening roll plays, the ruler keeps pace with it instead of easing.
const props = withDefaults(defineProps<{ rolling?: boolean; vertical?: boolean }>(), { vertical: false })
// Vertical: later years hang below the slot. Horizontal: they run to the right.
const V_STEP = 1.15
const index = computed(() => year.value - FIRST)
const clamp = (y: number) => Math.min(LAST, Math.max(FIRST, y))
// One step on the ruler: a year's width plus a gap, in em of the headline.
const STEP = 3.1

let acc = 0
function wheel(e: WheelEvent) {
  const d = Math.abs(e.deltaX) > Math.abs(e.deltaY) ? e.deltaX : e.deltaY
  e.preventDefault()
  acc += d
  if (Math.abs(acc) >= 40) { year.value = clamp(year.value + Math.sign(acc)); acc = 0 }
}
const root = ref<HTMLElement | null>(null)
const drag = ref<{ x: number; y: number; from: number; moved: boolean } | null>(null)
function down(e: PointerEvent) {
  ;(e.currentTarget as HTMLElement).setPointerCapture(e.pointerId)
  drag.value = { x: e.clientX, y: e.clientY, from: year.value, moved: false }
}
function move(e: PointerEvent) {
  if (!drag.value || !root.value) return
  const d = props.vertical ? e.clientY - drag.value.y : e.clientX - drag.value.x
  if (Math.abs(d) > 4) drag.value.moved = true
  const stepPx = parseFloat(getComputedStyle(root.value).fontSize) * (props.vertical ? V_STEP : STEP)
  year.value = clamp(drag.value.from - Math.round(d / stepPx))
}
function up(e: PointerEvent) {
  if (!drag.value) return
  const moved = drag.value.moved
  drag.value = null
  if (moved) return
  const y = Number((e.target as HTMLElement).closest<HTMLElement>('[data-y]')?.dataset.y)
  if (y && y !== year.value) year.value = y
  else emit('replay')
}
function key(e: KeyboardEvent) {
  const d = ({ ArrowRight: 1, ArrowLeft: -1, ArrowDown: 1, ArrowUp: -1 } as Record<string, number>)[e.key]
  if (d) { e.preventDefault(); year.value = clamp(year.value + d) }
  if (e.key === 'Enter' || e.key === ' ') { e.preventDefault(); emit('replay') }
}
const fade = (y: number) => {
  const d = y - year.value
  return d === 0 ? 1 : d < 0 ? 0 : Math.max(0, 0.2 - (d - 1) * 0.035)
}
</script>

<template>
  <span ref="root"
    class="relative inline-block touch-none select-none align-baseline font-mono font-semibold tracking-[-0.04em] outline-none focus-visible:ring-2 focus-visible:ring-outline-gray-3"
    :class="drag ? 'cursor-grabbing' : 'cursor-pointer'"
    role="slider" tabindex="0" aria-label="Year" :aria-valuemin="FIRST" :aria-valuemax="LAST" :aria-valuenow="year"
    @wheel="wheel" @pointerdown="down" @pointermove="move" @pointerup="up" @pointercancel="drag = null" @keydown="key"
  >
    <!-- Holds the slot's width in the line. -->
    <span class="invisible">{{ year }}</span>
    <!-- Vertical ruler: clipped at the slot's top edge, hanging down. -->
    <span v-if="vertical" class="absolute left-0 top-0 h-[1.2em] w-[2.4em] overflow-hidden sm:h-[9em] sm:[mask-image:linear-gradient(#000_0,#000_1.2em,transparent_8em)]">
      <span class="absolute left-0 top-0 flex flex-col transition-transform [transition-timing-function:cubic-bezier(.23,1,.32,1)] motion-reduce:transition-none"
        :class="props.rolling ? 'duration-0' : 'duration-300'"
        :style="{ transform: `translateY(${-index * V_STEP}em)` }">
        <span v-for="y in YEARS" :key="y.year" :data-y="y.year"
          class="relative block shrink-0 leading-[1.1] text-ink-gray-9 transition-opacity"
          :class="props.rolling ? 'duration-0' : 'duration-200'"
          :style="{ height: V_STEP + 'em', opacity: fade(y.year) }">{{ y.year }}<span
            class="absolute left-0 top-[1.1em] h-[0.04em] min-h-[2px] w-[2.24em] rounded-full bg-current"
            :class="y.year === year ? 'opacity-30' : 'opacity-0'" aria-hidden="true" /></span>
      </span>
    </span>
    <!-- Horizontal ruler: clipped at the slot's left edge, running off to the right. -->
    <span v-else class="absolute left-0 top-0 h-[1.25em] w-[100vw] overflow-hidden [mask-image:linear-gradient(90deg,#000_0,#000_3em,transparent_min(70vw,16em))]">
      <span class="absolute left-0 top-0 flex whitespace-nowrap transition-transform [transition-timing-function:cubic-bezier(.23,1,.32,1)] motion-reduce:transition-none"
        :class="props.rolling ? 'duration-0' : 'duration-300'"
        :style="{ transform: `translateX(${-index * STEP}em)` }">
        <span v-for="y in YEARS" :key="y.year" :data-y="y.year"
          class="relative block shrink-0 text-ink-gray-9 transition-opacity"
          :class="props.rolling ? 'duration-0' : 'duration-200'"
          :style="{ width: STEP + 'em', opacity: fade(y.year) }">{{ y.year }}<span
            class="absolute bottom-0 left-0 h-[0.04em] min-h-[2px] w-[2.24em] rounded-full bg-current"
            :class="[y.year === year ? 'opacity-30' : 'opacity-0', props.rolling ? 'duration-0' : '']" aria-hidden="true" /></span>
      </span>
    </span>
  </span>
</template>
