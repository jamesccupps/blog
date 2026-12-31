---
title: "mycel: a worm that asks for something that can't exist"
subtitle: "It tests whether your server is real with one impossible question. Mine failed, then passed"
description: "A worm I can't find written up anywhere asks Docker for an image that doesn't exist. A fake says yes. Mine did, and the worm left. A week later it asked again."
date: 2026-12-31 07:33:00 -0500
tags: [honeypot, malware, docker, threat-intel]
series: "five-fake-servers"
part: 11
---

On December 20 a visitor asked my fake Docker server to start a container from an image called `mycel-none:1`.

There is no such image. There never was. A real Docker says so: *No such image*. Mine wanted to be helpful, said "created", and the visitor left without another word.

I didn't notice. A few days later I fixed that answer for another reason. On December 25 the visitor came back and tried another door, and on December 27 it asked Docker the same question again. This time my server said no, and
**three seconds later the worm installed itself**. It has asked that question 44 more times since. It wants to be sure every time.

It calls itself mycel, like mycelium, the threads a fungus grows underground. I've searched for its names, its paths and its server, and found nothing public about it.

*This comes from five fake servers I put on the internet in December 2026. Nothing an attacker sends ever runs on them, and they never
download anything. [Here is how they work](/blog/honeypot-failed-the-test/#how-they-work). Day one is December 19, and this post covers everything until the morning
of December 27: 4.3 million visits from 38,090 addresses. A few things that happened until December 30 are marked.*

## What it does

It gets in through things that should never face the internet: an open Docker port, Redis without a password, the Kubernetes kubelet, and an old hole in ActiveMQ
(CVE-2023-46604). It also knocks at Tomcat's manager, Jenkins, n8n and PHPUnit.

On Docker it goes like this:

1. Ask for the image that can't exist. If the server says yes, it's a fake: leave.
2. Ask which images are already there, and use one of those. Nothing strange is downloaded from a registry, so nobody watching for that sees anything.
3. Start a container called `k8s_POD_kube-proxy-` and eight characters. On a machine that runs Kubernetes, that looks like furniture.
4. From inside, write the worm onto the real machine as `/usr/lib/.cache/.sd/.b` and start it with `--install --role scout`.
5. Report back to a link with a number that is used only once. 97 seconds later, look at the container's log to see how it went.

**Role: scout.** So there must be other roles. I don't know which.

## It keeps time, until it doesn't

It tried ActiveMQ every 94 minutes and 26 seconds. I have thirty rounds, and none of them is more than three seconds off. Redis has its own clock, every 90 minutes, and
Docker another one, a bit slower. Each way in runs by itself.

On the evening of December 27 the ActiveMQ clock broke. One round came after almost five hours, some were on time again, and one took twenty. It never found its rhythm again. I don't know what changed.

Then, on the morning of December 30, it stopped. All of its clocks, at once.

It also knocks on two doors of mine that are closed, 31337 and 8443: more than 3,000 tries in ten days. Nothing I run uses them. My guess is that it's looking for others of its kind.

## The victims hand it out

When it broke into my fake Kubernetes, it told my server where to get the program. There were two addresses to try. The second was its control server. The first was
**the machine that was attacking me**. Each victim is also a download server for the next one. That makes it a worm, and it means that closing the control server won't stop it.

I've seen two infected machines. One is a web hosting server in Turkey. The other belongs to [a court](/blog/honeypot-victims-who-knock/). Both only ever visited the
same one of my addresses, and once they came two minutes apart. Somebody, or something, hands out the work.

The court is why it went quiet. I had reported its server on December 27, and its country's emergency team asked me for the evidence. Three days later, after 321 visits in all, the server fell silent, and its name is gone from the internet. *(Nobody has told me what happened. My guess is that somebody finally pulled the plug.)*

The control server isn't what it seems, either. Its address belongs to a company that puts itself in front of other people's servers, to protect them from attacks. So the real one probably stands somewhere behind it, and only that company can see where. I've asked them to look.

## Have I seen this name before?

Maybe. In July the security company Flare wrote about
[an advertisement on a dark-web forum](https://flare.io/learn/resources/blog/mycelium-framework-ai-as-a-service-botnet) for a "Mycelium Framework": a botnet that gives every hacked machine a role and
turns them all into one big rented AI computer. The seller showed no proof that it exists.

The name fits, the roles fit, and three of the targets fit. But the seller says it's written in C++ and takes orders over IRC. What I see talks plain HTTP and
behaves like a program written in Go. So they may be related, or somebody else likes mushrooms. I can't tell.

## What to do

- **Close the ports:** 2375 (Docker), 6379 (Redis), 10250 (kubelet), 61616 (ActiveMQ).
- **Look for `/usr/lib/.cache/.sd/`** and, in your logs, for containers called `mycel-gate-`.
- **Look for a `k8s_POD_kube-proxy-` container on a machine that doesn't run Kubernetes.** That's never right.
- **If you run a honeypot,** ask it for an image that doesn't exist.

## Indicators

The two infected machines are left out: they're victims.

| Indicator | What it is |
|---|---|
| `/_mycel/b/linux/amd64`, `/_mycel/x/<id>.xml`, `/_mycel/cb/<id>` | program, ActiveMQ order, report |
| `/usr/lib/.cache/.sd/.b` | the installed worm |
| `mycel-gate-<id>` from image `mycel-none:1` | the test for a fake |
| `k8s_POD_kube-proxy-<8 hex>` | the container it hides in |
| Redis key `mycel` with a cron line | the way in through Redis |
| `<?php echo "MYC".(31*97); ?>` | its PHPUnit check |

{% assign parts = site.posts | where: "series", page.series | sort: "part" %}{% if parts.size > 1 %}
## More from the fake servers

{% for p in parts %}- {% if p.url == page.url %}{{ p.title }} (this one){% else %}[{{ p.title }}]({{ p.url | relative_url }}){% endif %}
{% endfor %}{% endif %}
