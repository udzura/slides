<script setup>
import udzura from '../assets/udzura.png'
import niao from '../assets/niao.png'
defineProps({ request: String, reply: String, link: String })
</script>
<template>
  <div class="chat"><small>DISCORD · EXAMPLE</small>
    <div class="msg"><img :src="udzura" alt=""><div><b>udzura</b><p>@niao {{ request }}</p><small v-if="link">{{ link }}</small><div><label>👀 1</label></div></div></div>
    <div class="msg" v-click><img :src="niao" alt=""><div><b>Niao</b><p>{{ reply }}</p></div></div>
  </div>
</template>
