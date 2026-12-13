<script setup lang="ts">
import { computed, ref } from 'vue'
import { YEARS, FIRST, LAST } from '../data'

// The headline's year as a wheel. The chosen year sits on the line; its
// neighbours fade above and below. Scroll, drag, arrow keys, or click a
// neighbour. Clicking the chosen year emits `replay` (roll again).
const year = defineModel<number>({ required: true })
const emit = defineEmits<{ replay: [] }>()
const index = computed(() => year.value - FIRST)
const clamp = (y: number) => Math.min(LAST, Math.max(FIRST, y))
const fade = (y: number) => ({ 0: 1, 1: 0.22 } as Record<number, number>)[Math.abs(y - year.value)] ?? 0

// Scroll: one year per notch, however the device reports it.
let acc = 0
function wheel(e: WheelEvent) {
  e.preventDefault()
  acc += e.deltaY
  if (Math.abs(acc) >= 40) { year.value = clamp(year.value + Math.sign(acc)); acc = 0 }
}
// Drag: one year per ~half a line of movement.
const drag = ref<{ y: number; from: number; moved: boolean } | null>(null)
function down(e: PointerEvent) {
  ;(e.currentTarget as HTMLElement).setPointerCapture(e.pointerId)
  drag.value = { y: e.clientY, from: year.value, moved: false }
}
function move(e: PointerEvent) {
  if (!drag.value) return
  const dy = e.clientY - drag.value.y
  if (Math.abs(dy) > 4) drag.value.moved = true
  year.value = clamp(drag.value.from - Math.round(dy / 36))
}
function up(e: PointerEvent) {
  if (!drag.value) return
  const moved = drag.value.moved
  drag.value = null
  if (moved) return
  // A tap: on a neighbour selects it, on the year itself replays the roll.
  const hit = (e.target as HTMLElement).closest<HTMLElement>('[data-y]')
  const y = Number(hit?.dataset.y)
  if (y && y !== year.value) year.value = y
  else emit('replay')
}
function key(e: KeyboardEvent) {
  const d = ({ ArrowDown: 1, ArrowUp: -1 } as Record<string, number>)[e.key]
  if (d) { e.preventDefault(); year.value = clamp(year.value + d) }
  if (e.key === 'Enter' || e.key === ' ') { e.preventDefault(); emit('replay') }
}
</script>

<template>
  <span
    class="relative inline-block h-[1.1em] w-[4.1ch] touch-none select-none align-bottom font-mono font-semibold tracking-[-0.04em] outline-none focus-visible:ring-2 focus-visible:ring-outline-gray-3"
    :class="drag ? 'cursor-grabbing' : 'cursor-ns-resize'"
    role="slider" tabindex="0" aria-label="Year" aria-orientation="vertical"
    :aria-valuemin="FIRST" :aria-valuemax="LAST" :aria-valuenow="year"
    @wheel="wheel" @pointerdown="down" @pointermove="move" @pointerup="up" @pointercancel="drag = null" @keydown="key"
  >
    <!-- A window three years tall, centred on the line: one neighbour above, one below. -->
    <span class="pointer-events-none absolute inset-x-0 -top-[1.1em] h-[3.3em] overflow-hidden max-sm:top-0 max-sm:h-[1.1em] [mask-image:linear-gradient(transparent,#000_30%,#000_70%,transparent)] max-sm:[mask-image:none]">
    <span class="absolute inset-x-0 top-[1.1em] transition-transform duration-200 [transition-timing-function:cubic-bezier(.23,1,.32,1)] motion-reduce:transition-none max-sm:top-0"
      :style="{ transform: `translateY(${-index * 1.1}em)` }">
      <span v-for="y in YEARS" :key="y.year" :data-y="y.year"
        class="pointer-events-auto block h-[1.1em] leading-[1.1] text-ink-gray-9 transition-opacity duration-200 max-sm:[&:not([data-on])]:!opacity-0"
        :data-on="y.year === year ? '' : undefined"
        :style="{ opacity: fade(y.year) }">{{ y.year }}</span>
    </span>
    </span>
    <span class="pointer-events-none absolute inset-x-0 bottom-0 border-b-2 border-outline-gray-3" aria-hidden="true" />
  </span>
</template>
