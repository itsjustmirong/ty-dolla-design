# ty-dolla-design: read the yaml block of audit/progress.md with awk alone.
#
#   LC_ALL=C awk -f yaml-read.awk <block file>
#
# Reads only the subset of YAML that reference/progress-format.md allows:
# two-space indents, no tabs; "key: value" on one line; a key with no value
# opens a mapping or a list indented under it; list items "- value" or
# "- key: value" (the item's other keys two spaces further in); flow lists
# "[a, b]" of plain or quoted words; values plain or quoted on one line;
# comments after " #". Prints "<path>=<value>" for each scalar, keys joined
# by "." and list items by index (pages.0.id=home); null and ~ print as empty.
# Anything outside the subset: exit 2 with the line and the reason on stderr.

function bad(m) { print "yaml-read: line " NR ": " m > "/dev/stderr"; failed = 1; exit 2 }

# Removes a comment that starts with " #" outside quotes; trims the end.
function uncomment(t,   i, c, q) {
  q = ""
  for (i = 1; i <= length(t); i++) {
    c = substr(t, i, 1)
    if (q != "") { if (c == q) q = ""; continue }
    if (c == "'" || c == "\"") { if (i == 1 || substr(t, i - 1, 1) == " " || substr(t, i - 1, 1) == "[" || substr(t, i - 1, 1) == ",") q = c; continue }
    if (c == "#" && (i == 1 || substr(t, i - 1, 1) == " ")) { t = substr(t, 1, i - 1); break }
  }
  sub(/[ ]+$/, "", t)
  return t
}

# One scalar: quoted or plain. Sets the global "sv".
function scalar(t,   q, body) {
  q = substr(t, 1, 1)
  if (q == "'") {
    if (t !~ /^'([^']|'')*'$/) bad("bad single-quoted value: " t)
    body = substr(t, 2, length(t) - 2); gsub(/''/, "'", body); sv = body; return
  }
  if (q == "\"") {
    if (t !~ /^"([^"\\]|\\.)*"$/) bad("bad double-quoted value: " t)
    body = substr(t, 2, length(t) - 2)
    gsub(/\\"/, "\"", body); gsub(/\\\\/, "\\", body); sv = body; return
  }
  if (t ~ /^[{|>&*!%@`]/) bad("not allowed in this block (flow mapping, block text, anchor, tag): " t)
  if (t ~ /: / || t ~ /:$/) bad("a plain value holds \": \"; put it in single quotes: " t)
  if (t == "~" || t == "null" || t == "Null" || t == "NULL") { sv = ""; return }
  sv = t
}

function put(path, t,   inner, m, i, part) {
  if (substr(t, 1, 1) == "[") {
    if (t !~ /\]$/) bad("a flow list must end on the same line: " t)
    inner = substr(t, 2, length(t) - 2)
    if (inner ~ /^ *$/) return
    m = split(inner, part, ",")
    for (i = 1; i <= m; i++) {
      gsub(/^ +| +$/, "", part[i])
      if (part[i] == "" || part[i] ~ /^[[{]/) bad("only plain or quoted words in a flow list: " t)
      scalar(part[i]); print path "." (i - 1) "=" sv
    }
    return
  }
  scalar(t); print path "=" sv
}

function key_line(t, lv,   k, v, p) {
  if (!match(t, /^("[^"]*"|'[^']*'|[^ "'#:][^:]*):( |$)/)) bad("expected \"key: value\": " t)
  k = substr(t, 1, RLENGTH); v = substr(t, RLENGTH + 1)
  sub(/:( )?$/, "", k); sub(/^ +/, "", v)
  if (k ~ /^["']/) k = substr(k, 2, length(k) - 2)
  if (k ~ /[.=]/) bad("a key may not hold \".\" or \"=\": " k)
  if (kind[top] == "list") bad("a key where a list item was expected: " t)
  kind[top] = "map"
  p = (pre[top] == "" ? k : pre[top] "." k)
  if (p in seen) bad("key given twice: " p)
  seen[p] = 1
  if (v == "") { pend = p; pind = lv; return }
  put(p, v)
}

BEGIN { top = 1; ind[1] = 0; pre[1] = ""; kind[1] = ""; pend = "" }
{
  line = $0
  sub(/\r$/, "", line)
  if (line ~ /^\t/ || line ~ /^ *\t/) bad("a tab in the indent")
  t = line; sub(/^ +/, "", t)
  if (t == "" || substr(t, 1, 1) == "#") next
  if (line ~ /^---/ || line ~ /^\.\.\./) bad("document markers are not used")
  n = length(line) - length(t)
  if (n % 2) bad("indent is not a multiple of two spaces")
  t = uncomment(t)
  if (pend != "") {
    if (n > pind) { top++; ind[top] = n; pre[top] = pend; kind[top] = ""; cnt[top] = 0 }
    else print pend "="
    pend = ""
  }
  while (top > 1 && ind[top] > n) top--
  if (ind[top] != n) bad("indent does not match any open level")
  if (t ~ /^-( |$)/) {
    if (kind[top] == "map") bad("a list item where a key was expected: " t)
    kind[top] = "list"
    p = pre[top] "." cnt[top]; cnt[top]++
    t = substr(t, 2); sub(/^ +/, "", t)
    if (t == "") bad("an empty list item")
    if (t ~ /^("[^"]*"|'[^']*'|[^ "'#:\[{][^:]*):( |$)/) {
      top++; ind[top] = n + 2; pre[top] = p; kind[top] = "map"; cnt[top] = 0
      key_line(t, n + 2)
    } else put(p, t)
    next
  }
  key_line(t, n)
}
END {
  if (failed) exit 2
  if (pend != "") print pend "="
  if (NR == 0 || !seenany()) { print "yaml-read: the block is empty" > "/dev/stderr"; exit 2 }
}
function seenany(   k) { for (k in seen) return 1; return 0 }
