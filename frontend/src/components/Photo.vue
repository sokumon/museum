<script setup lang="ts">
import { computed, onBeforeUnmount, onMounted, ref } from 'vue'
import EraScreen from './EraScreen.vue'
import { byYear } from '../data'
import { eraOf } from '../lib/eras'
import login2011 from '../assets/login2011.js'

// A print of one year: the screen as it looked, a white border, a caption
// written on the bottom, and the orange date stamp old cameras burned in.
// A print is a physical object, so its paper stays white in dark mode too.
const props = defineProps<{ year: number; small?: boolean }>()
const y = computed(() => byYear(props.year))
const era = computed(() => eraOf(props.year))
// Scale the fixed-size screen to whatever width the print is drawn at.
const box = ref<HTMLElement | null>(null)
const scale = ref(props.small ? 0.25 : 0.9)
let ro: ResizeObserver | undefined
onMounted(() => {
  ro = new ResizeObserver(() => box.value && (scale.value = box.value.clientWidth / 560))
  if (box.value) ro.observe(box.value)
})
onBeforeUnmount(() => ro?.disconnect())
const stamp = computed(() => {
  const [yy, m, d] = y.value.released.split('-')
  return `'${yy.slice(2)}  ${Number(m)}  ${Number(d)}`
})
</script>

<template>
  <div class="select-none bg-white p-[3.5%] pb-0 shadow-[0_1px_2px_rgba(0,0,0,.12),0_12px_32px_-8px_rgba(0,0,0,.28)]" style="border-radius:3px">
    <!-- The screen, drawn at one fixed size and scaled into the print. -->
    <div ref="box" class="relative aspect-[16/10] overflow-hidden" style="background:#ddd">
      <div class="absolute left-0 top-0 h-[350px] w-[560px] origin-top-left" :style="{ transform: `scale(${scale})` }">
        <img v-if="year === 2011" :src="login2011" alt="" class="h-full w-full object-contain" style="background:#dddddd" draggable="false" />
        <EraScreen v-else :era="era" :year="year" class="h-full" />
      </div>
      <!-- A little fade and grain so it reads as a photo, not a live screen. -->
      <div class="pointer-events-none absolute inset-0" style="background:radial-gradient(120% 90% at 50% 40%,transparent 55%,rgba(60,40,10,.16));mix-blend-mode:multiply" />
      <span v-if="!small" class="absolute bottom-[4%] right-[4%] font-mono text-[13px] font-semibold tracking-wider"
        style="color:#ff8a2a;text-shadow:0 0 4px rgba(255,120,30,.7);opacity:.9">{{ stamp }}</span>
    </div>
    <p v-if="!small" class="flex h-14 items-center justify-between px-1 text-[22px] leading-none"
      style="color:#2b2b2b;font-family:'Bradley Hand','Segoe Print','Marker Felt',cursive">
      <span>{{ y.era }}</span>
      <span class="opacity-70">{{ year }}</span>
    </p>
    <div v-else class="h-[14%]" />
  </div>
</template>
