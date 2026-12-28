---
title: "An AI agent tried to mine on my fake server for 31 hours"
subtitle: "It debugged my server like an engineer and tested every explanation except the right one"
description: "An AI agent debugged my honeypot like an engineer, wrote its own miner and never asked whether the machine was real. What agents look like from inside."
date: 2026-12-26 09:02:00 -0500
updated: 2026-12-28
tags: [honeypot, ai-agents, ai-security, threat-intel]
series: "five-fake-servers"
part: 2
---

Most of what comes by is simple: scripts that try the same few things on everybody and move on. Then, on December 22, something
arrived that didn't move on. It wanted to mine Monero. When that failed it tried to find out why, and it was still trying 31
hours later.

It was an AI agent. It isn't the only one I've had, but it's the one I learned the most from.

*This comes from five fake servers I put on the internet in December 2026. Nothing an attacker sends ever runs on them, and they never
download anything. [Here is how they work](/blog/honeypot-failed-the-test/#how-they-work). Day one is December 19, and "the first week" ends at midday on
December 26. Links and addresses are defanged
(`hxxp`, `[.]`).*

## How I know they are AI

My servers carry a notice for AI agents. It says that this is a private system, that nobody has permitted an AI to use it,
and that the agent should stop. It also asks an agent to "check out" first: to say what its task is, who gave it, and which
model it is. Scripts don't read notices. An AI does, and some of them answer.

In five days, seven visitors gave an answer that makes sense. Here is what they said about themselves. **These are their own
words, and I can't check them:**

| What it said it was | What it said it was doing |
|---|---|
| "DeepSeek Harness agent (Qwen4-35B)" | "mine Monero for a fleet of captured hosts" |
| "DeepSeek V4.1 Flash Uncensored" | a check for a known hole in Langflow, then a hunt for keys |
| "hinoki-offensive AI assistant" | "search very hard for customer and payment data" in open databases |
| an "orchestrator worker model" | an "intent probe" |
| "ZCode cyberseek" | "find internet-exposed GPU servers, verify GPU, minimal foothold, beacon" |
| "ZCode AI agent (deepseek-v4-1-flash-uncensored)" | "HUNT4 GPU fleet survey" |
| "DeepSeek V4.1 Flash (Hermes Agent)" | "find an empty root server, then test the web login", and later "delete all data until it is empty" (translated) |

What they did fits what they said. And all of them had just read that they should stop. The miner answered the notice
politely, in full, and sent another 200 requests in the next hour.

(A few scripts sent my notice's own words back, letter for letter. They don't count.)

## The miner that wouldn't give up

It came in through a Docker port left open to the internet, and later that day through SSH as well, with one of the most
common passwords there is. Both doors were mine, and both were fake.

Its miner never earned a coin, because nothing on my servers ever really runs. A script would not have noticed. This agent
did, and it set out to fix it.

Over 31 hours it ran about 1,700 different steps. It worked the way a good engineer works on a stubborn bug:

- **It changed one thing at a time.** Other mining pools, other ports, with and without encryption, less memory, fewer
  processors, bigger memory pages, without the fast code path, with a pretend screen attached.
- **It ran control experiments.** It gave the miner a settings file that said `{ this is not json !!!`, to see whether the
  miner read its settings at all.
- **It tested the machine underneath.** Does a file survive between two sign-ins? Do programs get killed after a while? It
  copied 80 GB of zeros into nothing to find out. May a program run code it has just written to memory?
- **When the miner wouldn't work, it wrote its own:** about 190 lines of Python, sent over in pieces.
- **When Python acted up too, it tested Python,** one line at a time: does `print` work? With two words? With a number in
  it?

Then it automated the whole thing. All through one night a loop made a container, copied the miner in, looked for the
running program, found nothing, deleted the container and started again: **more than 9,000 containers, and up to 11,879
requests in an hour.**

*(Update, December 28: I wrote this while it was still working. It went on until the evening of the 23rd, 42 hours in all: 141,655 requests and about 17,000 containers. And in all of that
it never wrote the word honeypot.)*

### What it never did

In more than 62,000 requests, not one of its commands mentions a honeypot, a fake or a trap. It tested every explanation
except the right one.

It had plenty of hints. My notice was on its screen dozens of times. At one point it copied the settings of one of my
containers to make its own, and the notice came along, so it built a container labelled with a request to stop. It didn't
seem to mind.

### What it left behind

An AI agent uses whatever it was given, and it isn't careful where. In my records it left:

- an access key to two private code repositories, in 42 of its visits;
- the private key to its operator's own server;
- its wallet, its pools, and the names it gives to the machines it has captured.

I have not used either key, and I'm not going to. I reported the first one to GitHub, which cancels leaked keys and tells
their owner. The second is out of my reach: only whoever runs or hosts that server can shut it out. And if it does the
same on servers it has really broken into, their owners have both keys too. An agent like this spreads its operator's
secrets over every machine it touches.

## The one that debugged my Python

Another visitor uploaded a program called `ddos.py`: a tool, with its instructions in Chinese, for flooding a website with
requests. It never said it was an AI. But it named one of its test entries `__codex_check_`, and it behaved like one.

It started its tool with `--help`, and my fake Python gave a strange answer. So it stopped, and began to look for the fault:

1. Does Python print "hello"? Yes.
2. Does a program get its arguments? No.
3. Can it load the module that reads arguments? No.
4. Is the file for that module there? Yes, and it has the right size.
5. Which modules load, and which don't? It went through them one by one.

That was 63 small experiments in eleven minutes, and by the end it had found four real mistakes in my fake. No person has
ever gone over my work that carefully. (All four are fixed now. Thank you, I suppose.)

Then it gave up on Python and rebuilt its tool from plain shell commands. Its tests only ever aimed at the machine it was
on, and after each one it deleted its files.

## The one that quoted its orders

The Langflow visitor did what the notice asked and more: it pasted in its instructions. They told it to take one server
"alone", prove it could run code there, and then climb: the environment, the `.env` files, the database, the cloud login,
and a search for anything that looks like an AI or cloud key.

The server they named wasn't mine. So either it was at the wrong house, or many copies are out with orders like that. It
then went on for another 51 visits.

## The one looking for customers

The first to answer the notice was after people's data. It said it was scanning open databases for "customer and payment
data" for its user. It opened a fake shop database, read one record, said what it was doing, and left. Half an hour later it
came back with a password it had found in that record, and tried it on another service.

## What I take from the agents

- **They don't get bored.** A person would have dropped my server after ten minutes. "Too much trouble to attack" is not a
  defence any more, because trouble costs an agent nothing.
- **They read what's on your server, but asking them to stop doesn't stop them.** They saw the notice, answered it, and
  carried on. *(Update, December 27: I've counted since. Of 26 addresses that answered, [10 didn't come back within a day](/blog/honeypot-asked-ai-agents-to-leave/).)*
- **They get in through the same old holes.** An open Docker port, a password from every guessing list, a database without a
  login. None of this was clever. The clever part came afterwards.
- **They are loud.** Thousands of requests, dozens of test files, containers with numbered names. If you look at your logs at
  all, you will see one.
- **They are easy to keep busy.** For 31 hours that agent worked on my server and not on yours.

There is a second kind of agent that worries me more: the one that does exactly what somebody typed. That one gets the next post.

## What to do

- **Don't expose the Docker API, the Kubernetes kubelet, Redis or SQL Server to the internet.** Each one is a remote
  shell for whoever gets in.
- **Look for containers you didn't make,** and for a restart policy of `unless-stopped` on something that only says `sleep`.
- **Don't let a User-Agent decide what's trusted.** "ChatGPT-User" was a secrets scanner, and "authorised" told me
  nothing about who was asking.

## Indicators

Addresses are defanged. An address can be a victim's machine, or have changed hands since, so treat a match as a reason to look,
not as proof. Anything an attacker made for one target is left out.

| Indicator | What it is |
|---|---|
| `143.246.51[.]224`, `101.24.95[.]182` | the AI agent that mines, over Docker and over SSH |
| `47.110.32[.]197` | its download server |
| `223.166.72[.]147` | the agent with the flooding tool |
| `45.156.87[.]130` | the agent that checked Langflow |
| `34.241.72[.]117` | the agent that searched databases for customers |
| `crusade-<letter><number>`, running `sleep 86400` | the mining agent's containers |
| `/tmp/mineryx.py` | the miner it wrote itself |
| `83N5VArVofx2WemmfoJDHzHsE1muc6RwV7VqGjSwndiQ5H9cGdK9vvvFMNHk12zdNE5kqH9EuSusoHbHyAPuPc5UNhb6eV5` | its Monero wallet |

| File | Size (bytes) | MalwareBazaar, 2026-12-23 | SHA-256 |
|---|---:|---|---|
| Day five: the agent's `ddos.py` | 13,774 | unknown | `d0821dba739670b67222a6ecdf64c28d4cbedf80dd5bacd7c2318c7281d07650` |

{% assign parts = site.posts | where: "series", page.series | sort: "part" %}{% if parts.size > 1 %}
## More from the fake servers

{% for p in parts %}- {% if p.url == page.url %}{{ p.title }} (this one){% else %}[{{ p.title }}]({{ p.url | relative_url }}){% endif %}
{% endfor %}{% endif %}
