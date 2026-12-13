<script setup lang="ts">
import { onBeforeUnmount, onMounted, ref, watch } from 'vue'
import YearSentence from './YearSentence.vue'
import { FIRST, LAST } from '../data'

// The home page's sentence, folded small into every year's app. Closed it reads
// "Frappe and ERPNext in 2014". Open, the same vertical ruler as the home page
// finishes "Take me to 2014", with later years hanging below.
// On the server nginx injects it into each period page.
const props = defineProps<{ year: number; open?: boolean }>()
const emit = defineEmits<{ go: [year: number]; leave: [] }>()
const open = ref(!!props.open)
watch(() => props.open, (v) => (open.value = !!v))
const pick = ref(props.year)
watch(() => props.year, (y) => (pick.value = y))
watch(open, (v) => v && (pick.value = props.year))
const root = ref<HTMLElement | null>(null)

function go() {
  open.value = false
  if (pick.value !== props.year) emit('go', pick.value)
}
function key(e: KeyboardEvent) {
  if ((e.target as HTMLElement)?.closest('input,textarea,select')) return
  if (e.key === ']' && props.year < LAST) emit('go', props.year + 1)
  if (e.key === '[' && props.year > FIRST) emit('go', props.year - 1)
  if (e.key === 'Escape') open.value ? (open.value = false) : emit('leave')
  if (e.key === 'Enter' && open.value) go()
}
const outside = (e: PointerEvent) => open.value && !root.value?.contains(e.target as Node) && (open.value = false)
onMounted(() => { window.addEventListener('keydown', key); window.addEventListener('pointerdown', outside) })
onBeforeUnmount(() => { window.removeEventListener('keydown', key); window.removeEventListener('pointerdown', outside) })
</script>

<template>
  <div ref="root" class="fixed bottom-4 left-1/2 z-30 -translate-x-1/2 sm:bottom-6">
    <!-- Closed: one line, the home page's sentence in small. -->
    <button v-if="!open" type="button" :aria-label="`Frappe and ERPNext in ${year}. Change year`"
      class="flex h-10 items-center gap-2 rounded-full bg-surface-white pl-4 pr-3 text-sm text-ink-gray-7 shadow-[0_1px_2px_rgba(0,0,0,.12),0_10px_30px_-8px_rgba(0,0,0,.3)] ring-1 ring-black/5 outline-none transition-transform duration-150 ease-out focus-visible:ring-2 focus-visible:ring-outline-gray-4 active:scale-[0.97]"
      @click="open = true">
      Frappe and ERPNext in
      <span class="font-mono font-semibold tracking-[-0.02em] text-ink-gray-9 underline decoration-outline-gray-3 decoration-2 underline-offset-4">{{ year }}</span>
      <span class="lucide-chevron-up size-4 text-ink-gray-5" aria-hidden="true" />
    </button>

    <!-- Open: the same ruler as the home page, finishing "Take me to …". -->
    <div v-else role="dialog" aria-label="Change year"
      class="w-[min(92vw,360px)] origin-bottom rounded-[18px] bg-surface-white p-5 pb-4 text-ink-gray-9 shadow-[0_1px_2px_rgba(0,0,0,.12),0_16px_48px_-10px_rgba(0,0,0,.35)] ring-1 ring-black/5 [animation:museum-label_200ms_cubic-bezier(.23,1,.32,1)_both] motion-reduce:[animation:none]">
      <p class="h-[214px] text-[28px] font-semibold leading-[1.1] tracking-[-0.02em]">
        Take me to <YearSentence v-model="pick" vertical />
      </p>
      <div class="mt-3 flex items-center justify-between">
        <button type="button" class="text-sm text-ink-gray-5 hover:text-ink-gray-8" @click="emit('leave')">Leave the museum</button>
        <button type="button"
          class="rounded-md bg-surface-gray-9 px-3 py-1.5 text-sm font-medium text-ink-white transition-transform duration-150 ease-out active:scale-[0.97] disabled:opacity-40"
          :disabled="pick === year" @click="go">{{ pick === year ? `You are in ${year}` : `Go to ${pick}` }}</button>
      </div>
    </div>
  </div>
</template>
