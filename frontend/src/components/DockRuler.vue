<script setup lang="ts">
import { computed, nextTick, onBeforeUnmount, onMounted, ref, watch } from 'vue'
import { Button } from 'frappe-ui'
import RulerTape from './RulerTape.vue'
import { FIRST, LAST } from '../data'

// The ruler as an island: a small capsule floating at the bottom of every
// year's app, in that desk's own colour. At rest it shows the year with an
// arrow either side that steps one year. Click the year and it grows into the
// full ruler; slide and let go to travel; move away and it settles back.
// On the server nginx injects it.
const props = defineProps<{ year: number; scrubTo?: number | null; desk?: string; open?: boolean }>()
const emit = defineEmits<{ go: [year: number]; leave: [] }>()
const target = ref(props.scrubTo ?? props.year)
watch(() => [props.year, props.scrubTo], () => (target.value = props.scrubTo ?? props.year))

// At rest the arrows step a year; the year itself opens the whole ruler.
// Hover no longer opens it, or the arrows would run away from the pointer.
const opened = ref(false)
const busy = ref(false)
const expanded = computed(() => props.open || props.scrubTo != null || opened.value || busy.value)
let closeTimer: ReturnType<typeof setTimeout> | undefined
function enter() { clearTimeout(closeTimer) }
// Once opened, it settles back shortly after the pointer leaves.
function leaveIsland() { clearTimeout(closeTimer); closeTimer = setTimeout(() => (opened.value = false), 500) }
function blur(e: FocusEvent) {
  if (!(e.currentTarget as HTMLElement).contains(e.relatedTarget as Node)) opened.value = false
}

// Focus follows the shape: opening moves it onto the ruler, closing brings it
// back to the year, so it is never left on a hidden layer.
const yearBtn = ref<{ $el: HTMLElement }>()
const tape = ref<{ $el: HTMLElement }>()
const openLayer = ref<HTMLElement>()
function openRuler() {
  opened.value = true
  nextTick(() => tape.value?.$el.focus())
}
watch(expanded, (now) => {
  if (!now && openLayer.value?.contains((openLayer.value.getRootNode() as Document | ShadowRoot).activeElement)) nextTick(() => yearBtn.value?.$el.focus())
})

let timer: ReturnType<typeof setTimeout> | undefined
function release(y: number) {
  clearTimeout(timer)
  if (y === props.year) { busy.value = false; return }
  // Stay open while a slide is pending; arrow clicks leave it at rest.
  busy.value = opened.value
  // A short pause, so a quick run of clicks or a slide past a year does not jump there.
  timer = setTimeout(() => { busy.value = false; emit('go', y) }, 450)
}
function step(d: number) {
  const y = Math.min(LAST, Math.max(FIRST, target.value + d))
  if (y === target.value) return
  target.value = y
  release(y)
}
// Left and right arrows (or [ and ]) step a year from anywhere on the page,
// except while typing, inside the year's own sliders and grids, or with a
// modifier held (Alt+Left is the browser's Back).
// The year's own dialogs keep their keys: Esc that closes a Frappe dialog must
// not also walk the visitor out of the year.
function key(e: KeyboardEvent) {
  if (e.defaultPrevented || e.altKey || e.ctrlKey || e.metaKey || e.shiftKey) return
  // composedPath()[0]: on a year's page the island lives in a shadow root,
  // where e.target is only the host.
  if ((e.composedPath()[0] as HTMLElement)?.closest?.('input,textarea,select,[contenteditable],[role=slider],[role=grid],[role=listbox],[role=menu],[role=dialog],[role=alertdialog],dialog,.modal')) return
  const d = e.key === 'ArrowRight' || e.key === ']' ? 1 : e.key === 'ArrowLeft' || e.key === '[' ? -1 : 0
  if (d) { e.preventDefault(); step(d) }
  if (e.key === 'Escape') opened.value ? (opened.value = false) : emit('leave')
}
onMounted(() => window.addEventListener('keydown', key))
onBeforeUnmount(() => { window.removeEventListener('keydown', key); clearTimeout(timer); clearTimeout(closeTimer) })
</script>

<template>
  <div class="pointer-events-none fixed inset-x-0 bottom-4 z-30 flex justify-center font-[Inter,system-ui,sans-serif]">
    <div
      class="pointer-events-auto relative overflow-hidden rounded-full border border-black/[.08] text-ink-gray-9 shadow-[0_10px_30px_-12px_rgba(0,0,0,.35),0_1px_2px_rgba(0,0,0,.06)] transition-[width,height] duration-[450ms] [transition-timing-function:cubic-bezier(.32,.72,0,1)] motion-reduce:transition-none"
      :class="expanded ? 'h-12 w-[min(640px,calc(100vw-32px))]' : 'h-10 w-[168px]'"
      :style="{ background: desk ?? '#fff' }"
      @pointerenter="enter" @pointerleave="leaveIsland" @focusout="blur"
    >
      <!-- At rest: step a year with the arrows, or open the ruler from the year. -->
      <div class="absolute inset-0 flex items-center justify-between px-1 transition-[opacity,filter,transform] duration-200 ease-out motion-reduce:transition-none"
        :class="expanded ? 'pointer-events-none scale-95 opacity-0 blur-[3px]' : 'opacity-100'" :inert="expanded">
        <button type="button" :disabled="target <= FIRST"
          class="grid size-8 place-items-center rounded-full text-ink-gray-6 transition-[background-color,color,transform] duration-150 ease-out [@media(hover:hover)]:hover:bg-black/[.05] [@media(hover:hover)]:hover:text-ink-gray-9 active:scale-[0.96] disabled:pointer-events-none disabled:opacity-30 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-inset focus-visible:ring-outline-gray-4"
          :aria-label="target > FIRST ? `Go to ${target - 1}` : 'No earlier year'" aria-keyshortcuts="ArrowLeft [" @click="step(-1)">
          <span class="lucide-chevron-left size-4" aria-hidden="true" />
        </button>
        <!-- The pill keeps the island's round shape and the year's weight. -->
        <Button ref="yearBtn" variant="ghost" size="md" :label="String(target)"
          class="!rounded-full !text-lg !font-semibold tracking-[-0.01em] text-ink-gray-9 active:scale-[0.96]"
          :aria-label="`${target}. Open the year ruler`" @click="openRuler" />
        <button type="button" :disabled="target >= LAST"
          class="grid size-8 place-items-center rounded-full text-ink-gray-6 transition-[background-color,color,transform] duration-150 ease-out [@media(hover:hover)]:hover:bg-black/[.05] [@media(hover:hover)]:hover:text-ink-gray-9 active:scale-[0.96] disabled:pointer-events-none disabled:opacity-30 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-inset focus-visible:ring-outline-gray-4"
          :aria-label="target < LAST ? `Go to ${target + 1}` : 'No later year'" aria-keyshortcuts="ArrowRight ]" @click="step(1)">
          <span class="lucide-chevron-right size-4" aria-hidden="true" />
        </button>
      </div>

      <!-- Open: the whole ruler, and the way out. -->
      <div ref="openLayer" class="absolute inset-0 transition-[opacity,filter] duration-200 ease-out motion-reduce:transition-none"
        :class="expanded ? 'opacity-100 delay-100' : 'pointer-events-none opacity-0 blur-[3px]'" :inert="!expanded">
        <RulerTape ref="tape" v-model="target" compact :step="56" class="!absolute inset-y-0 left-0 right-[150px]" @release="release" />
        <button type="button" class="absolute right-2 top-1/2 flex h-8 -translate-y-1/2 items-center gap-1.5 rounded-full px-2.5 text-xs text-ink-gray-5 transition-colors duration-150 [@media(hover:hover)]:hover:text-ink-gray-8 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-inset focus-visible:ring-outline-gray-4"
          @click="emit('leave')">
          Back to museum <kbd class="font-mono text-xs text-ink-gray-4">Esc</kbd>
        </button>
      </div>
    </div>
    <!-- Says where the arrows are heading before the year changes. -->
    <span class="sr-only" role="status">{{ target !== year ? `Going to ${target}` : '' }}</span>
  </div>
</template>
