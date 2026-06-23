<script setup>
import { computed } from 'vue'
import * as lucide from 'lucide-vue-next'

const props = defineProps({
  name: { type: String, required: true },
  size: { type: [Number, String], default: 18 },
})
const cmp = computed(() => lucide[props.name] || lucide.Square)
</script>

<template>
  <component :is="cmp" :size="Number(size)" :stroke-width="1.75" />
</template>
