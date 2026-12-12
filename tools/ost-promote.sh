#!/usr/bin/env bash
# Promote the OST standby site (ost-live/show/) to the root of ost-live/.
#
# Run from the repo root on a clean checkout of the standby branch:
#   git checkout -B ost-live-cutover ost-live-standby
#   bash tools/ost-promote.sh
#   git commit -am "Promote OST standby site to the site root"
#
# What it does:
#   1. Moves everything in ost-live/show/ up into ost-live/ (git mv, history kept).
#   2. Replaces _redirects: the root no longer redirects; /show and /show/* go to /.
#   3. Clears the /show X-Robots-Tag blocks in _headers.
#   4. Removes the noindex robots meta tags from the pages.
#   5. Points og:url / og:image and the disclaimer's back links at the root.
#   6. Replaces 404.html with a plain not-found page.
#   7. Fixes path text in the data README.
#   8. Fails loudly if any old-host, noindex, or /show/ reference is left behind.
#
# It is safe to re-run only on a fresh checkout (it will stop if ost-live/show is gone).

set -euo pipefail

cd "$(git rev-parse --show-toplevel)"
SITE=ost-live

[ -d "$SITE/show" ] || { echo "ERROR: $SITE/show not found. Run on a fresh checkout of the standby branch." >&2; exit 1; }
[ -z "$(git status --porcelain)" ] || { echo "ERROR: working tree not clean." >&2; exit 1; }

# 1. Move show/ contents up one level.
for item in "$SITE"/show/*; do
  name=$(basename "$item")
  if [ -e "$SITE/$name" ]; then
    echo "ERROR: $SITE/$name already exists; refusing to overwrite." >&2
    exit 1
  fi
  git mv "$item" "$SITE/$name"
done
rmdir "$SITE/show" 2>/dev/null || true

# 2. Redirects: old /show URLs go to the root. No redirect at "/".
cat > "$SITE/_redirects" <<'EOF'
# Old standby URLs now live at the site root.
/show     /       301
/show/    /       301
/show/*   /:splat 301
EOF

# 3. Headers: no more noindex.
cat > "$SITE/_headers" <<'EOF'
# Intentionally empty: the site is public and indexable.
EOF

# 4. Remove noindex robots meta (and the comment line that explains it).
for f in "$SITE/index.html" "$SITE/disclaimer/index.html"; do
  sed -i -e '/name="robots"/d' -e '/Remove the robots tag below/d' "$f"
done

# 5. Canonical-ish URLs and back links.
sed -i 's#https://onsecondthought.live/show/#https://onsecondthought.live/#g' "$SITE/index.html"
sed -i -e 's#href="/show/"#href="/"#g' "$SITE/disclaimer/index.html"

# 6. Plain 404 page, no external redirect.
cat > "$SITE/404.html" <<'EOF'
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Page not found | On Second Thought</title>
<link rel="icon" href="/favicon.ico" sizes="48x48">
<style>body{font-family:system-ui,sans-serif;background:#f6f1e4;color:#16303f;padding:48px;max-width:640px;margin:0 auto}a{color:#16303f}</style>
</head>
<body>
<h1>Page not found</h1>
<p>That page does not exist. <a href="/">Go to On Second Thought</a>.</p>
</body>
</html>
EOF

# 7. Data README path text.
sed -i -e 's#ost-live/show/#ost-live/#g' -e 's#(`/show/index.html`)#(`/index.html`)#g' "$SITE/data/README.md"

# 8. Safety net: nothing old may remain.
fail=0
check() { # $1 = description, $2 = extended regex
  if grep -r -n -i -E "$2" "$SITE" --include='*.html' --include='*.json' --include='_redirects' --include='_headers' --include='*.md' | grep -v -E 'open\.spotify\.com/show/'; then
    echo "ERROR: found leftover: $1" >&2
    fail=1
  fi
}
check "old-host reference"  'onsecondthought\.me|list-manage|mailchi\.mp'
check "noindex/nofollow"    'noindex|nofollow'
check "/show/ path"         '(href|src|content)="[^"]*/show(/|")'
[ "$fail" -eq 0 ] || exit 1

echo "OK: promote complete. Review with: git status && git diff --stat"
