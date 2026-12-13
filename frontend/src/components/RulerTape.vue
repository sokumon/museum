<script setup lang="ts">
import { computed, ref } from 'vue'
import { YEARS, FIRST, LAST } from '../data'
import { eraOf } from '../lib/eras'

// A ruler that slides past a fixed needle at its centre. Every year is a major
// tick with its label; three minor ticks sit between years. The needle's year
// can hide its own label when something else already says it (the headline).
const props = withDefaults(defineProps<{
  vertical?: boolean
  step?: number
  hideSelected?: boolean
  rolling?: boolean
  chapters?: boolean
  compact?: boolean
}>(), { vertical: false, step: 44, hideSelected: false, rolling: false, chapters: false, compact: false })
const year = defineModel<number>({ required: true })
const emit = defineEmits<{ release: [year: number] }>()
const index = computed(() => year.value - FIRST)
const clamp = (y: number) => Math.min(LAST, Math.max(FIRST, y))
const eraStart = (y: number) => eraOf(y).from === y
const minors = [1, 2, 3]

let acc = 0
function wheel(e: WheelEvent) {
  const d = props.vertical ? e.deltaY : Math.abs(e.deltaX) > Math.abs(e.deltaY) ? e.deltaX : e.deltaY
  e.preventDefault()
  acc += d
  if (Math.abs(acc) >= 40) { year.value = clamp(year.value + Math.sign(acc)); acc = 0; emit('release', year.value) }
}
const drag = ref<{ p: number; from: number; moved: boolean } | null>(null)
const pos = (e: PointerEvent) => (props.vertical ? e.clientY : e.clientX)
function down(e: PointerEvent) {
  ;(e.currentTarget as HTMLElement).setPointerCapture(e.pointerId)
  drag.value = { p: pos(e), from: year.value, moved: false }
}
function move(e: PointerEvent) {
  if (!drag.value) return
  const d = pos(e) - drag.value.p
  if (Math.abs(d) > 4) drag.value.moved = true
  year.value = clamp(drag.value.from - Math.round(d / props.step))
}
function up(e: PointerEvent) {
  if (!drag.value) return
  const moved = drag.value.moved
  drag.value = null
  if (!moved) {
    const y = Number((e.target as HTMLElement).closest<HTMLElement>('[data-y]')?.dataset.y)
    if (y) year.value = y
  }
  emit('release', year.value)
}
function key(e: KeyboardEvent) {
  const map: Record<string, number> = props.vertical ? { ArrowDown: 1, ArrowUp: -1 } : { ArrowRight: 1, ArrowLeft: -1 }
  const d = map[e.key]
  if (d) { e.preventDefault(); year.value = clamp(year.value + d) }
  if (e.key === 'Enter') emit('release', year.value)
}
const track = computed(() => (props.vertical ? `translateY(${-index.value * props.step}px)` : `translateX(${-index.value * props.step}px)`))
const at = (i: number) => (props.vertical ? { top: `${i * props.step}px` } : { left: `${i * props.step}px` })
</script>

<template>
  <div
    class="relative touch-none select-none overflow-hidden outline-none focus-visible:ring-2 focus-visible:ring-inset focus-visible:ring-outline-gray-4"
    :class="[drag ? 'cursor-grabbing' : 'cursor-grab',
      vertical ? '[mask-image:linear-gradient(transparent,#000_18%,#000_82%,transparent)]' : '[mask-image:linear-gradient(90deg,transparent,#000_14%,#000_86%,transparent)]']"
    role="slider" tabindex="0" aria-label="Year" :aria-orientation="vertical ? 'vertical' : 'horizontal'"
    :aria-valuemin="FIRST" :aria-valuemax="LAST" :aria-valuenow="year"
    @wheel="wheel" @pointerdown="down" @pointermove="move" @pointerup="up" @pointercancel="drag = null" @keydown="key"
  >
    <!-- The tape. Its origin sits on the needle; it slides so the chosen year lands there. -->
    <div class="absolute transition-transform [transition-timing-function:cubic-bezier(.23,1,.32,1)] motion-reduce:transition-none"
      :class="[vertical || compact ? (compact ? 'left-1/2 top-1/2' : 'left-0 top-1/2') : 'left-1/2 top-0', rolling ? 'duration-0' : 'duration-300']"
      :style="{ transform: track }">
      <template v-for="(y, i) in YEARS" :key="y.year">
        <!-- Major tick and label. -->
        <div :data-y="y.year" class="absolute flex items-center"
          :class="compact ? 'top-0 -translate-y-1/2 gap-1.5' : vertical ? '-translate-y-1/2 gap-3' : '-translate-x-1/2 flex-col gap-1.5'"
          :style="at(i)">
          <span class="flex shrink-0" :class="compact ? 'h-3 items-center' : vertical ? 'w-7 items-center' : 'h-4 flex-col items-center'">
            <span class="bg-surface-gray-5" :class="compact ? (eraStart(y.year) ? 'h-3 w-px' : 'h-2 w-px') : vertical ? (eraStart(y.year) ? 'h-px w-7' : 'h-px w-4') : (eraStart(y.year) ? 'h-4 w-px' : 'h-2.5 w-px')" />
          </span>
          <span class="whitespace-nowrap transition-opacity duration-150" :class="[compact ? 'leading-none' : 'text-xs', hideSelected && y.year === year ? 'opacity-0' : 'opacity-100']">
            <span :class="[compact ? 'font-sans text-xs' : 'font-mono', y.year === year ? 'font-semibold text-ink-gray-9' : 'text-ink-gray-5']">{{ y.year }}</span>
            <span v-if="chapters && eraStart(y.year)" class="ml-2 text-ink-gray-4">{{ eraOf(y.year).name }}</span>
          </span>
        </div>
        <!-- Minor ticks up to the next year. -->
        <template v-if="i < YEARS.length - 1">
          <span v-for="m in minors" :key="m" class="absolute bg-surface-gray-3"
            :class="compact ? 'top-0 h-1 w-px -translate-y-1/2' : vertical ? 'h-px w-2 -translate-y-1/2' : 'h-1.5 w-px -translate-x-1/2'"
            :style="vertical ? { top: `${(i + m / 4) * step}px` } : { left: `${(i + m / 4) * step}px` }" />
        </template>
      </template>
    </div>
    <!-- The needle. -->
    <span class="pointer-events-none absolute rounded-full bg-surface-gray-9"
      :class="compact ? 'inset-y-1.5 left-1/2 w-px' : vertical ? 'left-0 top-1/2 h-0.5 w-10 -translate-y-1/2' : 'left-1/2 top-0 h-6 w-0.5 -translate-x-1/2'" aria-hidden="true" />
  </div>
</template>
