<script setup lang="ts">
import { computed, nextTick, onBeforeUnmount, onMounted, ref } from 'vue'
import { Button } from 'frappe-ui'
import { byYear, FIRST, LAST, YEARS } from '../data'
import { eraOf } from '../lib/eras'

// The wall label beside a year: which era it is and what changed. It sits above
// the dock, folds down to a small tab, and carries the next step, so following
// it from 2011 onwards is the tour. In tour mode the next step is the main
// action; when exploring it is a quiet link.
const props = defineProps<{ year: number; tour?: boolean; desk?: string }>()
const open = defineModel<boolean>('open', { default: true })
const emit = defineEmits<{ go: [year: number]; end: [] }>()

const y = computed(() => byYear(props.year))
const era = computed(() => eraOf(props.year))
const fresh = computed(() => era.value.from === props.year)
const step = computed(() => props.year - FIRST + 1)
const next = computed(() => (props.year < LAST ? props.year + 1 : null))

// The tab and the card are one shape. Both contents are measured, and the
// shape morphs between their sizes from its bottom-left corner, like the island.
const tabEl = ref<HTMLElement>()
const cardEl = ref<HTMLElement>()
const tab = ref({ w: 160, h: 40 })
const card = ref({ w: 320, h: 200 })
const ready = ref(false)
let ro: ResizeObserver | undefined
function measure() {
  if (tabEl.value) tab.value = { w: tabEl.value.offsetWidth, h: tabEl.value.offsetHeight }
  if (cardEl.value) card.value = { w: cardEl.value.offsetWidth, h: cardEl.value.offsetHeight }
}
onMounted(async () => {
  measure()
  ro = new ResizeObserver(measure)
  if (tabEl.value) ro.observe(tabEl.value)
  if (cardEl.value) ro.observe(cardEl.value)
  // No morph on first paint: it simply appears at its size.
  await nextTick()
  requestAnimationFrame(() => (ready.value = true))
})
onBeforeUnmount(() => ro?.disconnect())
const size = computed(() => (open.value ? card.value : tab.value))
const ease = 'cubic-bezier(.32,.72,0,1)'
const still = window.matchMedia('(prefers-reduced-motion: reduce)').matches

// Focus follows the shape: opening lands on the fold button, folding returns
// to the tab. Only for the visitor's own clicks, never on load.
const foldEl = ref<HTMLButtonElement>()
function unfold() { open.value = true; nextTick(() => foldEl.value?.focus()) }
function fold() { open.value = false; nextTick(() => tabEl.value?.focus()) }
</script>

<template>
  <div class="pointer-events-auto">
  <div class="relative overflow-hidden rounded-[20px] border border-black/[.08] font-[Inter,system-ui,sans-serif] text-ink-gray-7 shadow-[0_10px_30px_-12px_rgba(0,0,0,.35),0_1px_2px_rgba(0,0,0,.06)]"
    :class="open ? '' : 'active:scale-[0.96]'"
    :style="{
      background: desk ?? '#fff',
      width: size.w + 2 + 'px',
      height: size.h + 2 + 'px',
      transition: ready && !still ? `width 450ms ${ease}, height 450ms ${ease}, transform 150ms ease-out` : 'none',
    }">
    <!-- Folded: a tab with the year's name. -->
    <button ref="tabEl" type="button"
      class="absolute bottom-0 left-0 flex h-10 items-center gap-2 whitespace-nowrap rounded-[20px] pl-3.5 pr-4 text-sm text-ink-gray-8 transition-[opacity,filter] duration-200 ease-out motion-reduce:transition-none focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-inset focus-visible:ring-outline-gray-4"
      :class="open ? 'pointer-events-none opacity-0 blur-[3px]' : 'opacity-100'"
      :inert="open"
      :aria-label="`About ${year}: ${era.name}`" @click="unfold">
      <span class="lucide-info size-4 text-ink-gray-5" aria-hidden="true" />{{ era.name }}
    </button>

    <!-- Open: the label itself. It fades in once the shape has room for it. -->
    <section ref="cardEl" :aria-label="`About ${year}`" :inert="!open"
      class="absolute bottom-0 left-0 w-[min(320px,calc(100vw-34px))] p-4 transition-[opacity,filter] duration-200 ease-out motion-reduce:transition-none"
      :class="open ? 'opacity-100 delay-150' : 'pointer-events-none opacity-0 blur-[3px]'">
      <div class="flex items-start justify-between gap-3">
        <h2 class="text-base font-semibold leading-snug text-ink-gray-9">{{ era.name }}</h2>
        <button type="button" class="-mr-1.5 -mt-1 grid size-7 shrink-0 place-items-center rounded-md text-ink-gray-5 transition-colors duration-150 [@media(hover:hover)]:hover:bg-black/[.05] [@media(hover:hover)]:hover:text-ink-gray-8 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-inset focus-visible:ring-outline-gray-4"
          ref="foldEl" aria-label="Fold the label" @click="fold"><span class="lucide-minus size-4" aria-hidden="true" /></button>
      </div>
      <p class="mt-0.5 text-sm text-ink-gray-5">
        {{ year }} · Frappe {{ y.frappe.startsWith('v') ? y.frappe : y.era }}<template v-if="fresh"> · new this year</template>
      </p>

      <p class="mt-3 text-p-sm text-ink-gray-7 [text-wrap:pretty]">{{ y.note }}</p>

      <!-- The way on. In a tour it leads; exploring, it stays out of the way. -->
      <div class="mt-4 flex items-center justify-between gap-3 border-t border-black/[.08] pt-3">
        <template v-if="tour">
          <span class="text-xs text-ink-gray-5">{{ step }} of {{ YEARS.length }}</span>
          <Button v-if="next" variant="solid" theme="gray" :label="`On to ${next}`" icon-right="lucide-arrow-right"
            class="transition-transform duration-150 ease-out active:scale-[0.97]" @click="emit('go', next)" />
          <Button v-else variant="solid" theme="gray" label="Finish the walk"
            class="transition-transform duration-150 ease-out active:scale-[0.97]" @click="emit('end')" />
        </template>
        <template v-else>
          <span class="text-xs text-ink-gray-5">Use ← → to change year</span>
          <button v-if="next" type="button" class="-my-1.5 -mr-2 flex h-8 items-center gap-1.5 rounded-md px-2 text-sm text-ink-gray-7 transition-colors duration-150 [@media(hover:hover)]:hover:text-ink-gray-9 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-inset focus-visible:ring-outline-gray-4"
            @click="emit('go', next)">{{ next }} <kbd class="rounded border border-black/[.12] px-1 font-mono text-[11px] leading-4 text-ink-gray-5" aria-label="Right arrow">→</kbd></button>
        </template>
      </div>
    </section>
  </div>
  </div>
</template>
