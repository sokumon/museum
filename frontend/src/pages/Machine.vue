<script setup lang="ts">
import { computed, ref } from 'vue'
import { useRouter } from 'vue-router'
import { Button } from 'frappe-ui'
import Back from '../components/Back.vue'
import YearRuler from '../components/YearRuler.vue'
import YearFlip from '../components/YearFlip.vue'
import { byYear, FIRST } from '../data'
import { eraOf } from '../lib/eras'

const router = useRouter()
const year = ref(FIRST)
const exhibit = computed(() => byYear(year.value))
const go = () => router.push(`/travel/${year.value}`)
</script>

<template>
  <Back to="/" label="the museum" />
  <div class="flex flex-1 flex-col justify-center px-5 py-20 sm:px-10">
    <div class="mx-auto w-full max-w-[760px]">
      <h1 class="text-[34px] font-semibold leading-[1.1] tracking-[-0.025em] text-ink-gray-9 sm:text-[64px]">
        Take me to <YearFlip :year="year" />.
      </h1>
      <p class="mt-5 truncate font-mono text-sm text-ink-gray-5">{{ eraOf(year).name }} · frappe {{ exhibit.frappe }} · erpnext {{ exhibit.erpnext }}</p>

      <div class="mt-12">
        <YearRuler v-model="year" />
      </div>

      <p class="mt-12 min-h-[3.5em] max-w-[52ch] text-p-lg text-ink-gray-6">{{ exhibit.note }}</p>
      <div class="mt-6 flex flex-wrap items-center gap-2">
        <Button variant="solid" theme="gray" size="lg" :label="`Travel to ${year}`" icon-right="lucide-arrow-right"
          class="transition-transform duration-150 ease-out active:scale-[0.97]" @click="go" />
        <Button variant="ghost" size="lg" label="Under the hood" :route="`/stack/${year}`" />
      </div>
    </div>
  </div>
</template>
