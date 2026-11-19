<script setup>
import coast from '../assets/coast-pop.webp'
import sun from '../assets/miyazaki-sun.webp'
defineProps({ travel: Boolean })
</script>
<template>
  <figure class="coast-card">
    <img :src="travel ? sun : coast" :alt="travel ? 'Sun and surf on the Miyazaki coast.' : 'A ruby sun over the Miyazaki coast.'">
    <figcaption>MIYAZAKI <span>KYUSHU, JAPAN</span></figcaption>
  </figure>
</template>
