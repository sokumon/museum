<script setup lang="ts">
import { computed, onBeforeUnmount, onMounted } from 'vue'
import Photo from './Photo.vue'
import { FIRST, LAST } from '../data'

// The one piece of the museum that lives inside every year's app. On the real
// server nginx injects it into each period page; here it floats over the
// recreation. Prints of the next years sit in the corner: take the top one.
const props = defineProps<{ year: number }>()
const emit = defineEmits<{ go: [year: number]; pile: [] }>()
const next = computed(() => (props.year < LAST ? props.year + 1 : null))
const after = computed(() => (props.year + 1 < LAST ? props.year + 2 : null))

function key(e: KeyboardEvent) {
  if (e.key === ']' && next.value) emit('go', next.value)
  if (e.key === '[' && props.year > FIRST) emit('go', props.year - 1)
  if (e.key === 'Escape') emit('pile')
}
onMounted(() => window.addEventListener('keydown', key))
onBeforeUnmount(() => window.removeEventListener('keydown', key))
</script>

<template>
  <div class="fixed bottom-4 right-4 z-30 flex items-end gap-2 font-[Inter,system-ui,sans-serif] sm:bottom-6 sm:right-6">
    <div class="mb-1 flex flex-col gap-1">
      <button type="button" aria-label="Back to the pile · Esc" title="Back to the pile · Esc"
        class="grid size-8 place-items-center rounded-full bg-white text-[#171717] shadow-[0_1px_2px_rgba(0,0,0,.15),0_4px_12px_rgba(0,0,0,.12)] transition-transform duration-150 ease-out active:scale-[0.94]"
        @click="emit('pile')"><span class="lucide-layers size-4" aria-hidden="true" /></button>
      <button v-if="year > FIRST" type="button" :aria-label="`Back to ${year - 1} · [`" :title="`Back to ${year - 1} · [`"
        class="grid size-8 place-items-center rounded-full bg-white text-[#171717] shadow-[0_1px_2px_rgba(0,0,0,.15),0_4px_12px_rgba(0,0,0,.12)] transition-transform duration-150 ease-out active:scale-[0.94]"
        @click="emit('go', year - 1)"><span class="lucide-undo-2 size-4" aria-hidden="true" /></button>
    </div>

    <button v-if="next" type="button" :aria-label="`Go to ${next} · ]`"
      class="group relative h-[118px] w-[150px] outline-none" @click="emit('go', next)">
      <Photo v-if="after" :year="after" small class="absolute inset-x-0 bottom-0 rotate-[7deg] transition-transform duration-300 [transition-timing-function:cubic-bezier(.23,1,.32,1)] [@media(hover:hover)]:group-hover:rotate-[10deg] [@media(hover:hover)]:group-hover:translate-x-1.5" />
      <Photo :year="next" small class="absolute inset-x-0 bottom-0 -rotate-[4deg] transition-transform duration-300 [transition-timing-function:cubic-bezier(.23,1,.32,1)] group-active:scale-[0.96] group-focus-visible:ring-2 group-focus-visible:ring-black/30 [@media(hover:hover)]:group-hover:-translate-y-3 [@media(hover:hover)]:group-hover:rotate-0" />
      <span class="absolute -top-2 left-2 z-10 rounded-full bg-[#171717] px-2 py-0.5 font-mono text-[11px] font-semibold text-white shadow">{{ next }} →</span>
    </button>
  </div>
</template>
