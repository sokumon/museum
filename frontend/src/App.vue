<script setup lang="ts">
import { RouterView } from 'vue-router'
import { ref } from 'vue'
import DesktopNote from './components/DesktopNote.vue'

// On a phone, the big-screen note covers the museum until it is dismissed.
const noteOpen = ref(false)

// Keyframes for the ticker and the warp. A prototype ships no CSS files,
// so they are added once here.
if (typeof document !== 'undefined' && !document.getElementById('museum-keyframes')) {
  const el = document.createElement('style')
  el.id = 'museum-keyframes'
  el.textContent = `
@keyframes museum-ticker { from { transform: translateX(0) } to { transform: translateX(-50%) } }
@keyframes museum-warp { 0% { transform: var(--from); opacity: 0 } 20% { opacity: 1 } 75% { opacity: 1 } 100% { transform: var(--to); opacity: 0 } }
@keyframes museum-pulse { 0%,100% { opacity: .45 } 50% { opacity: 1 } }
@keyframes museum-digit { from { transform: translateY(-35%); opacity: .35; filter: blur(2px) } to { transform: none; opacity: 1; filter: blur(0) } }
@keyframes museum-digit-next { from { transform: translateY(28%); opacity: .4; filter: blur(1.5px) } to { transform: none; opacity: 1; filter: blur(0) } }
@keyframes museum-digit-prev { from { transform: translateY(-28%); opacity: .4; filter: blur(1.5px) } to { transform: none; opacity: 1; filter: blur(0) } }
@keyframes museum-reveal { from { clip-path: inset(0 100% 0 0) } to { clip-path: inset(0 0 0 0) } }
@keyframes museum-fling { from { transform: rotate(var(--r0)) } to { transform: translate(var(--fx), var(--fy)) rotate(var(--fr)) } }
@keyframes museum-drop { from { transform: translateY(-14px) rotate(-3deg) scale(1.04); opacity: 0 } to { transform: none; opacity: 1 } }
@keyframes museum-toss { 0% { transform: none } 35% { transform: scale(.62) rotate(calc(var(--dir) * 4deg)) } 100% { transform: translateX(calc(var(--dir) * 120vw)) translateY(-6vh) scale(.62) rotate(calc(var(--dir) * 18deg)) } }
@keyframes museum-walk-in { from { transform: translateX(calc(var(--d) * 100%)) } to { transform: none } }
@keyframes museum-walk-out { from { transform: none } to { transform: translateX(calc(var(--d) * -100%)); filter: brightness(.85) } }
@keyframes museum-label { from { opacity: 0; transform: scale(.96) translateY(-4px) } to { opacity: 1; transform: none } }
@keyframes museum-sign { 0% { opacity: 0; transform: translate(-50%, 8px) } 15%, 75% { opacity: 1; transform: translate(-50%, 0) } 100% { opacity: 0; transform: translate(-50%, -6px) } }
@keyframes museum-stop { from { opacity: 0; transform: translate(-50%, -50%) scale(.6) } to { opacity: 1; transform: translate(-50%, -50%) scale(1) } }
@keyframes museum-ping { from { opacity: .7; transform: scale(1) } to { opacity: 0; transform: scale(2.2) } }
@keyframes museum-leave { from { opacity: 1; filter: blur(0) } to { opacity: 0; filter: blur(6px) } }
@keyframes museum-rise { from { opacity: 0; transform: translateY(10px) } to { opacity: 1; transform: none } }
`
  document.head.appendChild(el)
}
</script>

<template>
  <!-- No toolbar: the lobby is the home, and every other page has breadcrumbs back. -->
  <div class="flex min-h-screen w-full flex-col bg-surface-base text-ink-gray-9">
    <div class="contents" :inert="noteOpen">
      <RouterView />
    </div>
    <DesktopNote v-model:open="noteOpen" />
  </div>
</template>
