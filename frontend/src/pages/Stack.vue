<script setup lang="ts">
import { computed } from 'vue'
import { Button } from 'frappe-ui'
import Back from '../components/Back.vue'
import StackPanel from '../components/StackPanel.vue'
import CommitTicker from '../components/CommitTicker.vue'
import YearFlip from '../components/YearFlip.vue'
import { byYear, FIRST, LAST } from '../data'
import { stackOf } from '../lib/stacks'

const props = defineProps<{ year: string }>()
const y = computed(() => Number(props.year))
const exhibit = computed(() => byYear(y.value))
const s = computed(() => stackOf(y.value))
</script>

<template>
  <Back to="/machine" label="the time machine" />
  <div class="mx-auto w-full max-w-[940px] px-5 pt-20 pb-20 sm:px-10">
    <div class="flex flex-wrap items-end justify-between gap-4">
      <h1 class="text-[34px] font-semibold leading-[1.1] tracking-[-0.025em] text-ink-gray-9 sm:text-[52px]">
        What ran in <YearFlip :year="y" />.
      </h1>
      <div class="flex gap-1 pb-1.5">
        <Button variant="ghost" icon="lucide-arrow-left" aria-label="Previous year" :disabled="y <= FIRST" :route="`/stack/${y - 1}`" />
        <Button variant="ghost" icon="lucide-arrow-right" aria-label="Next year" :disabled="y >= LAST" :route="`/stack/${y + 1}`" />
      </div>
    </div>
    <p class="mt-5 font-mono text-sm text-ink-gray-5">{{ s.os }} · python {{ s.python }} · {{ s.db }}<template v-if="s.node && s.node !== '—'"> · node {{ s.node }}</template></p>
    <p class="mt-8 max-w-[52ch] text-p-lg text-ink-gray-6">{{ exhibit.note }}</p>
    <StackPanel :year="y" class="mt-12" />
    <CommitTicker :year="y" class="mt-6 rounded-5 border" />
  </div>
</template>
