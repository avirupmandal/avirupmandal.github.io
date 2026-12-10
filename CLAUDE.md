# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

Personal academic website for Avirup Mandal (IIT Palakkad), served by GitHub Pages at https://avirupmandal.github.io. It is a Jekyll site built on the Academic Pages / Minimal Mistakes theme. GitHub Pages builds it on every push to `main`. There is no CI, test suite, or linter.

## Local preview

```bash
./preview.sh              # jekyll serve --livereload at http://localhost:4000
./preview.sh --static     # JEKYLL_ENV=production build into _site/, served by python3 -m http.server on 127.0.0.1
./preview.sh --compare    # working copy on :PORT, `git archive HEAD` build (= live site) on :PORT+1
./preview.sh --setup      # only install gems
```

- Gems come from the `github-pages` gem, which pins GitHub's exact versions. They live in `~/.cache/avirupmandal-site`, not in the repo. The repo is on a world-writable drive (`/mnt/drive-d`), and bundler refuses to install gems there.
- This machine lacks `ruby-dev`. When the headers are missing, `preview.sh` downloads the matching `rubyX.Y-dev` .deb with `apt-get download`, unpacks it into the cache, and points mkmf at it with an `RbConfig` preload (`RUBYOPT`). No sudo is needed.
- Production builds need a `url:` override pointing at the local server, because the theme writes absolute asset URLs from `site.url`. `preview.sh` writes that override into the cache. `jekyll serve` rewrites the url to `http://localhost:PORT` by itself.
- The user reviews changes in the preview before committing. Don't `git add`, commit, or push unless asked.

## How the content is organized

All content is **hand-written HTML inside `_pages/*.md`**. There are no collections. The old template collections, demo pages, and `markdown_generator` were removed. Almost every content change edits one of these files: `about.md` (home, `/`), `cv.md` (nav "Bio"), `publications.md`, `students.md`, `teaching.md`, `awards.md` (nav "Accolades"), `conference-talks.md` (nav "Talks"), `contact.md`, `hobbies.md`.

- Every page uses the default `single` layout with `title: ""`, so no visible `<h1>`. `_includes/seo.html` builds the browser-tab title from `excerpt`, so keep each page's `excerpt` equal to its nav label.
- The top nav is `_data/navigation.yml`. `_includes/masthead.html` adds `class="active"` to the current page's link.
- The sidebar profile and the JSON-LD Person data come from the `author:` block in `_config.yml`. `site.description` is the meta description for every page.
- Fonts and colours are design tokens in **`_sass/_theme.scss`**, imported right after the theme's `_variables.scss`, so they override it everywhere: Inter for body text, Newsreader for headings and the name, and two colour palettes, `$palette-light` and `$palette-dark`. `_custom.scss` turns them into CSS custom properties, so page styles must use `var(--ink)`, `var(--accent)` and so on, never fixed colours, or dark mode breaks. Dark mode follows the visitor's system setting. The sun/moon button in `_includes/masthead.html` overrides it and saves the choice in `localStorage`. The inline script in `_includes/head/custom.html` applies the saved choice before the page paints. Keep that script free of `//` comments, because the compress layout joins its lines. The fonts are self-hosted in `assets/fonts/` (OFL licences sit beside them), so no Google Fonts request is made. `noto-serif-bengali-title.woff2` contains only the glyphs of the Bengali name in `site.title`. If that name changes, re-download the font with the matching `&text=` subset.
- Page-level styling lives in **`_sass/_custom.scss`**, which `assets/css/main.scss` imports. Don't add per-page `<style>` blocks. The theme's own SCSS in `_sass/` is left untouched.
- `body_class: prose` in a page's front matter gives it justified paragraphs (home and hobbies use it).
- PDFs live in `files/`. Never delete anything there. Pages link to them as `../files/NAME.pdf`.
- **Hidden notes go in `{% comment %}…{% endcomment %}`**, never in `<!-- -->`. HTML comments are published in the page source.
- Files use **CRLF line endings**. Keep them CRLF so diffs stay small.

### Entry conventions (copy the existing pattern)

A publication in `_pages/publications.md` is one `<p>` block, newest first. `<med>` is a custom inline tag for the secondary lines. Links inside it render as indigo `[Paper]`-style links.

```html
<p>
<b>Paper Title</b>
<a class="badge" href="../files/AWARD.pdf">&#11088; Best Paper Finalist</a><br>   <!-- optional -->
<med>Co-Author and <b>Avirup Mandal</b>.<br>
<i>Venue Full Name (ACRONYM). YEAR.</i><br>
<a href="https://avirupmandal.github.io/<project-repo>/">[Project Page]</a>
&nbsp;
<a href="../files/VENUE_Topic_YEAR.pdf">[Paper]</a>
</med>
</p>
```

- Preprints leave out the `<i>` venue line and link `[Preprint]` (an arXiv DOI).
- For a green remark, use `<span class="note"><i>(…)</i></span>`.
- Project pages are separate GitHub Pages repos, not part of this repo.

The Students page has one `<p><b>Name</b> (YYYY–Present)</p>` per person, inside the section's `<div class="people">`, which renders as a grid. Date ranges use an en dash `–`.

## Commit style

Commits are small, go directly to `main`, and have short lowercase messages such as "updated students list" or "added icvgip 2026 publication".
