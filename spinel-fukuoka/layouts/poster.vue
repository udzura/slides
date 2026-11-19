<script setup>
import { useNav } from '@slidev/client'
const props = defineProps({
  ink: { type: String, default: 'paper' },
  travel: Boolean,
  burst: String,
  burstAt: Number,
})
const { total } = useNav()
</script>

<template>
  <main class="poster" :class="[props.ink, { playing: $page === $slidev.nav.currentPage }]">
    <header class="mast">
      <span v-if="travel">?????? <b>/</b> FUKUOKA LT</span>
      <span v-else><i class="jewel" aria-hidden="true"></i> SPINEL <b>/</b> FUKUOKA LT</span>
      <span>{{ String($page).padStart(2, '0') }} <b>/</b> {{ total }}</span>
    </header>
    <section class="stage">
      <slot />
      <PopBurst v-if="burst" :spot="burst" :at="burstAt" />
    </section>
  </main>
</template>
