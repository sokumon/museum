<script setup lang="ts">
import { onBeforeUnmount, onMounted, ref } from 'vue'
import { RouterLink } from 'vue-router'
import { Button } from 'frappe-ui'
import Back from '../../components/Back.vue'
import EraWindow from '../../components/EraWindow.vue'
import Placard from '../../components/Placard.vue'
import YearFlip from '../../components/YearFlip.vue'
import { YEARS, FIRST } from '../../data'

// Idea 2. A gallery corridor: every year hung in a row, oldest first.
// The frame you are standing in front of is lit; the rest wait in the dim.
const strip = ref<HTMLElement | null>(null)
const lit = ref(FIRST)
let io: IntersectionObserver | undefined
onMounted(() => {
  io = new IntersectionObserver((entries) => {
    for (const e of entries) if (e.isIntersecting) lit.value = Number((e.target as HTMLElement).dataset.year)
  }, { root: strip.value, rootMargin: '0px -45% 0px -45%' })
  strip.value?.querySelectorAll('[data-year]').forEach((el) => io!.observe(el))
  window.addEventListener('keydown', key)
})
onBeforeUnmount(() => { io?.disconnect(); window.removeEventListener('keydown', key) })

function walk(d: number) {
  const next = Math.min(YEARS[YEARS.length - 1].year, Math.max(FIRST, lit.value + d))
  strip.value?.querySelector<HTMLElement>(`[data-year="${next}"]`)?.scrollIntoView({ behavior: 'smooth', inline: 'center', block: 'nearest' })
}
function key(e: KeyboardEvent) {
  if (e.key === 'ArrowRight') { e.preventDefault(); walk(1) }
  if (e.key === 'ArrowLeft') { e.preventDefault(); walk(-1) }
}
</script>

<template>
  <Back to="/ideas" label="ideas" />
  <div class="flex flex-1 flex-col justify-center py-20">
    <div class="flex items-end justify-between gap-6 px-5 sm:px-10">
      <div>
        <h1 class="text-[34px] font-semibold leading-[1.1] tracking-[-0.025em] text-ink-gray-9 sm:text-[56px]">Sixteen rooms.</h1>
        <p class="mt-3 text-p-lg text-ink-gray-6">Oldest first. Walk sideways to move forward in time.</p>
      </div>
      <div class="flex items-center gap-3">
        <YearFlip :year="lit" class="text-2xl text-ink-gray-9" />
        <Button variant="ghost" icon="lucide-arrow-left" aria-label="Earlier year" :disabled="lit === FIRST" @click="walk(-1)" />
        <Button variant="ghost" icon="lucide-arrow-right" aria-label="Later year" :disabled="lit === YEARS[YEARS.length - 1].year" @click="walk(1)" />
      </div>
    </div>
    <div ref="strip"
      class="mt-12 flex snap-x snap-mandatory gap-12 overflow-x-auto px-[max(20px,calc(50vw-310px))] pb-6 [mask-image:linear-gradient(90deg,transparent,#000_8%,#000_92%,transparent)] [scrollbar-width:none]">
      <figure v-for="y in YEARS" :key="y.year" :data-year="y.year"
        class="w-[min(86vw,620px)] shrink-0 snap-center transition-[opacity,transform,filter] duration-500 [transition-timing-function:cubic-bezier(.23,1,.32,1)] motion-reduce:transition-none"
        :class="lit === y.year ? 'opacity-100' : 'scale-[.96] opacity-40 saturate-50'">
        <RouterLink :to="`/travel/${y.year}`" class="block rounded-5 outline-none transition-transform duration-150 ease-out focus-visible:ring-2 focus-visible:ring-outline-gray-3 active:scale-[0.99]">
          <EraWindow :year="y.year" />
        </RouterLink>
        <figcaption class="mt-6 flex gap-6">
          <span class="font-mono text-3xl font-semibold tracking-[-0.04em] text-ink-gray-9">{{ y.year }}</span>
          <Placard :year="y.year" />
        </figcaption>
      </figure>
    </div>
  </div>
</template>
