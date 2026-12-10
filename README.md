# avirupmandal.github.io

Source of [avirupmandal.github.io](https://avirupmandal.github.io), the academic homepage of Avirup Mandal (IIT Palakkad).
It is a Jekyll site built on the [Academic Pages](https://github.com/academicpages/academicpages.github.io) template,
which is based on the [Minimal Mistakes](https://mmistakes.github.io/minimal-mistakes/) theme (MIT licensed, see `LICENSE`).
GitHub Pages rebuilds the live site on every push to `main`. There is no separate build or deploy step.

## Workflow

1. Edit the page you need (see [Where things are](#where-things-are)).
2. Preview it locally with `./preview.sh` and check it in the browser.
3. When it looks right, commit and push:
   ```bash
   git add <changed files>
   git commit -m "updated students list"
   git push
   ```
   The live site updates a minute or two after the push.

## Local preview

`preview.sh` builds the site with the same Jekyll and plugin versions that GitHub Pages uses
and serves it on your own machine, so you can check every change before it goes live.

### Requirements

- Ruby (`ruby -v`). Install it with `sudo apt install ruby-full` if it is missing.
- Python 3, for `--static` and `--compare`.
- An internet connection the first time, to download the gems.

### First run

```bash
cd /path/to/avirupmandal.github.io
./preview.sh --setup
```

This installs bundler and the site's gems into `~/.cache/avirupmandal-site`, outside the repository.
It takes a few minutes and is needed only once, or again after the `Gemfile` changes.
If the Ruby development headers (`ruby-dev`) are missing, the script fetches a private copy, so no sudo is
needed. You can also install them yourself with `sudo apt install ruby-dev`.

### Preview modes

| Command | What it does | Open in browser |
|---|---|---|
| `./preview.sh` | **Live preview.** The page rebuilds and the browser refreshes on every save. Best while editing. | http://localhost:4000 |
| `./preview.sh --compare` | **Before / after.** Builds your working copy and the last commit (what is live right now) and serves them side by side. Best for deciding whether to commit. | http://127.0.0.1:4000 (your changes)<br>http://127.0.0.1:4001 (live version) |
| `./preview.sh --static` | **Final check.** A one-off production build into `_site/`, served with `python3 -m http.server`. This is exactly what GitHub Pages will publish. | http://127.0.0.1:4000 |
| `./preview.sh --port 8000` | Any of the above on another port (with `--compare`, the live version uses port + 1). | http://127.0.0.1:8000 |
| `./preview.sh --help` | Show the options. | |

Stop a server with **Ctrl-C**. Servers listen on 127.0.0.1 only, so nobody else on the network can see them.
The script never runs `git add`, `commit` or `push`.

### Notes

- Changes to `_config.yml` are not picked up by the live preview. Press Ctrl-C and run `./preview.sh` again.
- The "GitHub Metadata" and "faraday-retry" messages during a build are harmless.
- `_site/` and `Gemfile.lock` are generated files. They are git-ignored and never need committing.

### Troubleshooting

| Problem | Fix |
|---|---|
| `Address already in use` | Another preview is still running. Stop it with Ctrl-C, or use another port, for example `./preview.sh --port 4010`. |
| Page looks unstyled, or shows old content | Hard-refresh the browser (Ctrl-Shift-R). In live mode, open `localhost`, not `127.0.0.1`. |
| Gem errors after a system or Ruby upgrade | Reinstall the gems: `rm -rf ~/.cache/avirupmandal-site Gemfile.lock && ./preview.sh --setup` |
| `Permission denied` when running the script | `chmod +x preview.sh`, or run it as `bash preview.sh`. |

## Where things are

| What | File |
|---|---|
| Home page text | `_pages/about.md` |
| Bio (experience, education, skills) | `_pages/cv.md` |
| Publications | `_pages/publications.md` |
| Students | `_pages/students.md` |
| Teaching | `_pages/teaching.md` |
| Accolades | `_pages/awards.md` |
| Talks | `_pages/conference-talks.md` |
| Contact, Hobbies | `_pages/contact.md`, `_pages/hobbies.md` |
| Top menu | `_data/navigation.yml` |
| Sidebar (photo, bio line, profile links), site description | `_config.yml` |
| Styles for all pages | `_sass/_custom.scss` |
| PDFs (papers, CV, certificates) | `files/` → served at `/files/NAME.pdf` |
| Videos | `videos/` |
| Favicon | `images/favicon.svg`, `images/favicon-32x32.png`, `images/apple-touch-icon.png` |

## Editing content

Each page is hand-written HTML inside a Markdown file. To add an entry, copy an existing block in the same file
and change the text.

**Publication** (`_pages/publications.md`, newest first):

```html
<p>
<b>Paper Title</b><br>
<med>Co-Author and <b>Avirup Mandal</b>.<br>
<i>Venue Full Name (ACRONYM). YEAR.</i><br>
<a href="https://avirupmandal.github.io/project-repo/">[Project Page]</a>
&nbsp;
<a href="../files/VENUE_Topic_YEAR.pdf">[Paper]</a>
</med>
</p>
```

- Put the PDF in `files/`.
- For an award, add a badge after the title:
  `<a class="badge" href="../files/AWARD.pdf">&#11088; Best Paper Finalist</a>`
- For a green remark, use `<span class="note"><i>(Specially selected for ...)</i></span>`.

**Student** (`_pages/students.md`): add one line inside the right section's `<div class="people">`:

```html
<p><b>Name</b> (2026–Present)</p>
```

**Hidden notes:** anything wrapped in `{% comment %} ... {% endcomment %}` stays in the source but is not published.
Don't use `<!-- -->` for private notes, because HTML comments appear in the page source that anyone can view.
