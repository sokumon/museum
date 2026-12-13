<script setup lang="ts">
import { onMounted, ref } from 'vue'
import { Button } from 'frappe-ui'

// On a phone, a small word before the tour: the years were built for desks,
// not pockets. Shown once per visit; the museum still works behind it.
const KEY = 'museum:desktop-note'
const show = ref(false)
onMounted(() => {
  show.value = window.matchMedia('(max-width: 767px)').matches && sessionStorage.getItem(KEY) !== 'seen'
})
function dismiss() {
  sessionStorage.setItem(KEY, 'seen')
  show.value = false
}
</script>

<template>
  <Transition enter-from-class="translate-y-2 opacity-0" leave-to-class="translate-y-1 opacity-0"
    enter-active-class="transition-[opacity,transform] duration-300 ease-out motion-reduce:transition-none"
    leave-active-class="transition-[opacity,transform] duration-200 ease-out motion-reduce:transition-none">
    <aside v-if="show" role="note" aria-labelledby="desktop-note-title"
      class="fixed inset-x-4 bottom-[max(1rem,env(safe-area-inset-bottom))] z-50 rounded-[20px] bg-surface-elevation-1 p-4 shadow-xl ring-1 ring-outline-gray-1 md:hidden">
      <div class="flex items-start gap-3">
        <span class="lucide-monitor mt-0.5 size-5 shrink-0 text-ink-gray-6" aria-hidden="true" />
        <div class="min-w-0">
          <p id="desktop-note-title" class="text-base font-semibold text-ink-gray-9">Best on a big screen</p>
          <p class="mt-1 text-pretty text-sm text-ink-gray-6">
            These desks were built for office monitors, years before anyone ran their books on a phone.
            Come back on a laptop for the full tour.
          </p>
        </div>
      </div>
      <Button class="mt-3 w-full" variant="subtle" theme="gray" size="md" label="Look around anyway" @click="dismiss" />
    </aside>
  </Transition>
</template>
