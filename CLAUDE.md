# blog (CUPPS.LOG): notes for Claude Code

James's blog, served by GitHub Pages at https://jamesccupps.github.io/blog/ from this repository
(`jamesccupps/blog`, `main`, "deploy from a branch": GitHub builds it with Jekyll 3.10 / the `github-pages` gem,
so only the plugins that gem allows work; no Actions workflow of our own). README.md is the user's guide to posting;
keep it current. Created and published 2026-12-11 (public repository, Pages source: `main`, `/ (root)`).

## Rules

- Never publish a post James hasn't seen. Text for a post comes from James; show the final Markdown and get James's OK
  before committing it to `_posts/`. Fixes to the site itself still get James's OK before a push (public repository).
- Commit as `James Cupps <148652101+jamesccupps@users.noreply.github.com>`, like the hub.
- James is described as a facilities director: no employer, city or state anywhere on the site.

## How it fits together

- Posts: `_posts/YYYY-MM-DD-slug.md`, address `/blog/slug/` (`permalink: /:title/`). The write page (`write.html`,
  `/blog/write/`, `noindex`, out of the sitemap) opens github.com's own editor with
  `/new/main/_posts?filename=…&value=…`, the front matter filled in (title, date with the local offset, and
  description, tags and `published: false` when given).
- Search tags are written by hand in `_includes/head.html` (not jekyll-seo-tag), to keep the hub's limits:
  `<title>` 60 characters or less (the " · CUPPS.LOG" suffix drops off a long title), description 160 or less,
  canonical, `og:*` with a sized image (the hub's `/og.png` by default), theme-color, JSON-LD (`Blog` or
  `BlogPosting`). Pages with `robots:` set get no canonical and no JSON-LD.
  Front matter it reads besides title/description/tags: `subtitle` (shown under the h1; link cards and
  `alternativeHeadline` get it), `image` written as `/blog/assets/img/x.png` plus `image_width`, `image_height`,
  `image_alt` (sized `og:image` and an `ImageObject`), `updated`, `robots`.
- Math: `math: true` loads KaTeX 0.19.1 from `assets/katex/` (self-hosted, MIT, woff2 fonts only: the CSS's woff/ttf
  entries were stripped; the npm tarball's sha512 matched the registry). Posts write `$$…$$`; kramdown (math engine
  mathjax, the default) emits `\(…\)` inline and `\[…\]` for a `$$…$$` paragraph of its own, and auto-render in
  `head.html` draws only those two delimiters. A single `$` is plain text to kramdown, so a pasted article with `$…$`
  needs converting (the first post was: 114 inline + 2 display, words checked unchanged).
- Link-preview cards: `tools/og-card.html` (1200 × 630, the hub's og.png style), rendered with headless Chrome
  (`--headless=new --window-size=1200,630 --screenshot=… --user-data-dir=<scratch>`) into `assets/img/`.
- `.github/workflows/indexnow.yml` pings IndexNow after each Pages build (`page_build`) with every `<loc>` of the
  live blog sitemap, using the hub's root key (a root key covers `/blog/`). A failed ping is only a warning.
- `jekyll-feed` makes `/blog/feed.xml`; `jekyll-sitemap` makes `/blog/sitemap.xml` (its `/blog/robots.txt` is
  harmless; crawlers only read the root one).
- The Cloudflare Web Analytics beacon (the hub's token) is in `_layouts/default.html`, only when
  `jekyll.environment == "production"`, which GitHub Pages sets; local previews don't count as visits.
- VT323 is copied from the hub's `fonts/` into `assets/fonts/` (OFL), so the blog doesn't depend on the hub's files.
- Every page sets `layout:` itself; a site-wide default layout would wrap `assets/css/site.css` in HTML.

## Preview

`tools\preview.ps1 [-Drafts]` builds in Docker (image `blog-jekyll` from `tools/Dockerfile`, `github-pages` gem)
into `_preview\blog\`, copying the source in with `docker cp` (no bind mount). Serve it with the `blog` entry in
`Desktop\.claude\launch.json` (port 4000) and open http://localhost:4000/blog/.

## The hub (jamesccupps.github.io)

Done 2026-12-12 (with the first post): the hub has a BLOG section and a `BLOG` terminal command linking here,
`robots.txt` has `Sitemap: https://jamesccupps.github.io/blog/sitemap.xml`, and the hub's `sitemap.xml` lists
`/blog/` (its date follows this repository's `_posts/` through `SOURCES` in `sitemap_dates.py`). Posts themselves
are listed only in this blog's sitemap. Google Search Console and Bing Webmaster Tools already cover the whole
`jamesccupps.github.io` site (James's accounts), and the Cloudflare beacon here is the hub's token, so visits show
in the same Cloudflare site under `/blog/`.

## Posts

Live since 2026-12-26: nine posts, a series about James's honeypots (`series: "five-fake-servers"`, `part: 1` to `9`).
Each post ends with a few lines of Liquid that list the published parts by their `part`, so a new
part shows up in all of them by itself. In the text, link only to parts that are already live.

**No attackers' server addresses in posts** (James, 2026-12-30): no IP address and no domain that leads to an attacker's server,
not in the text and not in the indicators. Hashes, file names, services, ports and behavior are fine; so are public services
(Solana's own servers, mining pools). Search every draft for addresses before it goes live.

The first post (2026-12-12, `97-experiments-68-bugs-zero-breakthroughs`, James's factor-lab write-up)
was removed at James's request on 2026-12-14, with its share card; the hub's BLOG list now says "No posts yet."
It is still in this repository's history (commits 16b87ab, c99076e). Don't put it back unless James asks.
