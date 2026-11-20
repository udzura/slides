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
        <span v-if="name === 'Wardite'" class="ratio-bubble"><strong>{{ relativeStartup }}×</strong> <span>Wasmtime’s native<br>startup time</span></span>
        <b>{{ Math.round(time) }} ms</b>
      </div>
      <div class="track"><div :style="{ width: (time / maximum * 100) + '%' }"></div></div>
    </div>
  </div>
  <footer class="fine"><a :href="samplesUrl" target="_blank" download="ruby-startup.json">Startup measurements ↗</a> &nbsp; median of {{ run.runs_per_config }} CLI runs · warm filesystem · lower is faster</footer>
</template>

<style scoped>
.wardite-row { position: relative; }
.ratio-bubble {
  position: absolute; z-index: 1; right: 78px; top: 0;
  display: inline-flex; gap: 10px; align-items: center; padding: 5px 12px;
  border: 3px solid var(--navy); border-radius: 16px 16px 3px 16px;
  color: var(--navy); background: var(--yellow); box-shadow: 3px 3px var(--navy);
  font: 700 16px/1.05 var(--body); white-space: nowrap;
}
.ratio-bubble strong { font: 800 40px/1 var(--display); }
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
