# CUPPS.LOG

James Cupps's blog, at **https://jamesccupps.github.io/blog/**.

Every post is a Markdown file in [`_posts/`](_posts). GitHub Pages turns them into the site by itself, about a
minute after each change; there's nothing to build or deploy by hand.

## Writing a post

**The easy way:** open **https://jamesccupps.github.io/blog/write/** (bookmark it; it works on a phone too). Type a
title, press **Open the editor on GitHub**, write the post, press **Commit changes**. Done.

**Straight on GitHub:** in [`_posts/`](_posts), choose **Add file → Create new file** and name it
`YYYY-MM-DD-short-title.md` (the date and title become the post's date and address). Start it like this:

```markdown
---
title: "What I learned replacing a VFD"
---

The first paragraph. It's also the summary on the front page.

The next paragraph.
```

**Or ask Claude:** "post this to my blog: …"

### Optional lines at the top

| Line | What it does |
|---|---|
| `description: "…"` | The summary shown in search results and link previews (160 characters or less). Without it, the first paragraph is used. |
| `tags: [hvac, networking]` | Tags, listed under the title and on the [Tags](https://jamesccupps.github.io/blog/tags/) page. |
| `published: false` | Keeps the post hidden: it's saved on GitHub but not on the blog. Delete the line to publish. |
| `updated: 2026-12-20` | Shows "updated …" next to the date. |
| `subtitle: "…"` | A second line under the title. Link previews show "Title: Subtitle". |
| `image: /blog/assets/img/photo.jpg` | The picture shown when the link is shared (Discord, LinkedIn, texts). Without it, the hub's picture is used. Best at 1200 × 630; add `image_width: 1200` and `image_height: 630` when it is that size, and `image_alt: "…"` to describe it. |
| `math: true` | Turns on math. Write it between double dollar signs: `$$x^2$$` inside a sentence, or on a line of its own (blank lines around it) for a centered equation. A single `$` stays a plain dollar sign. |

### Pictures

Upload them into [`assets/img/`](assets/img) (**Add file → Upload files**; the write page has a link), then in a
post:

```markdown
![What the picture shows](/blog/assets/img/photo.jpg)
*An optional caption on the next line, in italics.*
```

Phone photos are often 3–5 MB; shrinking them to about 1600 pixels wide first makes the page load faster.

A post's link-preview picture can be made like the first post's: `tools/og-card.html` is the card (1200 × 630,
the hub's terminal look). Change its text, then ask Claude to render it to a PNG in `assets/img/`.

### Editing or deleting a post

The write page lists every post with an edit link. Or open the post's file on GitHub, then the pencil to edit, or
the **···** menu → **Delete file**.

### Search engines and visit counts

Nothing to do per post. The blog is part of `jamesccupps.github.io`, so the Google Search Console and Bing
Webmaster Tools sites you already have cover it; `https://jamesccupps.github.io/blog/sitemap.xml` lists every post
and the hub's `robots.txt` points search engines to it. After each publish, the IndexNow job
(`.github/workflows/indexnow.yml`) tells Bing straight away. Visits count in the hub's Cloudflare Web Analytics
site; filter it by the path `/blog/`.

### Is it live yet?

The [Actions](https://github.com/jamesccupps/blog/actions) tab: a green check on the newest
"pages build and deployment" run means yes. A red X means a post has a mistake at the top (usually a missing `---`
or an unclosed quote); the run's log names the file.

[`_drafts/formatting-example.md`](_drafts/formatting-example.md) shows every kind of formatting (code, tables,
quotes, footnotes). Files in `_drafts/` are never published.

## Previewing on this PC

`tools\preview.ps1` builds the site in Docker with the same Jekyll and plugins GitHub Pages uses, into `_preview\`
(add `-Drafts` to include `_drafts\`). The `blog` entry in `Desktop\.claude\launch.json` serves it at
http://localhost:4000/blog/.

## What's where

| Path | What |
|---|---|
| `_posts/` | The posts |
| `_drafts/` | Unpublished drafts |
| `_config.yml` | Blog name, description, address, time zone |
| `_layouts/`, `_includes/head.html` | Page templates; `head.html` holds the search and link-preview tags |
| `assets/css/site.css` | The look (the hub's terminal colors) |
| `index.html`, `tags.html`, `write.html`, `404.html` | The front page, tags page, write page, not-found page |
| `assets/katex/` | KaTeX (MIT), the math drawing for posts with `math: true` |
| `.github/workflows/indexnow.yml` | Tells Bing about new posts after each publish |
| `tools/` | The local preview and the link-preview card (not published) |
