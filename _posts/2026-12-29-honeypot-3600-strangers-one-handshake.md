---
title: "3,600 strangers with the same handshake"
subtitle: "A third of everybody who tries my SSH doors is one botnet, and one line of a firewall rule finds it"
description: "They came from 3,600 addresses and claimed to be 157 different programs. Their SSH handshake gave them away. With a detection rule I tested."
date: 2026-12-29 16:27:00 -0500
tags: [honeypot, ssh, botnet, detection]
series: "five-fake-servers"
part: 22
---

If you have a server on the internet, you know the noise. Somebody tries `root` and `123456`. A few seconds later somebody else tries `root` and `qwerty`. It never stops, and every line in the log has another address. You could think the whole world is bored.

I had 11,207 addresses like that at my SSH doors in ten days. **About 3,600 of them are the same botnet.** I had counted five.

*This comes from the fake servers I put on the internet in December 2026. Nothing an attacker sends ever runs on them, and they never
download anything. [Here is how they work](/blog/honeypot-failed-the-test/#how-they-work).*

## What gave them away

First it was the rhythm. I looked for addresses that come like clockwork, and found dozens that seemed to have nothing to do with each other: a server in Germany, one in the Dominican Republic, a line in France. Each of them came nine times, about eight minutes apart, and then stopped. Others did eleven. Why nine?

Then I looked at what they call themselves. An SSH program says its name before anything else, `OpenSSH_9.6` or so. These gave a different one at every visit: 9.6, then 7.4 on a Raspberry Pi, then 6.0, then 9.2 on Debian. No computer changes its SSH version every eight minutes. I counted 157 names.

So they lie about the name. But after the name comes the handshake: a list of the encryption methods the program knows, in its order of preference. The order comes from the program's code. Hardly anybody thinks of changing it.

The checksum of that list is called [HASSH](https://github.com/salesforce/hassh). All these strangers have the same one:

`f02b0c4629050efa53687c1acd216b58`

## Whose is it?

3,817 addresses came with that handshake. 3,619 of them changed their name at least three times. Together they made 172,304 visits.

A few of them got in, because on my servers that's the idea. What they did then answers the question:

- **All 213** machines that ran a certain test script, marked `__SSHB_0__`, have this handshake.
- **All 29** that installed [Outlaw's](https://www.elastic.co/security-labs/outlaw-linux-malware) newest backdoor have it.
- **47 of the 50** that left Outlaw's SSH key, `mdrfckr`, have it.

So Outlaw's machines have this handshake. *(Sure.)* Is everybody with this handshake Outlaw? *(Likely. The handshake belongs to a program library, and somebody else may use the same one.)*

In May, a [SANS diary](https://isc.sans.edu/diary/32986) listed three handshakes of the same campaign, from older versions of its library. This one isn't among them, and I found it nowhere else. They seem to have updated.

## Why nobody notices

It's a clever way to guess. A machine tries nine or eleven passwords, eight minutes apart, or about thirty within half an hour. Then it stays away, half of the time for more than a day. In a sample, 83 % of the name-and-password pairs came up only once in the whole swarm. So somebody divides the work.

Tools like fail2ban block an address after a few tries. By then it's gone anyway, and the next stranger takes over. They come from ordinary rented servers: the most are in Singapore, China and the US. Their owners don't know. They're victims.

## A rule that finds them

[Suricata](https://docs.suricata.io/en/latest/rules/ssh-keywords.html) can read the handshake. In `suricata.yaml`, under `app-layer`, `protocols`, `ssh`, set `hassh: yes`. Then:

```
alert ssh any any -> any any (msg:"SSH client with the handshake of Outlaw's swarm"; flow:to_server; ssh.hassh; content:"f02b0c4629050efa53687c1acd216b58"; sid:9000001; rev:1;)
```

I ran it on three recorded visits with Suricata 7.0.10, and it caught all three. Start with `alert`, not `drop`, and look at what it finds for a week: a program of yours could use the same library.

It sees them before the first password.

## What I got wrong

I had filed 15 of these machines under "a new test for forgetful machines", 5 under "Outlaw" and thousands under "noise". The data was there all along. I was counting addresses, and that's exactly what they want you to count.

## What to do

- **No passwords for SSH.** Keys only: `PasswordAuthentication no`. Then 3,600 machines can guess until they rust.
- **Or put SSH behind a VPN.** Then they don't even see a door.
- **If your own server shows up in somebody's log,** look for `mdrfckr` in `authorized_keys`, and for a hidden folder called `.configrc` followed by a number.

{% assign parts = site.posts | where: "series", page.series | sort: "part" %}{% if parts.size > 1 %}
## More from the fake servers

{% for p in parts %}- {% if p.url == page.url %}{{ p.title }} (this one){% else %}[{{ p.title }}]({{ p.url | relative_url }}){% endif %}
{% endfor %}{% endif %}
