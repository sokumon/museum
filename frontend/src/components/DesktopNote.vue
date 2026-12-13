<script setup lang="ts">
import { nextTick, onMounted, ref } from 'vue'
import { Button } from 'frappe-ui'

// On a phone, a small word before the tour: the years were built for desks,
// not pockets. It takes the whole screen once per visit; the museum still
// works behind it.
const KEY = 'museum:desktop-note'
// The page behind is inert while it shows (App.vue).
const show = defineModel<boolean>('open', { default: false })
const button = ref<{ $el: HTMLElement }>()
onMounted(() => {
  show.value = window.matchMedia('(max-width: 767px)').matches && sessionStorage.getItem(KEY) !== 'seen'
  if (show.value) nextTick(() => button.value?.$el.focus())
})
function dismiss() {
  sessionStorage.setItem(KEY, 'seen')
  show.value = false
}
</script>

<template>
  <Transition enter-from-class="opacity-0" leave-to-class="opacity-0"
    enter-active-class="transition-opacity duration-300 ease-out motion-reduce:transition-none"
    leave-active-class="transition-opacity duration-200 ease-out motion-reduce:transition-none">
    <!-- On a phone it takes the whole screen; the museum waits behind it. -->
    <section v-if="show" role="dialog" aria-modal="true" aria-labelledby="desktop-note-title"
      class="fixed inset-0 z-50 flex flex-col bg-surface-base px-6 pb-[max(1.5rem,env(safe-area-inset-bottom))] pt-[max(1.5rem,env(safe-area-inset-top))] md:hidden">
      <div class="flex flex-1 flex-col justify-center">
        <span class="lucide-monitor size-8 text-ink-gray-5" aria-hidden="true" />
        <h1 id="desktop-note-title" class="mt-6 text-balance text-[34px] font-semibold leading-[1.1] tracking-[-0.025em] text-ink-gray-9">Best on a big screen</h1>
        <p class="mt-4 max-w-[36ch] text-pretty text-base leading-relaxed text-ink-gray-6">
          These desks were built for office monitors, years before anyone ran their books on a phone.
          Come back on a laptop for the full tour.
        </p>
      </div>
      <Button ref="button" class="w-full" variant="subtle" theme="gray" size="lg" label="Look around anyway" @click="dismiss" />
    </section>
  </Transition>
</template>
