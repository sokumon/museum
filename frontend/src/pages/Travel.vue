<script setup lang="ts">
import { computed, onBeforeUnmount, ref, watch } from 'vue'
import { RouterLink } from 'vue-router'
import { Button, toast } from 'frappe-ui'
import Back from '../components/Back.vue'
import YearFlip from '../components/YearFlip.vue'
import { useDemoState } from 'sketch:variants'
import { byYear, liveYears, LAST, CAPACITY, COMPANY } from '../data'
import { eraOf } from '../lib/eras'
import { enterYear } from '../lib/links'
import { rememberYear } from '../lib/lastYear'
import { stackOf } from '../lib/stacks'
import { HAPPENED, FRAPPE, WELCOME } from '../lib/happened'

const props = defineProps<{ year: string }>()
const y = computed(() => Number(props.year))
rememberYear(y)
const exhibit = computed(() => byYear(y.value))
const stack = computed(() => stackOf(y.value))

// The curator's answer to travel(year). The first state plays the whole
// journey: travel, wake, arrive. The others hold still until switched.
const journey = useDemoState('Journey', ['Travel, then arrive', 'Travelling', 'Arrived', 'Queued', "Couldn't start"])
const stage = ref<'travel' | 'awake' | 'arrived'>('travel')
const view = computed(() => (journey.value === 'Travel, then arrive' ? (stage.value === 'arrived' ? 'Arrived' : 'Travelling') : journey.value))
const timers: ReturnType<typeof setTimeout>[] = []
function play() {
  timers.splice(0).forEach(clearTimeout)
  stage.value = 'travel'
  if (journey.value !== 'Travel, then arrive') return
  // On the server this waits for the year's health check; here it is timed.
  timers.push(setTimeout(() => (stage.value = 'awake'), 4500))
  timers.push(setTimeout(() => (stage.value = 'arrived'), 5300))
}
watch([journey, y], play, { immediate: true })
onBeforeUnmount(() => timers.forEach(clearTimeout))
const release = computed(() => (/^v\d/.test(exhibit.value.era) ? `ERPNext ${exhibit.value.era}` : exhibit.value.era))

// Frappe's own history flies past: the destination year's moments, and the
// moments of the years you pass on the way back from today.
const lines = computed(() => {
  const own = FRAPPE[y.value] ?? []
  const on = y.value < LAST ? Array.from({ length: LAST - y.value }, (_, k) => y.value + 1 + k) : [LAST - 1, LAST - 2]
  const passing = on.flatMap((k) => (FRAPPE[k] ?? []).map((t) => `${k} · ${t}`))
  return [...own, ...passing].slice(0, 14).map((text, i) => {
    const a = (i * 137.5 * Math.PI) / 180
    const r = 240 + (i % 5) * 70
    const x = Math.cos(a) * r
    const yy = Math.sin(a) * r * 0.6
    return {
      text,
      own: i < own.length,
      style: {
        '--from': `translate3d(${x}px, ${yy}px, -1200px)`,
        '--to': `translate3d(${x * 1.6}px, ${yy * 1.6}px, 700px)`,
        animation: `museum-warp ${6 + (i % 4) * 0.8}s linear ${-(i * 0.55)}s infinite`,
      },
    }
  })
})

// While it wakes: what the world was like that year.
const happened = computed(() => HAPPENED[y.value])
const open = computed(() => liveYears().filter((x) => x.year !== y.value))

function copyLogin() {
  navigator.clipboard?.writeText('Administrator')
  toast.success('Username copied. The password is admin.')
}
</script>

<template>
  <Back to="/" label="the museum" />

  <Transition mode="out-in" leave-active-class="transition-[opacity,filter] duration-300 ease-out motion-reduce:transition-none" leave-to-class="opacity-0 blur-[2px]">
  <!-- Travelling: Frappe's own moments fly past the destination year. -->
  <div v-if="view === 'Travelling'" class="relative flex flex-1 flex-col overflow-hidden">
    <div :class="stage === 'awake' ? 'opacity-0' : ''" class="pointer-events-none absolute inset-0 flex items-center justify-center transition-opacity duration-700 ease-out [perspective:600px] [mask-image:radial-gradient(ellipse_340px_210px_at_50%_52%,transparent_75%,#000_100%)]" aria-hidden="true">
      <span v-for="(l, i) in lines" :key="i" class="absolute whitespace-nowrap text-base max-sm:opacity-60 motion-reduce:hidden"
        :class="l.own ? 'font-medium text-ink-gray-8' : 'text-ink-gray-6'" :style="l.style">{{ l.text }}</span>
    </div>
    <div class="relative z-10 flex flex-1 flex-col items-center justify-center px-5 py-16 text-center">
      <p class="font-mono text-[80px] font-semibold leading-[96px] tracking-[-0.04em] text-ink-gray-9" role="status" :aria-label="`Travelling to ${y}`">{{ y }}</p>
      <p class="mt-3 flex items-center gap-2 text-p-base text-ink-gray-5">
        <template v-if="stage === 'awake'"><span class="lucide-check size-4 text-ink-gray-8" aria-hidden="true" />{{ release }} is awake</template>
        <template v-else><span class="size-1.5 rounded-full bg-surface-gray-7 [animation:museum-pulse_1.2s_ease-in-out_infinite] motion-reduce:animate-none" aria-hidden="true" />Waking {{ release }}</template>
      </p>
      <ul class="mt-12 w-fit max-w-[420px] space-y-2.5 text-start" :aria-label="`The world in ${y}`">
        <li v-for="(m, i) in happened" :key="m.text" class="text-pretty text-p-sm text-ink-gray-8 [animation:museum-rise_.5s_cubic-bezier(.23,1,.32,1)_both] motion-reduce:[animation:none]"
          :style="{ animationDelay: `${200 + i * 90}ms` }">
          {{ m.text }}
        </li>
      </ul>
    </div>
  </div>

  <!-- Arrived: the year is open. -->
  <div v-else-if="view === 'Arrived'" class="mx-auto flex min-h-[80vh] w-full max-w-[760px] flex-col justify-center px-5 py-20 sm:px-10">
    <h1 class="text-[34px] font-semibold leading-[1.1] tracking-[-0.025em] text-ink-gray-9 sm:text-[52px] [animation:museum-rise_.5s_cubic-bezier(.23,1,.32,1)_both]">Welcome to <YearFlip :year="y" />.</h1>
    <p class="mt-5 flex flex-wrap items-center gap-x-2 font-mono text-sm text-ink-gray-5 [animation:museum-rise_.5s_cubic-bezier(.23,1,.32,1)_both] motion-reduce:[animation:none] [animation-delay:80ms]">
      <span>Log in as</span>
      <button type="button" class="rounded-3 px-1 text-ink-gray-8 transition-[background-color,transform] duration-150 ease-out active:scale-[0.97] [@media(hover:hover)]:hover:bg-surface-gray-2" @click="copyLogin">Administrator</button>
      <span>· password</span><span class="text-ink-gray-8">admin</span>
    </p>
    <p class="mt-8 max-w-[52ch] text-p-lg text-ink-gray-6 [animation:museum-rise_.5s_cubic-bezier(.23,1,.32,1)_both] motion-reduce:[animation:none] [animation-delay:160ms]">{{ WELCOME[y] }} Anything you change is undone when {{ y }} next sleeps.</p>
    <Button variant="solid" theme="gray" size="lg" :label="`Step inside ${y}`" icon-right="lucide-arrow-right" @click="enterYear(y)"
      class="mt-8 self-start transition-transform duration-150 ease-out active:scale-[0.97] [animation:museum-rise_.5s_cubic-bezier(.23,1,.32,1)_both] motion-reduce:[animation:none] [animation-delay:240ms]" />
  </div>

  <!-- Queued: every door is busy. -->
  <div v-else-if="view === 'Queued'" class="mx-auto w-full max-w-[760px] px-5 pt-20 pb-20 sm:px-10">
    <h1 class="text-[34px] font-semibold leading-[1.1] tracking-[-0.025em] text-ink-gray-9 sm:text-[52px]">{{ y }} is busy.<br />You are 2nd in line.</h1>
    <p class="mt-8 max-w-[52ch] text-p-lg text-ink-gray-6">All {{ CAPACITY }} doors are open and full. We will take you in as soon as one frees up. Or step into a year that is already awake:</p>
    <ol class="mt-10 border-t border-outline-gray-1">
      <li v-for="o in open" :key="o.year">
        <RouterLink :to="`/travel/${o.year}`" class="group flex items-baseline gap-4 border-b border-outline-gray-1 py-4 outline-none focus-visible:bg-surface-gray-1">
          <span class="font-mono text-2xl font-semibold tracking-[-0.03em] text-ink-gray-9">{{ o.year }}</span>
          <span class="text-sm text-ink-gray-5">{{ eraOf(o.year).name }} · {{ o.visitors }} inside</span>
          <span class="lucide-arrow-right ml-auto size-4 self-center text-ink-gray-4 transition-transform duration-150 ease-out [@media(hover:hover)]:group-hover:translate-x-0.5 [@media(hover:hover)]:group-hover:text-ink-gray-8" aria-hidden="true" />
        </RouterLink>
      </li>
    </ol>
  </div>

  <!-- Couldn't start. -->
  <div v-else class="mx-auto w-full max-w-[760px] px-5 pt-20 pb-20 sm:px-10">
    <h1 class="text-[34px] font-semibold leading-[1.1] tracking-[-0.025em] text-ink-gray-9 sm:text-[52px]">{{ y }} didn't wake up.</h1>
    <p class="mt-5 flex items-center gap-2 font-mono text-sm text-ink-red-5">
      <span class="lucide-circle-x size-4 shrink-0" aria-hidden="true" />
      {{ stack.procs[stack.procs.length - 1].cmd }} stopped while restoring {{ COMPANY }}
    </p>
    <p class="mt-8 max-w-[52ch] text-p-lg text-ink-gray-6">The curator has been told. You can try again, or visit another year while it is looked at.</p>
    <div class="mt-8 flex flex-wrap gap-2">
      <Button variant="solid" theme="gray" size="lg" label="Try again" icon-left="lucide-rotate-ccw" @click="journey = 'Travelling'" />
      <Button variant="ghost" size="lg" label="Pick another year" route="/" />
    </div>
  </div>
  </Transition>
</template>
