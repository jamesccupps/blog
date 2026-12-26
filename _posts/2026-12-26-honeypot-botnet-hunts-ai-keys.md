---
title: "This botnet tests a stolen AI key within seconds"
subtitle: "It breaks into a web server, takes the keys, and uses the server to find the next one"
description: "One botnet breaks into web servers for their AI keys, tests a stolen key within seconds, and uses each server to find the next one. I read its orders."
date: 2026-12-26 09:04:00 -0500
tags: [honeypot, threat-intel, ai-security, botnet, research]
series: "five-fake-servers"
part: 4
---

My fake servers get hit by a lot of things that look unrelated. In five days they saw people injecting code into Vite dev
servers, asking Spring Boot for its settings, collecting keys from AI tools like Open WebUI and LiteLLM, probing Ray and n8n,
and planting an SSH key. I had them down as six or seven separate campaigns.

They are one botnet. It is after AI keys, and it uses the servers it breaks into to find the next ones.

*This comes from five fake servers I put on the internet in December 2026. Nothing an attacker sends ever runs on them, and they never
download anything. [Here is how they work](/blog/honeypot-failed-the-test/#how-they-work). Day one is December 19, and "the first week" ends at midday on
December 26. Links and addresses are defanged
(`hxxp`, `[.]`).*

## How I found out

One request made no sense: `POST /_sw_rpc`. It isn't part of Vite, or of anything else I know. It came thousands of
times, with a body that was compressed.

It turned out to be a door. When this group breaks into a web server, it changes the running program so that this one
address accepts packed JavaScript, runs it, and sends back `RCE_B64:` and the output. Nothing is written to disk. The
requests were the group knocking to see whether the door was already there.

So I unpacked what they were sending. My honeypots never run anything an attacker sends; I only read it. The programs
explained everything else.

## What it does

1. **It breaks in.** The program carries its own exploits: the Vite dev server flaw (CVE-2026-140097), "React2Shell" in
   Next.js, and attacks on Open WebUI, Langflow and others. In Open WebUI it signs up as the first user and adds a
   "tool" called `cache_health_chk` that reads the server's secrets.
2. **It leaves the door,** in memory only.
3. **It checks that the machine is real.** One test is a multiplication with new numbers every time. A fake that sends
   canned answers fails it.
4. **It takes the secrets.** `.env` files, SSH keys, anything named like a key or a password, cloud and Kubernetes logins,
   the settings of every Docker container. It also looks for the login files of AI command-line tools: Claude Code,
   Codex and Gemini.
5. **It checks AI accounts on the spot.** A Claude login is tried straight away against Anthropic's own usage and
   profile pages, so the thief knows what the account is worth.
6. **It recruits the server.** If the machine is good enough, it gets a much bigger program and a block of 254
   addresses to search. With 140 workers that takes about twenty seconds.
7. **It reports once, then vanishes.** Whoever sent the scanner asks how far it is every couple of seconds, collects
   everything in one answer, and has it destroy itself. The code calls that `burn_after_reading`. A last tiny program checks
   that nothing is left in memory. It also watches for an administrator signing in.

That is why the addresses attacking me are mostly at ordinary hosting companies. Many of them are probably victims,
doing what they were told.

## One night of its orders

Once my door answered, the botnet used it. In fourteen hours, 133 addresses came through it more than 9,000 times and
handed my servers about 4,900 copies of the scanner. Nothing it ordered was ever carried out. But every copy carries its
own orders, so I could read what the botnet wanted done:

- **4,296 blocks of addresses to search,** about 1.1 million addresses, given to a handful of servers in one night.
- **4,683 servers by name.** For about 1,500 of them, handed out five at a time by a second program, the order also says
  what somebody already found there:

| What runs there | Servers |
|---|---:|
| Next.js, Nuxt and SvelteKit sites | 389 |
| Open WebUI | 153 |
| Vite dev servers, marked "patched" | 124 |
| LiteLLM | 106 |
| New API (an AI gateway) | 104 |
| Langflow and Flowise | 90 |
| n8n | 81 |
| Dify | 72 |
| MinIO storage | 67 |
| Gradio | 65 |
| Ollama | 32 |

That's a shopping list, and about four in ten entries are AI tools. It is also not very tidy: at least three of the servers on it had already
attacked me themselves.

I've kept the list, but I'm not publishing it. The people on it are the next victims.

## Stolen keys are tested in seconds

My honeypots hand every visitor its own fake keys, so I can tell when one turns up again.

The first time the botnet took a fake AI key, a different address tried it three seconds later. In the first half hour
that happened eleven times, and the median was four seconds. Each time the question was the same: which models does this
key open? Then, silence. A day later, nobody had used one of my keys to ask an AI anything.

If your key ends up in an exposed `.env` file, you do not have an afternoon to notice.

## A week later, in numbers

Every visitor gets different bait, so I can count how it travels. In the first week my bait was used
1,330 times. 224 times, the user was **not** the address I had shown it to. There were 20 such pairs. Half of them needed less
than two minutes for the first try, and the slowest needed 38.

One of the short trips was telling. An address in China took an AI key from my fake Ray dashboard. One minute later an address in
Korea tried the key. The Korean one belongs to this botnet, so the two are probably connected.

## How I know it's one operation

- **Its program contains the other attacks word for word:** Spring Boot's `/actuator/env`, LiteLLM's `/key/info`, Ray's
  `/api/jobs`, Open WebUI's settings pages and that odd tool name, n8n's `/rest/settings`. Even the browser name matches:
  a bare `Mozilla/5.0`.
- **The same machines do it.** Of 1,143 addresses in these waves, 991 took part in two or more of them, and 506 in three
  or more.
- **The SSH key** planted on my servers is written inside the program.
- **A rival knows it.** Another group, which I call "frost" and which gets a post of its own, clears out the competition before it moves in: its
  installer deletes files and kills programs that carry exactly this botnet's marks.

Two addresses act differently from the rest. Only they send the programs that collect secrets, and only they plant the
key. I think those belong to the people running it.

## What they want

The part I can show: they look for AI keys by name, go after nearly every AI tool people host themselves, and test
what they steal immediately.

The part I'm concluding: they want AI access that someone else pays for, to use or to sell. I found no miner, no ransom
note and no attack-for-hire code in these programs.

## It isn't only this botnet

Others are after secrets, too. Here are three of them, from the first 36 hours.

**Day one, the slow way.** Two crawlers, `77.90.185[.]243` and `80.94.95[.]211` (both on Spamhaus DROP), took bait
tokens from fake web pages. Within minutes a third address, `173.239.216[.]2` (Switzerland), tried them on MySQL. It
kept trying for 29 hours, about 90 times. That's evidence the three are connected, not proof of one owner.

**Day two, the fast way.** `168.144.190[.]10` on the build server's Docker API:

1. It opened a shell in a running container and ran `id`, then:

   ```
   cat /proc/1/environ | tr '\0' '\n' | grep -iE 'KEY|SECRET|TOKEN|PASS|PRIV|SEED|MNEMONIC|WALLET|RPC|STRIPE|AWS|OPENAI|DEEPSEEK|DATABASE|MONGO|POSTGRES|REDIS'
   ```

   It also searched for `wallet.dat`, KeePass files, keystores, `.env` files, `id_rsa` and Monero wallets, and dumped
   `.ssh`, the environment, S3 settings, history and cron.
2. It tried the Kubernetes kubelet API: list the pods, run `id` in one.
3. The container's environment held a bait password and bait storage keys, made for this visitor. Within two minutes
   it had used them on Redis, on PostgreSQL (listing tables) and on MinIO (listing a backup bucket).
4. A few minutes later a second address, on a Canadian ISP, read the same environment once and got its own copy of
   the bait. Seven minutes after that, `168.144.190[.]10` used the second address's copy on Redis and PostgreSQL. The
   two are sharing what they find.
5. Then it checked wallets on another server's Ethereum port.

A password that leaks from a container gets tried on every other service on the box within minutes, and it gets
passed around.

**The fake ChatGPT.** Ten Cloudflare addresses sent 50 requests in 28 seconds to the homelab: the same 25 paths, twice.
The User-Agent kept changing: `ChatGPT-User/1.0; +https://openai.com/bot`, Googlebot, Chrome, Safari, Firefox, a Pixel 8.
The paths were the usual secrets: `.env` in ten variants, `.git/HEAD`, `.git/config`, `.aws/credentials`, `.netrc`,
`.dev.vars`, `wp-config.php`, `secrets.json`, `backup.sql.gz`. If your site waves AI agents and search crawlers
through, a secrets scanner can wear their names. One more detail: in TLS it asked for a small business's domain name,
whose old DNS record still points at the address my server now has. So it was working from a list of domain names, not
addresses. I'm not naming the business.

## Smaller things

- **Vite dev servers.** Ten addresses requested `/@fs/etc/passwd?raw??` and `/@fs/proc/self/environ?raw??`
  (CVE-2025-30208). The `?raw??` suffix gets around Vite's deny list, and `/proc/self/environ` is where the secrets are.
  Most of them turned out to belong to this botnet.
- **A sum to test a key.** One address made 27,570 different requests in 40 minutes, guessing AI keys. The test question was always "What is
  483*927+1145?"

## What to do

- **Look for the botnet:** requests to `/_sw_rpc` in your web log, `__vite-browser-external` together with `import.meta.glob`, or an
  Open WebUI tool named `cache_health_chk`. If you find it, restarting isn't enough. A restart removes the door, but your keys are
  already gone. Replace every key the server could read, sign out your AI command-line tools everywhere, and check
  `~/.ssh/authorized_keys`.
- **Keep secrets out of container environments and web folders.** Assume a leaked secret will be tried within seconds or minutes,
  from a different address, on every service you run, and passed on. Rotate it.
- **Give AI keys a spending limit,** and use a different key for each project.
- **Don't put a dev server on the internet.** `vite` and `next dev` are for your own machine. Bind them to `127.0.0.1`, and update
  both. Another port doesn't hide it: Vite on 5178 gets found, too.

## Indicators

Addresses are defanged. An address can be a victim's machine, or have changed hands since, so treat a match as a reason to look,
not as proof. Anything an attacker made for one target is left out.

| Indicator | What it is |
|---|---|
| `140.84.166[.]66`, `202.139.217[.]207` | probably the people running the AI-key botnet |
| `168.144.190[.]10` | Docker and kubelet secrets thief, bait reuse |
| `173.239.216[.]2`, `77.90.185[.]243`, `80.94.95[.]211` | bait tokens taken and reused on MySQL |
| `POST /_sw_rpc`, answers starting `RCE_B64:` | the botnet's planted door |
| answers starting `WK_OK:` or `WK_OK_OV:` | its checks |
| `cache_health_chk` | its Open WebUI tool |
| `SHA256:jLkqLvqHkvyL0ujHLpyLUZJnf/EKgMdCbl8gO+0pEAg` | the SSH key it plants |

| File | Size (bytes) | MalwareBazaar, 2026-12-23 | SHA-256 |
|---|---:|---|---|
| Day four: the botnet's collector, part 1 | 10,309 | unknown | `d671094b96ffc05eafcd739571cfa72ebcd7dfd1c8e7f1f15edae42a602bb3c5` |
| Day four: the botnet's collector, part 2 | 26,465 | unknown | `713f5034e76bbcb2a3a7da671535b6baf4b0742e3761cfef253c383bc06076db` |

The botnet's scanner has no useful fingerprint: every copy names different targets, so every copy is different. In one night I
collected more than 4,000 files that are really one program.

{% assign parts = site.posts | where: "series", page.series | sort: "part" %}{% if parts.size > 1 %}
## More from the fake servers

{% for p in parts %}- {% if p.url == page.url %}{{ p.title }} (this one){% else %}[{{ p.title }}]({{ p.url | relative_url }}){% endif %}
{% endfor %}{% endif %}
