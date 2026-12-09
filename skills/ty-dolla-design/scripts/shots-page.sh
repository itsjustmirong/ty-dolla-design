#!/bin/bash
# ty-dolla-design: make one HTML page of before/after pictures.
#
#   bash shots-page.sh <shots dir> <page title> <id>...
#
# For each id, shows <id>-before.png and <id>-after.png side by side at their
# real (CSS) size, from shots.tsv (written by shot-crop.sh). Writes
# <shots dir>/index.html with relative image paths and nothing loaded from
# elsewhere, so it can be published as a private artifact together with the
# pictures, or opened from disk. Prints the page path.

set -u
dir="$1"; title="$2"; shift 2
tsv="$dir/shots.tsv"
esc() { printf '%s' "$1" | sed 's/&/\&amp;/g; s/</\&lt;/g; s/>/\&gt;/g; s/"/\&quot;/g'; }
size() { awk -F '\t' -v f="$1" '$1 == f {w = $2; h = $3} END {if (w) printf " width=\"%s\" height=\"%s\"", w, h}' "$tsv" 2>/dev/null; }

{
  printf '<!DOCTYPE html>\n<html lang="en"><head><meta charset="utf-8"><title>%s</title>\n' "$(esc "$title")"
  printf '<style>body{font:15px/1.4 system-ui,sans-serif;margin:24px;color:#111;background:#fff}section{margin:0 0 32px}h2{font-size:16px;margin:0 0 8px}.pair{display:flex;gap:24px;flex-wrap:wrap;align-items:flex-start}figure{margin:0}figcaption{font-size:13px;color:#555;margin-bottom:4px}img{display:block;outline:1px solid #ccc;max-width:none}</style>\n'
  printf '</head><body><h1 style="font-size:18px">%s</h1>\n<p>Pictures at actual size, with a little of what is around the change.</p>\n' "$(esc "$title")"
  for id in "$@"; do
    printf '<section><h2>%s</h2><div class="pair">\n' "$(esc "$id")"
    for side in before after; do
      f="$id-$side.png"
      if [ -f "$dir/$f" ]; then
        printf '<figure><figcaption>%s</figcaption><img src="%s" alt="%s %s"%s></figure>\n' "$side" "$(esc "$f")" "$(esc "$id")" "$side" "$(size "$f")"
      else
        printf '<figure><figcaption>%s: no picture</figcaption></figure>\n' "$side"
      fi
    done
    printf '</div></section>\n'
  done
  printf '</body></html>\n'
} > "$dir/index.html"
echo "$dir/index.html"
