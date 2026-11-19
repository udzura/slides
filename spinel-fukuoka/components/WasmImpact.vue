<script setup>
import logo from '../assets/wasm-logo.png'
</script>

<template>
  <div class="runway">
    <div class="module"><img :src="logo" alt="WebAssembly"><code>program.wasm</code></div>
    <div class="engine"><i aria-hidden="true"></i><strong>Wardite</strong></div>
    <b class="answer">42</b>
  </div>
</template>

<style scoped>
.runway {
  position: relative; margin-top: 26px; height: 172px;
  display: flex; align-items: center; justify-content: space-between; padding: 0 28px;
  border-block: 3px solid var(--navy);
}
.runway::before { content: ''; position: absolute; inset: 50% 45px auto; border-top: 4px dashed #9184bf; }
.module { position: relative; z-index: 2; text-align: center; }
.module img { display: block; width: 104px; height: 104px; margin: 0 auto 5px; box-shadow: 4px 4px var(--navy); }
.module code { background: var(--paper); font: 17px var(--mono); }
.engine { position: absolute; left: 50%; transform: translateX(-50%); }
.engine strong, .answer { display: block; position: relative; border: 3px solid var(--navy); box-shadow: 5px 6px var(--navy); }
.engine strong { background: var(--blue); color: white; border-radius: 16px; padding: 10px 25px; font: 800 56px/1.1 var(--display); }
.engine i { position: absolute; inset: -40px -35px; background: #ffba18; opacity: 0;
  clip-path: polygon(0 45%,24% 36%,13% 5%,41% 27%,53% 0,60% 25%,89% 4%,79% 36%,100% 40%,81% 56%,98% 89%,68% 74%,56% 100%,46% 75%,14% 96%,21% 63%); }
.answer { background: var(--yellow); padding: 0 19px; border-radius: 50%; font: 800 75px/1.15 var(--display); }
@media (prefers-reduced-motion: no-preference) {
  .playing .module img { animation: ram 2.6s both; }
  .playing .engine strong { animation: jolt .6s 1.52s both; }
  .playing .engine i { animation: impact .55s 1.52s both; }
  .playing .answer { animation: eject .7s 1.62s both; }
}
@keyframes ram {
  0%, 30% { transform: none; }
  40% { transform: translateX(-14px) rotate(-10deg); }
  59% { transform: translateX(239px) rotate(13deg) scale(1.12); }
  74% { transform: translate(148px,-20px) rotate(-12deg); }
  100% { transform: none; }
}
@keyframes jolt {
  25% { transform: translateX(28px) rotate(8deg); background: var(--red); }
  60% { transform: translateX(-7px) rotate(-3deg); }
}
@keyframes impact {
  0% { transform: scale(.45); opacity: 0; }
  25%, 65% { transform: scale(1.12); opacity: 1; }
  100% { transform: scale(1.28); opacity: 0; }
}
@keyframes eject {
  0% { transform: translateX(-285px) scale(.25); opacity: 0; }
  18% { opacity: 1; }
  70% { transform: translate(7px,-14px) scale(1.12) rotate(8deg); }
  100% { transform: none; }
}
</style>
