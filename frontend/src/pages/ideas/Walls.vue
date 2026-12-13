<script setup lang="ts">
import { onBeforeUnmount, onMounted, ref } from 'vue'
import { Button } from 'frappe-ui'
import Back from '../../components/Back.vue'
import EraWindow from '../../components/EraWindow.vue'
import Placard from '../../components/Placard.vue'
import YearFlip from '../../components/YearFlip.vue'
import { FIRST, LAST } from '../../data'

// Idea 1. The home page is the exhibit. The year in the headline is the picker;
// the room stays white and only the window on the wall looks its age.
const year = ref(FIRST)
const step = (d: number) => (year.value = Math.min(LAST, Math.max(FIRST, year.value + d)))
const key = (e: KeyboardEvent) => {
  if (e.key === 'ArrowRight') step(1)
  if (e.key === 'ArrowLeft') step(-1)
}
onMounted(() => window.addEventListener('keydown', key))
onBeforeUnmount(() => window.removeEventListener('keydown', key))
</script>

<template>
  <Back to="/ideas" label="ideas" />
  <div class="flex flex-1 flex-col justify-center px-5 py-20 sm:px-10">
    <div class="mx-auto w-full max-w-[1080px]">
      <h1 class="flex flex-wrap items-baseline gap-x-3 text-[34px] font-semibold leading-[1.1] tracking-[-0.025em] text-ink-gray-9 sm:text-[56px]">
        <span>Frappe and ERPNext in</span>
        <span class="inline-flex items-baseline gap-1">
          <YearFlip :year="year" />
          <span class="inline-flex translate-y-[-0.1em] gap-0.5 self-center">
            <Button variant="ghost" icon="lucide-chevron-left" aria-label="Earlier year" :disabled="year === FIRST" @click="step(-1)" />
            <Button variant="ghost" icon="lucide-chevron-right" aria-label="Later year" :disabled="year === LAST" @click="step(1)" />
          </span>
        </span>
      </h1>

      <div class="mt-12 grid items-end gap-8 lg:grid-cols-[1fr_auto]">
        <EraWindow :year="year" />
        <Placard :key="year" :year="year" class="lg:pb-2 [animation:museum-rise_320ms_cubic-bezier(.23,1,.32,1)_both] motion-reduce:[animation:none]" />
      </div>

      <div class="mt-10 flex flex-wrap items-center gap-2">
        <Button variant="solid" theme="gray" size="lg" :label="`Step inside ${year}`" icon-right="lucide-arrow-right"
          :route="`/travel/${year}`" class="transition-transform duration-150 ease-out active:scale-[0.97]" />
        <span class="text-sm text-ink-gray-5">Every year still runs. Log in as Administrator. <span class="hidden font-mono text-xs sm:inline">← → to change year</span></span>
      </div>
    </div>
  </div>
</template>
