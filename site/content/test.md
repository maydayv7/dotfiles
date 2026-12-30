+++
title = "Test"
description = "Test Page"
hidden = true

[extra]
ToC = true
edit = true
math = true
reading_progress = true
github = true
comments = true
+++

Here's a general demo of how things look![^1]

Written in [**Markdown**](https://www.markdownguide.org/), rendered using Zola's `pulldown-cmark` parser.

Hover over a heading and click § to copy its link.[^links]

- View the {{ <url path="sitemap.xml" text="Site Map" trail_slash={false} /> }}

# Content

[_Adwaita Mono_](https://gitlab.gnome.org/GNOME/adwaita-fonts) in regular, **bold**, _italic_ and **_bold italic_**.

Use <kbd>Tab</kbd> to move between links and <kbd>Enter</kbd> to follow one. Try ~~the old link~~ [a jump](#image) and return using the back button.[^links]

## Code

**Inline code**: `println!("Hello World!");`

**Multi-line code**:

```rs,linenos,hl_lines=2,name=example.rs
fn foo(arg: String) -> Result<u32, Io::Error> {
  println!("Nice!"); // LGTM
  if 1 != 0 {
    println!("How many ligatures can I contrive??");
    println!("Turns out a lot! ==> -/-> <!-- <$> >>=");
  }
  Ok(42)
}
```

## List

- 1
  - a
  - b
  - c
- [ ] 2
- [x] 3

1. Pick a theme from the footer
2. Check the nav bar
   1. Follow a heading link[^links]
   2. Use the ↑ arrow to return to the top

## Table

| Left | Center | Right |
| :--- | :----: | ----: |
| 1    |   A    |     ! |
| 2    |   B    |     @ |
| 3    |   C    |     # |
| 4    |   D    |     $ |

## Alerts

> [!NOTE]
> Highlights information to be taken into account, even when skimming.

> [!TIP]
> Optional information for greater success.
>
> A second paragraph can include **emphasis**, `inline code` and [links](#code).

> [!IMPORTANT]
> Necessary crucial information.

> [!WARNING]
> Critical content demanding immediate attention.

> [!CAUTION]
> Negative potential consequences of an action.

## Block Quote

> Do not fall in love with people like me.
> I will take you to museums, and parks, and monuments, and kiss you in every beautiful place, so that you can never go back to them without tasting me like blood in your mouth.
> I will destroy you in the most beautiful way possible.
> And when I leave you will finally understand, why storms are named after people.
>
> <footer>— <strong>Caitlyn Siehl</strong></footer>

## Math

Supports Math type-setting using [KaTeX](https://katex.org/)

```
$$
f(x) = \int_{-\infty}^\infty\hat f(\xi)\,e^{2 \pi i \xi x}\,d\xi
$$
```

$$
f(x) = \int_{-\infty}^\infty\hat f(\xi)\,e^{2 \pi i \xi x}\,d\xi
$$

## Dropdown

<details>
<summary><b>SPOILER</b></summary>

I'm not a fool to be fooled by a fool, you fool ;)

</details>

# Media

Supports wide range of Multi-Media using [_components_](https://www.getzola.org/documentation/)

## Image

{{ <figure src="https://picsum.photos/700" alt="Random" width={700} height={700} caption="Random Image" /> }}

## Video

Here's a sample video played using **_YouTube_** ©

{{ <youtube id="C0DPdy98e4c" /> }}

## GitHub

The button below shows the star count for this site's [source repo](https://github.com/maydayv7/dotfiles).

{{ <github repo="maydayv7/dotfiles" /> }}

# Headers

## II

### III

#### IV

##### V

###### VI

---

[^1]: This is a FOOTNOTE!

[^links]: This note has multiple references
