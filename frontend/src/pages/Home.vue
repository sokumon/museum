<script setup lang="ts">
import { lastYear } from '../lib/lastYear'
import { computed, h, nextTick, onBeforeUnmount, onMounted, ref, watch } from 'vue'
import { Button, Dropdown, useColorScheme } from 'frappe-ui'
import { useRouter } from 'vue-router'
import { useDemoState } from 'sketch:variants'
import { FIRST, LAST } from '../data'
import { enterYear } from '../lib/links'
import YearRuler from '../components/YearRuler.vue'
import YearRulerV from '../components/YearRulerV.vue'
import YearWheel from '../components/YearWheel.vue'
import YearTape from '../components/YearTape.vue'
import YearScrubber from '../components/YearScrubber.vue'
import YearSentence from '../components/YearSentence.vue'
import RulerTape from '../components/RulerTape.vue'
import RulerYear from '../components/RulerYear.vue'
import { COMMITS, type Commit } from '../commits'

// One authored moment: on arrival the year rolls back from the present to
// 2011, a real commit from each year flickering past, and it settles on the
// very first commit. Click the year to watch it again.
// Three ways to pick the year, kept as variants: a ruler beside the text,
// a wheel that is the headline's year, or a tape hanging off it.
const props = withDefaults(defineProps<{ picker?: 'ruler' | 'wheel' | 'tape' | 'scrub' | 'sentence' | 'sentence-v' | 'split' }>(), { picker: 'split' })

// In the vertical sentence the years hang below the headline's last word, so
// the text under the headline stops short of that column.
const slot = ref<HTMLElement | null>(null)
const slotX = ref<number | null>(null)
const measure = () => {
  const el = (slot.value as any)?.$el as HTMLElement | undefined
  if (!el || window.innerWidth < 640) return (slotX.value = null)
  slotX.value = el.offsetLeft
}
onMounted(() => { measure(); window.addEventListener('resize', measure); document.fonts?.ready.then(measure) })
onBeforeUnmount(() => window.removeEventListener('resize', measure))
// Split: the sentence on the left, a ruler on the right. The year's underline
// runs on across the gap and becomes the ruler's needle: one line, one choice.
const stage = ref<HTMLElement | null>(null)
const router = useRouter()
const cta = useDemoState('Step-in button', ['Left', 'Right'])
const stepIn = () => router.push(`/travel/${year.value}`)
const yearBtn = ref<HTMLElement | null>(null)
const rightCol = ref<HTMLElement | null>(null)
const headText = ref<HTMLElement | null>(null)
const baseEl = ref<HTMLElement | null>(null)
const line = ref<{ y: number; to: number; size: number; above: number; below: number; textW: number } | null>(null)
function place() {
  if (props.picker !== 'split' || !stage.value || !yearBtn.value || !baseEl.value || !headText.value || window.innerWidth < 1024) return (line.value = null)
  const s = stage.value.getBoundingClientRect()
  const y = yearBtn.value.getBoundingClientRect()
  // The zero-height marker after the digits sits on the baseline.
  const base = baseEl.value.getBoundingClientRect().top
  // The ruler's other years stack above and below the year in the sentence,
  // sharing its left edge. Keep the stack inside the window.
  const above = Math.max(120, Math.min(240, base - 32))
  const below = Math.max(120, Math.min(240, window.innerHeight - base - 64))
  line.value = { y: base - s.top, to: y.left - s.left, size: parseFloat(getComputedStyle(headText.value).fontSize), above, below, textW: y.left - headText.value.getBoundingClientRect().left - 32 }
}
// Re-measure whenever the headline or stage changes size, not just on mount:
// arriving from another page, the layout is still settling when this mounts.
let ro: ResizeObserver | undefined
onMounted(() => {
  place()
  requestAnimationFrame(place)
  window.addEventListener('resize', place)
  document.fonts?.ready.then(place)
  ro = new ResizeObserver(() => place())
  if (stage.value) ro.observe(stage.value)
  if (headText.value) ro.observe(headText.value)
})
onBeforeUnmount(() => { window.removeEventListener('resize', place); ro?.disconnect() })
const beside = computed(() =>
  props.picker === 'sentence-v' && slotX.value ? { maxWidth: `${slotX.value - 40}px` }
  // Split: everything under the headline stays left of the year, so the ruler has its own column.
  : props.picker === 'split' && line.value ? { maxWidth: `${line.value.textW}px` } : {},
)
const FIRST_COMMIT: Commit = { date: '8 Jun', author: 'Pratik Vyas', msg: 'Sourced WebNotes Framework from Google Code.' }
const year = ref(FIRST)
const rolling = ref(false)
// The ruler waits until the first roll has landed, then takes over the year.
const settled = ref(false)
const commit = computed<Commit>(() =>
  !rolling.value && year.value === FIRST ? FIRST_COMMIT : COMMITS[year.value]?.commits[0] ?? FIRST_COMMIT,
)
function pick(y: number) {
  clearTimeout(timer)
  rolling.value = false
  year.value = y
}

let timer: ReturnType<typeof setTimeout> | undefined
function roll() {
  clearTimeout(timer)
  if (window.matchMedia('(prefers-reduced-motion: reduce)').matches) {
    year.value = FIRST
    settled.value = true
    return
  }
  rolling.value = true
  year.value = LAST
  const steps = LAST - FIRST
  let i = 0
  const tick = () => {
    i++
    year.value = LAST - i
    if (i >= steps) {
      rolling.value = false
      settled.value = true
      return
    }
    // Ease out: quick through the recent years, slow into 2011.
    const t = i / steps
    timer = setTimeout(tick, 45 + 260 * t * t * t)
  }
  timer = setTimeout(tick, 500)
}
// Coming back from a year lands on that year, already settled. A first visit
// (or a click on the year) plays the roll from today.
onMounted(() => {
  const back = lastYear()
  if (back == null) return roll()
  year.value = back
  settled.value = true
})
// Which way the year last moved, so the digits enter from the side the ruler slides from.
const dir = ref(-1)
watch(year, (n, o) => { dir.value = Math.sign(n - o) || dir.value })
// Keep the ruler glued to the year if the headline ever reflows.
watch(year, () => nextTick(place))
onBeforeUnmount(() => clearTimeout(timer))

const { colorScheme, setColorScheme } = useColorScheme()
const themes = [
  { label: 'Light', value: 'light', icon: 'lucide-sun' },
  { label: 'Dark', value: 'dark', icon: 'lucide-moon' },
  { label: 'System', value: 'system', icon: 'lucide-monitor' },
] as const
const themeMenu = computed(() =>
  themes.map((t) => ({
    label: t.label,
    icon: t.icon,
    selected: colorScheme.value === t.value,
    slots: {
      suffix: ({ selected }: { selected: boolean }) =>
        selected ? h('span', { class: 'lucide-check size-4 shrink-0 text-ink-gray-7' }) : null,
    },
    onClick: () => setColorScheme(t.value),
  })),
)
</script>

<template>
  <div class="flex flex-1 flex-col justify-center overflow-x-clip px-5 py-16 sm:px-10">
    <div ref="stage" class="relative mx-auto grid w-full max-w-[980px] items-center gap-16 lg:gap-20 lg:justify-center" :class="picker === 'ruler' ? 'lg:grid-cols-[minmax(0,620px)_auto]' : picker === 'tape' ? 'lg:grid-cols-[minmax(0,620px)_240px]' : picker === 'split' ? 'lg:max-w-[1260px] lg:!gap-x-0 lg:grid-cols-[auto_120px]' : picker === 'scrub' || picker === 'sentence' || picker === 'sentence-v' ? 'lg:grid-cols-[minmax(0,1fr)]' : 'lg:grid-cols-[minmax(0,880px)]'">
    <div class="min-w-0">
      <h1 v-if="picker === 'sentence' || picker === 'sentence-v'" class="relative text-[34px] font-semibold leading-[1.1] tracking-[-0.025em] text-ink-gray-9 sm:text-[64px]">
        Frappe and ERPNext,<br />
        as they were in <YearSentence ref="slot" :vertical="picker === 'sentence-v'" :model-value="year" :rolling="rolling" @update:model-value="pick" @replay="roll" />
      </h1>
      <h1 v-else-if="picker === 'wheel'" class="text-[34px] font-semibold leading-[1.1] tracking-[-0.025em] text-ink-gray-9 sm:text-[64px]">
        Frappe and ERPNext,<br />
        <span class="lg:whitespace-nowrap">as they looked back in <YearWheel :model-value="year" @update:model-value="pick" @replay="roll" />.</span>
      </h1>
      <h1 v-else :class="picker === 'split' ? 'lg:whitespace-nowrap lg:!text-[clamp(36px,3.2vw,52px)]' : ''" class="relative text-[34px] font-semibold leading-[1.1] tracking-[-0.025em] text-ink-gray-9 [text-wrap:balance] sm:text-[64px]">
        <template v-if="picker === 'split'"><span ref="headText">Frappe and ERPNext in</span>{{ ' ' }}<button ref="yearBtn" type="button" class="inline-block w-[4ch] cursor-pointer text-start transition-transform duration-150 ease-out active:scale-[0.97]" :aria-label="`${year}, roll back through the years again`" @click="roll"><span :key="year" class="inline-block motion-reduce:[animation:none]" :class="dir > 0 ? '[animation:museum-digit-next_180ms_cubic-bezier(.23,1,.32,1)_both]' : '[animation:museum-digit-prev_180ms_cubic-bezier(.23,1,.32,1)_both]'">{{ year }}</span><i ref="baseEl" class="inline-block h-0 w-0" /></button></template>
        <template v-else>Frappe and ERPNext,<br />
        as they were in{{ ' ' }}</template><button
          v-if="picker !== 'split'"
          type="button"
          class="font-mono font-semibold tracking-[-0.04em] inline-block border-b-2 border-outline-gray-3 text-ink-gray-9 transition-[border-color,transform] duration-150 ease-out active:scale-[0.97] [@media(hover:hover)]:hover:border-outline-gray-5 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-outline-gray-3"
          :aria-label="rolling ? 'Rolling back through the years' : 'Roll back through the years again'"
          @click="roll"
        ><span :key="year" class="inline-block [animation:museum-digit_220ms_cubic-bezier(.23,1,.32,1)_both] motion-reduce:[animation:none]">{{ year }}</span></button><template v-if="picker !== 'split'">.</template>
        <span v-if="picker === 'tape'" class="absolute left-[calc(100%+40px)] top-[105px] hidden -translate-y-1/2 text-base font-normal leading-normal tracking-normal lg:block">
          <YearTape :model-value="year" @update:model-value="pick" />
        </span>
      </h1>

      <p v-if="picker !== 'split'" class="mt-6 flex min-h-6 items-baseline gap-2 font-mono text-sm text-ink-gray-5" :style="beside" aria-live="off">
        <span class="lucide-git-commit-horizontal size-4 shrink-0 translate-y-[3px]" aria-hidden="true" />
        <span class="shrink-0">{{ commit.date }} {{ year }}</span>
        <span
          :key="rolling ? 'rolling' : 'settled'"
          class="truncate transition-colors duration-150"
          :class="rolling ? 'text-ink-gray-4' : 'text-ink-gray-7 [animation:museum-reveal_700ms_cubic-bezier(.23,1,.32,1)_both] motion-reduce:[animation:none]'"
        >{{ commit.msg }}</span>
        <span class="hidden shrink-0 transition-opacity duration-300 sm:inline" :class="rolling ? 'opacity-0' : 'opacity-100'">— {{ commit.author }}</span>
      </p>

      <p class="mt-10 max-w-[54ch] text-pretty text-p-lg text-ink-gray-7" :style="beside">
        Frappe has been building web interfaces for a long time. It&nbsp;and the web almost grew together, like siblings.
        <br />Here’s a look back.
      </p>

      <div class="mt-10 transition-[opacity,transform,filter] duration-500 [transition-timing-function:cubic-bezier(.23,1,.32,1)] motion-reduce:transition-none"
        :class="settled ? 'opacity-100' : 'pointer-events-none translate-y-2 opacity-0 blur-[2px]'" :aria-hidden="!settled">
        <div v-if="!['scrub', 'sentence', 'sentence-v'].includes(picker)" class="mb-10 lg:hidden"><YearRuler :model-value="year" @update:model-value="pick" /></div>
        <Button variant="solid" theme="gray" size="lg" label="Step in" icon-right="lucide-arrow-right" :route="`/travel/${year}`"
          class="align-middle transition-transform duration-150 ease-out active:scale-[0.97]" :class="picker === 'split' && cta === 'Right' ? 'lg:hidden' : ''" />
        <!-- The other door: the whole history in order, one year at a time. -->
        <Button v-if="picker === 'split'" variant="ghost" theme="gray" size="lg" label="Walk through all 16 years" @click="enterYear(FIRST, true)"
          class="ml-2 align-middle transition-transform duration-150 ease-out active:scale-[0.97]" :class="cta === 'Right' ? 'lg:hidden' : ''" />
      </div>
    </div>

    <!-- The ruler stands beside the story; during the opening roll you watch it climb to 2011. -->
    <!-- Split: the right half holds the ruler; its needle sits on the year's underline. -->
    <div v-if="picker === 'split'" ref="rightCol" class="hidden self-stretch lg:block" aria-hidden="true" />
    <template v-if="picker === 'split' && line">
      <RulerYear inline :rolling="rolling" :big="line.size" :anchor="line.above" class="!absolute w-[260px]"
        :style="{ top: line.y - line.above + 'px', left: line.to + 'px', height: line.above + line.below + 'px' }"
        :model-value="year" @update:model-value="pick" @replay="roll" @enter="stepIn" />
      <!-- Comparison variant: the button under the ruler, on the year's edge. -->
      <div v-if="cta === 'Right'" class="absolute transition-[opacity,transform,filter] duration-500 [transition-timing-function:cubic-bezier(.23,1,.32,1)] motion-reduce:transition-none"
        :class="settled ? 'opacity-100' : 'pointer-events-none translate-y-2 opacity-0 blur-[2px]'"
        :style="{ top: line.y + line.below + 16 + 'px', left: line.to + 'px' }" :aria-hidden="!settled">
        <div class="flex flex-col items-start gap-1">
          <Button variant="solid" theme="gray" size="lg" label="Step in" icon-right="lucide-arrow-right" :route="`/travel/${year}`"
            class="transition-transform duration-150 ease-out active:scale-[0.97]" />
          <Button variant="ghost" theme="gray" size="lg" label="Walk through all 16 years" @click="enterYear(FIRST, true)"
            class="-ml-3 transition-transform duration-150 ease-out active:scale-[0.97]" />
        </div>
      </div>
    </template>
    <div v-if="picker === 'ruler'" class="hidden lg:block">
      <YearRulerV :model-value="year" @update:model-value="pick" />
      <p class="-ml-3 mt-4 flex items-center gap-2 text-xs text-ink-gray-5"><span class="size-1 rounded-full bg-surface-green-7" aria-hidden="true" />Awake now</p>
    </div>
    </div>
  </div>

  <!-- The floor: the whole history as a timeline you scrub. -->
  <div v-if="picker === 'scrub'" class="w-full px-5 pb-10 sm:px-10">
    <div class="mx-auto w-full max-w-[980px]"><YearScrubber :model-value="year" @update:model-value="pick" /></div>
  </div>

  <footer class="flex items-center justify-center gap-1 pb-5 text-sm">
    <Button variant="ghost" size="sm" label="Timeline" route="/timeline" />
    <span class="text-ink-gray-4" aria-hidden="true">·</span>
    <Button variant="ghost" size="sm" label="How it works" route="/about" />
    <span class="text-ink-gray-4" aria-hidden="true">·</span>
    <Button variant="ghost" size="sm" label="Variants" route="/ideas" />
    <span class="text-ink-gray-4" aria-hidden="true">·</span>
    <Dropdown :options="themeMenu">
      <Button variant="ghost" size="sm" icon="lucide-sun-moon" aria-label="Theme" />
    </Dropdown>
  </footer>
</template>
