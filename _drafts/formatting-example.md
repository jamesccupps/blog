---
title: "What a post looks like"
description: "A sample post showing every kind of formatting the blog supports. It's a draft, so it never appears on the live blog."
tags: [example, markdown]
---

This is a sample post. It lives in `_drafts/`, so GitHub Pages never publishes it; it's here to show how each kind
of formatting looks, and as something to copy from. The first paragraph doubles as the summary on the front page
when a post has no `description`.

## Headings, emphasis, links

Text can be **bold**, *italic*, or ~~struck out~~, and links look [like this](https://jamesccupps.github.io/).
A line with nothing but `---` on it draws a divider.

### A smaller heading

- Lists work with dashes
- and can nest:
  - like this
- Numbered lists start with `1.`

1. First
2. Second
3. Third

> A quote. Handy for pulling in something someone said, or an error message you fought with for an hour.

---

## Code

Inline code looks like `py -m http.server`. A block gets colors when you name the language after the three backticks:

```python
from math import atan

def wet_bulb(temp_f: float, rh: float) -> float:
    """Stull's approximation, in Fahrenheit."""
    t = (temp_f - 32) * 5 / 9
    tw = t * atan(0.151977 * (rh + 8.313659) ** 0.5) + atan(t + rh) - atan(rh - 1.676331) \
        + 0.00391838 * rh ** 1.5 * atan(0.023101 * rh) - 4.686035
    return tw * 9 / 5 + 32
```

```powershell
Get-ChildItem C:\Logs -Filter *.log | Sort-Object LastWriteTime -Descending | Select-Object -First 5
```

## Tables

| Point       | Value  | Units |
|-------------|--------|-------|
| Supply air  | 55.2   | °F    |
| Return air  | 72.8   | °F    |
| Static      | 1.25   | in WC |

## Pictures

Upload the picture to `assets/img/` (the blog's "write a post" page has a link), then:

```markdown
![What the picture shows](/blog/assets/img/file-name.jpg)
*An optional caption, in italics on the next line.*
```

That's it. Footnotes work too.[^1]

[^1]: Like this one.
