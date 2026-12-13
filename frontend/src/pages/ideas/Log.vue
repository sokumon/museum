<script setup lang="ts">
import { onBeforeUnmount, onMounted, ref } from 'vue'
import { RouterLink } from 'vue-router'
import Back from '../../components/Back.vue'
import { YEARS } from '../../data'
import { COMMITS } from '../../commits'

// Idea 4. The commit history is the floor. Scroll down and you walk forward in
// time; the releases are landmarks, and every year has a door.
const RELEASES: Record<number, string[]> = {
  2013: ['v3'], 2014: ['v4'], 2015: ['v5', 'v6'], 2016: ['v7'], 2017: ['v8', 'v9', 'v10'], 2018: ['v11'],
  2019: ['v12'], 2021: ['v13'], 2022: ['v14'], 2023: ['v15'], 2026: ['v16'],
}
const fmt = (n: number) => new Intl.NumberFormat('en-IN').format(n)
const max = Math.max(...YEARS.map((y) => COMMITS[y.year]?.count ?? 0))
// Square root, so a busy year reads as busy without flattening the quiet ones.
const width = (y: number) => `${Math.sqrt((COMMITS[y]?.count ?? 0) / max) * 100}%`

// Each year rises into view once, as you scroll down to it.
const seen = ref(new Set<number>())
let io: IntersectionObserver | undefined
onMounted(() => {
  io = new IntersectionObserver((entries) => {
    for (const e of entries) if (e.isIntersecting) {
      seen.value = new Set(seen.value).add(Number((e.target as HTMLElement).dataset.year))
      io?.unobserve(e.target)
    }
  }, { rootMargin: '0px 0px -12% 0px' })
  document.querySelectorAll('[data-year]').forEach((el) => io!.observe(el))
})
onBeforeUnmount(() => io?.disconnect())
const commitsOf = (y: number) => (COMMITS[y]?.commits ?? []).slice(0, 5)
</script>

<template>
  <Back to="/ideas" label="ideas" />
  <div class="px-5 py-20 sm:px-10">
    <div class="mx-auto w-full max-w-[760px]">
      <h1 class="text-[34px] font-semibold leading-[1.1] tracking-[-0.025em] text-ink-gray-9 sm:text-[56px]">Start at the first commit.</h1>
      <p class="mt-6 flex items-baseline gap-2 font-mono text-sm text-ink-gray-7">
        <span class="lucide-git-commit-horizontal size-4 shrink-0 translate-y-[3px] text-ink-gray-5" aria-hidden="true" />
        8 Jun 2011 · Sourced WebNotes Framework from Google Code. — Pratik Vyas
      </p>

      <section v-for="y in YEARS" :key="y.year" :data-year="y.year" class="relative mt-16 border-l border-outline-gray-2 pl-6 transition-[opacity,transform] duration-500 [transition-timing-function:cubic-bezier(.23,1,.32,1)] motion-reduce:transition-none sm:pl-8" :class="seen.has(y.year) ? 'opacity-100' : 'translate-y-2 opacity-50 motion-reduce:translate-y-0 motion-reduce:opacity-100'">
        <span class="absolute -left-[5px] top-3 size-2.5 rounded-full border-2 border-outline-gray-4 bg-surface-white" aria-hidden="true" />
        <div class="sticky top-0 z-10 -ml-px flex items-baseline gap-3 bg-surface-white py-2">
          <h2 class="font-mono text-3xl font-semibold tracking-[-0.04em] text-ink-gray-9">{{ y.year }}</h2>
          <span v-for="r in RELEASES[y.year] ?? []" :key="r" class="rounded border border-outline-gray-2 px-1.5 font-mono text-xs text-ink-gray-7">{{ r }}</span>
          <span class="ml-auto flex items-center gap-2 font-mono text-xs text-ink-gray-5">
            <span class="hidden h-1 w-24 overflow-hidden rounded-full bg-surface-gray-2 sm:block" aria-hidden="true"><span class="block h-full rounded-full bg-surface-gray-7 transition-[width] delay-150 duration-700 [transition-timing-function:cubic-bezier(.23,1,.32,1)]" :style="{ width: seen.has(y.year) ? width(y.year) : '0%' }" /></span>
            {{ fmt(COMMITS[y.year]?.count ?? 0) }} commits
          </span>
        </div>
        <p class="mt-2 max-w-[52ch] text-p-base text-ink-gray-6">{{ y.note }}</p>
        <ul class="mt-4 space-y-1.5 font-mono text-xs text-ink-gray-5">
          <li v-for="c in commitsOf(y.year)" :key="c.date + c.msg" class="flex gap-3">
            <span class="w-12 shrink-0 text-ink-gray-4">{{ c.date }}</span>
            <span class="truncate">{{ c.msg }}</span>
          </li>
        </ul>
        <RouterLink :to="`/travel/${y.year}`" class="mt-4 inline-flex items-center gap-1.5 text-sm font-medium text-ink-gray-9 underline decoration-outline-gray-3 underline-offset-4 transition-colors hover:decoration-outline-gray-5">
          Open {{ y.year }} <span class="lucide-arrow-right size-3.5" aria-hidden="true" />
        </RouterLink>
      </section>
    </div>
  </div>
</template>
