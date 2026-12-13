<script setup lang="ts">
import Back from '../components/Back.vue'
import { YEARS, FIRST, LAST } from '../data'
</script>

<template>
  <Back to="/" label="the museum" />
  <div class="mx-auto w-full max-w-[760px] px-5 pt-20 pb-20 sm:px-10">
    <h1 class="text-[34px] font-semibold leading-[1.1] tracking-[-0.025em] text-ink-gray-9 sm:text-[52px]">
      Sixteen years, <span class="font-mono tracking-[-0.04em]">{{ FIRST }}–{{ LAST }}</span>.
    </h1>
    <p class="mt-6 max-w-[52ch] text-p-lg text-ink-gray-6">
      Each year is the last stable release of Frappe and ERPNext from that year. 2011 is the very first commit.
    </p>

    <ol class="mt-12 border-t border-outline-gray-1">
      <li v-for="y in YEARS" :key="y.year">
        <RouterLink :to="`/travel/${y.year}`"
          class="group grid grid-cols-[4.5rem_minmax(0,1fr)_auto] items-baseline gap-x-4 border-b border-outline-gray-1 py-4 outline-none focus-visible:bg-surface-gray-1 sm:grid-cols-[6rem_minmax(0,1fr)_auto]">
          <span class="font-mono text-xl font-semibold tracking-[-0.03em] text-ink-gray-9 sm:text-2xl">{{ y.year }}</span>
          <span class="min-w-0">
            <span class="block text-base text-ink-gray-8">{{ y.note }}</span>
            <span class="mt-1 block font-mono text-xs text-ink-gray-5">{{ y.era }} · frappe {{ y.frappe }}</span>
          </span>
          <span class="flex items-center gap-2 text-sm text-ink-gray-5">
            <span v-if="y.status === 'live'" class="flex items-center gap-1.5">
              <span class="size-1.5 rounded-full bg-surface-green-7" aria-hidden="true" />
              <span class="hidden sm:inline">Awake</span>
            </span>
            <span class="lucide-arrow-right size-4 text-ink-gray-4 transition-transform duration-150 ease-out [@media(hover:hover)]:group-hover:translate-x-0.5 [@media(hover:hover)]:group-hover:text-ink-gray-8" aria-hidden="true" />
          </span>
        </RouterLink>
      </li>
    </ol>
  </div>
</template>
