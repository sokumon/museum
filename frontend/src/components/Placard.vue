<script setup lang="ts">
import { computed } from 'vue'
import { byYear } from '../data'
import { eraOf } from '../lib/eras'

// A wall label, the kind that hangs beside a painting. Facts only, small type.
const props = defineProps<{ year: number }>()
const y = computed(() => byYear(props.year))
const real = computed(() => props.year === 2011)
</script>

<template>
  <div class="max-w-[32ch] text-sm text-ink-gray-6">
    <p class="font-semibold text-ink-gray-9">{{ y.era }}, {{ year }}</p>
    <p class="text-ink-gray-5">{{ eraOf(year).name }}</p>
    <p class="mt-3 font-mono text-xs leading-5 text-ink-gray-5">
      frappe {{ y.frappe }}<br />erpnext {{ y.erpnext }}<br />{{ y.stack.join(' · ') }}
    </p>
    <p class="mt-3 text-p-sm">{{ y.note }}</p>
    <p class="mt-3 text-xs text-ink-gray-4">{{ real ? 'Screenshot of the running build.' : 'Recreation. Screenshot to come.' }}</p>
  </div>
</template>
