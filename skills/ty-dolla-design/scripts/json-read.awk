# ty-dolla-design: read JSON with awk alone, for machines without jq or python3.
#
#   LC_ALL=C awk -f json-read.awk [-v want=<path>] <file>
#
# Without want: prints every scalar as "<path>=<value>", path keys joined by
# "." and list items by index (items.0.id=D01). null prints as empty, newlines
# in values as spaces. With want=<path>: prints only that value, raw (newlines
# kept, no newline added), and exit 1 if it is not there.
# Exit 2, with the reason on stderr, if the text is not JSON.

function fail(m) { if (!err) err = m " (at character " pos ")" }
function ws(   c) {
  while (pos <= n) { c = substr(s, pos, 1); if (c != " " && c != "\t" && c != "\n" && c != "\r") break; pos++ }
}
function hexv(h,   i, v, d) {
  v = 0
  for (i = 1; i <= 4; i++) {
    d = index("0123456789abcdef", tolower(substr(h, i, 1))) - 1
    if (d < 0) { fail("bad \\u escape"); return 0 }
    v = v * 16 + d
  }
  return v
}
function utf8(c) {
  if (c < 128) return sprintf("%c", c)
  if (c < 2048) return sprintf("%c%c", 192 + int(c / 64), 128 + c % 64)
  if (c < 65536) return sprintf("%c%c%c", 224 + int(c / 4096), 128 + int(c / 64) % 64, 128 + c % 64)
  return sprintf("%c%c%c%c", 240 + int(c / 262144), 128 + int(c / 4096) % 64, 128 + int(c / 64) % 64, 128 + c % 64)
}
function str(   out, c, e, u, u2) {
  pos++
  out = ""
  while (pos <= n) {
    c = substr(s, pos, 1)
    if (c == "\"") { pos++; return out }
    if (c == "\\") {
      e = substr(s, pos + 1, 1); pos += 2
      if (e == "n") out = out "\n"
      else if (e == "t") out = out "\t"
      else if (e == "r") out = out "\r"
      else if (e == "b") out = out "\b"
      else if (e == "f") out = out "\f"
      else if (e == "\"" || e == "\\" || e == "/") out = out e
      else if (e == "u") {
        u = hexv(substr(s, pos, 4)); pos += 4
        if (u >= 55296 && u < 56320 && substr(s, pos, 2) == "\\u") {
          u2 = hexv(substr(s, pos + 2, 4))
          if (u2 >= 56320 && u2 < 57344) { pos += 6; u = 65536 + (u - 55296) * 1024 + (u2 - 56320) }
        }
        out = out utf8(u)
      } else { fail("bad escape \\" e); return out }
      continue
    }
    out = out c; pos++
  }
  fail("unterminated string")
  return out
}
function emit(path, v) {
  if (want != "") {
    if (path == want) { printf "%s", v; found = 1; exit 0 }
    return
  }
  gsub(/\n/, " ", v)
  print path "=" v
}
function join(path, k) { return path == "" ? k : path "." k }
function value(path,   c, k, i, lit) {
  ws()
  if (err) return
  c = substr(s, pos, 1)
  if (c == "{") {
    pos++; ws()
    if (substr(s, pos, 1) == "}") { pos++; return }
    while (!err) {
      ws()
      if (substr(s, pos, 1) != "\"") { fail("expected a key"); return }
      k = str(); ws()
      if (substr(s, pos, 1) != ":") { fail("expected :"); return }
      pos++
      value(join(path, k)); ws()
      c = substr(s, pos, 1); pos++
      if (c == "}") return
      if (c != ",") { fail("expected , or }"); return }
    }
    return
  }
  if (c == "[") {
    pos++; ws()
    if (substr(s, pos, 1) == "]") { pos++; return }
    for (i = 0; !err; i++) {
      value(join(path, i)); ws()
      c = substr(s, pos, 1); pos++
      if (c == "]") return
      if (c != ",") { fail("expected , or ]"); return }
    }
    return
  }
  if (c == "\"") { k = str(); if (!err) emit(path, k); return }
  lit = substr(s, pos, 40)
  if (match(lit, /^(true|false|null|-?[0-9][0-9.eE+-]*)/)) {
    lit = substr(lit, 1, RLENGTH); pos += RLENGTH
    emit(path, lit == "null" ? "" : lit)
    return
  }
  fail("unexpected \"" c "\"")
}
{ s = s $0 "\n" }
END {
  n = length(s); pos = 1
  value("")
  ws()
  if (!err && pos <= n) fail("text after the JSON value")
  if (err) { print "json-read: not JSON: " err > "/dev/stderr"; exit 2 }
  if (want != "" && !found) exit 1
}
