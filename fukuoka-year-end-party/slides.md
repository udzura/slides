---
theme: default
title: Road (Load) to Miyazaki
author: Uchio Kondo (@udzura)
info: A five-minute trip from Fukuoka to Miyazaki.
layout: poster
ink: blue
travel: true
burst: cover-pop
defaults:
  layout: poster
transition: slide-left
routerMode: hash
colorSchema: light
aspectRatio: 16/9
canvasWidth: 980
fonts:
  provider: none
drawings:
  enabled: false
presenter: true
record: false
mdc: true
favicon: 'data:image/svg+xml,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 50 50"><circle cx="25" cy="25" r="21" fill="gold" stroke="navy" stroke-width="3"/></svg>'
---

<div class="cover-copy">
<h1>Road <em>(Load)</em><br>to Miyazaki</h1>
<p>Fukuoka → Miyazaki</p>
<div class="byline">@udzura <a href="https://moneyforward.connpass.com/event/411467/" target="_blank">Fukuoka Tech LT Year-End Party 2026</a></div>
</div>
<CoastCard travel />

<!--
0:00–0:03
Hi, Fukuoka!
-->

---
ink: yellow
travel: true
---

<script setup>
import portrait from './assets/udzura.png'
</script>

<div class="speaker-intro">
<img :src="portrait" alt="udzura at a lectern">
<div><h1>I’m udzura.</h1><p>I work at SmartHR.</p></div>
</div>

<!--
0:03–0:08
I’m udzura. I work at SmartHR.
-->

---
ink: blue
travel: true
---

<WinterGust />
<div class="ask"><h1>It’s <em>chilly</em> in Fukuoka,<br>isn’t it?</h1></div>

<!--
0:08–0:15
It’s chilly in Fukuoka, isn’t it? Where would you go for a little warmth?
-->

---
ink: yellow
travel: true
burst: ticket-pop
burstAt: 1
---

<div class="ticket">
<div class="ticket-main">
<div class="overline">NEXT STOP</div>
<h1>Miyazaki.</h1>
<p>Ever been?</p>
<div class="ticket-reveal" v-click><strong>RubyKaigi 2027</strong><span>An international Ruby conference</span></div>
</div>
<div class="ticket-stub"><span>APRIL</span><strong>14<br>–16</strong><span>2027</span></div>
</div>

<!--
0:15–0:35
Anyone here been to Miyazaki? Would you go back? I’ve got some dates for you. [Click.] RubyKaigi, the international Ruby conference, is coming to town on April fourteenth through sixteenth.
-->

---
ink: red
---

<div class="ask">
<p>Show of hands.</p>
<h1>Who writes <em>Ruby?</em><br>Who uses <em>Rails?</em></h1>
</div>

<!--
0:35–0:49
Show of hands. Who writes Ruby? Who’s used Rails, the web framework? If you’ve never touched either, this next question is for you too.
-->

---
ink: paper
transition: fade
---

<div class="news">
<div class="news-mast">The Internet</div>
<div class="news-rule">OPINION <span>THE COMMENT SECTION</span></div>
<h1>“Ruby is <span class="dead">dead</span>.”</h1>
<p>Anyone heard that one?</p>
</div>

<!--
0:49–1:01
Ever seen this headline? “Ruby is dead.” Imagine opening the paper one morning and finding your own obituary.
-->

---
ink: yellow
---

<div class="meme-copy"><h1>That’s<br><em>news</em><br>to me.</h1><p>Ruby, reading its own obituary</p></div>
<script setup>
import obituary from './assets/obituary.webp'
</script>

<img class="meme-art" :src="obituary" alt="A very much alive ruby reads its own obituary over coffee.">

<!--
1:01–1:12
That’s news to me! Ruby is very much alive. And lately, some Ruby programs have been getting a whole lot faster.
-->

---
ink: paper
---

<h1 class="section-title compile-title">Compilation can make Ruby faster.</h1>
<div class="lanes">
<div><span class="mono">JUST IN TIME</span><h2>While it runs.</h2><p>Ruby’s YJIT and ZJIT compile code during execution.</p></div>
<div><span class="mono">AHEAD OF TIME</span><h2>Before it runs.</h2><p>Spinel builds a native executable you can run later.</p></div>
</div>

<!--
1:12–1:33
Ruby has two just-in-time compilers, YJIT and ZJIT. A JIT translates code while the program runs. What if you could do the translation ahead of time and hand someone an executable?
-->

---
ink: blue
burst: gem-pop
---

<div class="spinel-head"><div><h1>Spinel.</h1><p>Matz’s AI-assisted Ruby compiler</p></div><div class="big-gem" aria-hidden="true"></div></div>
<div class="console compact"><div><span>$</span> spinel hello.rb</div><div><span>$</span> ./hello</div><div class="output">Hello, Fukuoka!</div></div>
<div class="fine"><a href="https://github.com/matz/spinel" target="_blank">github.com/matz/spinel ↗</a></div>

<!--
1:33–1:57
That’s Spinel. Matz, the creator of Ruby, develops it with help from AI. Spinel works out types, generates C, and calls a C compiler. My Ruby file just prints a greeting. Compile it once, and the executable says hello to Fukuoka.
-->

---
ink: paper
---

<div class="wardite-head"><div class="overline">MY TEST CASE</div><h1>Wardite.</h1><p>I wrote a WebAssembly runtime in Ruby.</p></div>
<WasmImpact />

<!--
1:57–2:17
My test case is Wardite. It runs WebAssembly, or Wasm for short. Give it a file full of Wasm instructions and it executes them. Here the program returns forty-two. I wrote the runtime entirely in Ruby.
-->

---
ink: paper
---

<h1 class="chart-title">First, just compile it.</h1>
<MixChart />

<!--
2:17–2:39
This Wasm program mixes integers a hundred thousand times. On regular Ruby, my original runtime took just over a second. Same runtime, same input, compiled with Spinel: a third of a second. Three times faster. Could I go further?
-->

---
ink: blue
---

<h1 class="section-title">I rewrote the inner loop.</h1>
<div class="instruction-strip"><code>get a</code><code>get b</code><code>add</code></div>
<div class="fold"><span aria-hidden="true">↓</span><strong>add a, b</strong></div>
<p class="loop-caption">Wardite figures out where the values live ahead of time.<br><b>I still wrote the whole thing in Ruby.</b></p>

<!--
2:39–3:01
Take adding two numbers. The old engine pushed each value onto a stack, then popped them to add. In the new engine, I worked out where the values live before the loop starts. The add reads them directly. I wrote those changes in Ruby.
-->

---
ink: yellow
burst: result-pop
---

<h1 class="chart-title">Same benchmark. New engine.</h1>
<MixChart optimized />

<!--
3:01–3:20
Remember that full second? Now it’s thirteen milliseconds. Eighty times faster than where I started. That’s Spinel and the engine changes together. Same numbers in, same answer out.
-->

---
ink: navy
burst: version-pop
burstAt: 1
---

<h1 class="section-title">Ruby can load Ruby.</h1>
<p class="subhead">What if the Wasm file contains Ruby itself?</p>
<div class="console demo"><div><span>$</span> wardite -- ruby.wasm --disable-gems \</div><div>&nbsp;&nbsp;&nbsp; -e <i>'puts RUBY_VERSION'</i></div><div class="output version-output" v-click>4.0.10</div></div>

<!--
3:20–3:39
The Ruby interpreter itself comes as a Wasm file. So here’s my Ruby program running another Ruby. What version is it? [Click.] Four point zero point ten. That little number made my day.
-->

---
ink: paper
burst: startup-pop
burstAt: 1
---

<h1 class="chart-title">How fast does Ruby start?</h1>
<p class="subhead">Start Ruby 4.0.10, print its version, exit.</p>
<StartupChart />

<!--
3:39–4:16
I timed the whole command: start Ruby, print its version, exit. Wasmtime’s Pulley interpreter took 513 milliseconds. WAMR took 472. Wasmtime running native code took 161. Both Wasmtime runs used a cached module. And my Ruby runtime? [Click.] Wardite took 211 with one worker. It restores cached instructions and a startup snapshot. These are warm launches. The first run has to build those caches.
-->

---
ink: red
burst: chant-pop
burstAt: 1
clicks: 1
---

<div class="cheer-star" aria-hidden="true"></div>
<div class="chorus"><p>I’ll say it first. Then it’s your turn!</p><h1>Ruby is as<br><em :class="{ rhyming: $clicks >= 1 }">fa<span>st</span> as Ru<span>st</span>!</em></h1><div class="qualifier">* On that one warm-start benchmark. Almost.</div></div>
<button v-if="$clicks === 0 && $renderContext === 'slide'" class="chant-trigger" aria-label="Highlight the two st endings" @click.stop="$slidev.nav.next()"></button>

<!--
4:16–4:39
I’ll say it first. Then it’s your turn! Ruby is as fast as Rust! [Click and gesture to the audience.] Your turn! [Pause for the audience to repeat the line.] Thank you. If anyone quotes me, please take the footnote with you. Almost! On that one warm startup. I’ll take it.
-->

---
ink: yellow
---

<div class="closing-copy"><div class="overline">RUBYKAIGI 2027</div><h1>Ruby’s hot.<br>See you in<br><em>Miyazaki.</em></h1><p>April 14–16, 2027</p><a href="https://rubykaigi.org/2027/" target="_blank">rubykaigi.org/2027 ↗</a></div>
<CoastCard />

<!--
4:39–5:00
That’s why I’m excited about Spinel. I got to build a faster runtime and keep writing the language I love. And if you’re still cold, remember those palm trees. Miyazaki, April fourteenth to sixteenth. See you at RubyKaigi. Thank you!
-->
