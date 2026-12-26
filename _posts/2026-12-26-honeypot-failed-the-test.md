---
title: "My honeypot failed an attacker's test"
subtitle: "It asked sixteen quick questions to see whether the machine was real. I got about ten of them wrong"
description: "An attacker's script checks whether a server is real before it bothers. My fake servers failed ten of its sixteen questions. Here is the whole list."
date: 2026-12-26 09:01:00 -0500
tags: [honeypot, threat-intel, botnet, research]
series: "five-fake-servers"
part: 1
---

I put five fake servers on the internet (two at first, five by the end of the first day). Each one pretends to be something
worth breaking into: a GPU server running AI tools, a homelab, a build server, a box that runs a building's cameras and
controls, and the control network of a small water and power utility. None of it is real. Every service is an imitation that
answers just well enough to see what an attacker does next.

In the first week they logged about 4 million sessions and almost 2 million scans, from about 82,000 addresses in 169 countries. Most of
that is Telnet bots trying the same few passwords over and over. A small part is something else, and I'm writing it up in a series of posts. This is the first.

It's also the most embarrassing one. One visitor didn't try to break anything at first. It asked my servers whether they were real, and they gave
themselves away.

**About the numbers.** I went through the first 36 hours line by line (2026-12-19 01:18 to 2026-12-20 13:52 UTC: 454,114
sessions and 228,331 scans, from 48,462 addresses in 127 countries). This post is about that window, and says so when
something came later. Day one is December 19.

## How the honeypots work {#how-they-work}

- **Every service is fake.** SSH and Telnet lead to a pretend shell. There are web admin pages, Docker and Kubernetes
  APIs, databases (MySQL, PostgreSQL, Redis, SQL Server), AI model servers, Windows file sharing, camera and DVR
  protocols, and industrial protocols.
- **They play along.** If an attacker asks "did my exploit work?", a honeypot may say yes. If it tells the pretend
  shell to download something, the shell says it did. That's how I get to see the next step.
- **Nothing an attacker sends ever runs, and nothing is ever downloaded.** When a file is uploaded, the honeypot
  records its SHA-256 fingerprint. Since day five it also keeps one copy for study, scrambled so it can't run or be
  opened. Files from before that can still be read back from the servers' raw packet captures. Copies and captures stay
  on my own machines. When MalwareBazaar doesn't
  know a file, I rebuild it from the capture and share it with MalwareBazaar, so people who analyse malware can look.
  For files that nobody knows, I can give you their hashes and how they arrived, but not what they do.
- **Some pages and files hold bait:** passwords and tokens unique to each visitor. If one turns up later somewhere
  else, I know which visitor it was given to.
- **A collector gathers everything,** and my desktop does the deeper analysis: fingerprints of the attack tools,
  campaigns across addresses, and lookups in MalwareBazaar, a public malware catalogue. I also check addresses against
  abuse.ch URLhaus and ThreatFox and Spamhaus DROP.

I'm leaving out the servers' addresses and names, the exact bait, exact times, and any marker an attacker made for one
target, so this post can't be used to pick the honeypots out of anyone's logs. Links and addresses are defanged
(`hxxp`, `[.]`).

## The network that asks first

One network signed in, ran sixteen quick commands that measure whether
a machine is real, and my honeypots failed about ten of them. Its checklist is one of the most useful things they have collected.

`77.239.124[.]0/24` is a block of 256 addresses, announced since July 2026 by AS198364. That network's registry
entry says it serves hosting customers, so I'm naming the block, not the company. 36 of its addresses reached the
honeypots, on all five servers, with 11,275 sessions across both days. Every SSH connection used the same Go client.

It runs like a small company. Most addresses did one job each:

| Job | Addresses | What it does |
|---|---:|---|
| Password guessing | 17 | The whole block made 8,262 sign-ins with 8,210 different user/password pairs, so almost nothing repeats. Each address takes one server and about 500 pairs, then stops, and another address carries on elsewhere. |
| Realness check | 3 | The script below, after guessing a password that worked |
| Docker loop | 1 | The same "download and run" in the same container, 882 times in 32 hours |
| Android TV-box loader | 1 | A downloader pushed over the Android debug port |
| SSH download-and-run | 1 | Signs in as root and fetches a script |
| Payload host | 1 | Serves router malware ("spider"). It never visited me itself |
| Knocking | 5 | Connects to VNC, Telnet or remote desktop, sometimes types `echo hello` |

Eight more only connected and left. The Docker loop never ends because my fake never runs
the download, so the bot keeps coming back to finish a job that never finishes.

## The check

After signing in, three of the addresses ran the same commands, disconnected, and signed in again a few seconds later:

```
uname -s -v -n -r -m
if command -v find >/dev/null 2>&1; then find / -maxdepth 4 -xdev -type f 2>/dev/null | wc -l; else echo FIND_MISSING; fi
ls /proc | wc -l
cat /proc/uptime
wc -l /proc/net/tcp | awk '{print $1}'
nproc
grep -c ^processor /proc/cpuinfo
cat /proc/version
uname -a
ls /proc | grep -E '^[0-9]+$' | wc -l
cat /etc/passwd | wc -l
awk 'NR>2 {c++} END {print c+0}' /proc/net/dev
cat /var/log/auth.log /var/log/secure /var/log/messages | wc -l
cat ~/.bash_history ~/.ash_history ~/.sh_history | wc -l
ls -d /usr/share/cowrie /opt/cowrie /opt/kippo
for d in /tmp /var/tmp /dev/shm; do echo ok > "$d/.cache_<random>"; done
--- signs in again ---
for d in /tmp /var/tmp /dev/shm; do [ -f "$d/.cache_<random>" ] && cat "$d/.cache_<random>"; done
for d in /tmp /var/tmp /dev/shm; do rm -f "$d/.cache_<random>"; done
```

It scores how lived-in the machine is: files, processes, open connections, log lines, shell history. It looks for
Cowrie and Kippo, the two best-known open-source honeypots, by their install folders. And it checks whether a file
written in one session is still there in the next, because many honeypots reset between sessions.

It ran three times on day two, from three different addresses: once on the homelab, twice on the build server. Here is
what my honeypots answered:

| Check | My honeypot | A real server |
|---|---|---|
| Files within four levels of `/` | **0** | a few thousand |
| Entries in `/proc` | 21 | 150-400 |
| Running processes | **8** | 100 or more |
| `/proc/uptime` | **went backwards** between the two build-server checks (I had restarted the honeypot in between) | only grows |
| `nproc` vs `/proc/cpuinfo` | **8 vs 16** | the same number |
| The two `awk` one-liners | **nothing at all** | a number |
| Lines in `/etc/passwd` | 13 | 30-40 on Ubuntu |
| Lines in the system logs | **0** | thousands on an internet-facing machine |
| Shell history | 0 | varies |
| Cowrie or Kippo folders | none | none |
| Marker file still there | **in 2 of 3 folders** | all 3 |

That's about ten giveaways in sixteen commands. None of the three addresses signed in again afterwards. The network
as a whole kept going: its password guessing and its Docker loop never stopped. I can't see what its operator
decided. What I can see is a precise list of what to fix.

It's also a reminder of what this network is. The whole /24, and the server its Docker loop downloads from, are on
Spamhaus DROP ("Don't Route Or Peer", a list of networks run by criminals). Nobody needs a honeypot to block it. What
the honeypot adds is how it works.

## What I changed

The fake machines now look lived-in. Their disks look like a real server's, they have a full process table, logs that
grow by the hour and a shell history. The CPU counts agree everywhere, `find` and `awk` work, the uptime only grows,
and files stay put between visits. I'm not going to list exactly how, for obvious reasons. Before deploying, I ran
the same sixteen commands, and about thirty more checks, against every fake machine, and they all pass.

I didn't have to wait long to find out whether that was enough.

## Day three: it came back

This falls after the 36 hours, but it finishes the story.

Within a day of the fixes, the check ran three more times, from three new addresses: once on the homelab, twice on the
build server. The sixteen commands were the same, word for word. This time the answers held up, and the script kept
going. It ran seven more commands that I hadn't seen before:

- five that size up the hardware: the number of processors, the uptime, the processor model, and the graphics card's
  name and count;
- one that writes the password that had just worked into a small file, in three folders;
- one that downloads a program to `~/.sysmonitor`, trying `curl`, then `wget`, then a raw connection from the shell
  itself.

On day two, every run had stopped after the sixteenth command. So the check looks like a gate: fail it, and you never
see the rest. That's my reading of six runs, not something I can prove.

The second half caught me out three more times. My fake `awk` choked on the uptime arithmetic. The processor lookup
printed a shell error. And the raw connection printed its own request on the screen instead of sending it. Those are
fixed too.

A few hours later, other addresses in the same block started delivering. They signed in with default passwords and asked
about the processor and graphics card. They stopped rival miners and cleared out the temporary folders. Then they copied
in two programs over the SSH connection itself, which works even on a machine that can't reach the internet. Finally
they told the server to start one of them, and to wipe the command history. It happened more than 40 times on day three,
from seven addresses, on three of the servers:

- **A 29,257,168-byte program**, saved under a random name in `/var/tmp`. MalwareBazaar calls it a coin miner, first
  seen on December 13.
- **A 1,008,928-byte program**, saved as `/tmp/cache`. MalwareBazaar tags it `diicot`, the name of a cryptojacking
  group known for breaking in over SSH with weak passwords. A tag is someone else's label, so that's a hint, not an
  identification.

As always, nothing ran: the fake server only said it did. The delivering addresses never ran the check themselves, so I
can't say that passing it is what brought them.

On day five it was still going. By then the check had run ten times in all: the three that failed, and seven since
the fixes, which all went through to the end. And 24 addresses in the block had delivered the same two programs.

They found mistakes of mine too. The fake server listed four expensive graphics cards in one command and none in
another. And when they wiped the history, it printed the history instead.

## Other ways attackers test for a fake

That network wasn't the only one checking.

### A careful actor behind Tor, given away by its own key

Six SSH sign-ins came through Tor, from six different exit relays. Tor hides the address. But before trying a
password, the client offered its own SSH public key, and my honeypots record offered keys. The six sessions used two
keys between them, so it's the keys, not the addresses, that tie them together.

- **The first key** uploaded two tiny Linux programs, 512 and 348 bytes, ran each one and deleted it. MalwareBazaar
  tags both `cowrie` and `honeypot`: they're honeypot detectors. A real machine runs them; an emulated shell can't. The
  first time, my honeypot failed in an obvious way (it saved the upload as a folder). The second time, after a fix,
  the program "ran" and printed nothing. A real run probably prints something, so I most likely still fail this one.
  I can't know without running it, and I don't run things.
- **In between, the same key came back twice** just to see whether the server would forward traffic (a tunnel to
  google.com:443). Proxy testing and honeypot testing seem to be separate jobs.
- **The second key** uploaded a 1.5 MB ARM program that MalwareBazaar calls Mirai, then killed the SSH servers, which
  locks out the owner and rival bots. MalwareBazaar also tags the file `Torii`. Torii was a separate 2018 botnet,
  which Avast said was not a Mirai offshoot and named after the Tor exit nodes its attacks came from. The tag here most
  likely just means this file arrived through Tor.

Its other questions showed my honeypot's mistakes at the time. `ps` listed a process called `LC_ALL=C`. `getprop`
answered as an Android TV box on what claimed to be a Linux server. `passwd --help` "changed the password" for a user
named `--help`. `$OSTYPE` was empty. All fixed now.

### A password walk, three words an hour

Three addresses on one small UK hosting network all claimed to be PuTTY. Their SSH fingerprints show two different
libraries behind that same banner, so for at least one of them the banner is fake. One of them signs in as `admin`
about once an hour with exactly three passwords, first at one server, then at another 12-13 minutes later. Each visit
takes the next three words of a dictionary, working backwards from Z to A:

| Visit | Passwords |
|---|---|
| 1 | catalyst, carwash, carthage |
| 2 | carol1, carissa, bunnys |
| 3 | bumblebe, buggy, buckbuck |
| 4 | broodwar, brenda1, boswell |
| ... | ... |
| last that day | avengers, atlanta1, asssss |

At three words an hour per server, it never trips a lockout. Once in, it opens an SSH tunnel to a server in France
and sends nothing through it. The tunnel is the test: it's collecting SSH servers that will relay traffic.

This one caught a real flaw. My honeypot was too easy to get into, so this address got in as `admin` with 20
different passwords on one server and 21 on another. A real server has one password per account. That's fixed.

### "Do you answer everything?"

Small checks are everywhere. Requests for `/nope_zz9x`, `/zz_nope_9x` and `/__nonexistent_probe_404_check__` ask
whether a server answers every path with "200 OK", a classic honeypot giveaway. Mine said 404, as a real server would.

### Five countries, one question each, seven seconds

On day five, my fake Kubernetes server was asked five questions in seven seconds. They came from Paraguay, Brazil, Iraq,
France and Kosovo, all from ordinary home and mobile connections, and I had never seen any of the five before.

Four of the questions were normal: which programs run here, are you healthy? The fifth asked for a page called
`bogus-xyz-ctrl`. That page doesn't exist anywhere. It's a control: if a server says yes to that too, it says yes to
everything, and it's a fake.

All five requests were the same down to the letter, including one mistake. They claim to be `curl/8.0`, but the real
curl always gives three numbers, like 8.5.0. So this is most likely one script that says it's curl and sends each
question through a different borrowed connection. If you only look at one address at a time, you see five people who
each asked one thing.

The network at the start of this post does the same kind of testing with sixteen questions, always from the same few
addresses. This one is much better at hiding.

### Forty questions before the first theft

On day four, `151.241.178[.]36` made 11,931 visits to one server's SSH, and the first ones were an exam. What's my process
number, and what is it after a pause? Does the running time agree with the clock? What's the file number of the top folder?
How many kernel threads are there? What does the shell make of `{1..3}`?

Each answer is easy on a real machine. Together they are hard to fake, because they have to agree with each other. Only
after about forty of them did it start collecting keys, command histories and cloud logins. It numbers its questions in blocks,
and I found nothing public about them.

## If you run a honeypot

- **Run those sixteen commands on it.** If two of them disagree, somebody has already noticed.
- **Make the answers agree with each other.** A wrong number is a small thing. Two different numbers for the same question are a giveaway.
- **Keep files between visits,** and never let the uptime go backwards.

## If you run a real server

- **Use Spamhaus DROP.** It would have stopped the whole checking network and several of the payload hosts here. Block both
  ways: blocking who knocks is half of it, and blocking where a break-in would call home is the other half.
- **Turn off password sign-in for SSH** and use keys, for the account you made for your AI helper too. Turn off Telnet and the Android debug port.

## Indicators

Addresses are defanged. An address can be a victim's machine, or have changed hands since, so treat a match as a reason to look,
not as proof. Anything an attacker made for one target is left out.

| Indicator | What it is |
|---|---|
| `77.239.124[.]0/24` | the checking network (Spamhaus DROP): guessing, realness checks, Docker loop, a "spider" payload host |
| `93.152.221[.]227` | its Docker loop's download server (Spamhaus DROP) |
| `103.160.59[.]94` | where the check's second half downloads from (ThreatFox) |
| `2.57.121[.]25`, `62.210.131[.]144:2535` | slow password walk and its tunnel test target |
| `151.241.178[.]36` | the forty questions |
| `SHA256:A9Qq5IIkjtVqqeGcNK51q/2+QOjW+ZWuEd8c7copLBs` | SSH key of the Tor actor that uploads honeypot detectors |
| `SHA256:yVjsMRgAP4zSvtCTKqUSJESlE1wGWjQU4FuxMKUYKxY` | SSH key of the Tor actor that uploads Mirai and kills `sshd` |
| `/var/tmp/.p` | the checking network's Docker loop download |
| `~/.sysmonitor` | the download at the end of its check |
| `/var/tmp/<8 random letters>` together with `/tmp/cache` | its miner and the `diicot` file, copied in over SSH, then started |

| File | Size (bytes) | MalwareBazaar, 2026-12-23 | SHA-256 |
|---|---:|---|---|
| Honeypot detector | 512 | `cowrie`, `honeypot` | `e374a7ad447d2cf791ecae122894a51ba723901ea132e7fa16cd47c44e4a1769` |
| Honeypot detector | 348 | `cowrie`, `honeypot` | `f74a8b06db4f8f48f4a19ea5c01bade2a0dfb9290c4ed04a3f1a3eaa298a843d` |
| Mirai over Tor | 1,485,440 | Mirai (also tagged `Torii`) | `af1b818c2fd2a5f57b1621281bafc03b551280b14952213ae7f72881be43d2fc` |
| Day three: the checking network's miner | 29,257,168 | CoinMiner | `60e4d7dda63d7b6bb3af36361b2fae0087d2370f29da9d3f9022f3a6684782f0` |
| Day three: its `/tmp/cache` | 1,008,928 | tagged `diicot` | `0980b29bdac6b74fb3a4875a3215373c4ea392bc4a60a7bf931ad888ba063741` |

{% assign parts = site.posts | where: "series", page.series | sort: "part" %}{% if parts.size > 1 %}
## More from the fake servers

{% for p in parts %}- {% if p.url == page.url %}{{ p.title }} (this one){% else %}[{{ p.title }}]({{ p.url | relative_url }}){% endif %}
{% endfor %}{% endif %}
