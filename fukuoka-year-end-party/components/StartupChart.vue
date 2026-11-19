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
const maximum = Math.max(...Object.values(run.median_ms))
</script>
<template>
  <div class="startup-bars">
    <div v-for="{ name, mode, time } in rows" :key="name" v-click="name === 'Wardite' ? 1 : 0" class="bar-row" :class="{ 'wardite-row': name === 'Wardite' }">
      <div class="bar-label"><span><b>{{ name }}</b> <small>{{ mode }}</small></span><b>{{ Math.round(time) }} ms</b></div>
      <div class="track"><div :style="{ width: (time / maximum * 100) + '%' }"></div></div>
    </div>
  </div>
  <footer class="fine"><a :href="samplesUrl" target="_blank" download="ruby-startup.json">Startup measurements ↗</a> &nbsp; median of {{ run.runs_per_config }} CLI runs · warm filesystem · lower is faster</footer>
</template>
