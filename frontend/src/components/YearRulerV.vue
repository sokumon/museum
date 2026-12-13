<script setup lang="ts">
import { computed, ref } from 'vue'
import { YEARS, FIRST, LAST } from '../data'
import { eraOf } from '../lib/eras'

// The year picker stood on its end: 2011 at the top, today at the bottom.
// The marks stay still; one marker slides between them, so a fast roll reads
// as a single motion instead of sixteen flickers. Click, drag, or arrow keys.
const year = defineModel<number>({ required: true })
const strip = ref<HTMLElement | null>(null)
const dragging = ref(false)
const hover = ref<number | null>(null)
const clamp = (y: number) => Math.min(LAST, Math.max(FIRST, y))
const index = computed(() => year.value - FIRST)
const at = (e: PointerEvent) => {
  const r = strip.value!.getBoundingClientRect()
  return clamp(FIRST + Math.floor(((e.clientY - r.top) / r.height) * YEARS.length))
}

function down(e: PointerEvent) {
  dragging.value = true
  ;(e.currentTarget as HTMLElement).setPointerCapture(e.pointerId)
  year.value = at(e)
}
function move(e: PointerEvent) {
  if (e.pointerType === 'mouse') hover.value = at(e)
  if (dragging.value) year.value = at(e)
}
const up = () => (dragging.value = false)
function key(e: KeyboardEvent) {
  const d = ({ ArrowDown: 1, ArrowRight: 1, ArrowUp: -1, ArrowLeft: -1 } as Record<string, number>)[e.key]
  if (d) { e.preventDefault(); year.value = clamp(year.value + d) }
  if (e.key === 'Home') { e.preventDefault(); year.value = FIRST }
  if (e.key === 'End') { e.preventDefault(); year.value = LAST }
}
// The first year of each era is a chapter: a longer mark and its name.
const eraStart = (y: number) => eraOf(y).from === y
</script>

<template>
  <div
    ref="strip"
    class="relative h-[min(480px,62vh)] w-56 touch-none select-none rounded-3 outline-none focus-visible:ring-2 focus-visible:ring-outline-gray-3"
    :class="dragging ? 'cursor-grabbing' : 'cursor-pointer'"
    role="slider"
    tabindex="0"
    aria-label="Year"
    aria-orientation="vertical"
    :aria-valuemin="FIRST"
    :aria-valuemax="LAST"
    :aria-valuenow="year"
    @pointerdown="down"
    @pointermove="move"
    @pointerleave="hover = null"
    @pointerup="up"
    @pointercancel="up"
    @keydown="key"
  >
    <!-- The still marks. -->
    <div class="flex h-full flex-col">
      <div v-for="y in YEARS" :key="y.year" class="relative flex min-h-0 flex-1 items-center gap-3">
        <span class="h-px shrink-0 transition-[width,background-color] duration-150 ease-out"
          :class="[eraStart(y.year) ? 'w-6 bg-surface-gray-5' : 'w-3 bg-surface-gray-4', hover === y.year && y.year !== year ? '!w-7 !bg-surface-gray-7' : '']" />
        <span class="truncate text-xs transition-opacity duration-150"
          :class="y.year === year ? 'opacity-0' : eraStart(y.year) || hover === y.year ? 'opacity-100' : 'opacity-0'">
          <span class="font-mono text-ink-gray-5">{{ y.year }}</span>
          <span v-if="eraStart(y.year)" class="ml-2 text-ink-gray-4">{{ eraOf(y.year).name }}</span>
        </span>
        <span v-if="y.status === 'live'" class="absolute -left-3 size-1 rounded-full bg-surface-green-7" aria-hidden="true" />
      </div>
    </div>

    <!-- The marker: one element that slides, so motion is interruptible mid-roll. -->
    <div class="pointer-events-none absolute inset-x-0 top-0 flex items-center gap-3 transition-transform duration-300 [transition-timing-function:cubic-bezier(.23,1,.32,1)] motion-reduce:transition-none"
      :style="{ height: `${100 / YEARS.length}%`, transform: `translateY(${index * 100}%)` }" aria-hidden="true">
      <span class="h-0.5 w-10 shrink-0 rounded-full bg-surface-gray-9" />
      <span class="font-mono text-base font-semibold tracking-[-0.02em] text-ink-gray-9">{{ year }}</span>
    </div>
  </div>
</template>
