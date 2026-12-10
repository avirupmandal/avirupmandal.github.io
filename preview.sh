#!/usr/bin/env bash
# Preview the website locally before committing.
#
#   ./preview.sh              Live preview at http://localhost:4000
#                             (rebuilds on every save, the browser refreshes itself)
#   ./preview.sh --static     One production build into _site/, served with
#                             python3 -m http.server (exactly what GitHub Pages publishes)
#   ./preview.sh --compare    Side by side: your working copy at :4000 and the
#                             last commit (= the live site) at :4001
#   ./preview.sh --port 8000  Use another port (works with every mode)
#   ./preview.sh --setup      Only install / update the Ruby gems
#
# Everything is served on 127.0.0.1 only. Nothing here runs git add/commit/push.
# Gems are installed once into ~/.cache/avirupmandal-site (outside the repo).
# Stop the server with Ctrl-C.

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CACHE="${XDG_CACHE_HOME:-$HOME/.cache}/avirupmandal-site"
PORT=4000
MODE=live

usage() { sed -n '2,15p' "$0" | sed 's/^# \{0,1\}//'; }

while [ $# -gt 0 ]; do
  case "$1" in
    --static)  MODE=static ;;
    --compare) MODE=compare ;;
    --setup)   MODE=setup ;;
    --port)    PORT="${2:?--port needs a number}"; shift ;;
    --port=*)  PORT="${1#*=}" ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage >&2; exit 1 ;;
  esac
  shift
done

command -v ruby >/dev/null || { echo "Ruby is not installed. Run: sudo apt install ruby-full" >&2; exit 1; }

mkdir -p "$CACHE"
export GEM_HOME="$CACHE/gem-home"
export BUNDLE_PATH="$CACHE/bundle"
export BUNDLE_USER_HOME="$CACHE/bundler-home"
export BUNDLE_GEMFILE="$ROOT/Gemfile"
export PATH="$GEM_HOME/bin:$PATH"

# --------------------------------------------------------------------------
# Gems
# --------------------------------------------------------------------------

ruby_headers_installed() {
  ruby -rrbconfig -e 'exit File.exist?(File.join(RbConfig::CONFIG["rubyhdrdir"], "ruby.h"))'
}

# Some gems compile C code and need Ruby's headers (the ruby-dev package).
# If that package is missing, unpack the matching headers into the cache
# instead, so no sudo is required.
setup_local_ruby_headers() {
  local dir="$CACHE/ruby-dev" ver
  ver="$(ruby -e 'print RUBY_VERSION.split(".")[0, 2].join(".")')"
  if [ ! -d "$dir/root" ]; then
    command -v apt-get >/dev/null || return 1
    mkdir -p "$dir"
    (cd "$dir" && apt-get download "ruby$ver-dev") || return 1
    dpkg-deb -x "$dir"/ruby"$ver"-dev_*.deb "$dir/root" || return 1
  fi
  # The packaged libruby-X.Y.so link is relative; point it at the system library.
  local libdir libso libdev
  libdir="$(ruby -rrbconfig -e 'print RbConfig::CONFIG["libdir"]')"
  libso="$(ruby -rrbconfig -e 'print RbConfig::CONFIG["LIBRUBY_SO"]')"
  libdev="$(ruby -rrbconfig -e 'print RbConfig::CONFIG["LIBRUBY"]')"
  mkdir -p "$dir/root$libdir"
  ln -sf "$libdir/$libso" "$dir/root$libdir/$libdev"
  cat > "$dir/rbconfig-override.rb" <<'RUBY'
require "rbconfig"
root = ENV.fetch("SITE_RUBY_DEV_ROOT")
hdr  = root + RbConfig::CONFIG["rubyhdrdir"]
arch = root + RbConfig::CONFIG["rubyarchhdrdir"]
lib  = root + RbConfig::CONFIG["libdir"]
[RbConfig::CONFIG, RbConfig::MAKEFILE_CONFIG].each do |c|
  c["rubyhdrdir"] = hdr
  c["rubyarchhdrdir"] = arch
  c["LDFLAGS"] = "-L#{lib} #{c["LDFLAGS"]}"
end
RUBY
}

ensure_gems() {
  if [ ! -x "$GEM_HOME/bin/bundle" ]; then
    echo "==> Installing bundler into $CACHE"
    gem install bundler --no-document
  fi
  if bundle check >/dev/null 2>&1; then
    return
  fi
  echo "==> Installing the site's gems (first run only; takes a few minutes)"
  if ruby_headers_installed; then
    bundle install
  else
    echo "    Ruby headers (package ruby-dev) not found: using a private copy in $CACHE."
    echo "    (Alternatively: sudo apt install ruby-dev)"
    setup_local_ruby_headers || {
      echo "Could not set up Ruby headers. Please run: sudo apt install ruby-dev" >&2
      exit 1
    }
    SITE_RUBY_DEV_ROOT="$CACHE/ruby-dev/root" \
      RUBYOPT="-r$CACHE/ruby-dev/rbconfig-override.rb" \
      bundle install
  fi
}

# --------------------------------------------------------------------------
# Build / serve
# --------------------------------------------------------------------------

# build SOURCE_DIR DEST_DIR PORT: production build whose links point at 127.0.0.1:PORT
build() {
  local src="$1" dest="$2" port="$3" cfg="$CACHE/local-$3.yml"
  printf 'url: "http://127.0.0.1:%s"\n' "$port" > "$cfg"
  echo "==> Building $src"
  (cd "$src" && JEKYLL_ENV=production bundle exec jekyll build --config "_config.yml,$cfg" -d "$dest" 2>&1 \
    | { grep -v -e 'GitHub Metadata' -e 'faraday-retry' || true; })
}

serve_static() { # DIR PORT  (exec, so a background job's $! is the server itself)
  exec python3 -m http.server "$2" --bind 127.0.0.1 --directory "$1" >/dev/null 2>&1
}

ensure_gems

case "$MODE" in
  setup)
    echo "==> Gems are ready."
    ;;

  live)
    cd "$ROOT"
    # (jekyll serve writes asset links as http://localhost:PORT, so open that address)
    echo "==> Live preview: http://localhost:$PORT   (Ctrl-C to stop)"
    exec bundle exec jekyll serve --host 127.0.0.1 --port "$PORT" --livereload
    ;;

  static)
    build "$ROOT" "$ROOT/_site" "$PORT"
    echo
    echo "==> Serving _site/ at http://127.0.0.1:$PORT   (Ctrl-C to stop)"
    serve_static "$ROOT/_site" "$PORT"
    ;;

  compare)
    work="$CACHE/compare/working" head="$CACHE/compare/committed" snap="$CACHE/compare/committed-src"
    rm -rf "$snap" && mkdir -p "$snap"
    git -C "$ROOT" archive HEAD | tar -x -C "$snap"
    build "$ROOT" "$work" "$PORT"
    build "$snap" "$head" "$((PORT + 1))"
    serve_static "$work" "$PORT" & p1=$!
    serve_static "$head" "$((PORT + 1))" & p2=$!
    trap 'kill $p1 $p2 2>/dev/null' EXIT INT TERM
    echo
    echo "==> Your changes (working copy): http://127.0.0.1:$PORT"
    echo "==> Last commit (live site):     http://127.0.0.1:$((PORT + 1))"
    echo "    Ctrl-C to stop."
    wait
    ;;
esac
