<script setup>
import { computed } from 'vue'
const props = defineProps({ optimized: Boolean })
// November 4 full engine comparison, inline_mix, whole-process mean in ms.
const results = [
  { name: 'CRuby', build: 'Original VM', ms: 1039.26 },
  { name: 'Spinel', build: 'Original VM', ms: 341.02 },
  { name: 'Spinel', build: 'Optimized VM', ms: 12.95 },
]
const rows = computed(() => results.slice(0, props.optimized ? 3 : 2))
const speedup = computed(() => (results[0].ms / rows.value.at(-1).ms).toFixed(props.optimized ? 1 : 2))
</script>
<template>
  <div class="mix">
    <div class="metric"><strong>{{ speedup }}<small>×</small></strong><span>FASTER THAN THE ORIGINAL ON CRUBY</span></div>
    <div class="bars">
      <div v-for="row in rows" :key="row.name + row.build" class="bar-row">
        <div class="bar-label"><span>{{ row.build }} / <b>{{ row.name }}</b></span><b>{{ row.ms.toLocaleString('en-US', { minimumFractionDigits: 2 }) }} ms</b></div>
        <div class="track"><div :style="{ width: (row.ms / results[0].ms * 100) + '%' }"></div></div>
      </div>
    </div>
  </div>
  <footer class="fine"><a href="https://github.com/udzura/wardite/blob/9d8d8c42c610f1a2a165457fdabd4c06d046126f/benchmark/README.md#full-engine-comparison-2026-11-04" target="_blank">Wardite / inline_mix ↗</a> &nbsp; 100,000 rounds · whole-process mean of 5 runs · lower is faster</footer>
</template>
