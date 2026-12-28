---
title: "The ransomware that came in 84 pieces"
subtitle: "It was built on Christmas Eve, it speaks four languages, and I can't find a name for it"
description: "Somebody carried ransomware into my fake web server, 84 pieces typed with echo. It was three days old, has no public name, and came with a known worm's tool."
date: 2026-12-28 08:45:00 -0500
tags: [honeypot, malware, threat-intel, indicators]
series: "five-fake-servers"
part: 17
---

One of my fake servers pretends to be a Windows web server that hasn't been updated since the beginning of December. That's enough. The hole is called NemesIIS (CVE-2026-142748), and it lets a stranger run commands without a password.

In the last days of December somebody used it to bring me a program. First they told the server to download it. My servers never download anything. So they typed it in: they turned the program into text, cut the text into 84 pieces of up to
7,000 letters, and sent one `echo` command after another. It took less than a minute.

I put the pieces together, in memory, without running anything. It was ransomware.

*This comes from five fake servers I put on the internet in December 2026. Nothing an attacker sends ever runs on them, and they never
download anything. [Here is how they work](/blog/honeypot-failed-the-test/#how-they-work). Links and addresses are defanged (`hxxp`, `[.]`).*

## What it does

I only read it. This is what the program itself says:

- It encrypts databases, backups, virtual machines, documents, pictures, source code and password safes, and adds `.locked` to their names.
- Before that it stops the programs that hold files open or could save you: SQL Server, MySQL, PostgreSQL, Oracle, Veeam, Acronis, Docker, Hyper-V, VMware.
- It deletes Windows' own restore copies.
- It becomes administrator with a public tool that it carries inside, lightly scrambled.
- It looks for the words `gov` and `edu` in names. I don't know whether it spares those, or asks them for more.
- It leaves a note, `!!!READ_ME_TO_RESTORE!!!.txt`, **in English, Korean, Japanese and Chinese.** 72 hours, then they say they publish your files, 1,000 an hour. Pay fast, and it's 30% off.

The ransomware that others have reported for this hole is called Weaxor and Sorry ([Coalition](https://www.coalitioninc.com/blog/security-labs/security-alert-active-exploitation-of-nemesiis-is-underway)) and Mallox
([Bitdefender](https://github.com/bitdefender/malware-ioc/blob/master/2026_12-nemesiis-iocs.csv)). As far as I can tell, this is none of them. In its code it calls itself only `RNSMWARE`.

## How new is it?

The program carries the time it was built: **December 24, in the morning.** (That can be faked, but I see no reason to.) It reached me on the evening of the 27th. Three hours later another honeypot sent the same file to MalwareBazaar, the public malware catalogue. It has no family name there.

I wasn't first. One scanning company had seen it on Christmas Day.

Its Bitcoin address is older than the program. Since December 19 it was paid four times, about 0.1 Bitcoin together, and each time the money was moved on within two days or so. I can't see whether those were victims. The address was in use before this
version existed, so there may be older ones.

## It came by worm

Eleven minutes earlier another machine had done exactly the same: the same commands, the same names, pieces of the same length. It brought a different program, and that one isn't new: by the look of it, an installer for a miner. It contains the name `autohunt.exe`.

On December 14 [ESET](https://x.com/ESETresearch/status/2132531269439197588) described a worm for the same hole and called it NemesIIS Autohunt: every infected web server looks for the next one. As far as I can read the program I got, each server
even hands it to the next one, out of its own `/images/` folder.

So one tool brought both, the worm's program and the ransomware (proven). That it's ESET's worm, and that the same people are behind both, is likely, not certain. And I've found nobody who has written that this worm's tool brings ransomware.

**If your server had the worm, don't think that you got off lightly.** The next thing through the same door may be this.

## The machines that sent it

I'm not naming them. One is in Korea, one in Iran, and both are probably somebody's hacked computers: victims that now carry the programs to others.

## What to do

- **Install December's updates for .NET Framework and IIS, and restart the machine.** Restarting only the web server isn't enough. If the server was open to the internet before that, look for visitors, too: an update doesn't throw anybody out.
- **Keep one backup that the server can't reach.** This program looks for the backup software by name.
- **Look for** `u.b64` and `dl_err.txt` in `C:\Windows\Temp`, `Sync.exe` in `C:\Users\Public`, and `SyncHost.exe` in `C:\Windows\Temp` or your website's `images` folder.
- **If it has already happened:** don't delete `_hostkey.dat` in the root of the drives, and don't reinstall before you have copied the encrypted files somewhere. If a free decryptor ever comes, it will need them. Then tell the police or your country's CERT.

## Indicators

| Indicator | What it is |
|---|---|
| `!!!READ_ME_TO_RESTORE!!!.txt`, `_hostkey.dat`, `.locked` | the ransomware's traces |
| `Global\{3A8F2B71-5C4D-4E9A-8B2F-7D1E6C3A9B54}` | the mark it sets so that it runs only once |
| `45.197.12[.]226` | served it as `/sys/h.exe` (URLhaus knows the address for miners since December 17) |
| `my.robifirex[.]com`, `au.cliudbet[.]com`, `site.cliudbet[.]com` | servers named in the worm's program |
| `bc1qkju6wy5uarkwep24weua8qhupw9t20ywv53puv` | the ransom's Bitcoin address |

| File | Size (bytes) | MalwareBazaar, 2026-12-28 | SHA-256 |
|---|---:|---|---|
| the ransomware | 440,320 | known since 2026-12-28, no name | `6cdfeb9dc32ef974ab798774f799543ad2ea3625915dd57ce935fa51f2815e81` |
| the worm's program, `SyncHost.exe` | 587,776 | EdgeFetch, since 2026-12-25 | `830b211bd4ea45db8a98f2d27a0f4358ccb1ff0a69daa0d2ca908c95f1b500ff` |

{% assign parts = site.posts | where: "series", page.series | sort: "part" %}{% if parts.size > 1 %}
## More from the fake servers

{% for p in parts %}- {% if p.url == page.url %}{{ p.title }} (this one){% else %}[{{ p.title }}]({{ p.url | relative_url }}){% endif %}
{% endfor %}{% endif %}
