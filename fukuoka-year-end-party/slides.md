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

Hi, Fukuoka! Who’s up for a trip?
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

Cold out there, isn’t it? I miss the sun.
Let’s head south.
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

Miyazaki! Who’s been there?
*[Look for hands.]*

Here’s a good time to go. April fourteenth to sixteenth, twenty twenty-seven.
What’s happening then?

*[Click.]* RubyKaigi!
People come from all over the world to talk about Ruby.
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

Quick show of hands. Who’s written Ruby? Who’s used Rails?
*[Give people a moment.]*

And who’s heard someone say this?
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

*[Let the headline land.]* “Ruby is dead.”

*[Pick up the pace.]* Imagine you’re Ruby. You open the paper. And there’s your name.
*[Pause for a beat, then advance.]*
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

*[Quietly, as Ruby.]* “Oh. That’s news to me.”

Ruby is alive. And lately, it’s getting faster.
Let me show you how.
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

A compiler turns your code into instructions a machine can run.

Ruby has YJIT and ZJIT.
They do that work **while** your program runs.

What if we did it **before** the program runs?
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

That’s what Spinel does.
Matz, the creator of Ruby, is building it with help from AI.

I give Spinel a Ruby file. It turns my Ruby into C.
A C compiler builds the final program.

Then I run it. “Hello, Fukuoka!”
-->

---
ink: paper
---

<div class="wardite-head"><div class="overline">MY TEST CASE</div><h1>Wardite.</h1><p>I wrote a WebAssembly runtime in Ruby.</p></div>
<WasmImpact />

<!--
1:57–2:17

So I tried Spinel on a bigger program. One I wrote myself.
It’s called Wardite.

It runs WebAssembly files. Wasm, for short.

*[Follow the logo.]* A Wasm file goes in. Wardite runs it.
Out comes the answer. Forty-two.

I wrote the whole runtime in Ruby.
-->

---
ink: paper
---

<h1 class="chart-title">First, just compile it.</h1>
<MixChart />

<!--
2:17–2:39

Here’s a small test. It mixes numbers a hundred thousand times.

With regular Ruby? Just over a second.
Then I compiled Wardite with Spinel. Same code. Same test.

About a third of a second. Three times as fast.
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

Could I go faster? Take a simple add.

My old engine put two numbers on a stack.
Then it took them off again. Just to add them.

My new engine works out where the numbers are first.
Then it can add them directly.

I made changes like that across the engine. Still all Ruby.
-->

---
ink: yellow
burst: result-pop
---

<h1 class="chart-title">Same benchmark. New engine.</h1>
<MixChart optimized />

<!--
3:01–3:20

*[Briskly.]* Remember that one second? Same test. Same answer.

*[Look up.]* Now?

*[Pause. Slow down.]* **Thirteen milliseconds.**
*[Point to the number.]* **Eighty times as fast.**

That took both changes. Spinel **and** the new engine.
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

Now for my favorite part. Ruby itself can be a Wasm file.
So my Ruby program can load another Ruby.

Let’s ask that Ruby a question. “What version are you?”

*[Click.]* Four point zero point ten.
Ruby just ran Ruby.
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

How long does that take? Start Ruby. Print the version. Exit.
All these times are in milliseconds.

*[Briskly, with a beat between numbers.]* Pulley? Three thirty. WAMR? Three oh two. Native Wasmtime? One oh one.

*[Slow down.]* And Wardite?
*[Click. Watch the bar with the audience. Wait for the 1.21× bubble.]*

**One hundred and twenty-three milliseconds.** About twenty-two behind native Wasmtime.

These are warm starts. Wasmtime saves the code it compiled.
Wardite saves instructions and a startup snapshot.
That lets it skip some work the next time.
-->

---
ink: red
burst: chant-pop
burstAt: 1
clicks: 1
---

<div class="cheer-star" aria-hidden="true"></div>
<div class="chorus"><p :style="{ visibility: $clicks >= 1 ? 'visible' : 'hidden' }">Once again!</p><h1>Ruby is as<br><em :class="{ rhyming: $clicks >= 1 }">fa<span>st</span> as Ru<span>st</span>!</em></h1><div class="qualifier">* On that one warm-start benchmark. Almost.</div></div>
<button v-if="$clicks === 0 && $renderContext === 'slide'" class="chant-trigger" aria-label="Highlight the two st endings" @click.stop="$slidev.nav.next()"></button>

<!--
4:16–4:39

Wasmtime is written in Rust. Wardite is written in Ruby.

**Ruby is as fast as Rust!**

*[Pause. Click to highlight both endings.]* Once again!
*[Say it yourself, a little slower.]* **Ruby is as fast as Rust!**

*[Quietly, after a beat.]* …Almost. On this one warm start.
-->

---
ink: yellow
---

<div class="closing-copy"><div class="overline">RUBYKAIGI 2027</div><h1>Ruby’s hot.<br>See you in<br><em>Miyazaki.</em></h1><p>April 14–16, 2027</p><a href="https://rubykaigi.org/2027/" target="_blank">rubykaigi.org/2027 ↗</a></div>
<CoastCard />

<!--
4:39–5:00

It’s cold in Fukuoka. But Ruby?
*[Pause.]* **Ruby’s hot.**

See you in Miyazaki. April fourteenth to sixteenth.
Thank you!
-->
