## My Personal Website

[![website](../files/images/website.png)](https://maydayv7.dev)

Built with [Zola](https://www.getzola.org/)  
Deployed via [Nix](https://nixos.org/) and [Cloudflare](https://www.cloudflare.com/)  
Hosted at [maydayv7.dev](https://maydayv7.dev)

### Build

Run these commands from the repository root:

```sh
nix develop .#website
zola -r site check --skip-external-links
zola -r site serve
```

Open the [local site](http://localhost:1111/) or [test page](http://localhost:1111/test/).  
Use `zola -r site serve --drafts` to include unpublished pages.

Run `nix build .#website` to build the site.  
To override the URL, run: <pre><code>nix build --impure --expr 'with (builtins.getFlake (toString ../.)).legacyPackages.x86_64-linux; callPackage ./site { site = "<b><i>URL</i></b>"; }'</code></pre>

#### Continuous Integration

[`GitHub Actions`](../.github/workflows/website.yml) is used to automatically build the site and deploy it to Cloudflare

### Features

- [x] Pagination
- [x] Tags and series
- [x] Social Links
- [x] Search
- [x] Analytics
- [x] Comments using [Disqus](https://disqus.com/)/[Giscus](https://giscus.app/)
- [x] Theme switcher
- [x] Reading progress
- [x] Syntax Highlighting Theme
- [x] [KaTeX](https://katex.org/) for math

### Writing

Paths in this section are relative to `site/`.  
Start each Markdown file with TOML front matter between two `+++` lines. Put the body below the closing line.

#### Standalone pages

Create `content/notes.md` to publish a page at `/notes/`.

```md
+++
title = "Notes"
description = "Things I want to remember."

[extra]
skip-meta = true
edit = true
+++

# Shortcuts

Press Tab to move between links.
```

To add it to the nav bar, insert `{ url = "/notes/", name = "Notes" },` in `main_menu_items` in [zola.toml](zola.toml).

The [home page](content/_index.md) and [blog index](content/blog/_index.md) use `_index.md`.

#### Blog posts

Create `content/blog/first-post.md` to publish at `/blog/first-post/`.  
Use a publication date and add `updated` when you revise the post.
Its listing uses `description` (else the text before `<!-- more -->`).

```md
+++
title = "My first post"
description = "Setting up a local preview."
date = 2026-01-15

[taxonomies]
tags = ["NixOS"]
series = ["NixOS Desktop"]

[extra]
ToC = true
comments = true
edit = true
+++

# Preview

Run `zola -r site serve` from the repository root.
```

Omit either taxonomy if it doesn't apply.

Keep page fields above `[taxonomies]` and `[extra]`.
Use `draft = true` while writing, `in_search_index = false` to omit a page from search, or `hidden = true` for an unlisted page (still has a public URL).

#### Page flags

Set these booleans under `[extra]`:

| Flag               | Effect                                                                                                 |
| ------------------ | ------------------------------------------------------------------------------------------------------ |
| `skip-meta`        | Hides the date, reading time, word count, series and tags below the title.                             |
| `ToC`              | Builds a table of contents from headings. The site-wide `table_of_contents` option can also enable it. |
| `reading_progress` | Shows the reading progress bar. Defaults to true for blog posts and false elsewhere.                   |
| `edit`             | Shows the source link when `edit_page` is enabled in the site configuration.                           |
| `comments`         | Shows the button that loads the comment provider on demand.                                            |
| `math`             | Loads KaTeX when `math_katex` is enabled. Use `$a^2$` inline or `$$a^2$$` for display math.            |
| `github`           | Loads the script for GitHub star buttons.                                                              |
| `archive`          | Adds the blog post count and list, as on the [archive page](content/archive.md).                       |
| `feed`             | Adds the RSS link, as on the [feed page](content/feed.md).                                             |

The [projects page](content/projects.md) also uses a separate `[[extra.projects]]` block for each project.

#### Markdown and components

- Internal link `{{ <url path="/blog" text="Blog" /> }}`
- Local image `{{ <image src="/webrings/nix.svg" alt="Nix logo" width={96} /> }}`
- Captioned figure `{{ <figure src="/photo.jpg" caption="Caption" caption_position="left" /> }}` for a file in `static/photo.jpg`
- GitHub button `{{ <github repo="USER/REPO" /> }}` with `github = true`
- YouTube embed `{{ <youtube id="VIDEO_ID" /> }}`

Add `name` for a filename, `linenos` for line numbers and `hl_lines` to highlight a line:

````md
```nix,linenos,hl_lines=2,name=configuration.nix
{
  networking.hostName = "nixos";
}
```
````

Put a quote's attribution inside a footer after a blank quoted line.

```md
> Quoted text
>
> <footer>— <strong>Author</strong></footer>
```

## `git` Site

The [`git`](./git) directory contains the configuration for my static `git` frontend, hosted at [git.maydayv7.dev](https://git.maydayv7.dev)  
It is built using [`stagit`](./git/stagit) to generate static HTML pages for my repositories

### Build

To build it, run `nix run .#gitsite`  
[`GitHub Actions`](../.github/workflows/website-git.yaml) is used to automatically build the site and deploy it every week

For testing, run the following commands:

```sh
PREVIEW=$(mktemp -d)
nix run .#gitsite -- "$PREVIEW/site" .
python3 -m http.server 1112 --bind 127.0.0.1 --directory "$PREVIEW/site"
```

Then click [here](http://localhost:1112)
