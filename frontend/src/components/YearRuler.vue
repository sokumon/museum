<script setup lang="ts">
import { ref } from 'vue'
import { YEARS, FIRST, LAST } from '../data'

// Sixteen marks, one per year. Click one, drag along it, or use the arrow keys.
const year = defineModel<number>({ required: true })
const strip = ref<HTMLElement | null>(null)
const dragging = ref(false)
const clamp = (y: number) => Math.min(LAST, Math.max(FIRST, y))

function pick(e: PointerEvent) {
  const r = strip.value?.getBoundingClientRect()
  if (!r) return
  const t = (e.clientX - r.left) / r.width
  year.value = clamp(FIRST + Math.floor(t * YEARS.length))
}
function down(e: PointerEvent) {
  dragging.value = true
  ;(e.currentTarget as HTMLElement).setPointerCapture(e.pointerId)
  pick(e)
}
const move = (e: PointerEvent) => dragging.value && pick(e)
const up = () => (dragging.value = false)
function key(e: KeyboardEvent) {
  const d = ({ ArrowRight: 1, ArrowUp: 1, ArrowLeft: -1, ArrowDown: -1 } as Record<string, number>)[e.key]
  if (d) { e.preventDefault(); year.value = clamp(year.value + d) }
  if (e.key === 'Home') { e.preventDefault(); year.value = FIRST }
  if (e.key === 'End') { e.preventDefault(); year.value = LAST }
}
</script>

<template>
  <div
    ref="strip"
    class="group/ruler relative flex h-14 w-full touch-none select-none items-end rounded-3 outline-none focus-visible:ring-2 focus-visible:ring-outline-gray-3"
    :class="dragging ? 'cursor-grabbing' : 'cursor-pointer'"
    role="slider"
    tabindex="0"
    aria-label="Year"
    :aria-valuemin="FIRST"
    :aria-valuemax="LAST"
    :aria-valuenow="year"
    @pointerdown="down"
    @pointermove="move"
    @pointerup="up"
    @pointercancel="up"
    @keydown="key"
  >
    <div v-for="y in YEARS" :key="y.year" class="group/mark relative flex h-full flex-1 flex-col items-center justify-end">
      <span
        class="mb-2 font-mono text-[11px] transition-opacity duration-150"
        :class="y.year === year ? 'text-ink-gray-9 opacity-100' : 'text-ink-gray-5 opacity-0 [@media(hover:hover)]:group-hover/mark:opacity-100'"
      >{{ String(y.year).slice(2) }}</span>
      <span
        class="w-0.5 rounded-full transition-[height,background-color] duration-200 [transition-timing-function:cubic-bezier(.23,1,.32,1)]"
        :class="y.year === year ? 'h-7 bg-surface-gray-9' : 'h-3 bg-surface-gray-4 [@media(hover:hover)]:group-hover/mark:h-4'"
      />
      <span v-if="y.status === 'live'" class="absolute -bottom-2.5 size-1 rounded-full bg-surface-green-7" aria-hidden="true" />
    </div>
  </div>
  <div class="mt-4 flex justify-between font-mono text-xs text-ink-gray-5">
    <span>{{ FIRST }}</span>
    <span class="flex items-center gap-1.5"><span class="size-1 rounded-full bg-surface-green-7" aria-hidden="true" />awake now</span>
    <span>{{ LAST }}</span>
  </div>
</template>
