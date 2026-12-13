<script setup lang="ts">
import { computed, ref } from 'vue'
import { YEARS, FIRST, LAST } from '../data'
import { eraOf } from '../lib/eras'

// A tape measure hanging off the headline's year. The needle stays level with
// the year; the tape slides past it. The chosen year is not printed here —
// the headline already says it.
const year = defineModel<number>({ required: true })
const ROW = 30
const index = computed(() => year.value - FIRST)
const clamp = (y: number) => Math.min(LAST, Math.max(FIRST, y))
const eraStart = (y: number) => eraOf(y).from === y

let acc = 0
function wheel(e: WheelEvent) {
  e.preventDefault()
  acc += e.deltaY
  if (Math.abs(acc) >= 40) { year.value = clamp(year.value + Math.sign(acc)); acc = 0 }
}
// Dragging the tape up brings later years to the needle.
const drag = ref<{ y: number; from: number; moved: boolean } | null>(null)
function down(e: PointerEvent) {
  ;(e.currentTarget as HTMLElement).setPointerCapture(e.pointerId)
  drag.value = { y: e.clientY, from: year.value, moved: false }
}
function move(e: PointerEvent) {
  if (!drag.value) return
  const dy = e.clientY - drag.value.y
  if (Math.abs(dy) > 4) drag.value.moved = true
  year.value = clamp(drag.value.from - Math.round(dy / ROW))
}
function up(e: PointerEvent) {
  if (!drag.value) return
  const moved = drag.value.moved
  drag.value = null
  if (moved) return
  const y = Number((e.target as HTMLElement).closest<HTMLElement>('[data-y]')?.dataset.y)
  if (y) year.value = y
}
function key(e: KeyboardEvent) {
  const d = ({ ArrowDown: 1, ArrowRight: 1, ArrowUp: -1, ArrowLeft: -1 } as Record<string, number>)[e.key]
  if (d) { e.preventDefault(); year.value = clamp(year.value + d) }
}
</script>

<template>
  <div
    class="relative h-[440px] w-52 touch-none select-none outline-none [mask-image:linear-gradient(transparent,#000_22%,#000_78%,transparent)] focus-visible:ring-2 focus-visible:ring-outline-gray-3"
    :class="drag ? 'cursor-grabbing' : 'cursor-grab'"
    role="slider" tabindex="0" aria-label="Year" aria-orientation="vertical"
    :aria-valuemin="FIRST" :aria-valuemax="LAST" :aria-valuenow="year"
    @wheel="wheel" @pointerdown="down" @pointermove="move" @pointerup="up" @pointercancel="drag = null" @keydown="key"
  >
    <!-- The tape. -->
    <div class="absolute inset-x-0 top-1/2 transition-transform duration-300 [transition-timing-function:cubic-bezier(.23,1,.32,1)] motion-reduce:transition-none"
      :style="{ transform: `translateY(${-index * ROW - ROW / 2}px)` }">
      <div v-for="y in YEARS" :key="y.year" :data-y="y.year" class="group flex items-center gap-3" :style="{ height: ROW + 'px' }">
        <span class="h-px shrink-0 transition-[width,background-color] duration-200"
          :class="y.year === year ? 'w-0' : eraStart(y.year) ? 'w-6 bg-surface-gray-5' : 'w-3 bg-surface-gray-4 [@media(hover:hover)]:group-hover:w-5'" />
        <span class="truncate text-xs transition-opacity duration-200" :class="y.year === year ? 'opacity-0' : 'opacity-100'">
          <span class="font-mono" :class="eraStart(y.year) ? 'text-ink-gray-6' : 'text-ink-gray-4'">{{ y.year }}</span>
          <span v-if="eraStart(y.year)" class="ml-2 text-ink-gray-4">{{ eraOf(y.year).name }}</span>
        </span>
      </div>
    </div>
    <!-- The needle, level with the headline's year. -->
    <span class="pointer-events-none absolute left-0 top-1/2 h-0.5 w-10 -translate-x-3 -translate-y-1/2 rounded-full bg-surface-gray-9" aria-hidden="true" />
  </div>
</template>
