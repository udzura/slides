<script setup>
import { useNav } from '@slidev/client'
defineProps({ ink: String, chrome: { type: Boolean, default: true } })
const { total } = useNav()
</script>
<template>
  <main class="poster" :class="ink">
    <header v-if="chrome"><span>NIAO-DISCO　/　FUKUOKA LT</span><span>{{ $page }} / {{ total }}</span></header>
    <section><slot /></section>
  </main>
</template>
