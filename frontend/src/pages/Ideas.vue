<script setup lang="ts">
import Back from '../components/Back.vue'

// Every direction kept as a variant, to compare side by side.
const ideas = [
  { to: '/pile', n: 'A', title: 'The photo pile', line: 'Flick through a pile of prints, one per year. Inside, the next years wait in the corner.' },
  { to: '/room/2011', n: 'B', title: 'Museum rooms', line: 'Each year is a room. Walk through the doorways, jump with the floor plan, open the numbered stops.' },
  { to: '/', n: 'C', title: 'Rolling year · split', line: 'The sentence on the left, a ticked ruler on the right. The year’s underline runs across into the ruler’s needle.' },
  { to: '/home/vertical', n: 'Cv', title: 'Rolling year · vertical sentence ruler', line: 'Later years hang below the sentence’s last word.' },
  { to: '/inside/2014', n: 'In', title: 'Inside a year', line: 'The old app, with the home page’s ruler docked along the bottom. States: Docked, Sliding to 2017.' },
  { to: '/home/sentence', n: 'C+', title: 'Rolling year · horizontal sentence ruler', line: 'Same, with later years running on to the right.' },
  { to: '/home/timeline', n: 'C0', title: 'Rolling year · timeline floor', line: 'A full-width timeline along the bottom, each bar as tall as that year’s commits.' },
  { to: '/home/ruler', n: 'C1', title: 'Rolling year · vertical ruler', line: 'A vertical ruler beside the text picks the year.' },
  { to: '/home/wheel', n: 'C2', title: 'Rolling year · wheel', line: 'The headline year is the picker: a wheel, neighbours fading above and below. Scroll, drag, or click.' },
  { to: '/home/tape', n: 'C3', title: 'Rolling year · tape', line: 'A tape hangs off the headline year and slides past a needle level with it. The year is printed once.' },
  { to: '/ideas/walls', n: '1', title: 'White walls', line: 'The museum stays quiet. Only the exhibit looks its age, with a wall label beside it.' },
  { to: '/ideas/corridor', n: '2', title: 'The corridor', line: 'All sixteen years hung in a row. Scroll sideways through time.' },
  { to: '/ideas/invoice', n: '3', title: 'One invoice, sixteen times', line: 'The same screen, redrawn by every era. Drag the year and watch it change.' },
  { to: '/ideas/log', n: '4', title: 'The git log', line: 'No machine. Scroll down the real commit history, and the releases are the landmarks.' },
]
</script>

<template>
  
  <div class="flex flex-1 flex-col justify-center px-5 py-20 sm:px-10">
    <div class="mx-auto w-full max-w-[760px]">
      <h1 class="text-[34px] font-semibold leading-[1.1] tracking-[-0.025em] text-ink-gray-9 sm:text-[56px]">Variants.</h1>
      <ol class="mt-12 divide-y divide-outline-gray-1 border-y border-outline-gray-1">
        <li v-for="i in ideas" :key="i.to">
          <RouterLink :to="i.to" class="group flex items-baseline gap-5 py-6 outline-none focus-visible:bg-surface-gray-1">
            <span class="font-mono text-sm text-ink-gray-4">{{ i.n }}</span>
            <span class="flex-1">
              <span class="block text-xl font-semibold text-ink-gray-9">{{ i.title }}</span>
              <span class="mt-1 block text-p-base text-ink-gray-6">{{ i.line }}</span>
            </span>
            <span class="lucide-arrow-right size-4 shrink-0 text-ink-gray-4 transition-transform duration-150 ease-out [@media(hover:hover)]:group-hover:translate-x-0.5" aria-hidden="true" />
          </RouterLink>
        </li>
      </ol>
    </div>
  </div>
</template>
