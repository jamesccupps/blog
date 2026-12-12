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
| `image: /blog/assets/img/photo.jpg` | The picture shown when the link is shared (Discord, LinkedIn, texts). Without it, the hub's picture is used. |

### Pictures

Upload them into [`assets/img/`](assets/img) (**Add file → Upload files**; the write page has a link), then in a
post:

```markdown
![What the picture shows](/blog/assets/img/photo.jpg)
*An optional caption on the next line, in italics.*
```

Phone photos are often 3–5 MB; shrinking them to about 1600 pixels wide first makes the page load faster.

### Editing or deleting a post

The write page lists every post with an edit link. Or open the post's file on GitHub, then the pencil to edit, or
the **···** menu → **Delete file**.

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
| `tools/` | The local preview (not published) |
