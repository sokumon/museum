<script setup lang="ts">
import { computed } from 'vue'
import { COMMITS } from '../commits'

const props = defineProps<{ year: number }>()
const data = computed(() => COMMITS[props.year] ?? { count: 0, commits: [] })
const fmt = (n: number) => new Intl.NumberFormat('en-IN').format(n)
</script>

<template>
  <div class="flex items-center gap-4 overflow-hidden border-t border-outline-gray-1 bg-surface-gray-1 px-3 py-2.5 sm:px-5">
    <p class="shrink-0 text-sm text-ink-gray-5">
      <span class="font-mono text-ink-gray-9">{{ fmt(data.count) }}</span> commits in {{ year }}
    </p>
    <div class="relative min-w-0 flex-1 overflow-hidden [mask-image:linear-gradient(90deg,transparent,#000_6%,#000_94%,transparent)]">
      <div :key="year" class="flex w-max gap-10 [animation:museum-ticker_70s_linear_infinite] motion-reduce:[animation:none]">
        <span v-for="(c, i) in [...data.commits, ...data.commits]" :key="i" class="whitespace-nowrap text-sm text-ink-gray-7">
          <span class="font-mono text-xs text-ink-gray-5">{{ c.date }}</span>
          <span class="mx-2 text-ink-gray-4">·</span>{{ c.msg }}
          <span class="ml-2 text-ink-gray-5">{{ c.author }}</span>
        </span>
      </div>
    </div>
  </div>
</template>
