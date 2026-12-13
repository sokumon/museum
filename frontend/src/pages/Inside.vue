<script setup lang="ts">
import { computed, ref, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { useDemoState } from 'sketch:variants'
import EraScreen from '../components/EraScreen.vue'
import DockRuler from '../components/DockRuler.vue'
import YearPlacard from '../components/YearPlacard.vue'
import { deskOf, eraOf } from '../lib/eras'
import { rememberYear } from '../lib/lastYear'
import login2011 from '../assets/login2011.js'

// Standing inside one year's app. Here it is the recreation; on the server it
// is the real period app with the docked ruler injected along the bottom.
// Moving to another year crossfades through a soft blur.
const props = defineProps<{ year: string }>()
const router = useRouter()
const route = useRoute()
// Walking through every year (from the home page) or exploring freely.
const tour = computed(() => 'tour' in route.query)
// The label starts folded: opening it is the visitor's choice, and it stays
// as they left it from year to year. On a walk-through it starts open,
// because it carries the way on.
const label = useDemoState('Label', ['Folded', 'Open', 'Tour'])
const labelOpen = ref(false)
watch(label, (v) => (labelOpen.value = v !== 'Folded' || tour.value), { immediate: true })
const y = computed(() => Number(props.year))
rememberYear(y)
const out = ref<{ year: number; dir: number } | null>(null)
// Demo states for the design: the year switcher closed or open.
const ruler = useDemoState('Year switcher', ['Island', 'Open', 'Sliding to 2017'])

function go(to: number) {
  if (out.value) return
  out.value = { year: y.value, dir: to > y.value ? -1 : 1 }
  router.replace({ path: `/inside/${to}`, query: route.query })
  setTimeout(() => (out.value = null), 420)
}
</script>

<template>
  <div class="fixed inset-0 overflow-hidden" :style="{ background: deskOf(y) }">
    <div :key="y" class="absolute inset-0">
      <img v-if="y === 2011" :src="login2011" alt="The 2011 WebNotes login screen" class="h-full w-full object-contain object-top pt-[8vh]" />
      <EraScreen v-else :era="eraOf(y)" :year="y" class="h-full w-full" />
    </div>

    <!-- The year being left: it shrinks into a print and is thrown off the table. -->
    <div v-if="out" class="pointer-events-none absolute inset-0 z-20 [animation:museum-leave_420ms_cubic-bezier(.23,1,.32,1)_forwards] motion-reduce:hidden"
      :style="{ '--dir': out.dir }">
      <div class="h-full w-full overflow-hidden" :style="{ background: deskOf(out.year) }">
        <img v-if="out.year === 2011" :src="login2011" alt="" class="h-full w-full object-contain object-top pt-[8vh]" />
        <EraScreen v-else :era="eraOf(out.year)" :year="out.year" class="h-full w-full" />
      </div>
    </div>

    <!-- The wall label, bottom left. Until the open island has room beside it,
         it sits above the island instead. -->
    <YearPlacard v-model:open="labelOpen" :year="y" :desk="deskOf(y)" :tour="tour || label === 'Tour'" :key="'p' + y"
      class="absolute bottom-[68px] left-4 z-30 min-[1360px]:bottom-4" @go="go" @end="router.push('/')" />

    <DockRuler :key="ruler" :year="y" :desk="deskOf(y)" :scrub-to="ruler === 'Sliding to 2017' ? 2017 : null" :open="ruler === 'Open'" @go="go" @leave="router.push('/')" />
  </div>
</template>
