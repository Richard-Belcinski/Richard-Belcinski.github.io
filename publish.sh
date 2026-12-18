#!/usr/bin/env bash
# Usage: ./publish.sh "Post title" ["markdown body..."]
# Scaffolds a new post, commits everything and pushes. One command = live blog.
set -euo pipefail

if [ $# -lt 1 ]; then
  echo "Usage: $0 \"Post title\" [optional body text]" >&2
  exit 1
fi

TITLE="$1"
BODY="${2:-}"

slug=$(echo "$TITLE" | tr '[:upper:]' '[:lower:]' | sed 's/[^a-z0-9]+/-/g; s/^-//; s/-$//' | cut -c1-60)
date_prefix=$(date +%Y-%m-%d)
file="_posts/${date_prefix}-${slug}.md"

if [ -e "$file" ]; then
  echo "Post file already exists: $file" >&2
  exit 1
fi

{
  echo "---"
  echo "layout: post"
  echo "title: \"$TITLE\""
  echo "date: $(date '+%Y-%m-%d %H:%M:%S %z')"
  echo "---"
  echo
  if [ -n "$BODY" ]; then
    echo "$BODY"
    echo
  fi
} > "$file"

git add -A
git commit -m "post: $TITLE"
git push

echo "Published: https://Richard-Belcinski.github.io$(sed 's/^_posts\///; s/\.md$//' <<< "$file" | sed 's/-[0-9][0-9]-[0-9][0-9]-[0-9][0-9]*-/\/' | sed 's/$/\//')"
echo "(GitHub Pages takes ~1 minute to build after push)"
