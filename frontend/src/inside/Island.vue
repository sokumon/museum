<script setup lang="ts">
import { ref } from 'vue'
import DockRuler from '../components/DockRuler.vue'
import YearPlacard from '../components/YearPlacard.vue'
import { deskOf } from '../lib/eras'
import { rememberYear } from '../lib/lastYear'
import { TOUR_KEY } from '../lib/links'

// The real inside screen: the period app is the page itself, and this is the
// museum's layer over it. Moving to another year is a plain navigation; when
// the curator exists, nginx sends a sleeping year to /travel/<year>.
const props = defineProps<{ year: number }>()
rememberYear(ref(props.year))

// A walk through all the years starts from the home page and lasts the session.
const tour = sessionStorage.getItem(TOUR_KEY) === '1'
// The label starts folded unless the walk-through needs it to lead the way.
const labelOpen = ref(tour)

const go = (to: number) => location.assign(`/${to}/`)
function leave() {
  sessionStorage.removeItem(TOUR_KEY)
  location.assign('/')
}
</script>

<template>
  <div class="pointer-events-none fixed inset-0">
    <YearPlacard v-model:open="labelOpen" :year="year" :desk="deskOf(year)" :tour="tour"
      class="absolute bottom-[68px] left-4 min-[1360px]:bottom-4" @go="go" @end="leave" />
    <DockRuler :year="year" :desk="deskOf(year)" @go="go" @leave="leave" />
  </div>
</template>
