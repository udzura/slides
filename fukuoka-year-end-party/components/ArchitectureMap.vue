<script setup>
import rssIcon from '../assets/rss.svg'
import discordIcon from '../assets/discord.svg'
</script>

<template>
  <svg class="architecture-map" viewBox="50 55 1140 1100" role="img" aria-label="RSS and Discord are outside the My Mac boundary. RSS reaches the Outbox through the Feed Fetcher. Discord reaches the Inbox through the Discord Event Listener. Both boxes lead to the Notifier. GPT-5.5 Terra replies to Discord.">
    <defs>
      <marker id="niao-map-tip" viewBox="0 0 14 14" refX="11" refY="7" markerWidth="3.7" markerHeight="3.7" orient="auto">
        <path d="M1 1 12 7 1 13Z" fill="#241642"/>
      </marker>
      <path id="niao-map-cloud" d="M-94 44C-119 45-126 24-121 9C-141-15-129-41-109-48C-103-71-82-80-61-73C-41-97-7-99 14-76C36-91 71-82 80-54C118-45 133-15 115 12C126 36 112 55 87 57C68 80 39 85 14 76C-21 98-69 90-94 44Z"/>
      <rect id="niao-map-store" x="-77" y="-66" width="154" height="132" rx="22"/>
    </defs>
    <rect x="68" y="323" width="1100" height="810" rx="28" fill="#fffaf1" stroke="#241642" stroke-width="6"/>
    <g class="mac-label">
      <rect x="98" y="295" width="142" height="55" rx="16" fill="#66e9d8" stroke="#241642" stroke-width="5"/>
      <text x="169" y="335" text-anchor="middle">My Mac</text>
    </g>
    <rect x="565" y="430" width="462" height="346" rx="9" fill="#dcd6ff" stroke="#4535b2" stroke-width="5" stroke-dasharray="16 10"/>
    <g class="edges">
      <path d="M258 274V453"/>
      <path d="M258 638V855"/>
      <path d="M739 274V331Q739 363 709 363H636Q604 363 604 395V453"/>
      <path d="M604 638V711Q604 748 571 748H554Q527 748 527 777V855"/>
      <path d="M620 939H705"/>
      <path d="M258 1020V1073Q258 1103 290 1103H843Q873 1103 873 1071V1038"/>
      <path d="M873 856V837Q873 805 904 805H1016Q1046 805 1046 771V749"/>
      <path d="M1046 550V442Q1046 411 1016 411H865Q835 411 835 381V275"/>
    </g>
    <g class="cards">
      <use href="#niao-map-cloud" transform="translate(258 171) scale(.94)" fill="#ffda37"/>
      <path d="M605 257 660 105H930L986 257Z" fill="#ad9fff"/>
      <rect x="105" y="469" width="307" height="154" rx="22" fill="#fffaf1"/>
      <rect x="451" y="469" width="306" height="154" rx="22" fill="#fffaf1"/>
      <use href="#niao-map-cloud" transform="translate(748 720) scale(.82 .62)" fill="#fffaf1"/>
      <ellipse cx="1046" cy="652" rx="96" ry="86" fill="#ff80b9"/>
      <use href="#niao-map-store" transform="translate(258 941)" fill="#ffda37"/>
      <use href="#niao-map-store" transform="translate(527 941)" fill="#ffda37"/>
      <rect x="720" y="873" width="307" height="154" rx="22" fill="#fffaf1"/>
    </g>
    <image :href="rssIcon" x="232" y="116" width="52" height="52"/>
    <image :href="discordIcon" x="758" y="124" width="76" height="58"/>
    <g class="labels">
      <text x="258" y="216">RSS</text><text x="796" y="232">Discord</text>
      <text x="258" y="538">Feed<tspan x="258" dy="47">Fetcher</tspan></text>
      <text x="604" y="538">Discord<tspan x="604" dy="47">Event Listener</tspan></text>
      <text x="850" y="595" class="session">Codex<tspan x="850" dy="39">Session</tspan></text>
      <text x="748" y="732">Context…</text>
      <text x="1046" y="644">GPT-5.5<tspan x="1046" dy="45">Terra</tspan></text>
      <text x="258" y="961">Outbox</text><text x="527" y="961">Inbox</text><text x="873" y="964">Notifier</text>
    </g>
  </svg>
</template>

<style scoped>
.architecture-map { height:96%; max-height:526px; max-width:98%; width:auto; overflow:visible }
.edges { fill:none; stroke:var(--navy); stroke-width:7; stroke-linecap:round; marker-end:url(#niao-map-tip) }
.cards { stroke:var(--navy); stroke-width:6; stroke-linejoin:round; filter:drop-shadow(6px 8px 0 var(--navy)) }
.mac-label text { fill:var(--navy); font:800 40px var(--display) }
.labels { fill:var(--navy); font:800 47px var(--display); text-anchor:middle }
.session { fill:var(--blue); font-size:39px }
</style>
