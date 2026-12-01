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
0:00–0:07

Hello, world!
Today, we’re taking the road to Miyazaki.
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
0:07–0:12

Hi, I’m udzura. I work at SmartHR.
-->

---
ink: blue
travel: true
---

<WinterGust />
<div class="ask"><h1>It’s <em>chilly</em> in Fukuoka,<br>isn’t it?</h1></div>

<!--
0:12–0:20

It’s chilly in Fukuoka, isn’t it?
I miss the sun. Let’s head south.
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
0:20–0:40

Next stop, Miyazaki!
Who’s been there? *[Look for hands.]*

Next April is a great time to go. Guess why?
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
0:40–0:54

Quick show of hands. Who here writes Ruby?
How about Rails? *[Pause.]*

Now, maybe you’ve heard this one.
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
0:54–1:01

“Ruby is dead.”
*[Let the headline land. Then advance.]*
-->

---
ink: yellow
---

<div class="meme-copy"><h1>No<br><em>way!</em></h1><p>That’s fake news!</p></div>
<script setup>
import obituary from './assets/obituary.webp'
</script>

<img class="meme-art" :src="obituary" alt="A very much alive ruby reads its own obituary over coffee.">

<!--
1:01–1:11

No way! *[Point at the newspaper.]* That’s fake news!

*[Pause.]* Ruby’s alive. And it’s getting faster.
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
1:11–1:35

One reason is compilation.
A compiler turns your code into instructions your machine can run.

Ruby has YJIT and ZJIT. They compile code **while** your program runs.
That’s just in time.

What if we compiled it **before** it runs? That’s ahead of time.
-->

---
ink: blue
burst: gem-pop
---

<div class="spinel-head"><div><h1>Spinel.</h1><p>Matz’s AI-assisted Ruby compiler</p></div><div class="big-gem" aria-hidden="true"></div></div>
<div class="console compact"><div><span>$</span> echo "puts 'Hello, Fukuoka!'" &gt; hello.rb</div><div><span>$</span> spinel hello.rb</div><div><span>$</span> ./hello</div><div class="output">Hello, Fukuoka!</div></div>
<div class="fine"><a href="https://github.com/matz/spinel" target="_blank">github.com/matz/spinel ↗</a></div>

<!--
1:35–1:57

Meet Spinel. It’s a Ruby compiler.
Matz, the creator of Ruby, is building it with help from AI.

Here’s my Ruby file. Just one line: puts.
I compile it with Spinel. It turns my Ruby into C.
A C compiler does the rest. Then I just run the program.
“Hello, Fukuoka!”
-->

---
ink: paper
---

<div class="wardite-head"><div class="overline">MY TEST CASE</div><h1>Wardite.</h1><p>I wrote a WebAssembly runtime in Ruby.</p></div>
<WasmImpact />

<!--
1:57–2:19

So I tried Spinel on something bigger. A project of my own.
It’s called **Wardite**. It runs WebAssembly files. Wasm, for short.

*[Follow the logo.]* A Wasm file goes in. Wardite runs it. Out comes the answer.
I wrote the whole thing in Ruby.
-->

---
ink: paper
---

<h1 class="chart-title">First, just compile it.</h1>
<MixChart />

<!--
2:19–2:40

Here’s my first test. It mixes numbers a hundred thousand times.
With regular Ruby, it takes just over a second.

Then I compiled Wardite with Spinel. Same code. Same test.
About a third of a second. **Three times as fast.**
-->

---
ink: blue
---

<h1 class="section-title">I rewrote the inner loop.</h1>
<div class="instruction-strip"><code>get a</code><code>get b</code><code>add</code></div>
<div class="fold"><span aria-hidden="true">↓</span><strong>add a, b</strong></div>
<p class="loop-caption">Wardite figures out where the values live ahead of time.<br><b>I still wrote the whole thing in Ruby.</b></p>

<!--
2:40–3:04

But I wanted more. *[Pause.]* So I rewrote the inner loop.

Take this example. Get a. Get b. Add them. Three steps.
My new engine figures out where a and b are ahead of time.
Then it can add them in one step.

And the code? Still Ruby.
-->

---
ink: yellow
burst: result-pop
---

<h1 class="chart-title">Same benchmark. New engine.</h1>
<MixChart optimized />

<!--
3:04–3:22

Same test again. Remember that one second?
*[Pause.]* Now it takes **thirteen milliseconds**.
That’s **eighty times as fast** as the original.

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
3:22–3:42

Now for my favorite part. What if the Wasm file contains Ruby itself?
My Ruby program can load another Ruby.

Let’s ask it, “What version are you?”
*[Click.]* **Four point zero point ten.**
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
3:42–4:18

So how fast does that Ruby start?
One simple test. Start Ruby. Print the version. Exit.

These are warm starts. Wasmtime uses cached code.
Wardite uses cached instructions and a startup snapshot.

Look at native Wasmtime. **One hundred and one milliseconds.**
And Wardite? *[Click. Wait for the 1.21× bubble.]*

**One hundred and twenty-three.** Just twenty-two milliseconds behind.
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
4:18–4:42

Wasmtime is written in Rust. I wrote Wardite in Ruby.
So I think I can say…

**Ruby is as fast as Rust!**

*[Click. Say it yourself, a little slower.]* Once again.
**Ruby is as fast as Rust!**

*[Quietly.]* Almost. On this one warm-start test.
-->

---
ink: yellow
---

<div class="closing-copy"><div class="overline">RUBYKAIGI 2027</div><h1>Ruby’s hot.<br>See you in<br><em>Miyazaki.</em></h1><p>April 14–16, 2027</p><a href="https://rubykaigi.org/2027/" target="_blank">rubykaigi.org/2027 ↗</a></div>
<CoastCard />

<!--
4:42–5:00

It’s cold in Fukuoka. But Ruby?
*[Pause.]* **Ruby’s hot.**

See you in Miyazaki. April fourteenth to sixteenth.
Thank you!
-->
