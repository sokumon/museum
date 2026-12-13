<script setup lang="ts">
import Back from '../components/Back.vue'
import { COMPANY, CAPACITY } from '../data'

const rules = [
  { title: 'One exhibit per year', body: 'Each year shows the last stable release of Frappe and ERPNext from that year. 2011 is the first commit, from 8 June 2011.' },
  { title: 'The stack is the exhibit', body: 'Every year runs on the stack it ran on: Apache and CGI in 2011, Celery in 2014, one runner process in 2026. Where a piece of that stack can no longer be found, a small faithful replica stands in, and the year says so.' },
  { title: `${COMPANY} is in every year`, body: 'A small clock shop with the same customers, items and first invoice in every exhibit, so you can watch one invoice change shape over fifteen years.' },
  { title: 'Years sleep when no one is visiting', body: `A year wakes when its first visitor arrives and sleeps when its last one leaves. Up to ${CAPACITY} can be awake at once.` },
  { title: 'Nothing you do is permanent', body: 'Log in as Administrator with the password admin. Every year goes back to its clean state each time it wakes, and every night.' },
]
</script>

<template>
  <Back to="/" label="the museum" />
  <div class="mx-auto w-full max-w-[760px] px-5 pt-20 pb-20 sm:px-10">
    <h1 class="text-[34px] font-semibold leading-[1.1] tracking-[-0.025em] text-ink-gray-9 sm:text-[52px]">How the museum works.</h1>
    <dl class="mt-12 border-t border-outline-gray-1">
      <div v-for="r in rules" :key="r.title" class="grid gap-x-10 gap-y-1 border-b border-outline-gray-1 py-6 sm:grid-cols-[14rem_minmax(0,1fr)]">
        <dt class="text-base-semibold text-ink-gray-9">{{ r.title }}</dt>
        <dd class="text-p-base text-ink-gray-6">{{ r.body }}</dd>
      </div>
    </dl>
  </div>
</template>
