<script setup>
import { useNav, useSlideContext } from '@slidev/client'

defineProps({ spot: String, at: { type: Number, default: 0 } })
const { currentPage } = useNav()
const { $page, $clicks, $renderContext } = useSlideContext()
</script>

<template>
  <div v-if="currentPage === $page && $clicks >= at && ['slide', 'presenter'].includes($renderContext)"
       class="pop-burst" :class="spot" aria-hidden="true">
    <span v-for="n in 8" :key="n" class="ray" :style="{ '--turn': (n * 45 - 12) + 'deg' }">
      <i class="spark"></i><i v-if="n % 2" class="puff"></i>
    </span>
  </div>
</template>

<style scoped>
.pop-burst { position: absolute; z-index: 3; pointer-events: none; --reach: 115px; --ink: #4932a8; }
.cover-pop { left: 59%; top: 27%; }
.ticket-pop { left: 43%; top: 64%; --reach: 93px; }
.gem-pop { left: 89%; top: 21%; }
.result-pop { left: 16%; top: 43%; --reach: 137px; }
.version-pop { left: 18%; top: 71%; }
.startup-pop { right: 6%; top: 81%; --reach: 79px; }
.chant-pop { left: 81%; top: 44%; --reach: 152px; }
.ray { position: absolute; transform: rotate(var(--turn)); }
.spark, .puff { position: absolute; top: 0; left: 0; opacity: 0; }
.spark {
  width: 24px; height: 24px; background: #ffdc35;
  clip-path: polygon(50% 0%,62% 32%,98% 36%,72% 60%,81% 96%,50% 77%,18% 96%,27% 60%,1% 36%,37% 32%);
}
.ray:nth-child(even) .spark { background: #fd68ac; width: 12px; height: 28px; border-radius: 55%; clip-path: none; }
.ray:nth-child(3n) .spark { background: #59ecdb; }
.puff {
  width: 46px; height: 23px; border-radius: 60% 65% 40% 40%;
  background: #fff; box-shadow: inset 0 -5px #e5caff, 0 2px var(--ink);
}
.puff::before { content: ''; position: absolute; left: 14px; top: -8px; width: 23px; height: 20px; border-radius: 50%; background: white; }
@media (prefers-reduced-motion: no-preference) {
  .spark { animation: sprinkle .68s .13s ease-out both; }
  .puff { animation: smoke-pop .49s cubic-bezier(.18,.7,.32,1) both; }
}
@keyframes smoke-pop {
  0% { opacity: 0; transform: translateY(-8px) scale(.15); }
  24% { opacity: 1; }
  65% { opacity: 1; transform: translateY(calc(var(--reach) * -.62)) scale(1.05); }
  100% { opacity: 0; transform: translateY(calc(var(--reach) * -.93)) scale(.55); }
}
@keyframes sprinkle {
  0% { opacity: 0; transform: translateY(-12px) scale(.25); }
  20% { opacity: 1; }
  63% { opacity: 1; }
  100% { opacity: 0; transform: translateY(calc(-1 * var(--reach))) rotate(48deg) scale(.65); }
}
</style>
