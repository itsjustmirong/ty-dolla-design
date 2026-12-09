#!/bin/bash
# ty-dolla-design: record where the change is on a saved screenshot.
#
#   bash shot-region.sh <round dir> <picture> <row id> <cell> <before|after> <x> <y> <width> <height> <viewport width> [pad]
#
# <round dir>: audit/shots/bundle-<n>-<round>/, one folder per bundle round.
# <picture>: the file name, inside <round dir>, of a whole viewport screenshot
# as the browser saved it, never cropped or changed: <row id>-c<cell number>-before.png.
# x, y, width, height: the changed region in CSS pixels, from the top left of
# the viewport (the union of the changed elements' getBoundingClientRect()).
# viewport width: innerWidth when the picture was taken. pad: CSS pixels of
# context to show around the region (default 16).
#
# Appends one line to <round dir>/shots.tsv; shots-page.sh shows only that
# region of the picture, at real size. Needs only bash and awk. A picture
# already in shots.tsv is refused, so nothing is overwritten. Prints the line,
# or the reason and exit 1.

set -u
[ $# -ge 10 ] || { echo "usage: shot-region.sh <round dir> <picture> <row id> <cell> <before|after> <x> <y> <width> <height> <viewport width> [pad]" >&2; exit 2; }
dir="$1"; pic="$2"; row="$3"; cell="$4"; side="$5"; x="$6"; y="$7"; w="$8"; h="$9"; vw="${10}"; pad="${11:-16}"
tsv="$dir/shots.tsv"
[ -d "$dir" ] || { echo "no such folder: $dir" >&2; exit 1; }
case "$pic" in */*|"") echo "give the picture's file name inside $dir, not a path: $pic" >&2; exit 1 ;; esac
[ -s "$dir/$pic" ] || { echo "no picture, or an empty one: $dir/$pic" >&2; exit 1; }
case "$side" in before|after) ;; *) echo "side must be before or after: $side" >&2; exit 1 ;; esac
for v in "$x" "$y" "$w" "$h" "$vw" "$pad"; do
  printf '%s' "$v" | awk '{ exit !($0 ~ /^-?[0-9]+(\.[0-9]+)?$/) }' || { echo "not a number: $v" >&2; exit 1; }
done
awk -v w="$w" -v h="$h" -v vw="$vw" 'BEGIN { exit !(w > 0 && h > 0 && vw > 0) }' || { echo "width, height and viewport width must be above 0" >&2; exit 1; }
case "$row$cell" in *$'\t'*|*$'\n'*) echo "no tab or line break in the row id or cell" >&2; exit 1 ;; esac
if [ -f "$tsv" ] && awk -F '\t' -v p="$pic" '$1 == p { found = 1 } END { exit !found }' "$tsv"; then
  echo "$pic is already recorded in $tsv; take a new picture with a new name instead of reusing one" >&2; exit 1
fi
line="$(printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s' "$pic" "$row" "$cell" "$side" "$x" "$y" "$w" "$h" "$vw" "$pad")"
printf '%s\n' "$line" >> "$tsv" || { echo "could not write $tsv" >&2; exit 1; }
printf '%s\n' "$line"
