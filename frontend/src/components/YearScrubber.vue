<script setup lang="ts">
import { computed, ref } from 'vue'
import { YEARS, FIRST, LAST } from '../data'
import { ERAS, eraOf } from '../lib/eras'
import { COMMITS } from '../commits'

// The floor of the page: sixteen years edge to edge, each bar as tall as that
// year's real commit count (square-rooted so quiet years still show). Eras run
// along the top like chapters. Drag across it to scrub through time.
const year = defineModel<number>({ required: true })
const band = ref<HTMLElement | null>(null)
const dragging = ref(false)
const hover = ref<number | null>(null)
const clamp = (y: number) => Math.min(LAST, Math.max(FIRST, y))
const count = (y: number) => COMMITS[y]?.count ?? 0
const max = Math.max(...YEARS.map((y) => count(y.year)))
const height = (y: number) => `${18 + Math.sqrt(count(y) / max) * 82}%`
const fmt = (n: number) => new Intl.NumberFormat('en-IN').format(n)
const shown = computed(() => hover.value ?? year.value)

const at = (e: PointerEvent) => {
  const r = band.value!.getBoundingClientRect()
  return clamp(FIRST + Math.floor(((e.clientX - r.left) / r.width) * YEARS.length))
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
  const d = ({ ArrowRight: 1, ArrowLeft: -1 } as Record<string, number>)[e.key]
  if (d) { e.preventDefault(); year.value = clamp(year.value + d) }
  if (e.key === 'Home') { e.preventDefault(); year.value = FIRST }
  if (e.key === 'End') { e.preventDefault(); year.value = LAST }
}
// Each era's share of the width, for the chapter row.
const chapters = computed(() => ERAS.map((e) => ({ ...e, span: e.to - e.from + 1 })))
</script>

<template>
  <div class="w-full">
    <!-- Chapters. -->
    <p class="text-xs text-ink-gray-9 sm:hidden" aria-hidden="true">{{ eraOf(year).name }}</p>
    <div class="hidden text-xs sm:flex" aria-hidden="true">
      <div v-for="c in chapters" :key="c.key" class="min-w-0 border-l border-outline-gray-2 pl-2 first:border-l-0 first:pl-0"
        :style="{ flex: c.span }">
        <span class="block truncate transition-colors duration-150" :class="eraOf(year) === c ? 'text-ink-gray-9' : 'text-ink-gray-4'">{{ c.name }}</span>
      </div>
    </div>

    <!-- The bars. -->
    <div
      ref="band"
      class="mt-3 flex h-28 touch-none select-none items-end gap-1 rounded-2 outline-none focus-visible:ring-2 focus-visible:ring-outline-gray-3 sm:gap-1.5"
      :class="dragging ? 'cursor-grabbing' : 'cursor-pointer'"
      role="slider" tabindex="0" aria-label="Year"
      :aria-valuemin="FIRST" :aria-valuemax="LAST" :aria-valuenow="year"
      :aria-valuetext="`${year}, ${fmt(count(year))} commits`"
      @pointerdown="down" @pointermove="move" @pointerleave="hover = null" @pointerup="up" @pointercancel="up" @keydown="key"
    >
      <div v-for="y in YEARS" :key="y.year" class="relative h-full flex-1">
        <span class="absolute inset-x-0 bottom-0 rounded-t-[3px] transition-[background-color,height] duration-100 [transition-timing-function:cubic-bezier(.23,1,.32,1)]"
          :class="y.year === year ? 'bg-surface-gray-9' : hover === y.year ? 'bg-surface-gray-5' : 'bg-surface-gray-3'"
          :style="{ height: height(y.year) }" />
        <span v-if="y.status === 'live'" class="absolute -top-1 left-1/2 size-1 -translate-x-1/2 rounded-full bg-surface-green-7" aria-hidden="true" />
      </div>
    </div>

    <!-- Years under the bars, and what you are pointing at. -->
    <div class="mt-2 flex font-mono text-[11px]" aria-hidden="true">
      <span v-for="y in YEARS" :key="y.year" class="flex-1 text-center transition-colors duration-150"
        :class="y.year === shown ? 'text-ink-gray-9' : 'text-ink-gray-4'">’{{ String(y.year).slice(2) }}</span>
    </div>
    <p class="mt-3 flex justify-between text-xs text-ink-gray-5">
      <span><span class="font-mono text-ink-gray-7">{{ fmt(count(shown)) }}</span> commits in {{ shown }}</span>
      <span class="flex items-center gap-1.5"><span class="size-1 rounded-full bg-surface-green-7" aria-hidden="true" />Awake now</span>
    </p>
  </div>
</template>
