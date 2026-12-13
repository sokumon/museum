<script setup lang="ts">
// A year that flips in when it changes. The same motion as the home page.
defineProps<{ year: number }>()
</script>

<template>
  <span class="inline-block font-mono font-semibold tracking-[-0.04em]">
    <span :key="year" class="inline-block [animation:museum-digit_220ms_cubic-bezier(.23,1,.32,1)_both] motion-reduce:[animation:none]">{{ year }}</span>
  </span>
</template>
