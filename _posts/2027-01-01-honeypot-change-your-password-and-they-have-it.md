---
title: "Change your password, and they have the new one"
subtitle: "A gang swaps the command you'd reach for first after a break-in. It looks and talks exactly like the real one"
description: "One gang replaces the passwd command on servers it has hacked. Whoever changes the password hands it over. How to tell, and what to do first instead."
date: 2027-01-01 09:55:00 -0500
updated: 2027-01-01 20:57:00 -0500
tags: [honeypot, malware, linux, incident-response]
series: "five-fake-servers"
part: 33
---

Somebody has broken into your server. What do you do first? You change the password.

There's a gang that has thought of that.

*This comes from the fake servers I put on the internet in December 2026. Nothing an attacker sends ever runs on them, and they never
download anything. [Here is how they work](/blog/honeypot-failed-the-test/#how-they-work).*

## The program

It's called Diicot, a name it gave itself. It guesses SSH passwords, moves in, and mines cryptocurrency. Companies like [Akamai](https://www.akamai.com/blog/security-research/mexals-cryptojacking-malware-resurgence) and
[Wiz](https://www.wiz.io/blog/diicot-threat-group-malware-campaign) have written about it, and it was there on the third day of my honeypots, from the same small network as [the visitors who tested whether I'm real](/blog/honeypot-failed-the-test/).

Since December 26 the gang has had a new version. It brought it to my fake servers 190 times. Nothing runs there, so for six days I had a 29-megabyte file and no idea what it does.

On January 1 I let it run, in a computer that's made to be infected and that can't reach anything. I got to watch.

## Three seconds

That's how long it takes until the machine is theirs. It

- throws out the scheduled jobs of the administrator, and other people's miners;
- makes a new user called `node`;
- gives that one, and *every user who was already there*, the right to do everything;
- leaves its own SSH key with each of them;
- and locks those files, so that you can't simply delete them.

And then it does something I had to read twice. It renames `passwd` to `passwd.orig`, `chpasswd` to `chpasswd.orig`, and puts one program of its own in both places.

`passwd` is the command that changes a password on Linux. `chpasswd` does it for scripts.

## The copy

I unpacked the new `passwd` and read it. I didn't run it. It's a careful piece of work: the same questions as the real one ("New password:", "Retype new password:"), the same help text, the same complaint when the two don't match. At the end it says
*all authentication tokens have been successfully updated*. And that's true. It really changes your password.

It also holds something that no `passwd` needs: the address of a server on the internet, and a web address with a gap in it. The gap is where your new password goes.

**So the one thing everybody does after a break-in hands the attackers the new key.** Use the same password somewhere else, and they have that one, too.

**Update, January 1, evening:** when I published this in the morning, I had only read that in the program, and I said so here: I hadn't *seen* it send a password. Now I have. In my closed-off computer, a made-up administrator typed `passwd` and a new password. Within seconds it was on its way to their server, readable for
everybody along the way. On the screen, everything looked fine.

I have three versions of this program by now. It was the same with each of them.

The trick itself is old. Hidden tools have been swapping system commands since the nineties. I haven't found anybody who describes it for this gang, though. *(Two searches.)*

## The rest of the morning

- **It moves house every minute.** Every 60 seconds the program moves to a folder with a new made-up name, and changes the scheduled jobs to match. Find it, blink, and it's gone.
- **It calls in every minute,** to that same server. It says one Romanian word, the one for chocolate, then your server's name, and waits ten seconds. Most likely for orders.
- **It tries the neighbors.** In five and a half minutes it knocked on SSH doors in its own network 117,248 times. Your other machines are next.
- **And it mines.** That's what it's all for. The coin is called Zephyr.

## What to do

If you think that somebody got into a server:

1. **Don't change the password there.** Not first, and not on that machine.
2. **Cut it off from the network,** or start it from your provider's rescue system.
3. **Look from there** (the disk is usually mounted under something like `/mnt`): `ls -l /mnt/usr/bin/passwd* /mnt/usr/sbin/chpasswd*`. A file that ends in `.orig` doesn't belong there.
4. **Set the machine up anew.** With a stranger's key in every account, cleaning isn't enough.
5. **Then choose new passwords,** on the new machine. Also for everything else where you used the old one.

Did you already change it on a hacked machine? Then treat the new password as stolen.

And before anything happens:

- **Turn off password sign-in for SSH** and use keys. This gang gets in by guessing, and only by guessing, as far as I can see.
- **Ask your system now and then whether its programs are still the original ones.** On Debian and Ubuntu: `dpkg -V passwd`. No answer is the good answer. On a machine that's already hacked you can't rely on it.

## What I got wrong

My sandbox reported: "It hides." There was a folder on the disk that the running system hadn't shown. I nearly wrote that here.

Then I looked at the clock. The folder was created two tenths of a second *after* the sandbox had finished looking. It wasn't hidden, it was new. This program doesn't hide at all. It's just never at home.

## Indicators

The addresses are left out.

| Indicator | What it is |
|---|---|
| `/usr/bin/passwd.orig`, `/usr/sbin/chpasswd.orig` | the real commands, put aside |
| `0661104035c3875f0e50890fcb09c74de8fc798234fb70e4899f7729c9d6c620` | the false `passwd` and `chpasswd` (SHA-256), 59,396 bytes |
| `ce6c5a26740e8195579219cb0899db03740af6d78d7647433e011c3e11a4ab0a` | the whole program, 29 MB |
| `c18b80247989708fed353873bfe057d4abf973aafa0146495ea4a581c90f58f2` | its newest version, since January 1, 29 MB |
| `/usr/bin/ssshd` (with three s), `myservices.service` | how it comes back after a restart |
| `/var/tmp/<8 letters and digits>/7a683381` | where it lives for the next minute |
| a user `node` that you didn't make, and a file for every user in `/etc/sudoers.d/` | its back doors |
| `ElPatrono1337` | the label of its SSH key |
| a connection to port 222, every 60 seconds | its call for orders |
| a connection to port 1010, right after a password was changed | the new password, on its way |

{% assign parts = site.posts | where: "series", page.series | sort: "part" %}{% if parts.size > 1 %}
## More from the fake servers

{% for p in parts %}- {% if p.url == page.url %}{{ p.title }} (this one){% else %}[{{ p.title }}]({{ p.url | relative_url }}){% endif %}
{% endfor %}{% endif %}
