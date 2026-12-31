---
title: "The ones who break in are victims too"
subtitle: "A court, two hospitals, an army school and a bakery attacked my servers. So I wrote letters"
description: "A court, two hospitals and a bakery attacked my fake servers. They were hacked first. I wrote to three of them, and one has switched its machine off."
date: 2026-12-29 12:55:00 -0500
tags: [honeypot, threat-intel, botnet, research]
series: "five-fake-servers"
part: 10
---

Many of the machines that attack my fake servers don't belong to attackers.

I knew that in theory. A worm takes a computer and uses it to look for the next one. But an address is only a number, so for a week I
looked at what visitors did, and hardly ever at who they were. When I finally did, I found a court.

It's the court system of a province in South America. One of its servers came to me every hour and a half, day and night, and tried to install
[a worm that I can't find written up anywhere](/blog/honeypot-mycel-a-worm-that-asks-first/). I don't think anybody there knew.

*This comes from five fake servers I put on the internet in December 2026. Nothing an attacker sends ever runs on them, and they never
download anything. [Here is how they work](/blog/honeypot-failed-the-test/#how-they-work). Day one is December 19, and this post covers everything until the morning
of December 27: 4.3 million visits from 38,090 addresses. What happened after I told people goes to December 29.*

## How a number gets a name

Many addresses on the internet have a name, and you can ask for it. But whoever runs the address can write any name they like. One of my attackers was
called after a New York City government site. It stands in Turkey.

So I asked twice. First: which name belongs to this address? Then the other way round: which address belongs to this name? The owner of the name
decides that second answer. When both fit, the name is real. New York had never heard of the machine in Turkey.

Here is who was left, all of them caught attacking, none of them named here:

- the court,
- a transport ministry,
- an officers' school of an army,
- a state printing company, a school district and a purchasing office, each in a different country,
- a non-profit that brings solar power to villages,
- a company that sells security systems,
- four universities, in Asia and the Americas.

## Two hospitals

One belongs to a hospital in the United States that closed this year. No patients, no doctors. But the address its staff
used to connect from home still carries its name, and on December 21 it sent me two requests, two seconds apart. They are the opening move of a tool that breaks into Microsoft web servers through a hole called NemesIIS.

61 machines have sent me exactly this pair. Are they attackers, or victims? I looked them up in Shodan, a public catalog of what's open on the internet, so I didn't
have to touch anybody's server. It knew 45 of them, and **29 run Microsoft's web server themselves**. Then I took 61 other attackers at random and looked those up too.
None of them did. So these are servers that were broken into through that hole and now look for others with the same one.

Two requests aren't proof about one hospital. But it looked as if somebody had turned off the lights and forgotten a computer. I wanted to know, so I asked. The answer is further down.

The other hospital is in East Africa. A Windows server tried to sign in to mine and, as Windows does, gave its own name and the name of the network it belongs to.
Those are the initials the hospital uses for itself, and the address belongs to that country's government. I'm fairly sure.

## They tell you their names

Windows machines do that a lot. When one SQL Server attacks another, the first message says what the computer is called. 135 of them told me. Some of the names:

`FRONTDESK1`, `KITCHEN`, `FILESERVER1`, `BKPSERVER`, `VCENTER`, `ERP-SQL1`, `GISSYSTEM`

Going by its name, one is a pastry shop in Turkey, another a hairdresser in Tunisia. `BKPSERVER` is somebody's backup server, the one machine that should save them when
everything else is gone, and it's attacking strangers. `VCENTER` usually runs all the other servers a company has.

Behind most of these names is an ordinary business where somebody thinks the computer has been a bit slow lately.

## What happened when I told them

On December 27 I wrote to three of them: the court and both hospitals.

- **The American hospital.** Who reads the mail of a closed hospital? I wrote to a state office that deals with break-ins, asked them to pass it on, and sent a copy to an old address of the hospital. Two days later the
  hospital itself wrote back. A small crew still looks after the building. Nobody needed that machine any more, **and now it's switched off.**
- **The court.** The country's emergency team for computers answered within a day. They asked for proof, first the log and then the recorded traffic, and they have both. On December 29 the server was still attacking me. *(Added December 31: on the morning of December 30 it fell silent, and its name is gone from the internet.)*
- **The hospital in East Africa.** No answer yet.

One out of three in two days. No blocklist did that. It took one letter, and an address where somebody reads the mail.

I haven't told the others yet. That's also why their names aren't here.

## What this changes for me

- **Blocking an address punishes a victim.** It also doesn't help much. There will be another one in a minute.
- **"We're too small to be a target" is wrong.** Nobody picked the bakery. A program tried every address there is, and the bakery's answered.
- **Being attacked is boring. Being the attacker is the news.** If your server is on this list, the break-in already happened, and what you'd notice is a letter from
  a stranger like me.

## What to do

- **Look at what your servers send out,** not only at what comes in. A web server or a database has no reason to open connections to thousands of strangers. That one
  graph would have told the court, both hospitals and the bakery.
- **Don't put SQL Server, Remote Desktop or WinRM on the internet.** Put them behind a VPN.
- **Patch NemesIIS (CVE-2026-142748)** if you run a website on Windows, and afterwards check whether somebody was faster. Patching doesn't throw anybody out.
- **Publish an address where people can reach you about security.** For the three I wrote to, I had to go looking for one.

## Indicators

There are none in this post. Every address in it belongs to somebody who was broken into.

{% assign parts = site.posts | where: "series", page.series | sort: "part" %}{% if parts.size > 1 %}
## More from the fake servers

{% for p in parts %}- {% if p.url == page.url %}{{ p.title }} (this one){% else %}[{{ p.title }}]({{ p.url | relative_url }}){% endif %}
{% endfor %}{% endif %}
