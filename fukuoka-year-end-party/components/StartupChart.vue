<script setup>
import run from '../data/ruby-startup.json'
import samplesUrl from '../data/ruby-startup.json?url'
const workers = run.selected_workers === 1 ? '1 worker' : `${run.selected_workers} workers`
const rows = [
  ['Wasmtime (Pulley)', 'pulley64 bytecode cached'],
  ['WAMR', 'Interpreter'],
  ['Wasmtime', 'Native code cached'],
  ['Wardite', `Instructions cached + startup snapshot · ${workers}`],
].map(([name, mode]) => ({ name, mode, time: run.median_ms[name] }))
const relativeStartup = (run.median_ms.Wardite / run.median_ms.Wasmtime).toFixed(2)
const maximum = Math.max(...Object.values(run.median_ms))
</script>
<template>
  <div class="startup-bars">
    <div v-for="{ name, mode, time } in rows" :key="name" v-click="name === 'Wardite' ? 1 : 0" class="bar-row" :class="{ 'wardite-row': name === 'Wardite' }">
      <div class="bar-label"><span><b>{{ name }}</b> <small>{{ mode }}</small></span>
        <span v-if="name === 'Wardite'" class="ratio-bubble">{{ relativeStartup }}× Wasmtime’s native startup time</span>
        <b>{{ Math.round(time) }} ms</b>
      </div>
      <div class="track"><div :style="{ width: (time / maximum * 100) + '%' }"></div></div>
    </div>
  </div>
  <footer class="fine"><a :href="samplesUrl" target="_blank" download="ruby-startup.json">Startup measurements ↗</a> &nbsp; median of {{ run.runs_per_config }} CLI runs · warm filesystem · lower is faster</footer>
</template>

<style scoped>
.ratio-bubble {
  margin-left: auto; padding: 4px 9px; border: 2px solid var(--navy); border-radius: 12px 12px 2px 12px;
  color: var(--navy); background: var(--yellow); box-shadow: 2px 2px var(--navy);
  font: 700 15px/1.1 var(--body); white-space: nowrap;
}
@media (prefers-reduced-motion: no-preference) {
  .playing .wardite-row:not(.slidev-vclick-hidden) .ratio-bubble {
    animation: ratio-pop .45s var(--bar-growth-time) cubic-bezier(.2,.9,.3,1.2) both;
  }
}
@keyframes ratio-pop {
  from { opacity: 0; transform: translateY(6px) scale(.8); }
  to { opacity: 1; transform: none; }
}
</style>
