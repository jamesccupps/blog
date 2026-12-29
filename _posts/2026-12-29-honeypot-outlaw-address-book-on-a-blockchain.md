---
title: "The botnet that keeps its address on a blockchain"
subtitle: "Outlaw is eight years old. Now it reads its boss's address from payment notes that nobody can delete"
description: "Four layers down in one command sat a program that asks the Solana blockchain where its boss lives. The whole history of its servers is public."
date: 2026-12-29 16:25:00 -0500
tags: [honeypot, malware, botnet, threat-intel]
series: "five-fake-servers"
part: 21
---

A botnet has one weak spot. Every hacked machine has to know where its boss is. Take that server away, and the whole army stands around with nobody to talk to.

Outlaw has found a way around that. It writes the address of its server on a blockchain.

*This comes from the fake servers I put on the internet in December 2026. Nothing an attacker sends ever runs on them, and they never
download anything. [Here is how they work](/blog/honeypot-failed-the-test/#how-they-work). Links and addresses are defanged (`hxxp`, `[.]`).*

## An old acquaintance

Outlaw has been around since 2018. It guesses SSH passwords, moves in, mines Monero, and leaves an SSH key with the name `mdrfckr` so it can come back. [Elastic](https://www.elastic.co/security-labs/outlaw-linux-malware) and [Kaspersky](https://securelist.com/outlaw-botnet/116444/) have
described it well. Its bot got its orders over IRC, an old chat system, from an address written into the program.

Between December 23 and 29, 29 machines broke into my fake servers and left something else.

## Four layers down

The last command each of them typed was a wall of letters. I had looked at it before and written down "a test for machines that forget", because that's what the lines around it do.

This time I let a program undo everything that looked encoded, and then undo what came out, and so on:

1. a shell command, with a long text in it;
2. that text, unpacked: an installer for a service called `systemd-rsync`. There is no such thing in systemd;
3. in the installer, another long text;
4. that one, unpacked: 700 lines of Perl. The file is called `c2.pl`, and it introduces itself to the outside world as `SolanaMemoReader/3.1`.

I'd had the first one for six days.

## How it finds its boss

Solana is a blockchain, like Bitcoin but faster and cheaper. When you pay somebody, you can add a note, and the note is public, forever.

The program knows one wallet. It asks public Solana servers for the newest payment that this wallet made, reads the note, and connects to the address in it. That's all.

It's careful, too. It only believes notes in payments that the wallet itself signed. So nobody else can send the botnet somewhere by paying the wallet a cent.

If somebody takes the boss's server down, the boss rents another one, sends a tiny payment from one of their wallets to the other, and writes the new address in the note. The fee is five millionths of a coin. The next time the machines look, they know. Nobody can delete the note, and nobody can switch Solana off.

This trick isn't new. [GlassWorm](https://thehackernews.com/2026/03/glassworm-malware-uses-solana-dead.html), a worm for programmers' computers, used it, and in May [CrowdStrike, Google and Shadowserver](https://www.crowdstrike.com/en-us/blog/inside-crowdstrike-takedown-of-a-developer-targeting-botnet) managed to cut that botnet off anyway. So it's hard to stop, not impossible. I haven't found anybody who has seen the trick with Outlaw. *(I searched twice. If you know a report, tell me.)*

## The other side of forever

But a public ledger is public for me as well. I don't have to break into anything to read it. Here is every address the two wallets have ever announced:

| When (UTC, 2026) | The note |
|---|---|
| Nov 19, 08:13 | `179.43.139[.]85` |
| Nov 19, 10:45 | `127.0.0.1` |
| Nov 19, 11:22 | `179.43.139[.]84` |
| Dec 3, 08:40 | five addresses |
| Dec 21, 14:00 | `102.135.110[.]100` |
| Dec 23, 12:46 | `130.12.181[.]185` |
| Dec 26, 11:16 | the five from December 3, and three more |

You can watch them try it out. One address, then `127.0.0.1`, which means "this computer", so probably a test. Then the next one, half an hour later.

And there's one more line in the ledger. The wallet got its first money on March 31, almost eight months before the first note. It came from an account with at least a thousand payments since October. That looks like an exchange or a similar service *(likely, I can't prove it)*. If so, somebody there knows
whose wallet it is.

## What I don't know

What the program does once it's connected. My servers kept only the first 8,000 letters of a command, and the end of the program was behind that. That's fixed on my list, a bit late.

## What to do

- **Look for a service called `systemd-rsync`:** `systemctl cat systemd-rsync`. If it's there, the machine is taken.
- **Look for the key:** `grep -r mdrfckr /root/.ssh /home/*/.ssh`.
- **Does your server need Solana?** Most don't. A web server that asks a Solana address for something every few minutes has a problem. Look for the names below in your DNS logs.
- **Switch off passwords for SSH.** All 29 came in with one. The favorite was `root` for the user `root`.

## Indicators

| Indicator | What it is |
|---|---|
| `AJUGXSHTQrYh88tLFarRn1nyG9QQm8Dk7DE3RnuXmHVL` | the wallet whose notes the program reads |
| `DG1sAPCDFWRsFkfZgTEGASYv3HUSHoX1MLBYu1VWqhPP` | the second wallet, with the lists |
| `SolanaMemoReader/3.1` | what the program calls itself |
| `systemd-rsync`, `c2.pl` | the service and the program |
| `X369-SSHRC3`, `/tmp/.x369_persist_` | its other scripts |
| `130.12.181[.]185` | the server in the newest note the program believes |
| `102.135.110[.]100`, `179.43.139[.]82`, `.84`, `.85`, `.86`, `179.43.180[.]82` | earlier ones, and those on the lists |
| `209.99.184[.]59`, `209.99.186[.]23`, `209.99.187[.]3`, `209.99.187[.]89` | on the lists |
| `api.mainnet-beta.solana[.]com`, `solana-rpc.publicnode[.]com`, `public.rpc.solanavibestation[.]com`, `solana.leorpc[.]com` | the public Solana servers it asks. They're innocent |

{% assign parts = site.posts | where: "series", page.series | sort: "part" %}{% if parts.size > 1 %}
## More from the fake servers

{% for p in parts %}- {% if p.url == page.url %}{{ p.title }} (this one){% else %}[{{ p.title }}]({{ p.url | relative_url }}){% endif %}
{% endfor %}{% endif %}
