<template>
  <svg class="winter-gust" viewBox="0 0 900 465" preserveAspectRatio="none" aria-hidden="true" focusable="false">
    <g class="wind-lines" fill="none" stroke="white" stroke-width="5" stroke-linecap="round">
      <path pathLength="1" d="M-80 104 Q85 23 180 62 T377 61 Q412 42 397 30 Q381 20 375 37" />
      <path pathLength="1" d="M-40 117 Q69 65 154 76" />
      <path pathLength="1" d="M444 404 Q555 342 666 367 T989 302" />
    </g>
    <g v-for="n in 32" :key="n"
       :transform="'translate(' + ((n * 173) % 1090 - 140) + ' ' + ((n * 89) % 452) + ')'">
      <g class="snow" :style="{ '--lag': -(n % 11) * 0.31 + 's', '--duration': (2 + (n % 5) * 0.24) + 's' }">
        <circle v-if="n % 4" :r="2 + n % 3" fill="white" />
        <path v-else d="M0 -9V9 M-8 -4.5L8 4.5 M-8 4.5L8 -4.5" stroke="white" stroke-width="3" stroke-linecap="round" />
      </g>
    </g>
  </svg>
</template>

<style scoped>
.winter-gust { position: absolute; inset: 0 -43px; width: calc(100% + 86px); height: 100%; pointer-events: none; }
.wind-lines { opacity: .78; }
@media (prefers-reduced-motion: no-preference) {
  .playing .snow { animation: drift var(--duration) var(--lag) linear infinite; }
  .playing .wind-lines path { stroke-dasharray: 1; animation: sweep 3.6s ease-in-out infinite; }
  .playing .wind-lines path:last-child { animation-delay: -.9s; }
}
@keyframes drift {
  0% { transform: translate(-85px, -24px); opacity: 0; }
  18%, 73% { opacity: .95; }
  100% { transform: translate(160px, 34px); opacity: 0; }
}
@keyframes sweep {
  0%, 15% { stroke-dashoffset: 1; }
  45% { stroke-dashoffset: 0; }
  80%, 100% { stroke-dashoffset: -1; }
}
</style>
