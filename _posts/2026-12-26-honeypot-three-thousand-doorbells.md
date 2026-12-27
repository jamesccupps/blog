---
title: "Three thousand doorbells"
subtitle: "Somebody knocked on my servers from 126 countries and never said a word. That and other quiet visitors"
description: "3,168 home connections knocked on my fake servers and never said a word. Plus a phone fraud that hides 38 numbers, and what open proxies are used for."
date: 2026-12-26 09:08:00 -0500
updated: 2026-12-27
tags: [honeypot, threat-intel, research]
series: "five-fake-servers"
part: 8
---

I almost missed this one, because nobody said anything.

In the first week, 3,168 addresses opened a connection to the SSH port, the Telnet port or both, and closed it again
without sending a single letter. They are in 126 countries, with more than a thousand different internet providers. Only six are at a big
cloud company. The rest are mostly ordinary home connections: Ukraine, Russia, Argentina, the US, Brazil. Most of them came once or twice, to
one of my servers, and that was it.

One by one, they're noise. Together they have three things in common. They all open a connection in exactly the same way, down to
the details that differ between operating systems, and those details fit Android. They come at about the same pace day and night,
around 480 a day. And they spread themselves evenly over all my servers.

So this is likely one visitor with a very long list of other people's connections: TV boxes and phones that have somebody's
proxy program in them, often without their owners knowing. Companies rent out networks like that.
[Trend Micro](https://www.trendmicro.com/vinfo/gb/security/news/cybercrime-and-digital-threats/the-rise-of-residential-proxies-and-its-impact-on-cyber-risk-exposure-management)
measured the same connection detail at one of them. What the visitor wants is probably simple: a list of everybody who
answers on SSH and Telnet, made in a way that no blocklist can stop.

*This comes from five fake servers I put on the internet in December 2026. Nothing an attacker sends ever runs on them, and they never
download anything. [Here is how they work](/blog/honeypot-failed-the-test/#how-they-work). Day one is December 19, and "the first week" ends at midday on
December 26. Links and addresses are defanged
(`hxxp`, `[.]`).*

## Seven thousand phone numbers that were 38

One of my fakes is an office phone system. In the first week it was asked to place at least 76,000 calls. Some went to short numbers, looking for
the company's own extensions. The rest went to 7,067 different long ones. That looks like
chaos until you read the numbers from the end.

Office phone systems want a code before they let you call outside: a 0, a 9, sometimes 00 or 011, sometimes something the company
made up. The caller doesn't know it. So it takes one real number and tries it with every beginning it can think of. One number
came with 2,464 different beginnings. Cut the beginnings off, and **38 real numbers** are left behind nearly all of it (7,032 of the 7,067). They are in Israel or
the Palestinian territories, Slovakia, Britain, Mexico, Poland, Italy, the US and a few more places.

This is an old fraud. The numbers belong to lines that pay a share of the call to whoever arranged it, and the company with the
open phone system gets the bill. It has been known for years, and others have
[measured it](https://offseq.com/en/research/the-honeypot-that-gets-robbed/) better than I can.

The nice part is what the numbers give away. The attackers change addresses. They can't change the number that pays them. Three
addresses at three hosting companies dial the same number in London and the same one in Mexico. Three others share two numbers. So a
phone number does what a crypto wallet does for miners: it shows who belongs together.

## What people do with a connection that isn't theirs

Some of my fakes look like machines that pass your traffic on under their own address: an open proxy, and SSH servers that allow
tunnels. In the first week they were asked for 7,881 different destinations, and the list says what such machines are used for.

- **Reading the web in bulk.** One address asked for 7,514 different websites in six days, about 1,100 a day and hardly any twice. Most are
  small: a dental clinic, a tree surgeon, a hotel, online shops. That's a crawler that doesn't want to be seen (likely).
- **Sending mail.** One tried Gmail's mail server about every 62 seconds, for hours at a time. Another went for the mail servers of Japanese
  phone companies.
- **Checking the goods.** Twenty addresses in two blocks try the same twelve destinations, again and again, in three
  proxy languages. They're testing proxies for a list. A list like that gets sold.

None of it went anywhere. My fakes answer, but they don't pass anything on.

## Not every flood is an attack

On day one a sixth server, which I retired the same evening, received 5,004 TLS sessions from 4,701 addresses in five
minutes. 80% of them were in Iran. They weren't attackers. They looked like people's censorship-circumvention apps,
which hide inside requests to allowed names, still trying to reach a VPN server that had used the address before me
(cloud providers recycle addresses). I'm keeping only counts here. These are ordinary people in a country where using
a VPN can be dangerous. My desktop's analysis called the traffic "template injection", which was wrong.

## Industrial control: a survey, not an attack

The first servers spoke a few industrial protocols from day one. The fake utility joined that evening, so it saw 15 of
the first 36 hours. Nearly all of its traffic was reading:

- **Identity reads** came over every protocol it speaks:
  - Siemens S7 reads from Palo Alto's scanners;
  - Modbus device ID;
  - EtherNet/IP identity;
  - BACnet, where one reader asked a "device" for its vendor, model, firmware and location;
  - Niagara Fox hellos;
  - OPC UA endpoint lists;
  - a tank-gauge query;
  - KNX and LonWorks probes.
- **The deepest reads:**
  - an IEC 104 "general interrogation" ("send me every point") from ten addresses on seven networks: research
    scanners (Shodan, ONYPHE, Shadowserver, Internet Census), four at one British host, and two others;
  - a Schneider UMAS identity read;
  - a CODESYS runtime probe followed by a second request.
- **One control frame:** an IEC 104 "stop data transfer", which pauses the data stream but changes nothing.
- **Nobody wrote to a point or an output.** The 577 sessions on the protection relay's Telnet console were mostly
  password bots typing `root` and `admin` at a relay prompt.

That matches the common picture: industrial ports are surveyed constantly and attacked rarely. After the first week it still does: I have
seen no command that would have changed something.

*(Added December 27.)* The day after the first week, somebody did break in, not through an industrial port but through the web server behind a control screen (NemesIIS). For fourteen minutes they worked by hand,
and they didn't care about the machines at all. They asked for the domain controller, the administrators, the shares and the saved passwords. To them the factory was a way into the office.

## Smaller things

From the first 36 hours:

- **The phpinfo upload race.** One address sent 1.1 MB uploads to twelve phpinfo-style pages. It's an old trick. You
  upload a big file to a page that prints `phpinfo()` and read the temporary file's name off the page. Then a separate
  file-inclusion bug has to run it before PHP deletes it.
- **Telegram and SMS modems.** Fifteen addresses ran the same script, and by day five it had come from 38 networks. It ran a MikroTik command, then listed Telegram
  Desktop session folders, GSM and USB modems, and SMS spool folders. A stolen Telegram session is somebody's whole account,
  and a server with a modem can receive the codes that banks and apps send.
- **An Ethereum wallet check.** One address called `eth_accounts`, then `eth_getBalance` and `eth_getCode` for two
  accounts. That's the check for a node with an unlocked wallet.
- **A downloader that saves its password.** Three addresses, on three servers, each fetched a program, ran it with a long
  encrypted argument, and saved the password they had used into `/tmp/.opass`. I found no public write-up of that file.
- **Research.** An address in a German research network connects to one server's SSH once an hour, offers a new public
  key each time, and leaves. That looks like academic research on SSH keys, not an attack.
- **IPv6.** There were no IPv6 attackers at all, though one server has an IPv6 address.
- **Payload servers on no list.** Three servers named in attackers' download commands were on neither URLhaus nor ThreatFox, nor
  on Spamhaus DROP, when I checked on 12-20: `47.116.125[.]38`, `60.205.215[.]190` and `185.65.245[.]140`. URLhaus has had
  the first since 12-22, three days after I saw it. The other two are still on none of them (checked on 12-23).

From the rest of the first week:

- **AI helpers have become accounts to guess.** By day five, thirty addresses in 29 networks had tried the same 12 passwords
  for the users `claude` and `hermes`. [The network that checks whether a server is real](/blog/honeypot-failed-the-test/) also tries `codex`, `openclaw`, `clawdbot`, `cursor`,
  `agent` and `ai`.
- **Your server's name is a password.** Four addresses guessed passwords made from my servers' made-up names. Say the server
  is called `web-db7`. Then the guesses go `web-db7`, `Webdb7!`, `db7`, `Web-Db7$`, and so on, 1,972 of them from one address. They only tried
  SSH, which doesn't show a server's name before you're in. So they had it before they came, likely from a service that scans the whole
  internet.
- **A password for one day.** On December 25, for twelve hours, 325 machines, mostly rented servers, each tried to sign in as `root` with
  `kK8tvY4vmZ`. Then they stopped, and nobody had tried it again a day later. A web search finds nothing about it.
- **A link for every try.** One group (`138.124.79[.]202`) puts a new link into every single attack. It used about 25 different
  holes, sent through 43 other machines, and deletes its folder afterwards.
- **A label for every kind of victim.** Another group's link ends in the product it was made for: `?t=plone`, `?t=robustel`. It came from 77
  addresses.
- **An implant that thinks about tomorrow.** A program for routers (sent by `92.118.39[.]10`) gives points to every place it could store itself, and places that
  survive a restart get more. Most router malware is gone after a restart.
- **18 ways to say "shell".** On the utility's fake protection relay, one visitor tried `shell`, `enable`, `start shell`, `set shell` and so
  on, with a mark after each one to see which had worked.
- **No Christmas break.** I count the addresses that pause to think between commands. 186 on the 23rd, 187 on Christmas Eve, 155 on
  Christmas Day.

## What to do

- **Be careful with cheap TV boxes and "free" VPN or proxy apps.** Some of them rent out your internet connection, and then strangers do
  their knocking from your address.
- **If you have an office phone system,** limit calls abroad, and ask your provider for a daily maximum.
- **Don't build passwords from the machine's name,** the company's name or the year.

## Indicators

Addresses are defanged. An address can be a victim's machine, or have changed hands since, so treat a match as a reason to look,
not as proof. Anything an attacker made for one target is left out.

| Indicator | What it is |
|---|---|
| `138.124.79[.]202` | a new link for every try |
| `syncnode.ddnss[.]de` | the loader with a label for each product |
| `62.105.220[.]51` | loader of the router implant that picks its disk |
| `60.205.215[.]190`, `185.65.245[.]140` | payload servers on no list (12-23) |
| `47.116.125[.]38` | payload server (URLhaus since 12-22) |
| `/tmp/.opass` | the password a downloader saves after running |
| `root` with `kK8tvY4vmZ` | the password of one day (12-25) |

{% assign parts = site.posts | where: "series", page.series | sort: "part" %}{% if parts.size > 1 %}
## More from the fake servers

{% for p in parts %}- {% if p.url == page.url %}{{ p.title }} (this one){% else %}[{{ p.title }}]({{ p.url | relative_url }}){% endif %}
{% endfor %}{% endif %}
