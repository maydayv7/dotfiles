## My Personal Website

[![website](../files/images/website.png)](https://maydayv7.dev)

Built with [Zola](https://www.getzola.org/)  
Deployed via [Nix](https://nixos.org/) and [Cloudflare](https://www.cloudflare.com/)  
Hosted at [maydayv7.dev](https://maydayv7.dev)

### Build

You can grab all the required dependencies using `nix develop github:maydayv7/dotfiles#website` or `nix-shell`

For testing, run the following commands:

```
zola -r site check
zola -r site serve
```

Then click [here](http://localhost:1111)

To build the site, run `nix build .#website`.
The build also subsets webfonts, retaining text glyphs, ligatures, and Nerd icons referenced by generated HTML/CSS/JS.

To produce the same optimized assets from the `site` development shell:

```sh
cd site
zola build
python3 scripts/optimize_fonts.py public
```

To override the URL, run: <pre><code>nix build --impure --expr 'with (builtins.getFlake (toString ../.)).legacyPackages.x86_64-linux; callPackage ./site { site = "<b><i>URL</i></b>"; }'</code></pre>

#### Continuous Integration

[`GitHub Actions`](../.github/workflows/website.yml) is used to automatically build the site and deploy it to Cloudflare

### Features

- [x] Pagination
- [x] Categories
- [x] Social Links
- [x] Search
- [x] Analytics
- [x] Comments using [Disqus](https://disqus.com/)/[Giscus](https://giscus.app/)
- [x] Theme Switcher
- [x] Syntax Highlighting Theme
- [x] [KaTeX](https://katex.org/) Support -
  - Inline : `\\( \KaTeX \\)` / `$ \KaTeX $`
  - Block-Style : `\\[ \KaTeX \\]` / `$$ \KaTeX $$`
- Content components -
  - Link `{{ <url path="/blog" text="Blog" /> }}`
  - Image `{{ <image src="photo.jpg" alt="Alternative text" /> }}`
  - Figure `{{ <figure src="/photo.jpg" caption="Caption" caption_position="left" /> }}`
  - GitHub star count `{{ <github repo="USER/REPO" /> }}`
  - YouTube embed `{{ <youtube id="VIDEO_ID" /> }}`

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
