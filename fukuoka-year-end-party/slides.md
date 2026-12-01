---
theme: default
title: The Simplest AI Agent?
seoMeta:
  ogTitle: "The Simplest AI Agent?"
  ogDescription: "Meet Niao, a Discord bot that talks to Codex on my Mac."
  ogUrl: "https://udzura.jp/slides/2026/fukuoka-year-end-party/"
  ogImage: "https://udzura.jp/slides/2026/fukuoka-year-end-party/og.png"
  twitterCard: summary_large_image
  twitterImage: "https://udzura.jp/slides/2026/fukuoka-year-end-party/og.png"
author: Uchio Kondo (@udzura)
layout: poster
ink: mint
defaults:
  layout: poster
transition: slide-left
routerMode: hash
preloadImages: false
canvasWidth: 980
aspectRatio: 16/9
fonts:
  provider: none
---

<div class="hero"><h1>The Simplest<br><em>AI Agent?</em></h1><p>Talking to my local Codex from Discord</p><strong class="tag">udzura / SmartHR</strong></div>

<!--
0:00–0:12

Hello, world. I’m udzura. I work at SmartHR.

Do you use an AI agent?
[Look around. Pause.]

Mine is called Niao. Let me show you.
-->

---
ink: pink
---

<div class="split"><h1>Review<br><em>this PR.</em></h1><ChatExample request="Can you review this PR?" link="Pull request #42" reply="The new flag looks good. Can we add a test for the default?" /></div>

<!--
0:12–0:35

Niao is on Discord.
Say a pull request comes in.

Can the agent review this?
[Click. Let the reply appear.] Yes!
-->

---
ink: sun
---

<div class="split"><h1>Sum up<br><em>this site.</em></h1><ChatExample request="Can you sum up this site?" link="https://rubykaigi.org/2027/" reply="RubyKaigi 2027 is in Miyazaki, Japan. It runs from April 14 to 16." /></div>

<!--
0:35–0:55

What if I want a quick look at a website?

Can the agent sum it up?
[Click. Let the reply appear.] Yes!
-->

---
ink: violet
---

<div class="hero"><h1>Here’s how<br><em>it works.</em></h1></div>
<div v-click class="architecture-reveal"><ArchitectureMap /></div>

<!--
0:55–1:00

Here’s how it works.
[Click. Show the sketch for a beat, then advance.]
-->

---
ink: mint
---

<div class="hero mac-hero"><h1>It all runs<br><em>on my Mac.</em></h1><div class="laptop" role="img" aria-label="A silver laptop with an open terminal"><div class="laptop-lid"><span aria-hidden="true">❯ ▍</span></div><div class="laptop-base"></div></div><div v-click class="codex-bubble">Powered by Codex!</div></div>

<!--
1:00–1:15

First of all, I don’t rent a server for this.
She lives on my Mac!

[Click.] And one Codex session does all the thinking.
-->

---
ink: sun
---

<div class="hero mail-hero"><h1>Give it two<br><em>mailboxes.</em></h1><div class="stamp">Both live in SQLite.</div><MailPair /></div>

<!--
1:15–1:30

I gave Niao’s Codex session two mailboxes.

An inbox for requests from Discord.
An outbox for posts from other apps.
-->

---
ink: mint
---

<h1>Inbox: <em>a request.</em></h1>
<MailRoutes :nodes="['Listener', 'SQLite|Inbox', 'Codex', 'Discord']" :arrows="['save', 'read', 'send']" />
<p>Codex replies directly, then marks the request as handled.</p>

<!--
1:30–2:00

Remember my review request?
The listener saves messages in the inbox in the order they arrive.

Codex reads it a moment later, reviews the code, and sends a reply.
-->

---
ink: cream
---

<h1>Just listen to the<br><em>Discord Gateway.</em></h1>
<div class="route logo-route">
  <b><img src="./assets/discord.svg" alt="">Discord Gateway</b>
  <div class="arrow"><small>post event</small><span class="flow-arrow">→</span></div>
  <b><img src="./assets/go-logo.png" alt="">Go listener</b>
  <div class="arrow"><small>save</small><span class="flow-arrow">→</span></div>
  <b class="box"><small>SQLite</small>Inbox</b>
</div>

<!--
2:00–2:20

It’s simple. I wrote a little program in Go.
It listens to the Discord Gateway.

When I post a message, the listener gets the event and saves it in SQLite.
Then it waits for the next one. That’s the whole loop.
-->

---
ink: pink
---

<h1>Outbox: <em>a post.</em></h1>
<MailRoutes :nodes="['Another app', 'SQLite|Outbox', 'Go sender', 'Discord']" :arrows="['enqueue', 'ready', 'post']" />

<!--
2:20–2:45

Now suppose another app has something to tell me.
All it has to do is write a post to the outbox.
-->

---
ink: cream
---

<h1>Subscribe to <em>a feed.</em></h1>
<div class="route logo-route">
  <b class="rss-cloud"><img src="./assets/rss.svg" alt="">RSS feed</b>
  <div class="arrow"><small>new item</small><span class="flow-arrow">→</span></div>
  <b><img src="./assets/go-logo.png" alt="Go">RSS fetcher</b>
  <div class="arrow"><small>enqueue</small><span class="flow-arrow">→</span></div>
  <b class="box"><small>SQLite</small>Outbox</b>
</div>
<p>The fetcher’s job ends with one write.</p>

<!--
2:45–3:17

Take my RSS app, for example.
It checks a feed. When it finds a new article, it writes an item into SQLite.

That’s all.
-->

---
ink: violet
---

<h1>What wakes <em>Codex?</em></h1>
<div class="route poll-route"><b>Go notifier</b><div class="arrow"><small>polls both</small><span class="flow-arrow">→</span></div><div class="poll-boxes"><b class="box">Inbox <small>New request?</small></b><b class="box">Outbox <small>Article needs a summary?</small></b></div></div>
<div v-click class="wake"><span>Found one? The notifier runs</span><code>codex queue --thread … --resume</code><strong>→ Codex chat</strong></div>

<!--
3:17–3:40

OK. We’ve got requests in SQLite. Now what?

My Go notifier checks both boxes regularly.
A new request in the inbox? An article waiting for a summary in the outbox?

So what happens when it finds one?
[Pause. Click.] Codex queue. That’s how Go wakes my chat.
What does it tell Codex?
-->

---
ink: sun
---

<div class="queue-demo"><h1>codex <em>queue</em></h1><pre><code>codex queue --thread "$THREAD_ID" &#92;
  --resume &#92;
  --message <mark>"Check the inbox and reply."</mark></code></pre></div>

<!--
3:40–4:07

Here’s the trick. Normally, I type a prompt into my Codex session myself.
With Niao, the Go notifier sends the prompt automatically.

[Point to the highlighted prompt.] “Check the inbox and reply.” That’s the message. The thread ID tells Codex to use Niao’s session.

[Pause.] And just like that, an ordinary Codex session becomes a Discord bot!
-->

---
ink: pink
---

<div class="split"><h1>Isn’t it<br>just <em>Codex?</em></h1><div class="portrait" v-click><img src="./assets/niao.png" alt="Niao’s Discord icon"><b class="niao-quip">You rang? 👀</b></div></div>

<!--
4:07–4:53

Wait. Isn’t that just Codex?

Well, I use Discord every day.
When I have a question, I can ask Niao right in the chat.
So I ask more often.

And the best part?
[Pause. Click. Let the audience read Niao’s bubble.]

Oh, come on. Look at that cute anime avatar!
-->

---
ink: sun
chrome: false
---

<div class="repo-card"><a class="repo" href="https://github.com/udzura/niao-disco">github.com/udzura/<strong>niao-disco</strong></a><img class="repo-qr" src="./assets/repo-qr.svg" alt="QR code for the niao-disco repository"></div>

<!--
4:53–5:00

Curious about the code?
[Give the audience a moment to scan.]

You can find Niao here. Thank you!
-->
