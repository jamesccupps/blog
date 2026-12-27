---
title: "600 workers, one website"
subtitle: "Somebody told other people's AI servers to download from one site, 960 times a second"
description: "Somebody used other people's open AI servers as a crowd: 5,592 orders in 13 minutes, all aimed at one website. The servers' owners are the weapon."
date: 2026-12-27 12:44:00 -0500
tags: [honeypot, ai-security, ollama, ddos]
series: "five-fake-servers"
part: 15
---

On December 27, at 04:13 UTC, somebody told my fake AI server to download a model. Then another one. Then 5,590 more, in thirteen minutes.

As far as I can tell, none of these models exists. The orders looked like this:

```
{"model": "<a website>/swarm/w10-438:latest", "stream": false}
```

`w10` is worker 10. `438` is that worker's 438th order. There were 600 workers, and all of them counted upward. It isn't about models. It's about the website.

*This comes from five fake servers I put on the internet in December 2026. Nothing an attacker sends ever runs on them, and they never
download anything. [Here is how they work](/blog/honeypot-failed-the-test/#how-they-work). Day one is December 19, and this post covers everything until the morning
of December 27: 4.3 million visits from 38,090 addresses. Links and addresses are defanged (`hxxp`, `[.]`).*

## How to borrow a crowd

Ollama is a program that runs AI models on your own computer. If you leave it open to the internet, anybody can tell it: get this model from that address. Your server then
goes to that address and asks. That's what it's for.

Now do that with a few hundred servers at once, and give every order a different name, so that no cache can answer. The website sees a flood from all over the world. It never sees
who sent it.

My servers are fake and sent nothing. But I could count. The first run lasted exactly 240 seconds, the second exactly 300. The orders came to my addresses in turns, as if somebody
were dealing cards. From my share of the cards I can work out the size of the deck: **about 100 servers in the first run and 600 in the second, with 820 to 960 orders a second.**
That's an estimate. It only holds if everybody got the same share.

The whole thing came from one address. It had looked at my server for the first time four minutes earlier.

I found reports about this order being used to make a server call home once. I found nothing about using many of them together to flood a website.

## It wasn't the first time

Three days earlier somebody else did the same with Docker. They spent a day testing whether containers on my servers can reach one particular website, a shop that sells access to AI models.
They measured the size of its answers to the byte. On Christmas Eve they started a container with 24 downloads at a time that never ends, always the largest answer, always a page that doesn't exist. Two
hours later they took it away.

It could be the owners testing their own sites. But you don't borrow strangers' computers for that.

So an open AI server isn't only something to steal, for [its graphics card](/blog/honeypot-graphics-card-hunters/) or
[its keys](/blog/honeypot-botnet-hunts-ai-keys/). It's also something to throw at others. And the complaint goes to you.

## What to do

- **Don't put Ollama on the internet.** It listens only to your own computer unless you change that. Port 11434 has no password.
- **If others need it,** put something in front that asks who they are, and block `/api/pull`, `/api/push` and `/api/create`.
- **Limit what it may reach.** An AI server needs one or two addresses for its models. It doesn't need the whole internet.
- **If your website is being flooded** by requests for `/v2/.../manifests/...` and you don't run a model or container registry, this is what it looks like from the other side.

## Indicators

The two websites are left out: they were the targets.

| Indicator | What it is |
|---|---|
| `177.202.71[.]77` | sent all 5,592 orders (Python-urllib) |
| `38.76.169[.]83` | the Docker flood of December 24 |
| `/api/pull` with names like `.../swarm/w<worker>-<number>:latest` | the orders |

{% assign parts = site.posts | where: "series", page.series | sort: "part" %}{% if parts.size > 1 %}
## More from the fake servers

{% for p in parts %}- {% if p.url == page.url %}{{ p.title }} (this one){% else %}[{{ p.title }}]({{ p.url | relative_url }}){% endif %}
{% endfor %}{% endif %}
