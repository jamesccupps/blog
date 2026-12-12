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

Not done yet (needs James's OK, and is made in the hub's repository following its CLAUDE.md): a link to the blog
from the hub, a `Sitemap: https://jamesccupps.github.io/blog/sitemap.xml` line in its `robots.txt`, and `/blog/` in
its `sitemap.xml` (plus a `SOURCES` entry in its `sitemap_dates.py` so the date follows `_posts/`).
