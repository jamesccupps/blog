---
title: "What my honeypots got wrong, and what you can do"
subtitle: "My mistakes, everything I'd do on a real server after this week, and what I still don't know"
description: "After a week with five fake servers: the mistakes I made reading my own logs, a checklist for real servers, and the questions I can't answer yet."
date: 2026-12-26 09:09:00 -0500
tags: [honeypot, threat-intel, research]
series: "five-fake-servers"
part: 9
---

This is the useful part of the first week with my five fake servers, and the part I'd rather have kept quiet.

*This comes from five fake servers I put on the internet in December 2026. Nothing an attacker sends ever runs on them, and they never
download anything. [Here is how they work](/blog/honeypot-failed-the-test/#how-they-work). Day one is December 19, and "the first week" ends at midday on
December 26. Links and addresses are defanged
(`hxxp`, `[.]`).*

## What I got wrong

Most of these posts are about attackers, so it's only fair to list my own mistakes besides [the giveaways](/blog/honeypot-failed-the-test/) of the first post. Nearly
all of these are fixed:

- **Labels.**
  - LiteLLM command execution was called an "SSRF check".
  - A fixed SQL Server script was called an "AI agent?" 46 times.
  - Every React2Shell attempt was its own "unnamed attack", because each one carried a random form boundary.
  - NemesIIS went unnamed for its first 1,005 probes, from two scanners.
  - The Iranian VPN users were read as injection.
- **Counting.**
  - The miner's pieces counted as 637 files and wasted lookups.
  - A SQL Server assembly was fingerprinted from only its first 99,972 bytes.
  - My blocklist held research scanners whose network names don't say so (Shadowserver, Palo Alto's Cortex Xpanse,
    Shodan, Internet Census). 2,981 addresses are now recognised by reverse DNS and known ranges, and left out of the
    blocklist. They are still in the totals of [the first post](/blog/honeypot-failed-the-test/).
- **Head starts.** My collector reported three addresses as seen hours before the public lists. Checked against each
  list's full history, all three had been listed before they reached me, one since 2021. The collector only compared
  against the recent entries it downloads.
- **Blind spots.**
  - Until the evening of day one, a capture filter dropped web traffic from common source ports, so NemesIIS left
    no packets.
  - Four homelab ports were dark for their first hour, because a firewall had been loaded before they were added.
  - The debug-port trap lost its push records.
- **Victims.** For one night my collector listed 1,474 of the botnet's victims as attackers' servers, because its orders came in
  a form I hadn't seen. My blocklist wasn't affected, and I've taken them all out.
- **Hidden groups.** I looked at one address at a time, so an operator with 74 of them looked like 74 harmless visitors. A
  program now looks for addresses that send something nobody else sends, and for numbers that only one visitor was told.
- **My blocklist only knew visitors.** It listed who came to me, and not the servers they download from and report to. About
  230 of those are on it now. Some had been hiding in encoded commands: a pool, two download servers and about ten wallets.
- **Silence.** My tools sort visitors by what they say. 3,168 of them said nothing, so for a week nothing told me about them. I found them
  while looking for something else.
- **Owners.** At first I gave frost's relays to [the botnet that hunts for AI keys](/blog/honeypot-botnet-hunts-ai-keys/), because both attack Vite. And one address on my list of
  attackers was my own, from a test.
- **What the agents found.** Four faults in my fake Python, and a fake miner that "stopped" six seconds after it was started. That
  last one kept an AI agent busy for a whole night. Later ones noticed a download with the wrong size, a full disk with room
  to spare, planted SSH keys that didn't work, and a folder that couldn't be deleted. All of that is fixed now.

## What to do {#what-to-do}

Everything from the other posts in one place.

- **Don't expose the Docker API, the Kubernetes kubelet, Redis or SQL Server to the internet.** Each one is a remote
  shell for whoever gets in.
- **Treat AI tools as servers, not apps.** Finish Open WebUI's setup (make the admin account) before it's reachable, and turn off
  open sign-up. Put Open WebUI, LiteLLM, Langflow, Flowise, n8n, Ray and Ollama behind a login or a VPN.
- **Never put ComfyUI or Jupyter on the internet without a login.** Both are built to run what they're sent. Update ComfyUI's add-ons, too.
- **Keep a backup the server can't delete.** [The agent that emptied my server](/blog/honeypot-ai-agent-emptied-a-server/) emptied the backup disk along with everything else, because the
  disk was attached. A backup only counts if the server can't reach it, or can only add to it.
- **If you rent graphics cards, watch for a miner:** all cards busy with no job of yours, connections to a mining pool, and
  folders that start with a dot (`/usr/local/lib/.rt` was one).
- **Don't put a dev server on the internet.** `vite` and `next dev` are for your own machine. Bind them to `127.0.0.1`, and update
  both. Another port doesn't hide it: Vite on 5178 gets found, too.
- **Keep secrets out of container environments and web folders.** Assume a leaked secret will be tried within seconds or minutes,
  from a different address, on every service you run, and passed on. Rotate it.
- **Give AI keys a spending limit,** and use a different key for each project.
- **Patch NemesIIS and React2Shell, and turn off SMB1.**
- **On Windows, look for a local user called `k8h3d`.** If it's there, [an old Windows worm](/blog/honeypot-old-worm-victims-names/) (Beapy, also called PCASTLE) has been. In your sign-in logs, failed sign-ins
  for users called `accounts` and `for` mean that another machine in your network has it.
- **Don't build passwords from the machine's name,** the company's name or the year.
- **Be careful with cheap TV boxes and "free" VPN or proxy apps.** Some of them rent out your internet connection, and then strangers do
  their knocking from your address.
- **If you have an office phone system,** limit calls abroad, and ask your provider for a daily maximum.
- **Turn off password sign-in for SSH** and use keys, for the account you made for your AI helper too. Turn off Telnet and the Android debug port.
- **Change default passwords** on Raspberry Pis, DVRs, TV boxes and routers.
- **Look for containers you didn't make,** and for a restart policy of `unless-stopped` on something that only says `sleep`.
- **Look for the botnet:** requests to `/_sw_rpc` in your web log, `__vite-browser-external` together with `import.meta.glob`, or an
  Open WebUI tool named `cache_health_chk`. If you find it, restarting isn't enough. A restart removes the door, but your keys are
  already gone. Replace every key the server could read, sign out your AI command-line tools everywhere, and check
  `~/.ssh/authorized_keys`.
- **Use Spamhaus DROP.** It would have stopped [the whole checking network](/blog/honeypot-failed-the-test/) and several of the payload hosts here. Block both
  ways: blocking who knocks is half of it, and blocking where a break-in would call home is the other half.
- **Look at your logs by request, not only by address.** The same unusual line from many networks within minutes is one
  visitor. That goes for addresses that say nothing, too: compare how they knock.
- **Don't let a User-Agent decide what's trusted.** "ChatGPT-User" was a secrets scanner, and "authorised" told me
  nothing about who was asking.

## What I don't know

- **What the unknown files do.** The honeypots don't run anything. I can now read what's written inside a file, which often
  says enough, but not always. I'm sharing the files with MalwareBazaar so others can find out.
- **Whether my fixes are enough.** My honeypots now get past that network's sixteen questions. A careful person at a
  keyboard would still notice things a script doesn't.
- **Who owns what.** Shared files, keys and bait show that addresses are connected. They don't show they have one
  owner.
- **Whether the agents are the models they claim to be,** and whether a person was watching. The miner paused for hours at a time,
  which could be somebody sleeping. I also only count the agents that answered or gave themselves away. One that stays quiet looks
  like any other visitor.
- **Who the silent three thousand are.** That one visitor is behind them is likely, not proven. I can't see who owns a device, or whether its
  owner agreed to anything.
- **Who runs the botnet, how big it is, and since when.** I only see what reaches a handful of servers, and my honeypots are younger
  than it is. I can't say whether the stolen keys are sold.

I'm leaving some things out on purpose: anything that would identify my servers, what exactly they answer, the keys attackers left
behind, and the addresses the botnet was sent to attack, because those are victims.

{% assign parts = site.posts | where: "series", page.series | sort: "part" %}{% if parts.size > 1 %}
## More from the fake servers

{% for p in parts %}- {% if p.url == page.url %}{{ p.title }} (this one){% else %}[{{ p.title }}]({{ p.url | relative_url }}){% endif %}
{% endfor %}{% endif %}
