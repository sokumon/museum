<script setup lang="ts">
import { computed, nextTick, onMounted, ref, watch } from 'vue'
import { YEARS, FIRST, LAST } from '../data'
import { eraOf } from '../lib/eras'

// A vertical ruler whose chosen year sits on the ruler itself, at headline
// size, sitting on the sentence's baseline. The ruler parts around it: years
// before move up out of its way, years after stay below. There is no needle
// line; the year itself is the mark.
const year = defineModel<number>({ required: true })
const emit = defineEmits<{ replay: []; enter: [] }>()
const props = withDefaults(defineProps<{ rolling?: boolean; step?: number; big?: number; anchor?: number; inline?: boolean }>(), { rolling: false, step: 30, big: 64, anchor: 0, inline: false })
const clamp = (y: number) => Math.min(LAST, Math.max(FIRST, y))
const eraStart = (y: number) => eraOf(y).from === y
const index = computed(() => year.value - FIRST)

// Where a mark at fractional position p (years from FIRST) sits, relative to the needle.
const offset = (p: number) => {
  const k = p - index.value
  if (k === 0) return 0
  return k > 0 ? k * props.step + props.big * 0.22 : (k + 1) * props.step - props.big * 1.05 - props.step / 2
}

// Measure where the big year's baseline falls inside its box, so the baseline
// (not a guessed em offset) lands exactly on the needle, level with the sentence.
const bigEl = ref<HTMLElement | null>(null)
const baseEl = ref<HTMLElement | null>(null)
const baseOff = ref(0)
function measure() {
  if (bigEl.value && baseEl.value) baseOff.value = baseEl.value.getBoundingClientRect().top - bigEl.value.getBoundingClientRect().top
}
onMounted(() => { measure(); document.fonts?.ready.then(measure) })
watch(() => props.big, () => nextTick(measure))

let acc = 0
function wheel(e: WheelEvent) {
  e.preventDefault()
  instant.value = false
  if (acc && Math.sign(e.deltaY) !== Math.sign(acc)) acc = 0
  acc += e.deltaY
  if (Math.abs(acc) >= 40) { year.value = clamp(year.value + Math.sign(acc)); acc = 0 }
}
const drag = ref<{ p: number; from: number; moved: boolean } | null>(null)
// The sub-step part of a drag, so the ruler tracks the pointer instead of jumping a year at a time.
const dragPx = ref(0)
// Keyboard steps are instant: animation on a key you press repeatedly only feels slow.
const instant = ref(false)
function down(e: PointerEvent) {
  ;(e.currentTarget as HTMLElement).setPointerCapture(e.pointerId)
  instant.value = false
  drag.value = { p: e.clientY, from: year.value, moved: false }
}
function move(e: PointerEvent) {
  if (!drag.value) return
  const d = e.clientY - drag.value.p
  if (Math.abs(d) > 4) drag.value.moved = true
  const target = drag.value.from - d / props.step
  const y = clamp(Math.round(target))
  year.value = y
  // Past either end, the ruler resists instead of stopping dead.
  const over = target - y
  dragPx.value = (Math.abs(over) > 0.5 ? Math.sign(over) * (0.5 + (Math.abs(over) - 0.5) * 0.25) : over) * -props.step
}
function up(e: PointerEvent) {
  if (!drag.value) return
  const moved = drag.value.moved
  drag.value = null
  dragPx.value = 0
  if (moved) return
  const hit = (e.target as HTMLElement).closest<HTMLElement>('[data-y]')
  const y = Number(hit?.dataset.y)
  if (y && y !== year.value) year.value = y
  else if (hit) emit('replay')
}
function key(e: KeyboardEvent) {
  const d = ({ ArrowDown: 1, ArrowUp: -1 } as Record<string, number>)[e.key]
  if (d) { e.preventDefault(); instant.value = true; year.value = clamp(year.value + d) }
  // Enter steps into the chosen year, so you never have to travel back to the button.
  if (e.key === 'Enter') { e.preventDefault(); emit('enter') }
  if (e.key === ' ') { e.preventDefault(); emit('replay') }
}
const ease = computed(() => (props.rolling || drag.value || instant.value ? 'transition-none' : 'transition-transform duration-200 [transition-timing-function:cubic-bezier(.23,1,.32,1)] motion-reduce:transition-none'))
</script>

<template>
  <div
    class="relative touch-none select-none overflow-hidden outline-none [mask-image:linear-gradient(transparent,#000_16%,#000_84%,transparent)] focus-visible:ring-2 focus-visible:ring-outline-gray-3"
    :class="drag ? 'cursor-grabbing' : 'cursor-grab'"
    role="slider" tabindex="0" aria-label="Year" aria-keyshortcuts="Enter" aria-orientation="vertical"
    :aria-valuemin="FIRST" :aria-valuemax="LAST" :aria-valuenow="year"
    @wheel="wheel" @pointerdown="down" @pointermove="move" @pointerup="up" @pointercancel="drag = null; dragPx = 0" @keydown="key"
  >
    <div class="absolute inset-x-0" :class="[anchor ? '' : 'top-1/2', drag ? '' : 'transition-transform duration-200 [transition-timing-function:cubic-bezier(.23,1,.32,1)] motion-reduce:transition-none']"
      :style="{ ...(anchor ? { top: anchor + 'px' } : {}), transform: `translateY(${dragPx}px)` }">
      <template v-for="(y, i) in YEARS" :key="y.year">
        <!-- Minor ticks between this year and the next, right of the label column. -->
        <template v-if="i < YEARS.length - 1">
          <span v-for="m in [1, 2, 3]" :key="m" class="absolute left-11 h-px w-2 bg-surface-gray-3" :class="ease"
            :style="{ transform: `translateY(${offset(i + m / 4)}px)` }" />
        </template>
        <!-- A year: label on the shared left edge (the big year's edge), then its tick. -->
        <div v-if="y.year !== year" :data-y="y.year" class="group/y absolute left-0 flex items-center whitespace-nowrap text-xs" :class="ease"
          :style="{ transform: `translateY(${offset(i)}px) translateY(-50%)` }">
          <span class="w-11 shrink-0 font-mono transition-colors duration-150 [@media(hover:hover)]:group-hover/y:text-ink-gray-9" :class="eraStart(y.year) ? 'text-ink-gray-6' : 'text-ink-gray-5'">{{ y.year }}</span>
          <span class="w-8 shrink-0"><span class="block h-px bg-surface-gray-5 transition-[width,background-color] duration-150 ease-out [@media(hover:hover)]:group-hover/y:w-6 [@media(hover:hover)]:group-hover/y:bg-surface-gray-7" :class="eraStart(y.year) ? 'w-6' : 'w-3'" /></span>
        </div>
      </template>
      <!-- The chosen year, its baseline level with the sentence's. -->
      <div v-if="!inline" ref="bigEl" class="absolute left-0 top-0" :style="{ transform: `translateY(${-baseOff}px)` }">
        <span :data-y="year" class="block cursor-pointer whitespace-nowrap font-semibold leading-none tracking-[-0.025em] text-ink-gray-9 transition-transform duration-150 ease-out active:scale-[0.97]"
          :style="{ fontSize: big + 'px' }">
          <span :key="year" class="inline-block [animation:museum-digit_220ms_cubic-bezier(.23,1,.32,1)_both] motion-reduce:[animation:none]">{{ year }}</span><i ref="baseEl" class="inline-block h-0 w-0" />
        </span>
      </div>
    </div>
  </div>
</template>
