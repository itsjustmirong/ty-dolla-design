#!/bin/bash
# ty-dolla-design: stage gate. Checks that the records in audit/ are complete
# enough to end a stage. Run it from the site repository root:
#
#   bash <skill folder>/scripts/gate.sh <stage 0..7>
#   bash <skill folder>/scripts/gate.sh fix <item id>   (before writing the marker)
#
# Prints one "FAIL: ..." line per problem, then "gate <what>: pass" or
# "gate <what>: fail (<n>)". Exit 0 on pass, 1 on fail, 2 on bad use.
# Write the last line in the stage's evidence (`gate:`).
#
# Limit: it reads only the records. It cannot tell whether a record is true,
# and it cannot make anyone run it. The plugin hook runs "fix <item>" before
# it lets the fixing marker be written; nothing else calls it by itself.
#
# Needs bash, awk and git. YAML (the block in progress.md) is parsed with ruby,
# or python3 -I with PyYAML; JSON with jq or python3 -I.

what="$1"
arg="$2"
case "$what" in
  [0-7]) ;;
  fix) [ -n "$arg" ] || { echo "usage: gate.sh fix <item id>" >&2; exit 2; } ;;
  *) echo "usage: gate.sh <0..7> | fix <item id>" >&2; exit 2 ;;
esac

fails=0
fail() { echo "FAIL: $*"; fails=$((fails + 1)); }

A=audit
P="$A/progress.md"

# ---------------------------------------------------------------- progress.md
# Flattens the yaml block into "key=value" lines (nested keys joined by ".",
# list items by index), or prints "PARSE-ERROR: ..." .
flat=""
if [ ! -f "$P" ]; then
  fail "$P is missing"
else
  block="$(awk 'NR==1 && !/^```yaml[[:space:]]*$/ {exit} NR==1 {next} /^```[[:space:]]*$/ {exit} {print}' "$P")"
  if [ -z "$block" ]; then
    fail "$P does not start with a \`\`\`yaml block"
  elif command -v ruby >/dev/null 2>&1; then
    flat="$(printf '%s\n' "$block" | ruby -ryaml -rdate -e '
      begin
        d = YAML.safe_load(STDIN.read, [Date, Time], [], true)
      rescue Exception => e
        puts "PARSE-ERROR: #{e.message.lines.first.strip}"; exit
      end
      def walk(v, k)
        case v
        when Hash then v.each { |a, b| walk(b, k.empty? ? a.to_s : "#{k}.#{a}") }
        when Array then v.each_with_index { |b, i| walk(b, "#{k}.#{i}") }
        else puts "#{k}=#{v}"
        end
      end
      d.is_a?(Hash) ? walk(d, "") : puts("PARSE-ERROR: not a mapping")' 2>&1)" \
      || flat="PARSE-ERROR: the YAML parser (ruby) failed: $(printf '%s' "$flat" | head -n 1)"
  elif command -v python3 >/dev/null 2>&1 && python3 -I -c 'import yaml' 2>/dev/null; then
    flat="$(printf '%s\n' "$block" | python3 -I -c '
import sys, yaml
try:
    d = yaml.safe_load(sys.stdin.read())
except Exception as e:
    print("PARSE-ERROR: " + str(e).splitlines()[0]); sys.exit()
def walk(v, k):
    if isinstance(v, dict):
        for a, b in v.items(): walk(b, str(a) if not k else k + "." + str(a))
    elif isinstance(v, list):
        for i, b in enumerate(v): walk(b, k + "." + str(i))
    else:
        print(k + "=" + ("" if v is None else str(v)))
walk(d, "") if isinstance(d, dict) else print("PARSE-ERROR: not a mapping")' 2>&1)" \
      || flat="PARSE-ERROR: the YAML parser (python3) failed: $(printf '%s' "$flat" | head -n 1)"
  else
    fail "no YAML parser here (ruby, or python3 with PyYAML); $P could not be checked"
  fi
  case "$flat" in PARSE-ERROR*) fail "$P: the yaml block does not parse: ${flat#PARSE-ERROR: }"; flat="" ;; esac
fi
pv() { printf '%s\n' "$flat" | sed -n "s/^$1=//p" | head -n 1; }

if [ -n "$flat" ]; then
  [ -n "$(pv run_id)" ] || fail "progress.md: run_id is empty"
  case "$(pv fix_mode)" in command|reference) ;; *) fail "progress.md: fix_mode is not command or reference" ;; esac
  printf '%s\n' "$flat" | grep -q '^pages\.0\.id=' || fail "progress.md: no pages"
fi

# ------------------------------------------------------------ Markdown tables
# rows <file> <col>...: prints the rows of every table in <file> that has all
# the named columns, those columns only, separated by \037, cells trimmed. An
# escaped pipe "\|" stays inside its cell.
rows() {
  local f="$1"; shift
  [ -f "$f" ] || return 0
  awk -v want="$*" '
    function split_row(line, out,   n, i) {
      gsub(/\\\|/, "\001", line)
      sub(/^[[:space:]]*\|/, "", line); sub(/\|[[:space:]]*$/, "", line)
      n = split(line, out, "|")
      for (i = 1; i <= n; i++) { gsub(/^[[:space:]]+|[[:space:]]+$/, "", out[i]); gsub("\001", "\\|", out[i]) }
      return n
    }
    BEGIN { nw = split(want, w, " ") }
    /^[[:space:]]*\|/ {
      if (!intable) {
        n = split_row($0, h); ok = 1
        for (j = 1; j <= nw; j++) { idx[j] = 0; for (i = 1; i <= n; i++) if (tolower(h[i]) == tolower(w[j])) idx[j] = i; if (!idx[j]) ok = 0 }
        intable = 1; sep = 1; next
      }
      if (sep) { sep = 0; if ($0 ~ /^[[:space:]]*\|[[:space:]]*:?-/) next }
      if (!ok) next
      split_row($0, c); s = ""
      for (j = 1; j <= nw; j++) s = s (j > 1 ? "\037" : "") c[idx[j]]
      print s; next
    }
    { intable = 0 }
  ' "$f"
}

finding_files() { ls "$A/design-system.md" "$A"/pages/*.md "$A/final-check.md" 2>/dev/null; }
fix_files() { ls "$A/common.md" "$A"/pages/*.md 2>/dev/null; }

check_findings() {
  local f id st
  for f in $(finding_files); do
    while IFS=$'\037' read -r id _ st; do
      [ -n "$id" ] || continue
      case "$st" in
        open|fact-mismatch|conflict-excluded|standard-change-proposal|standard-unsettled|to-fix-list|to-decision|no-action) ;;
        "") fail "$f: finding $id has no status" ;;
        *) fail "$f: finding $id has status \"$st\", not one of reference/findings-format.md" ;;
      esac
    done < <(rows "$f" id where status)
  done
}

check_targets() {
  local n=0 cell st href width actions state obs reason
  [ -f "$A/targets.md" ] || { fail "$A/targets.md is missing"; return; }
  while IFS=$'\037' read -r cell st href width actions state obs reason; do
    [ -n "$cell" ] || continue
    n=$((n + 1))
    case "$st" in
      seen)
        local miss=""
        [ -n "$href" ] || miss="$miss href"
        [ -n "$width" ] || miss="$miss width"
        [ -n "$actions" ] || miss="$miss actions"
        [ -n "$state" ] || miss="$miss state"
        [ -n "$obs" ] || miss="$miss observation"
        [ -z "$miss" ] || fail "targets.md: cell \"$cell\" is seen without:$miss" ;;
      unseen) [ -n "$reason" ] || fail "targets.md: cell \"$cell\" is unseen without a reason" ;;
      *) fail "targets.md: cell \"$cell\" is \"$st\", not seen or unseen" ;;
    esac
  done < <(rows "$A/targets.md" cell status href width actions state observation reason)
  [ $n -gt 0 ] || fail "targets.md has no cells"
}

check_fix_rows() {
  local f id kind vis st
  for f in $(fix_files); do
    while IFS=$'\037' read -r id kind vis st; do
      [ -n "$id" ] || continue
      case "$kind" in type|color|layout|finishing|edge-case|naming|copy|accessibility|motion|none) ;;
        *) fail "$f: row $id has kind \"$kind\"" ;; esac
      case "$vis" in visible*|not-visible*|measure-failed*) ;;
        *) fail "$f: row $id has no visibility result" ;; esac
      [ -n "$st" ] || fail "$f: row $id has no status"
    done < <(rows "$f" id kind visibility status)
  done
}

stage4() {
  local id check
  check_targets
  check_findings
  check_fix_rows
  for id in $(printf '%s\n' "$flat" | sed -n 's/^pages\.\([0-9]*\)\.id=.*/\1/p'); do
    check="$(pv "pages\\.$id\\.check")"
    case "$check" in checked|awaiting-answer) ;;
      *) fail "progress.md: page $(pv "pages\\.$id\\.id") check is \"$check\"" ;; esac
  done
}

json_ok() {
  if command -v jq >/dev/null 2>&1; then jq -e . "$1" >/dev/null 2>&1
  else python3 -I -c 'import json,sys; json.load(open(sys.argv[1]))' "$1" 2>/dev/null; fi
}

choices() {
  if command -v jq >/dev/null 2>&1; then jq -r '.items[] | "\(.id)\u001f\(.choice)"' "$1"
  else python3 -I -c 'import json,sys
for i in json.load(open(sys.argv[1]))["items"]: print(i.get("id","")+"\x1f"+str(i.get("choice","")))' "$1"; fi
}

case "$what" in
  0) ;;
  1)
    [ -f "$A/design-system.md" ] || fail "$A/design-system.md is missing"
    grep -q '^#.*Observed' "$A/design-system.md" 2>/dev/null || fail "design-system.md has no \"Observed\" section"
    grep -q '^#.*Findings' "$A/design-system.md" 2>/dev/null || fail "design-system.md has no \"Findings\" section"
    [ -n "$(rows "$A/targets.md" cell status)" ] || fail "targets.md has no cells"
    check_findings ;;
  2|3)
    if [ ! -f "$A/decisions.json" ]; then fail "$A/decisions.json is missing"
    elif ! json_ok "$A/decisions.json"; then fail "decisions.json does not parse"
    else
      while IFS=$'\037' read -r id ch; do
        case "$ch" in recommended|keep|different|no-answer) ;;
          *) fail "decisions.json: $id choice is \"$ch\"" ;; esac
      done < <(choices "$A/decisions.json")
    fi
    [ "$what" = 3 ] && { [ -f DESIGN.md ] || fail "DESIGN.md is missing"; } ;;
  4) stage4 ;;
  fix)
    stage4
    [ "$(pv 'bundles\.2')" = answered ] || fail "bundle 2 is not answered"
    found=""
    for f in $(fix_files); do
      while IFS=$'\037' read -r id st ap; do
        [ "$id" = "$arg" ] || continue
        found=1
        case "$st" in approved|held) ;; *) fail "item $arg has status \"$st\", not approved" ;; esac
        [ -n "$ap" ] || fail "item $arg has no approved_in"
      done < <(rows "$f" id status approved_in)
    done
    [ -n "$found" ] || fail "item $arg is not a row in common.md or a page fix table" ;;
  5|6)
    [ ! -e "$A/fixing.txt" ] || fail "$A/fixing.txt is still there"
    if [ "$what" = 5 ]; then list="$A/common.md"; else list="$(ls "$A"/pages/*.md 2>/dev/null)"; fi
    for f in $list; do
      while IFS=$'\037' read -r id st cm; do
        [ -n "$id" ] || continue
        case "$st" in
          approved) fail "$f: $id is still approved, not fixed or held" ;;
          fixed)
            h="$(printf '%s' "$cm" | grep -oE '[0-9a-f]{7,40}' | head -n 1)"
            { [ -n "$h" ] && git cat-file -e "$h^{commit}" 2>/dev/null; } || fail "$f: $id is fixed without a commit on this repository" ;;
        esac
        case "$st" in fixed|held)
          grep -q "^|[[:space:]]*$id[[:space:]]*|" "$A/fix-log.md" 2>/dev/null || fail "$id has no line in fix-log.md" ;;
        esac
      done < <(rows "$f" id status commit)
    done ;;
  7)
    [ -f "$A/final-check.md" ] || fail "$A/final-check.md is missing"
    check_findings ;;
esac

label="$what${arg:+ $arg}"
if [ $fails -eq 0 ]; then
  echo "gate $label: pass"
  exit 0
fi
echo "gate $label: fail ($fails)"
exit 1
