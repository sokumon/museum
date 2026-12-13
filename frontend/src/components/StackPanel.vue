<script setup lang="ts">
import { computed, ref } from 'vue'
import { TabButtons } from 'frappe-ui'
import { stackOf } from '../lib/stacks'

const props = defineProps<{ year: number }>()
const stack = computed(() => stackOf(props.year))
const tab = ref('path')
const tabs = [
  { label: 'Request path', value: 'path' },
  { label: 'Processes', value: 'ps' },
  { label: 'Dependencies', value: 'deps' },
]
</script>

<template>
  <section class="rounded-5 border border-outline-gray-1 bg-surface-base" :aria-label="`Stack in ${year}`">
    <div class="border-b border-outline-gray-1 px-4 py-3">
      <TabButtons v-model="tab" :buttons="tabs" :options="tabs" />
    </div>

    <!-- How one click travels through the stack. -->
    <ol v-if="tab === 'path'" class="px-4 pt-5 pb-4">
      <li v-for="(h, i) in stack.hops" :key="h.name" class="relative flex gap-3 pb-1">
        <div class="flex w-4 flex-col items-center">
          <span class="mt-1.5 size-2 rounded-full" :class="i === 0 ? 'bg-surface-gray-5' : 'bg-surface-gray-7'" />
          <span v-if="i < stack.hops.length - 1" class="w-px flex-1 bg-surface-gray-3" />
        </div>
        <div class="min-w-0 flex-1 pb-3">
          <p class="font-mono text-sm text-ink-gray-9">
            {{ h.name }}<span v-if="h.version" class="ml-1.5 text-ink-gray-5">{{ h.version }}</span>
          </p>
          <p class="text-p-sm text-ink-gray-6">{{ h.note }}</p>
          <p v-if="h.via" class="mt-1.5 inline-flex items-center gap-1.5 rounded-1 bg-surface-gray-2 px-1.5 py-0.5 font-mono text-2xs text-ink-gray-6">
            <span class="lucide-arrow-down size-3" aria-hidden="true" />{{ h.via }}
          </p>
        </div>
      </li>
    </ol>

    <!-- What is running, ps style. -->
    <div v-else-if="tab === 'ps'" class="overflow-x-auto px-4 pt-3 pb-4">
      <div class="min-w-[34rem] font-mono text-xs">
        <div class="grid grid-cols-[9.5rem_4.5rem_10rem_minmax(0,1fr)] gap-3 border-b border-outline-gray-1 pb-1.5 text-ink-gray-5">
          <span>COMMAND</span><span>VERSION</span><span>LISTEN</span><span>ROLE</span>
        </div>
        <div v-for="p in stack.procs" :key="p.cmd" class="grid grid-cols-[9.5rem_4.5rem_10rem_minmax(0,1fr)] gap-3 border-b border-outline-gray-1 py-1.5 last:border-0">
          <span class="truncate text-ink-gray-9">{{ p.cmd }}</span>
          <span class="text-ink-gray-7">{{ p.version || '—' }}</span>
          <span class="truncate text-ink-gray-7" :title="p.listen">{{ p.listen }}</span>
          <span class="text-ink-gray-6">{{ p.role }}</span>
        </div>
      </div>
    </div>

    <!-- What is pinned. -->
    <div v-else class="px-4 pt-3 pb-4 font-mono text-xs">
      <p class="text-ink-gray-5"><span class="text-ink-gray-4">$</span> pip freeze | head</p>
      <p v-for="d in stack.deps" :key="d" class="mt-1 text-ink-gray-8">{{ d }}</p>
    </div>

    <p class="border-t border-outline-gray-1 px-4 py-2.5 text-xs text-ink-gray-5">
      Source: {{ stack.source }}<span v-if="stack.inferred"> · Inferred: {{ stack.inferred }}</span> · Build: {{ stack.build }}
    </p>
  </section>
</template>
