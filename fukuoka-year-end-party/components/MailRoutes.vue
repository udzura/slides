<script setup>
defineProps({ nodes: Array, arrows: Array })
</script>
<template>
  <div class="route">
    <template v-for="(node, i) in nodes" :key="i">
      <div v-if="i" class="arrow"><small>{{ arrows[i-1] }}</small><span class="flow-arrow">→</span></div>
      <b :class="{ box: node.includes('SQLite') }"><small v-if="node.includes('|')">{{ node.split('|')[0] }}</small>{{ node.split('|').at(-1) }}</b>
    </template>
  </div>
</template>
