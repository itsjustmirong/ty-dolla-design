#!/bin/bash
# ty-dolla-design: make one HTML page of before and after pictures for a
# bundle round.
#
#   bash shots-page.sh <round dir> <page title> [<row id>...]
#
# Reads <round dir>/shots.tsv (written by shot-region.sh) and writes
# <round dir>/index.html. For each row (all rows if none is named) and each
# cell, it shows the before and after pictures side by side. Each picture is
# the whole screenshot, shown at real (CSS) size inside a frame that shows
# only the changed region and a little around it (CSS overflow: hidden and an
# offset); the same region on both sides. A link opens the whole picture.
# Image paths are relative and nothing is loaded from elsewhere, so the folder
# can be published as a private artifact, or opened from disk.
# Needs only bash and awk. Prints the page path, or the reason and exit 1.

set -u
[ $# -ge 2 ] || { echo "usage: shots-page.sh <round dir> <page title> [<row id>...]" >&2; exit 2; }
dir="$1"; title="$2"; shift 2
tsv="$dir/shots.tsv"
[ -s "$tsv" ] || { echo "no regions recorded: $tsv is missing or empty (shot-region.sh)" >&2; exit 1; }
rows="$*"
miss="$(awk -F '\t' -v rows=" $rows " 'rows == "  " || index(rows, " " $2 " ") { print $1 }' "$tsv" | while IFS= read -r p; do [ -s "$dir/$p" ] || printf ' %s' "$p"; done)"
[ -z "$miss" ] || { echo "pictures listed in $tsv are missing:$miss" >&2; exit 1; }
for r in $rows; do
  awk -F '\t' -v r="$r" '$2 == r { f = 1 } END { exit !f }' "$tsv" || { echo "no picture recorded for row $r" >&2; exit 1; }
done
half="$(awk -F '\t' -v rows=" $rows " 'rows != "  " && !index(rows, " " $2 " ") { next } { k = $2 " (" $3 ")"; if (!(k in s)) o[++n] = k; s[k] = s[k] " " $4 } END { for (i = 1; i <= n; i++) if (index(s[o[i]], " before") == 0 || index(s[o[i]], " after") == 0) printf " %s", o[i] }' "$tsv")"
[ -z "$half" ] || { echo "before or after picture missing for:$half (these rows count as not shown)" >&2; exit 1; }
out="$dir/index.html"
tmp="$dir/.index.html.tmp"
awk -F '\t' -v rows=" $rows " -v title="$title" '
  function esc(s) { gsub(/&/, "\\&amp;", s); gsub(/</, "\\&lt;", s); gsub(/>/, "\\&gt;", s); gsub(/"/, "\\&quot;", s); return s }
  rows != "  " && !index(rows, " " $2 " ") { next }
  {
    k = $2 SUBSEP $3
    if (!(k in seen)) { seen[k] = 1; order[++n] = k; rowof[k] = $2; cellof[k] = $3 }
    pic[k, $4] = $1; vw[k, $4] = $9
    # fields: picture, row, cell, side, x, y, width, height, viewport width, pad
    x0 = $5 - $10; y0 = $6 - $10; x1 = $5 + $7 + $10; y1 = $6 + $8 + $10
    if (!(k in X0) || x0 < X0[k]) X0[k] = x0
    if (!(k in Y0) || y0 < Y0[k]) Y0[k] = y0
    if (!(k in X1) || x1 > X1[k]) X1[k] = x1
    if (!(k in Y1) || y1 > Y1[k]) Y1[k] = y1
  }
  END {
    print "<!DOCTYPE html>"
    print "<html lang=\"en\"><head><meta charset=\"utf-8\"><title>" esc(title) "</title>"
    print "<style>body{font:15px/1.4 system-ui,sans-serif;margin:24px;color:#111;background:#fff}section{margin:0 0 32px}h2{font-size:16px;margin:0 0 8px}h3{font-size:14px;font-weight:normal;margin:8px 0}.pair{display:flex;gap:24px;flex-wrap:wrap;align-items:flex-start}figure{margin:0}figcaption{font-size:13px;color:#555;margin-bottom:4px}.crop{position:relative;overflow:hidden;outline:1px solid #ccc}.crop img{position:absolute;max-width:none;height:auto}</style>"
    print "</head><body><h1 style=\"font-size:18px\">" esc(title) "</h1>"
    print "<p>Each frame shows the changed part at actual size, with a little of what is around it. The link under a frame opens the whole screenshot.</p>"
    last = ""
    for (i = 1; i <= n; i++) {
      k = order[i]
      if (rowof[k] != last) { if (last != "") print "</section>"; print "<section><h2>" esc(rowof[k]) "</h2>"; last = rowof[k] }
      print "<h3>" esc(cellof[k]) "</h3><div class=\"pair\">"
      x0 = X0[k] < 0 ? 0 : X0[k]; y0 = Y0[k] < 0 ? 0 : Y0[k]
      for (s = 1; s <= 2; s++) {
        side = s == 1 ? "before" : "after"
        if (!((k, side) in pic)) { print "<figure><figcaption>" side ": no picture</figcaption></figure>"; continue }
        v = vw[k, side]; x1 = X1[k] > v ? v : X1[k]
        printf "<figure><figcaption>%s</figcaption><div class=\"crop\" style=\"width:%dpx;height:%dpx\"><img src=\"%s\" alt=\"%s %s, %s\" style=\"width:%dpx;left:-%dpx;top:-%dpx\"></div><a href=\"%s\">whole screenshot</a></figure>\n", side, x1 - x0 + 0.5, Y1[k] - y0 + 0.5, esc(pic[k, side]), esc(rowof[k]), side, esc(cellof[k]), v + 0.5, x0 + 0.5, y0 + 0.5, esc(pic[k, side])
      }
      print "</div>"
    }
    if (last != "") print "</section>"
    print "</body></html>"
  }' "$tsv" > "$tmp" || { rm -f "$tmp"; echo "could not write the page in $dir" >&2; exit 1; }
mv -f "$tmp" "$out" || { rm -f "$tmp"; echo "could not write $out" >&2; exit 1; }
echo "$out"
