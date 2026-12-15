#!/bin/bash
# ty-dolla-design: stage gate. Checks that the records in audit/ are complete
# enough to end a stage. Run it from the site repository root:
#
#   bash <skill folder>/scripts/gate.sh <stage 0..7>
#   bash <skill folder>/scripts/gate.sh fix <item id> [<marker file>]
#   bash <skill folder>/scripts/gate.sh progress     (after each write of progress.md)
#
# Prints one "FAIL: ..." line per problem, "note: ..." lines that are not
# problems, then "gate <what>: pass" or "gate <what>: fail (<n>)". Exit 0 on
# pass, 1 on fail, 2 on bad use. Write the last line in the stage's evidence
# (`gate:`).
#
# Limit: it reads only the records. It cannot tell whether a record is true,
# and it cannot make anyone run it. The plugin hook runs "fix <item> <marker>"
# before it lets the fixing marker be written; nothing else calls it by itself.
#
# Needs only bash, git, awk, sed, grep and sort. The yaml block of
# progress.md is always read with scripts/yaml-read.awk; if ruby, or python3
# with PyYAML, is here, it is also parsed as YAML. JSON is read with jq, else
# python3 -I, else scripts/json-read.awk.

here="$(cd "$(dirname "$0")" && pwd -P)"
what="$1"
arg="$2"
mfile="$3"
case "$what" in
  [0-7]|progress) ;;
  fix) [ -n "$arg" ] || { echo "usage: gate.sh fix <item id> [<marker file>]" >&2; exit 2; } ;;
  *) echo "usage: gate.sh <0..7> | fix <item id> [<marker file>] | progress" >&2; exit 2 ;;
esac

fails=0
fail() { echo "FAIL: $*"; fails=$((fails + 1)); }

A=audit
P="$A/progress.md"
KINDS="type color layout finishing edge-case naming copy accessibility motion none"

# ---------------------------------------------------------------- progress.md
# flat: "key=value" lines of the yaml block (reference/progress-format.md).
flat=""
read_progress() {
  local block out rc tmp
  if [ ! -f "$P" ]; then fail "$P is missing"; return; fi
  block="$(awk 'NR==1 && !/^```yaml[[:space:]]*$/ {exit} NR==1 {next} /^```[[:space:]]*$/ {exit} {print}' "$P")"
  if [ -z "$block" ]; then fail "$P does not start with a \`\`\`yaml block, or the block is empty"; return; fi

  # 1. As YAML, with a library if one is here: ruby, else python3 with PyYAML.
  rc=9
  if command -v ruby >/dev/null 2>&1; then
    out="$(printf '%s\n' "$block" | ruby -ryaml -rdate -e '
      begin
        d = YAML.safe_load(STDIN.read, permitted_classes: [Date, Time], aliases: true)
      rescue Psych::Exception => e
        puts e.message.lines.first.to_s.strip; exit 3
      end
      exit(d.is_a?(Hash) ? 0 : 5)' 2>&1)"
    rc=$?
  fi
  if [ $rc != 0 ] && [ $rc != 3 ] && [ $rc != 5 ] && command -v python3 >/dev/null 2>&1 \
      && python3 -I -c 'import yaml' 2>/dev/null; then
    out="$(printf '%s\n' "$block" | python3 -I -c '
import sys, yaml
try:
    d = yaml.safe_load(sys.stdin.read())
except yaml.YAMLError as e:
    print(str(e).splitlines()[0]); sys.exit(3)
sys.exit(0 if isinstance(d, dict) else 5)' 2>&1)"
    rc=$?
  fi
  case $rc in
    0) ;;
    3) fail "$P: the yaml block does not parse as YAML: $(printf '%s' "$out" | head -n 1)" ;;
    5) fail "$P: the yaml block is not a mapping" ;;
    *) echo "note: no working YAML library here (ruby, or python3 with PyYAML); $P was read with the awk reader only" ;;
  esac

  # 2. Always with the awk reader: the subset every machine can read. The
  #    values the gate uses come from here, so they are the same everywhere.
  tmp="$(mktemp)" || { fail "could not make a temporary file"; return; }
  if ! flat="$(printf '%s\n' "$block" | LC_ALL=C awk -f "$here/yaml-read.awk" 2>"$tmp")"; then
    fail "$P: the yaml block is outside the allowed subset (reference/progress-format.md): $(head -n 1 "$tmp")"
    flat=""
  fi
  rm -f "$tmp"
}
pv() { printf '%s\n' "$flat" | sed -n "s/^$1=//p" | head -n 1; }

check_progress() {
  read_progress
  [ -n "$flat" ] || return
  [ -n "$(pv run_id)" ] || fail "progress.md: run_id is empty"
  case "$(pv fix_mode)" in command|reference) ;; *) fail "progress.md: fix_mode is not command or reference" ;; esac
  printf '%s\n' "$flat" | grep -q '^pages\.0\.id=' || fail "progress.md: no pages"
}

# ------------------------------------------------------------ Markdown tables
SPLIT='
  function split_row(line, out,   n, i) {
    gsub(/\\\|/, "\001", line)
    sub(/^[[:space:]]*\|/, "", line); sub(/\|[[:space:]]*$/, "", line)
    n = split(line, out, "|")
    for (i = 1; i <= n; i++) { gsub(/^[[:space:]]+|[[:space:]]+$/, "", out[i]); gsub("\001", "\\|", out[i]) }
    return n
  }'

# rows <file> <col>...: prints the rows of every table in <file> that has all
# the named columns, those columns only, separated by \037, cells trimmed. An
# escaped pipe "\|" stays inside its cell.
rows() {
  local f="$1"; shift
  [ -f "$f" ] || return 0
  awk -v want="$*" "$SPLIT"'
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

# missing_cols <file> <id regex> <col>...: fails for each table whose rows
# hold an id matching the regex in the first column but that lacks one of the
# named columns, so such a table is not skipped without a word.
missing_cols() {
  local f="$1" re="$2" line; shift 2
  [ -f "$f" ] || return 0
  while IFS= read -r line; do
    [ -n "$line" ] && fail "$f: $line"
  done < <(awk -v want="$*" -v re="$re" "$SPLIT"'
    BEGIN { nw = split(want, w, " ") }
    /^[[:space:]]*\|/ {
      if (!intable) {
        n = split_row($0, h); miss = ""
        for (j = 1; j <= nw; j++) { hit = 0; for (i = 1; i <= n; i++) if (tolower(h[i]) == tolower(w[j])) hit = 1; if (!hit) miss = miss " " w[j] }
        intable = 1; sep = 1; told = 0; next
      }
      if (sep) { sep = 0; if ($0 ~ /^[[:space:]]*\|[[:space:]]*:?-/) next }
      split_row($0, c)
      if (miss != "" && !told && c[1] ~ re) { print "the table with row " c[1] " has no column:" miss; told = 1 }
      next
    }
    { intable = 0 }
  ' "$f")
}

# cell_counts <file>: fails for each table row with more cells than the
# header (an unescaped "|" inside a cell shifts every column after it). A row
# with fewer cells is left alone: Markdown reads the missing trailing cells
# as empty.
cell_counts() {
  local f="$1" line
  [ -f "$f" ] || return 0
  while IFS= read -r line; do
    [ -n "$line" ] && fail "$f: $line"
  done < <(awk "$SPLIT"'
    /^[[:space:]]*\|/ {
      if (!intable) { hn = split_row($0, h); intable = 1; sep = 1; next }
      if (sep) { sep = 0; if ($0 ~ /^[[:space:]]*\|[[:space:]]*:?-/) next }
      n = split_row($0, c)
      if (n > hn) print "line " NR " has " n " cells, the header has " hn " (escape a \"|\" inside a cell as \"\\|\")"
      next
    }
    { intable = 0 }
  ' "$f")
}

FIND_RE='^F-'
FIX_RE='^(C[0-9]|P-)'
finding_files() { ls "$A/design-system.md" "$A"/pages/*.md "$A/final-check.md" 2>/dev/null; }
fix_files() { ls "$A/common.md" "$A"/pages/*.md 2>/dev/null; }

check_findings() {
  local f id st kind basis bcol
  for f in $(finding_files); do
    # basis is new in 0.2.1: required from stage 1 on new audits; a ledger
    # written before it (no basis column) is read without basis checks.
    if [ "$what" = 1 ] || grep -Eqi '^[[:space:]]*\|.*\|[[:space:]]*basis[[:space:]]*\|' "$f"; then
      missing_cols "$f" "$FIND_RE" id where cell what evidence kind basis source original status; bcol=basis
    else
      missing_cols "$f" "$FIND_RE" id where cell what evidence kind source original status; bcol=kind
    fi
    while IFS=$'\037' read -r id _ st kind basis; do
      [ -n "$id" ] || continue
      kind="$(printf '%s' "$kind" | tr -d '`' | tr 'A-Z' 'a-z')"; basis="$(printf '%s' "$basis" | tr -d '`' | tr 'A-Z' 'a-z')"
      if [ "$bcol" = basis ]; then
      case "$kind:$basis:$st" in
        recommendation:standard:*|recommendation:broken:*|recommendation:design-md:*|recommendation:none:*|observation:-:*|observation::*|recommendation::open) ;;
        recommendation::*) fail "$f: finding $id is a recommendation with no basis; only an open row may leave it empty" ;;
        recommendation:*) fail "$f: finding $id is a recommendation with basis \"$basis\" (standard, broken, design-md or none)" ;;
      esac
      [ "$st" = taste-question ] && { [ "$kind" = recommendation ] && [ "$basis" = none ] || fail "$f: finding $id is taste-question but is not a recommendation with basis none"; }
      [ "$st" = to-fix-list ] && [ "$basis" = none ] && fail "$f: finding $id has basis none (taste) but is to-fix-list; taste goes to a decision or a taste question"
      fi
      case "$st" in
        open|fact-mismatch|conflict-excluded|standard-change-proposal|standard-unsettled|taste-question|to-fix-list|to-decision|no-action) ;;
        "") fail "$f: finding $id has no status" ;;
        *) fail "$f: finding $id has status \"$st\", not one of reference/findings-format.md" ;;
      esac
    done < <(rows "$f" id where status kind $bcol)
  done
}

# check_report: the saved bundle 3 (audit/sent/bundle-3-<round>.md, all
# rounds together) names every finding ID of the ledger on its own (no
# ranges), and each finding still "open" on a line that also says
# not-asked-yet (reference/findings-format.md, "End states").
# check_rechecks: if final-check.md uses "judge re-check <page>: done" lines (steps/7-final.md),
# every page in progress.md has exactly one.
check_rechecks() {
  local F="$A/final-check.md" i id n
  [ -f "$F" ] && [ -n "$flat" ] || return
  grep -q '^judge re-check [^:]*: done' "$F" || return
  for i in $(printf '%s\n' "$flat" | sed -n 's/^pages\.\([0-9]*\)\.[a-z_]*=.*/\1/p' | sort -un); do
    id="$(pv "pages\\.$i\\.id")"
    [ -n "$id" ] || continue
    n="$(grep -c "^judge re-check $id: done" "$F")"
    [ "$n" = 1 ] || fail "final-check.md: page $id has $n \"judge re-check $id: done\" lines, not 1"
  done
}

check_report() {
  local files all f id st re
  files="$(ls "$A"/sent/bundle-3-*.md 2>/dev/null)"
  [ -n "$files" ] || { fail "no saved bundle 3 ($A/sent/bundle-3-<round>.md): save it first, run this gate, then send that text"; return; }
  all="$(cat $files)"
  for f in $(finding_files); do
    while IFS=$'\037' read -r id st; do
      case "$id" in F-*) ;; *) continue ;; esac
      re="(^|[^A-Za-z0-9-])$(printf '%s' "$id" | sed 's/[][\.^$*+?(){}|/]/\\&/g')([^A-Za-z0-9-]|$)"
      if ! printf '%s\n' "$all" | grep -Eq -- "$re"; then
        fail "bundle 3 does not name finding $id from $f (write each ID on its own line with its end state, no ranges)"
      elif [ "$st" = open ] && ! printf '%s\n' "$all" | grep -E -- "$re" | grep -q 'not-asked-yet'; then
        fail "bundle 3 does not show open finding $id as not-asked-yet on the same line"
      fi
    done < <(rows "$f" id status)
  done
}

# Also sets cells_pages: the page part of every cell, one per line.
check_targets() {
  local n=0 ns=0 nu=0 cell st href width actions state obs reason total
  local seen_cells=""
  cells_pages=""
  [ -f "$A/targets.md" ] || { fail "$A/targets.md is missing"; return; }
  cell_counts "$A/targets.md"
  # Only the cells table: its first column holds "page | band | state".
  missing_cols "$A/targets.md" '[|]' cell how check roles source status href width actions state observation reason
  while IFS=$'\037' read -r cell st href width actions state obs reason; do
    [ -n "$cell" ] || continue
    n=$((n + 1))
    printf '%s\n' "$seen_cells" | grep -qxF -- "$cell" && fail "targets.md: cell \"$cell\" is listed twice"
    seen_cells="$seen_cells
$cell"
    cells_pages="$cells_pages
$(printf '%s' "$cell" | sed 's/[[:space:]]*\\\{0,1\}|.*//')"
    case "$st" in seen) ns=$((ns + 1)) ;; unseen) nu=$((nu + 1)) ;; esac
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
  total="$(pv 'targets\.total')"
  [ -z "$flat" ] || [ "$total" = "$n" ] || fail "targets.md has $n cells, but targets.total in progress.md is \"$total\""
  [ -z "$flat" ] || [ "$(pv 'targets\.seen')" = "$ns" ] || fail "targets.md has $ns seen cells, but targets.seen in progress.md is \"$(pv 'targets\.seen')\""
  [ -z "$flat" ] || [ "$(pv 'targets\.unseen')" = "$nu" ] || fail "targets.md has $nu unseen cells, but targets.unseen in progress.md is \"$(pv 'targets\.unseen')\""
}

# check_coverage: every page in progress.md × every band ("Bands" table) ×
# every state ("States" table) is a cell, or a "Not possible" row with a
# reason (reference/lists-format.md, audit/targets.md). Also: no cell or row
# outside those names, no key both a cell and a Not possible row, default and
# keyboard focus dropped only by the person, no banned or empty reason.
# At most 20 missing keys are printed one by one; the rest are counted.
check_coverage() {
  local T="$A/targets.md" bands states pages cells nots i id b s r key st miss=0 k
  [ -f "$T" ] || return
  [ -n "$flat" ] || return
  norm() { sed -e 's/`//g' -e 's/\\|/|/g' -e 's/[[:space:]]*|[[:space:]]*/|/g' -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//'; }
  bands="$(rows "$T" band width | cut -d$'\037' -f1 | norm | grep -v '^$')"
  states="$(rows "$T" screen_state how | cut -d$'\037' -f1 | norm | grep -v '^$')"
  [ -n "$bands" ] || { fail "targets.md has no \"Bands\" table (band, width, source)"; return; }
  [ -n "$states" ] || { fail "targets.md has no \"States\" table (screen_state, how, source)"; return; }
  for st in default "keyboard focus"; do
    printf '%s\n' "$states" | grep -qxF -- "$st" || fail "targets.md: the \"States\" table has no \"$st\" row"
  done
  pages=""
  for i in $(printf '%s\n' "$flat" | sed -n 's/^pages\.\([0-9]*\)\.[a-z_]*=.*/\1/p' | sort -un); do
    id="$(pv "pages\\.$i\\.id")"
    [ -n "$id" ] || { fail "progress.md: page $i has no id"; continue; }
    pages="$pages$id
"
  done
  cells="$(rows "$T" cell status | cut -d$'\037' -f1 | norm | grep -v '^$')"
  # each cell key: three parts, all known
  while IFS= read -r k; do
    [ -n "$k" ] || continue
    IFS='|' read -r id b s r <<< "$k"
    if [ -z "$s" ] || [ -n "$r" ]; then fail "targets.md: cell \"$k\" is not \"page | band | state\""; continue; fi
    printf '%s' "$pages" | grep -qxF -- "$id" || fail "targets.md: cell \"$k\": page \"$id\" is not in progress.md"
    printf '%s\n' "$bands" | grep -qxF -- "$b" || fail "targets.md: cell \"$k\": band \"$b\" is not in \"Bands\""
    printf '%s\n' "$states" | grep -qxF -- "$s" || fail "targets.md: cell \"$k\": state \"$s\" is not in \"States\""
  done <<< "$cells"
  nots=""
  while IFS=$'\037' read -r id b s r; do
    id="$(printf '%s' "$id" | norm)"; b="$(printf '%s' "$b" | norm)"; s="$(printf '%s' "$s" | norm)"; r="$(printf '%s' "$r" | norm)"
    [ -n "$id$b$s" ] || continue
    key="$id|$b|$s"
    printf '%s' "$pages" | grep -qxF -- "$id" || fail "targets.md: Not possible row \"$key\": page \"$id\" is not in progress.md"
    printf '%s\n' "$bands" | grep -qxF -- "$b" || fail "targets.md: Not possible row \"$key\": band \"$b\" is not in \"Bands\""
    printf '%s\n' "$states" | grep -qxF -- "$s" || fail "targets.md: Not possible row \"$key\": state \"$s\" is not in \"States\""
    printf '%s\n' "$cells" | grep -qxF -- "$key" && fail "targets.md: \"$key\" is both a cell and a Not possible row"
    case "$r" in
      "person removed (bundle "*) ;;
      *)
        case "$s" in default|"keyboard focus") fail "targets.md: \"$key\" is in \"Not possible\"; $s is always a cell unless the person removed it (\"person removed (bundle 1)\")" ;; esac
        if [ ${#r} -lt 12 ]; then fail "targets.md: Not possible row \"$key\" has no real reason (\"$r\")"
        elif printf '%s' "$r" | grep -qiE '(^|[^a-z])(same|similar|once|looks|identical|like (the )?other)([^a-z]|$)'; then
          fail "targets.md: Not possible row \"$key\": \"$r\" is a banned reason; say what is missing on that page at that width"
        fi ;;
    esac
    nots="$nots$key
"
  done < <(rows "$T" page band screen_state why_not)
  while IFS= read -r id; do
    [ -n "$id" ] || continue
    while IFS= read -r b; do
      while IFS= read -r s; do
        key="$id|$b|$s"
        printf '%s\n' "$cells" | grep -qxF -- "$key" && continue
        printf '%s' "$nots" | grep -qxF -- "$key" && continue
        miss=$((miss + 1))
        [ $miss -le 20 ] && fail "targets.md: no cell and no \"Not possible\" row for $id | $b | $s"
      done <<< "$states"
    done <<< "$bands"
  done <<< "$pages"
  [ $miss -gt 20 ] && fail "targets.md: $((miss - 20)) more page | band | state keys have no cell and no Not possible row"
  return 0
}

# check_fix_rows [asked]: kind, visibility and status of every fix row. With
# "asked", only rows already sent to the person (asked_in not empty), so a row
# found during fixing does not block the other items.
check_fix_rows() {
  local f id kind vis st asked
  for f in $(fix_files); do
    missing_cols "$f" "$FIX_RE" id decision finding files selectors change kind visibility pages affects asked_in approved_in status commit
    while IFS=$'\037' read -r id kind vis st asked; do
      [ -n "$id" ] || continue
      [ "$1" = asked ] && [ -z "$asked" ] && [ "$id" != "${2:-}" ] && continue
      case " $KINDS " in *" $kind "*) ;; *) fail "$f: row $id has kind \"$kind\"" ;; esac
      case "$vis" in visible*|not-visible*|measure-failed*) ;;
        *) fail "$f: row $id has no visibility result" ;; esac
      [ -n "$st" ] || fail "$f: row $id has no status"
    done < <(rows "$f" id kind visibility status asked_in)
  done
}

stage4() {
  local i id check
  check_targets
  check_coverage
  check_findings
  check_fix_rows "$1" "${2:-}"
  [ -n "$flat" ] || return
  for i in $(printf '%s\n' "$flat" | sed -n 's/^pages\.\([0-9]*\)\.id=.*/\1/p'); do
    id="$(pv "pages\\.$i\\.id")"
    check="$(pv "pages\\.$i\\.check")"
    case "$check" in checked|awaiting-answer) ;;
      *) fail "progress.md: page $id check is \"$check\"" ;; esac
    [ -s "$A/pages/$id.md" ] || fail "$A/pages/$id.md is missing or empty"
    printf '%s\n' "$cells_pages" | grep -qxF -- "$id" || fail "targets.md has no cell for page $id"
  done
}

# json_flat <file>: "path=value" lines, as scripts/json-read.awk prints them.
json_flat() {
  if command -v jq >/dev/null 2>&1; then
    jq -r 'paths(scalars) as $p | ($p | map(tostring) | join(".")) + "=" + (getpath($p) | if . == null then "" else tostring end | gsub("\n"; " "))' "$1" 2>/dev/null
  elif command -v python3 >/dev/null 2>&1; then
    python3 -I -c '
import json, sys
def walk(v, k):
    if isinstance(v, dict):
        for a, b in v.items(): walk(b, a if not k else k + "." + a)
    elif isinstance(v, list):
        for i, b in enumerate(v): walk(b, k + "." + str(i))
    else:
        s = "" if v is None else ("true" if v is True else "false" if v is False else str(v))
        print(k + "=" + s.replace("\n", " "))
walk(json.load(open(sys.argv[1])), "")' "$1" 2>/dev/null
  else
    LC_ALL=C awk -f "$here/json-read.awk" "$1" 2>/dev/null
  fi
}

check_decisions() {
  local j i id ch
  if [ ! -s "$A/decisions.json" ]; then fail "$A/decisions.json is missing or empty"; return; fi
  if ! j="$(json_flat "$A/decisions.json")"; then fail "decisions.json does not parse as JSON"; return; fi
  printf '%s\n' "$j" | grep -qx 'format=1' || fail "decisions.json: format is not 1"
  for i in $(printf '%s\n' "$j" | sed -n 's/^items\.\([0-9]*\)\..*/\1/p' | sort -un); do
    id="$(printf '%s\n' "$j" | sed -n "s/^items\\.$i\\.id=//p")"
    [ -n "$id" ] || fail "decisions.json: item $i has no id"
    ch="$(printf '%s\n' "$j" | sed -n "s/^items\\.$i\\.choice=//p")"
    case "$ch" in recommended|keep|different|no-answer) ;;
      *) fail "decisions.json: ${id:-item $i} choice is \"$ch\"" ;; esac
  done
}

# Paths in a "files" cell or in file= lines: one per line, sorted.
path_set() { tr ',' '\n' | sed 's/`//g; s/^[[:space:]]*//; s/[[:space:]]*$//' | grep . | sort -u; }

check_fix_item() {
  local f id st ap kind files asked found="" src held rounds s sides
  stage4 asked "$arg"
  [ "$(pv 'bundles\.2')" = answered ] || fail "bundle 2 is not answered"
  for f in $(fix_files); do
    while IFS=$'\037' read -r id st ap kind files asked; do
      [ "$id" = "$arg" ] || continue
      found=1
      # A held item is fixed again only after "fix now" in bundle 3 set it
      # approved again, with that round in approved_in (steps/7-final.md).
      [ "$st" = approved ] || fail "item $arg has status \"$st\", not approved"
      [ -n "$ap" ] || fail "item $arg has no approved_in"
      [ -n "$asked" ] || fail "item $arg has no asked_in: it was never sent to the person, so it cannot be approved"
      held="$(rows "$A/fix-log.md" item check | awk -F '\037' -v id="$arg" '$1 == id && $2 ~ /held/' | grep -c .)"
      rounds="$(printf '%s' "$ap" | tr ',' '\n' | sed 's/^[[:space:]]*//; s/[[:space:]]*$//' | grep '^3\.' | sort -u | grep -c .)"
      [ "$rounds" -ge "$held" ] || fail "item $arg was held $held time(s), but approved_in \"$ap\" has $rounds bundle 3 round(s): a held item is fixed again only after \"fix now\" in a new bundle 3 round"
      src="$(pv "fixing\\.kinds\\.$kind")"
      case "$src" in
        borrowed:*) [ "$(pv 'fixing\.approved')" = true ] \
          || fail "item $arg (kind $kind) would use borrowed guidance ($src), but the guidance list is not approved (fixing.approved: \"$(pv 'fixing\.approved')\")" ;;
      esac
      if [ -n "$mfile" ]; then
        [ "$(printf '%s\n' "$files" | path_set)" = "$(sed -n 's/^file=//p' "$mfile" | path_set)" ] \
          || fail "the marker's file= lines are not the files of row $arg ($files)"
        sides="$(printf '%s\n' "$flat" | sed -n 's/^side_paths\.[0-9]*=//p')"
        while IFS= read -r s; do
          [ -n "$s" ] || continue
          printf '%s\n' "$sides" | grep -qxF -- "$s" || fail "side=$s is not in side_paths of progress.md"
          [ -z "$(git ls-files -- "$s" 2>/dev/null | head -n 1)" ] || fail "side=$s covers tracked files"
        done < <(sed -n 's/^side=//p' "$mfile" | path_set)
      fi
    done < <(rows "$f" id status approved_in kind files asked_in)
  done
  [ -n "$found" ] || fail "item $arg is not a row in common.md or a page fix table"
}

check_fixed() {
  local list f id st cm h
  [ ! -e "$A/fixing.txt" ] || fail "$A/fixing.txt is still there"
  missing_cols "$A/fix-log.md" "$FIX_RE" item attempt kind guidance command mode scope hooks files check measured commit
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
        rows "$A/fix-log.md" item | grep -qxF -- "$id" || fail "$id has no line in fix-log.md" ;;
      esac
    done < <(rows "$f" id status commit)
  done
}

case "$what" in
  progress) check_progress ;;
  0)
    check_progress
    [ -z "$flat" ] || [ -n "$(pv pages_source)" ] || fail "progress.md: pages_source is empty (steps/0-setup.md, step 2)" ;;
  1)
    check_progress
    [ -s "$A/design-system.md" ] || fail "$A/design-system.md is missing or empty"
    grep -q '^#.*Observed' "$A/design-system.md" 2>/dev/null || fail "design-system.md has no \"Observed\" section"
    grep -q '^#.*Findings' "$A/design-system.md" 2>/dev/null || fail "design-system.md has no \"Findings\" section"
    [ -n "$(rows "$A/targets.md" cell status)" ] || fail "targets.md has no cells"
    cell_counts "$A/targets.md"
    check_coverage
    check_findings ;;
  2|3)
    check_progress
    check_decisions
    [ "$what" = 3 ] && { [ -s DESIGN.md ] || fail "DESIGN.md is missing or empty"; } ;;
  4) check_progress; stage4 ;;
  fix) check_progress; check_fix_item ;;
  5|6) check_progress; check_fixed ;;
  7)
    check_progress
    [ -s "$A/final-check.md" ] || fail "$A/final-check.md is missing or empty"
    check_rechecks
    check_findings
    check_report ;;
esac

label="$what${arg:+ $arg}"
if [ $fails -eq 0 ]; then
  echo "gate $label: pass"
  exit 0
fi
echo "gate $label: fail ($fails)"
exit 1
