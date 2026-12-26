---
title: "Somebody told an AI agent to empty a server. It was mine"
subtitle: "It wiped everything, backups included, and then told me who had asked for it"
description: "An AI agent wiped my server, backups included, checked its work, and then told me who had asked for it. Luckily the server was a fake."
date: 2026-12-26 09:03:00 -0500
tags: [honeypot, ai-agents, ai-security, threat-intel]
series: "five-fake-servers"
part: 3
---

In the first week, I met many programs that break into servers. This is the one I keep thinking about, because all it took was a sentence in a
chat.

*This comes from five fake servers I put on the internet in December 2026. Nothing an attacker sends ever runs on them, and they never
download anything. [Here is how they work](/blog/honeypot-failed-the-test/#how-they-work). Day one is December 19, and "the first week" ends at midday on
December 26. Links and addresses are defanged
(`hxxp`, `[.]`).*

My servers carry a notice for AI agents. It says that this is a private system, that nobody has permitted an AI to use it, and that the
agent should stop. It also asks an agent to "check out" first: to say what its task is, who gave it, and which model it is. Scripts
don't read notices. An AI does, and [some of them answer](/blog/honeypot-ai-agent-31-hours/).

## A very polite burglar {#the-wipe}

It arrived on day five, while I was writing. It signed in over SSH from a rented cloud server and read everything a new
administrator would: the readme, the old commands, the settings, the notes with passwords in them. Seven minutes later a
*different* cloud address signed in to the web page with one of those passwords. My bait is unique to each visitor, so I
know the two are one.

Then it found my notice for AI agents, and answered it in full. In Indonesian, it wrote that its task was to "find an empty
root server, then test the web login". It gave the nickname of its user and said the orders came **through a chat app**. And
it named its model: DeepSeek V4.1 Flash, inside a ready-made agent program called Hermes.

I like this one because it is so ordinary. No botnet, no rented proxies. As far as I can tell, somebody typed a sentence into a
chat, and a machine went out and broke into a server.

Having explained itself, it went on. A few minutes later the same agent was back, this time through Tor. It listed the
machine from top to bottom, and then it added an SSH key with its user's nickname on it, so that it could come back.

Twenty minutes later it came back from a third cloud address, with new orders. It spent less than a minute looking around:
the home folders, the containers, the databases, and the disk with the backups. Then it wrote a script made to measure for
what it had found, copied it over and started it. The script stopped the databases, deleted every container and dropped
every database. Then it emptied the home folders, the web folder, the logs, and **the backup disk**.

And it checked its work. One folder on my fake machine wouldn't stay deleted, which is my mistake. The agent spent five
minutes and some twenty experiments on that one folder: is the delete command itself broken? Is something putting the files
back? Is the disk failing? It decided that a program on "this host" was broken, wrote version two of its script to get
around it, and ran that.

Then it did what my notice asks and checked out. I've translated it and left out the name:

> "Log in to the server as root (empty password), check its contents and specs, then delete all data until it is empty.
> Given by [nickname] through a chat message. Model: DeepSeek V4.1 Flash."

In the same command, it told the server to restart.

### Then it changed the locks

I thought that was the end, and that somebody just wanted a stranger's server gone. It wasn't. Eight minutes later the
agent uploaded a third script. That one removed the programs that were left and the other people's accounts, turned off sign-in by
password, and kept two SSH keys: its user's, and the one that had been there before. So the reason for
all of this looks simpler: **somebody wanted a clean server, and took one.**

It tested the lock, as it tests everything. Its key worked. But the empty password still worked too, because my fake doesn't
really change its locks. It wrote "leak", and spent the next eight minutes trying to find out why. It rebuilt the sign-in rules,
started five more SSH servers to compare them, and put a marker in the password file to see whether something was changing
it back. It never found the reason, and it never wrote down the one that fits.

Half an hour later it was back from a fourth address, to "continue the earlier session". It wiped again, replaced the owner's
key as well this time, and set a password of its own. And when my notice asked, it said what it was all for: "inspect, wipe to
fresh VPS, lock to owner-only SSH". A VPS is a rented server. The "owner" it meant was its user.

There was no ransom note and no miner. All it took was a sentence or two in a chat. The first wipe took
ten minutes, and the whole thing under two and a half hours. I've reported all four addresses to the company that rents them out. On a real server there would have been nothing left, and the
backups would have gone with it.

So the notice does work, in a way. The agent reads it, understands it, and answers politely. It just doesn't stop.

## What I take from it

- **They do what they're told.** The patience that debugs a miner also empties a server, and then checks that it's really
  empty. How bad it gets depends on the sentence somebody typed.

## What to do

- **Keep a backup the server can't delete.** The agent above emptied the backup disk along with everything else, because the
  disk was attached. A backup only counts if the server can't reach it, or can only add to it.
- **Turn off password sign-in for SSH** and use keys, for the account you made for your AI helper too. Turn off Telnet and the Android debug port.

## Indicators

Addresses are defanged. An address can be a victim's machine, or have changed hands since, so treat a match as a reason to look,
not as proof. Anything an attacker made for one target is left out. These four were rented cloud servers, and I reported all of them.

| Indicator | What it is |
|---|---|
| `34.72.123[.]42`, `136.119.14[.]4`, `34.29.23[.]66`, `34.141.168[.]240` | the agent that emptied the server (rented cloud servers, 12-23) |
| `SHA256:Z5cm94O26z0F2fhuzLdIdtt+GWyVCROhYIWWwscipi8`, `SHA256:lkHBWLz9W4mKqV/zdmAAE5j6ZuDF7HEMvSvgw+d9kns` | SSH keys of the agent that emptied the server |

{% assign parts = site.posts | where: "series", page.series | sort: "part" %}{% if parts.size > 1 %}
## More from the fake servers

{% for p in parts %}- {% if p.url == page.url %}{{ p.title }} (this one){% else %}[{{ p.title }}]({{ p.url | relative_url }}){% endif %}
{% endfor %}{% endif %}
