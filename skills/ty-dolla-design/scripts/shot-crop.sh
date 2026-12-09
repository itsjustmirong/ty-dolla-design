#!/bin/bash
# ty-dolla-design: crop the changed region out of a screenshot file.
#
#   bash shot-crop.sh <in.png> <out.png> <x> <y> <width> <height> [dpr] [pad]
#
# x, y, width, height: the changed region in CSS pixels, relative to the
# top-left of the screenshot (for a viewport screenshot: the union of the
# changed elements' getBoundingClientRect()). dpr: devicePixelRatio of the
# screenshot (default 1). pad: CSS pixels of context kept around the region
# (default 16). The crop is clamped to the image.
#
# Appends "<out file name>\t<css width>\t<css height>" to shots.tsv next to
# <out.png>, so a page can show the picture at its real (CSS) size.
# Needs sips (macOS). Prints the output path, or an error and exit 1.

set -u
in="$1"; out="$2"; x="$3"; y="$4"; w="$5"; h="$6"; dpr="${7:-1}"; pad="${8:-16}"
[ -f "$in" ] || { echo "no such file: $in" >&2; exit 1; }
command -v sips >/dev/null 2>&1 || { echo "sips not found: crop by hand, or say the picture could not be cropped" >&2; exit 1; }

iw="$(sips -g pixelWidth "$in" 2>/dev/null | awk '/pixelWidth/ {print $2}')"
ih="$(sips -g pixelHeight "$in" 2>/dev/null | awk '/pixelHeight/ {print $2}')"
[ -n "$iw" ] && [ -n "$ih" ] || { echo "cannot read the size of $in" >&2; exit 1; }

read -r px py pw ph cw ch <<< "$(awk -v x="$x" -v y="$y" -v w="$w" -v h="$h" -v d="$dpr" -v p="$pad" -v iw="$iw" -v ih="$ih" '
  function r(v) { return int(v + 0.5) }
  BEGIN {
    x0 = r((x - p) * d); y0 = r((y - p) * d); x1 = r((x + w + p) * d); y1 = r((y + h + p) * d)
    if (x0 < 0) x0 = 0; if (y0 < 0) y0 = 0; if (x1 > iw) x1 = iw; if (y1 > ih) y1 = ih
    pw = x1 - x0; ph = y1 - y0
    print x0, y0, pw, ph, r(pw / d), r(ph / d)
  }')"
[ "$pw" -gt 0 ] && [ "$ph" -gt 0 ] || { echo "the region is outside the image ($iw x $ih)" >&2; exit 1; }

mkdir -p "$(dirname "$out")"
sips -c "$ph" "$pw" --cropOffset "$py" "$px" "$in" --out "$out" >/dev/null 2>&1 \
  || { echo "sips could not crop $in" >&2; exit 1; }
printf '%s\t%s\t%s\n' "$(basename "$out")" "$cw" "$ch" >> "$(dirname "$out")/shots.tsv"
echo "$out"
