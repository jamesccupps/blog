---
title: "The botnet that wasn't dead"
subtitle: "Hacked mail servers went quiet on December 7. On the 21st they were back, looking for crypto"
description: "A botnet of hacked Zimbra mail servers went silent on December 7. Two weeks later 71 of them knocked on my door, looking for crypto and graphics cards."
date: 2026-12-29 16:23:00 -0500
updated: 2027-01-01
tags: [honeypot, botnet, threat-intel, research]
series: "five-fake-servers"
part: 12
---

Early in December, researchers at Acidripp [took a botnet apart](https://cybersecurity.acidripp.com/en/research/malware-analysis/irc-botnets-ezo-pi-worm/). It breaks into Zimbra mail
servers, and it makes them guess SSH passwords on other machines. They even sat in its chat room and read along while the boss gave orders to 330 hacked servers.

On December 7 the room went dark. On December 20 they wrote that it was still silent.

**On December 21, at 11:40 in the morning UTC, 49 of these servers came to me.** Half of them arrived within twelve minutes. They did it again on the 22nd, and again on
Christmas Eve. Then it was quiet for a week. **On New Year's Eve they came back, and this time they stayed** ([see below](#update-january-1-the-fourth-wave)).

*This comes from five fake servers I put on the internet in December 2026. Nothing an attacker sends ever runs on them, and they never
download anything. [Here is how they work](/blog/honeypot-failed-the-test/#how-they-work). Day one is December 19, and this post covers everything until the morning
of December 27: 4.3 million visits from 38,090 addresses, and for this botnet until December 29. Links and addresses are defanged (`hxxp`, `[.]`).*

## How I know it's the same one

I didn't see their program, because none of them guessed right and got in. What I have is this:

- **The voice.** The botnet's password guesser introduces itself as `SSH-2.0-russh_0.45.0`. In ten days, 71 addresses said that to me.
- **Most of them are mail servers.** I looked them up in Shodan, a public catalog, so nobody was touched. It knew 60 of them, and 35 have mail ports open. Ten have the port that
  only Zimbra's administrators use. For comparison I took 61 other password guessers from the same days at random: two and zero.
- **The mix is the same.** Of the 330 servers Acidripp counted, 88 were rented at Tencent. That's 27 percent. Of my 71 it's 19. That's 27 percent.

Any other program could use the same SSH library, so the first point alone wouldn't be enough. All three together are.

## Somebody gave an order

The servers stand in at least twenty countries. They have nothing to do with each other, and most only make a guess or two and leave. When half of them turn up within minutes, something told them to. It could be a timer. I think it's a
person with a new chat room.

What they want is new, too. The names they tried:

| Day | User names |
|---|---|
| December 21 | crypto, trader, user, blockchain, solana, centos |
| December 22 | root, gpu, ubuntu, bitcoin, gpu-mining |
| December 24 | gpu, crypto, admin, solana, wallet |
| December 31 and January 1 | bitcoin, and made-up names around it; from the afternoon of January 1 also exchange, solana, metaverse, ethereum, nft and Chinese names |

Those are people with coins, or with expensive graphics cards. The write-ups from early December don't mention it.

## Update, January 1: the fourth wave

The first three waves were 415 tries altogether. The fourth began on December 31 at 13:18 UTC and is still going on. By 17:54 UTC on January 1 it was **4,075 tries from 68 machines:** 29 of the 71 I knew, and 39 new ones. Half of them only turned up that afternoon.

At first, nine of ten tries were for one single user name: `bitcoin`. Since about 16:00 UTC on January 1 it's a mix of other crypto words (`exchange`, `solana`, `metaverse`, `nft`) and Chinese names. Nobody has guessed right.

Acidripp has compared my list with theirs in the meantime. **15 of the 81 machines I had seen by that morning are among the 330 they counted on December 3.** They think it's the same botnet, and they can explain the names: the bots don't make them up, they get a list with names and passwords from whoever gives the orders. A new list means that somebody is giving orders again. The old chat room still
doesn't answer, so the orders must come from somewhere else now, and neither of us knows where. *(My thanks to them. It's in [their paper](https://cybersecurity.acidripp.com/en/research/malware-analysis/irc-botnets-ezo-pi-worm/#update-1-january), too.)*

## Whose mail is it?

If the program runs on a mail server, whoever controls it can very likely read the mail. Among these 71 are a national government's digital office, a state printing company, a
school district, a purchasing office, two colleges, and a long list of ordinary companies. I'm not naming any of them. I sent the list to Acidripp on December 27, because they had already warned the hosting companies about their 330. They're
[victims](/blog/honeypot-victims-who-knock/), and the password guessing is the smallest of their problems.

## What to do

- **If you run Zimbra, update to 10.1.20 or later.** The way in is CVE-2026-73570. It needs the optional `zimbra-snmp` package with notifications turned on.
- **Then check whether you're already part of it.** Look for a process that calls itself `[kworker/2:51S]` but belongs to an ordinary user, and for a program called `ksmd` in
  `/dev/shm`. A mail server that opens SSH connections to strangers is the clearest sign of all.
- **Turn off password sign-in for SSH,** everywhere. This whole botnet lives on guessed passwords.
- **Don't call an account `gpu` or `wallet`.**

## Indicators

| Indicator | What it is |
|---|---|
| `SSH-2.0-russh_0.45.0` | how its password guesser introduces itself (other programs can use the same library) |
| user names `solana`, `trader`, `crypto`, `gpu`, `gpu-mining`, `wallet`, and since December 31 `bitcoin` | its lists |

For its files and control servers, see [Acidripp](https://cybersecurity.acidripp.com/en/research/malware-analysis/irc-botnets-ezo-pi-worm/). The machines' addresses are left out.

{% assign parts = site.posts | where: "series", page.series | sort: "part" %}{% if parts.size > 1 %}
## More from the fake servers

{% for p in parts %}- {% if p.url == page.url %}{{ p.title }} (this one){% else %}[{{ p.title }}]({{ p.url | relative_url }}){% endif %}
{% endfor %}{% endif %}
