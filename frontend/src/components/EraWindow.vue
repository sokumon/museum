<script setup lang="ts">
import { computed } from 'vue'
import EraScreen from './EraScreen.vue'
import { eraOf } from '../lib/eras'
import login2011 from '../assets/login2011.js'

const props = defineProps<{ year: number }>()
const era = computed(() => eraOf(props.year))
</script>

<template>
  <div class="w-full">
    <div class="overflow-hidden rounded-5 border border-outline-gray-2 shadow-xl">
      <!-- Browser chrome, dressed for the era. -->
      <div
        v-if="era.chrome === 'glossy'"
        class="flex items-center gap-2 px-3 py-2"
        style="background:linear-gradient(#e9e9e9,#c4c4c4);border-bottom:1px solid #9a9a9a"
      >
        <span class="flex gap-1.5">
          <span class="size-3 rounded-full" style="background:radial-gradient(circle at 35% 35%,#ff9a8f,#d9382b)" />
          <span class="size-3 rounded-full" style="background:radial-gradient(circle at 35% 35%,#ffd98a,#e0a01b)" />
          <span class="size-3 rounded-full" style="background:radial-gradient(circle at 35% 35%,#b5f08f,#47a325)" />
        </span>
        <span class="ml-2 flex-1 truncate rounded-full px-3 py-0.5 text-[11px]" style="background:#fff;border:1px solid #8d8d8d;color:#333;font-family:Verdana,sans-serif;box-shadow:inset 0 1px 2px rgba(0,0,0,.2)">http://{{ year === 2011 ? 'localhost/index.cgi' : era.url }}</span>
      </div>
      <div
        v-else
        class="flex items-center gap-2 px-3 py-2"
        :style="era.chrome === 'flat' ? 'background:#e8e8e8;border-bottom:1px solid #cfcfcf' : 'background:#f4f4f5;border-bottom:1px solid #e4e4e7'"
      >
        <span class="flex gap-1.5">
          <span class="size-2.5 rounded-full" style="background:#ff5f57" />
          <span class="size-2.5 rounded-full" style="background:#febc2e" />
          <span class="size-2.5 rounded-full" style="background:#28c840" />
        </span>
        <span class="ml-2 flex-1 truncate rounded-md px-3 py-0.5 text-[11px]" style="background:#fff;color:#52525b">{{ era.chrome === 'flat' ? 'http://' : '' }}{{ era.url }}</span>
      </div>
      <div class="h-[300px] sm:h-[330px]">
        <Transition
          mode="out-in"
          enter-from-class="opacity-0 blur-sm scale-[.985]"
          leave-to-class="opacity-0 blur-sm"
          enter-active-class="transition duration-300 ease-out"
          leave-active-class="transition duration-150 ease-in"
        >
          <img v-if="year === 2011" key="real-2011" :src="login2011" alt="The 2011 WebNotes login screen, as the running build serves it" class="h-full w-full object-contain" style="background:#dddddd" />
          <EraScreen v-else :key="era.key" :era="era" :year="year" class="h-full" />
        </Transition>
      </div>
    </div>
  </div>
</template>
