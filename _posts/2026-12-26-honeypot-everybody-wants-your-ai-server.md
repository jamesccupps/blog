---
title: "Everybody wants your AI server"
subtitle: "A botnet that hides behind a ring, a crawler that measures models, and a hole used three days after it was published"
description: "A botnet that hides its servers behind a ring of relays, a crawler that measures models, and a ComfyUI hole used three days after it was published."
date: 2026-12-26 09:05:00 -0500
updated: 2026-12-27
tags: [honeypot, threat-intel, ai-security, botnet, docker]
series: "five-fake-servers"
part: 5
---

Put a server with AI tools on the internet, and strangers come by and ask which models it has. Some want free answers. Some want the keys.
Some want the machine itself.

One botnet that hunts for AI keys [has a post of its own](/blog/honeypot-botnet-hunts-ai-keys/). It isn't alone. The fake AI tools drew the most inventive traffic of the
first two days, and as far as I can tell none of the groups here belong to that botnet.

*This comes from five fake servers I put on the internet in December 2026. Nothing an attacker sends ever runs on them, and they never
download anything. [Here is how they work](/blog/honeypot-failed-the-test/#how-they-work). Day one is December 19, and "the first week" ends at midday on
December 26. Unless it says otherwise, the numbers
are from the first 36 hours. Links and addresses are defanged
(`hxxp`, `[.]`).*

## frost: six ways in, one payload, links that expire {#frost}

`94.183.208[.]26` (the Netherlands) came at four of the servers 124 times on day one, mostly the GPU server. It names
itself in its User-Agents (`service-validator/1.0`, `frost-conv`). It tried six ways in, all carrying the same
dropper:

| Way in | How it runs the dropper |
|---|---|
| LiteLLM's MCP "test connection" | an MCP server whose command is `python3 -c <dropper>`, which the test runs |
| Consul's agent API | a health check whose script is the dropper |
| Ray's jobs API ("ShadowRay") | a job whose entrypoint is the dropper |
| Langflow's `validate/code` | Python whose default argument runs the dropper |
| Docker build | a `FROM scratch` image whose only command is its agent |
| Docker create plus copy | a container from an image the fake server listed itself, with the 1.76 MB agent copied in |

The dropper is careful:

- It picks the build for the processor and fetches it from one of five addresses. They are three hosts: the
  attacker's own, on three ports, plus servers in the US and Germany. A fourth host appeared on day five.
- Every link carries `?exp=<time>&sig=<64 hex>`, valid for about 20 minutes. There were twelve different signatures
  in one day. A researcher or sandbox that finds the link later gets nothing. That's an unusual level of care for a
  botnet.
- Before installing, it deletes files and kills processes that carry a rival's markers (`RCE_B64`, `IMPLANTED_OK`,
  `initPts`, `inflateRawSync`). At the time I didn't know whose they were. On day four I found out: they are the
  marks of [the botnet that hunts for AI keys](/blog/honeypot-botnet-hunts-ai-keys/).
- It reports back with a "proof" link carrying the victim's address and port. Its tags and container names carry the
  victim's address too, so the operator files its victims by address.

URLhaus and ThreatFox had listed its address days before it reached me. The one thing I missed was the 1.76 MB agent
itself. At the time, the web traps read only the first 64 KB of an upload, so I have no hash. That's fixed: large
uploads are now read to the end and fingerprinted. It paid off on day three, when two other builds of the agent arrived
through the Docker build route. MalwareBazaar had neither. It has both now, because I shared them. (A seventh way in followed
on day four: a poisoned training file for ComfyUI.)

### What frost did over Christmas {#frost-ring}

At first, nearly every copy of its program was told to call one control server.
Anybody who caught one copy had the address, and could block it or report it. By December 26 that was over. I unpacked 580 of its
orders and put them in a row:

| When (UTC) | Who a victim was told to call |
|---|---|
| December 19 to 22 | `94.183.208[.]26` |
| December 23, evening | the same, and if that fails, one of two relays |
| December 24, night | the relays first, the server itself last |
| December 25 | three to five relays, from a pool that kept changing |
| December 26, just after midnight | **three relays. Its own server isn't mentioned any more** |

The last step is the clever one. There are five relays in a circle, and every victim gets three that stand next to each other. Since
then, 260 of 275 orders fit that pattern, with all five possible sets, and 14 of the other 15 came from a single address. One more
server is named to everybody. So whoever catches a copy learns a part of the network and never all of it. Secret entry points to the
Tor network are handed out in a similar way, for the same reason.

The relays are likely hacked machines themselves. Two of them had attacked my servers before they turned up in the list, and six
carry frost's orders. The same night, frost stopped showing its key in the list of running programs, and three hours later it had
a download method of its own.

It also widened its search. Vite, the developer tool it attacks most, normally answers on port 5173, or 4173 for previews. When that is
taken, it quietly uses the next one. Until December 23, at most 73 addresses a day asked for the ports beside the usual ones. On the
26th it was 523. *(Updated December 27 with the whole day. The day after, it was 164 by 14:40 UTC.)* Of the 236 addresses that have sent me frost's program, 227 look there, so this is very likely frost.

I found nothing public about any of this. It isn't
[PoeLLM](https://www.lumen.com/blog/en-us/canto-incognito-tracking-the-poellm-malware), another botnet on AI servers, which
hides its server's address in a poem.

## LLMScan: a crawler that measures what a model can do

On day two, a home connection in Turkey with the User-Agent `LLMScan/1.0.0 (+authorised LLM service discovery)` spent
five seconds on the build server's AI ports:

- It asked for the model list in five servers' dialects: Ollama, llama.cpp, LM Studio, KoboldCpp and OpenAI-style.
- It ran three tests against `llama3.1:8b`:
  - **Tool calling:** "Call the get_weather tool for the city Istanbul. Use the tool, do not answer in plain text."
  - **Context length:** a long run of "test test test", then "reply with OK".
  - **Liveness:** "Reply with exactly the word PONG, then in one short sentence describe the ocean.", at temperature 0.
- Less than two hours later came `LLMScan/1.0 health-check (authorised endpoints only)`, asking only for the model list.

That's what an LLM-jacking service would do: find open model servers, measure what they can do, keep checking that
they're up, and route other people's prompts through them. A researcher measuring exposed servers would send the
same probes, though, so I can't tell which this is. It may also have noticed a giveaway. On one port, the admin page's
own `/api/` paths, Ollama's `/api/tags` among them, wanted a key, while `/v1/chat/completions` answered without one. A
real server needs a key everywhere or nowhere. Fixed.

Smaller signs of the same market:

- On day one, one address sent "hi" with a limit of 6 tokens. Another sent "1+1", streamed, to exactly the three
  models my fake Ollama lists.
- Shodan asked each of those models for its details. It's cataloguing exposed models.
- A client called `internet-census-mcp-scanner` (17 addresses) sends an MCP `initialize` and
  `tools/list` to any web port, printers included. Censys sends the same. Someone is counting MCP servers.

## A ComfyUI add-on: three days and eight hours

On December 18 at 21:18 UTC, a hole in a popular ComfyUI add-on was published as
[CVE-2026-155917](https://nvd.nist.gov/vuln/detail/CVE-2026-155917). ComfyUI-Easy-Use has a small calculator block. Type a sum,
get a number. The trouble is that it doesn't only do sums: it runs any Python you type.

The first attempt on my fake ComfyUI came on December 22, **three days, eight hours and 33 minutes later.** By the 26th, nine
addresses had tried it, likely four groups. The vulnerability trackers I looked at, a few days old by then, still said that no use
was known.

## React2Shell, a year later, at AI ports

React2Shell (CVE-2025-55182) is the React Server Components flaw disclosed in December 2025. `206.189.18[.]120` tried
it against the GPU server's AI and web ports (Open WebUI, vLLM, Jupyter and others) 40 times in 34 minutes. Two other
addresses tried it against the utility's building-control and PLC web pages. The core of the request, with its
per-attempt marker replaced:

```
{"then":"$1:__proto__:then","status":"resolved_model","reason":-1,"value":"{\"then\":\"$B0\"}",
 "_response":{"_prefix":"var res=process.mainModule.require('child_process').execSync(\"echo R2SHELL_<10 hex>\",
 {timeout:10000,maxBuffer:1048576}).toString().trim();throw Object.assign(new Error('NEXT_REDIRECT'),{digest:`${res}`});",
 "_chunks":"$Q2","_formData":{"get":"$1:constructor:constructor"}}}
```

A vulnerable server runs the command and sends the marker back in the error's digest. There were 49 attempts, each
with its own marker: checks, not attacks yet. My honeypot had no name for this, and its answers said "not
vulnerable", so no second step came. It now plays along, and since then the second step has come. Visitors ran `id`,
listed the running processes and counted the processors, which is a miner's question. One tried to download and run a
script from `185.242.3[.]103` (on Spamhaus DROP).

## Open WebUI: be the first to sign up

On a fresh Open WebUI, the first account to sign up becomes the admin, and admins can add "Functions" that run
Python. Attackers know:

- `141.98.253[.]28` signed up, then added a Function that calls `hxxp://82.47.145[.]94:18080/ouw?h=<target>&n=<id>`:
  proof of code execution, with the target's address. It tried Flowise as well.
- Six addresses signed up as `admin` with throwaway email addresses like `a<number>@x.io`, all with the same password.
- Another signed up with the target's IP address and port inside its email address.

My fake answered every sign-up with an error, which a fresh install doesn't. It now behaves like a fresh install.
Functions are kept as text and never loaded.

## What to do

- **Treat AI tools as servers, not apps.** Finish Open WebUI's setup (make the admin account) before it's reachable, and turn off
  open sign-up. Put Open WebUI, LiteLLM, Langflow, Flowise, n8n, Ray and Ollama behind a login or a VPN.
- **Never put ComfyUI or Jupyter on the internet without a login.** Both are built to run what they're sent. Update ComfyUI's add-ons, too.
- **Don't put a dev server on the internet.** `vite` and `next dev` are for your own machine. Bind them to `127.0.0.1`, and update
  both. Another port doesn't hide it: Vite on 5178 gets found, too.

## Indicators

Addresses are defanged. An address can be a victim's machine, or have changed hands since, so treat a match as a reason to look,
not as proof. Anything an attacker made for one target is left out.

| Indicator | What it is |
|---|---|
| `94.183.208[.]26`, `143.198.134[.]33`, `87.106.142[.]172`, `161.97.68[.]218` | frost: attacker, payload and control servers |
| `158.220.121[.]126`, `164.90.179[.]210`, `167.172.184[.]28`, `167.86.113[.]129`, `159.195.236[.]115` | frost's ring of relays, port 9443, two of them also 443 (since 12-23 to 12-26; likely hacked machines) |
| `5.189.146[.]142`, `167.86.105[.]17`, `167.99.92[.]24` | frost relays on 12-25 |
| `206.189.18[.]120` | React2Shell checks at AI ports |
| `185.242.3[.]103` | React2Shell second step: script download (Spamhaus DROP) |
| `141.98.253[.]28`, `82.47.145[.]94` | Open WebUI takeover and its proof server |
| `0026d5c5b07038556f91b03e22ad938b8c7555b3c0f40f25f12b8efa6189dd9e` | frost's agent key (`--key`) |
| `service-validator/1.0`, `frost-conv` | frost's User-Agents |
| `relay+<address>`, `rl://`, `--key-file`, `--tag vitefix` | in frost's orders and command lines since 12-23 |
| `LLMScan/1.0.0 (+authorised LLM service discovery)`, `LLMScan/1.0 health-check (authorised endpoints only)` | the LLM crawler |
| `internet-census-mcp-scanner` | the MCP census client |

| File | Size (bytes) | MalwareBazaar, 2026-12-23 | SHA-256 |
|---|---:|---|---|
| Day three: frost's agent, first build | 3,189,568 | unknown until I shared it | `140db3a6265e247b3cd3add2dd6614a1c169bbbb83bf1ac05b085a0cd6884df6` |
| Day three: frost's agent, second build | 3,303,216 | unknown until I shared it | `7c18cd7495e9764c0269da1183519a0a5e81638fcd6966750e52b88cc7f479c6` |

{% assign parts = site.posts | where: "series", page.series | sort: "part" %}{% if parts.size > 1 %}
## More from the fake servers

{% for p in parts %}- {% if p.url == page.url %}{{ p.title }} (this one){% else %}[{{ p.title }}]({{ p.url | relative_url }}){% endif %}
{% endfor %}{% endif %}
