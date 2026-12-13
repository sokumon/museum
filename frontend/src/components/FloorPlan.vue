<script setup lang="ts">
import { computed } from 'vue'
import { ERAS } from '../lib/eras'
import { YEARS } from '../data'

// Museum wayfinding: wings for eras, rooms for years, and a "you are here".
// Black and white like the signs in a real gallery.
const props = defineProps<{ year: number }>()
const emit = defineEmits<{ go: [year: number] }>()
const wings = computed(() =>
  ERAS.map((e, i) => ({ ...e, letter: String.fromCharCode(65 + i), years: YEARS.filter((y) => y.year >= e.from && y.year <= e.to).map((y) => y.year) })),
)
const here = computed(() => wings.value.find((w) => w.years.includes(props.year)))
</script>

<template>
  <nav aria-label="Floor plan" class="w-[264px] rounded-[6px] bg-[#111] p-3 font-[Inter,system-ui,sans-serif] text-white shadow-[0_8px_30px_rgba(0,0,0,.35)]">
    <div class="flex items-baseline justify-between">
      <span class="text-[11px] font-semibold uppercase tracking-[.12em]">Floor plan</span>
      <span class="text-[11px] text-white/55">Wing {{ here?.letter }} · Room {{ year }}</span>
    </div>
    <div class="mt-3 flex gap-1">
      <div v-for="w in wings" :key="w.key" class="flex-1" :style="{ flexGrow: w.years.length }">
        <div class="flex gap-px">
          <button v-for="y in w.years" :key="y" type="button" :aria-label="`Room ${y}`" :aria-current="y === year ? 'location' : undefined"
            class="group relative h-7 flex-1 rounded-[2px] outline-none transition-colors duration-150 focus-visible:ring-2 focus-visible:ring-white"
            :class="y === year ? 'bg-white' : 'bg-white/15 [@media(hover:hover)]:hover:bg-white/35'"
            @click="emit('go', y)">
            <span v-if="y === year" class="absolute left-1/2 top-1/2 size-1.5 -translate-x-1/2 -translate-y-1/2 rounded-full bg-[#e5484d]" aria-hidden="true" />
            <span class="pointer-events-none absolute -top-6 left-1/2 -translate-x-1/2 rounded-[2px] bg-white px-1 font-mono text-[10px] text-black opacity-0 transition-opacity duration-150 [@media(hover:hover)]:group-hover:opacity-100">{{ y }}</span>
          </button>
        </div>
        <div class="mt-1 text-center text-[10px] font-semibold" :class="w === here ? 'text-white' : 'text-white/40'">{{ w.letter }}</div>
      </div>
    </div>
    <p class="mt-2 flex items-center gap-1.5 text-[11px] text-white/70">
      <span class="size-1.5 rounded-full bg-[#e5484d]" aria-hidden="true" />You are here · {{ here?.name }}
    </p>
  </nav>
</template>
