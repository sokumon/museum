<script setup lang="ts">
import { onBeforeUnmount, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { Button } from 'frappe-ui'

// The only way out of a room: a quiet arrow in the corner, or Esc.
const props = defineProps<{ to: string; label: string }>()
const router = useRouter()
const onKey = (e: KeyboardEvent) => {
  if (e.key === 'Escape' && !document.querySelector('[role="dialog"]')) router.push(props.to)
}
onMounted(() => window.addEventListener('keydown', onKey))
onBeforeUnmount(() => window.removeEventListener('keydown', onKey))
</script>

<template>
  <Button variant="ghost" icon="lucide-arrow-left" :aria-label="`Back to ${label}`" :tooltip="`Back to ${label} · Esc`"
    :route="to" class="fixed left-3 top-3 z-20 sm:left-5 sm:top-5" />
</template>
