<script setup lang="ts">
import { computed, onBeforeUnmount, onMounted, ref } from 'vue'
import { Button } from 'frappe-ui'
import Back from '../../components/Back.vue'
import EraWindow from '../../components/EraWindow.vue'
import YearRuler from '../../components/YearRuler.vue'
import { FIRST, LAST } from '../../data'
import { eraOf } from '../../lib/eras'

// Idea 3. One task, redrawn by every era. The screen is the whole page;
// the ruler under it is the only control.
const year = ref(2014)
const era = computed(() => eraOf(year.value))

// Play: a flip book through every year, slowing at each new era.
const playing = ref(false)
let timer: ReturnType<typeof setTimeout> | undefined
function play() {
  if (playing.value) return stop()
  playing.value = true
  year.value = FIRST
  const tick = () => {
    if (year.value >= LAST) return stop()
    const before = eraOf(year.value)
    year.value++
    timer = setTimeout(tick, eraOf(year.value) !== before ? 900 : 420)
  }
  timer = setTimeout(tick, 700)
}
function stop() { playing.value = false; clearTimeout(timer) }
const key = (e: KeyboardEvent) => {
  if ((e.target as HTMLElement)?.getAttribute('role') === 'slider') return
  if (e.key === 'ArrowRight' && year.value < LAST) { stop(); year.value++ }
  if (e.key === 'ArrowLeft' && year.value > FIRST) { stop(); year.value-- }
  if (e.key === ' ') { e.preventDefault(); play() }
}
onMounted(() => window.addEventListener('keydown', key))
onBeforeUnmount(() => { window.removeEventListener('keydown', key); stop() })
</script>

<template>
  <Back to="/ideas" label="ideas" />
  <div class="flex flex-1 flex-col justify-center px-5 py-20 sm:px-10">
    <div class="mx-auto w-full max-w-[880px]">
      <h1 class="text-[34px] font-semibold leading-[1.1] tracking-[-0.025em] text-ink-gray-9 sm:text-[48px]">One invoice, sixteen times.</h1>
      <div class="mt-3 flex flex-wrap items-center justify-between gap-3">
        <p :key="era.key" class="min-h-7 text-p-lg text-ink-gray-6 [animation:museum-rise_300ms_cubic-bezier(.23,1,.32,1)_both] motion-reduce:[animation:none]"><span class="text-ink-gray-9">{{ era.name }}.</span> {{ era.mood }}.</p>
        <Button variant="subtle" :icon-left="playing ? 'lucide-pause' : 'lucide-play'" :label="playing ? 'Pause' : 'Play all sixteen'" class="transition-transform duration-150 ease-out active:scale-[0.97]" @click="play" />
      </div>
      <div class="mt-10"><EraWindow :year="year" /></div>
      <div class="mx-auto mt-10 max-w-[640px]" @pointerdown="stop"><YearRuler v-model="year" /></div>
    </div>
  </div>
</template>
