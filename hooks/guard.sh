#!/bin/bash
# ty-dolla-design test build (b-test): scope guard for stages 5 and 6.
#
# Does nothing unless <site repo>/audit/fixing.txt exists, or is being written.
# The site repo is found from the event's cwd first, then CLAUDE_PROJECT_DIR,
# then the working folder. The skill writes the marker with Write when it
# starts an approved item and removes it with rm after the common check
# (reference/rules.md, "Fixing").
#
# Marker lines (one key=value per line; file= and side= may repeat):
#   ty-dolla-design fixing 1
#   run=<run_id in audit/progress.md>  item=<item id>  base=<HEAD at item start>
#   file=<repo-relative path the item may change>
#   side=<repo-relative path prefix a card may write as a side effect>
# Trailing spaces and CR are ignored.
#
# Writing the marker (PreToolUse on Write of audit/fixing.txt, no marker yet):
# allowed only if the content is well formed, run= matches progress.md, base=
# is HEAD, the tree is clean apart from audit/ and the side= paths, and
# scripts/gate.sh passes for "fix <item>" (stage 4 records complete, bundle 2
# answered, the item approved). Then the content's hash goes to
# audit/fixing.ok. A marker whose hash is not there (for example one written
# by a shell command) counts as not written through the gate.
#
# Modes:
#   pre        PreToolUse on Edit/Write: deny paths outside the item's files.
#   post-edit  PostToolUse on Edit/Write: short note of changed files and lines
#              (exit 0 with additionalContext); problems with exit 2.
#   post-bash  PostToolUse on Bash: speak only if something is out of scope
#              (exit 2), and not twice in a row for the same problem.
# Edits under audit/ get no note and no problem report.
#
# Needs bash and git. The hook input is read with jq, or with python3 -I if jq
# is missing; if neither works, pre denies while a marker exists.

mode="$1"
input="$(cat)"
here="$(cd "$(dirname "$0")" && pwd -P)"
gate="$here/../skills/ty-dolla-design/scripts/gate.sh"
MARK1="ty-dolla-design fixing 1"

have_jq=0; have_py=0
command -v jq >/dev/null 2>&1 && have_jq=1
command -v python3 >/dev/null 2>&1 && have_py=1

# jfield <jq filter> <python expression on d>: prints a string field, raw.
jfield() {
  if [ $have_jq = 1 ]; then
    printf '%s' "$input" | jq -j "$1" 2>/dev/null
  elif [ $have_py = 1 ]; then
    printf '%s' "$input" | python3 -I -c '
import json, sys
d = json.load(sys.stdin)
v = eval(sys.argv[1], {}, {"d": d})
sys.stdout.write(v if isinstance(v, str) else "")' "$2" 2>/dev/null
  else
    return 1
  fi
}

trim() { tr -d '\r' | sed 's/[[:space:]]*$//'; }

# Finds the site repo: the first of cwd, CLAUDE_PROJECT_DIR, PWD whose repo
# has a marker. Sets root (physical path) or leaves it empty.
cwd="$(jfield '.cwd // empty' 'd.get("cwd") or ""')"
root=""
for start in "$cwd" "${CLAUDE_PROJECT_DIR:-}" "$PWD"; do
  [ -n "$start" ] && [ -d "$start" ] || continue
  r="$(git -C "$start" rev-parse --show-toplevel 2>/dev/null)" || continue
  r="$(cd "$r" && pwd -P)" || continue
  if [ -f "$r/audit/fixing.txt" ]; then root="$r"; break; fi
done

# read_path <repo>: reads the edited path into fp (physical) and rel
# (relative to <repo>, empty if outside it). Returns 1 if it cannot be read.
read_path() {
  fp="$(jfield '.tool_input.file_path // .tool_input.notebook_path // empty' \
    'd.get("tool_input", {}).get("file_path") or d.get("tool_input", {}).get("notebook_path") or ""')" || return 1
  rel=""
  [ -n "$fp" ] || return 1
  case "$fp" in /*) ;; *) fp="${cwd:-$PWD}/$fp" ;; esac
  local d rest real
  d="$(dirname "$fp")"
  rest="$(basename "$fp")"
  while [ ! -d "$d" ]; do
    rest="$(basename "$d")/$rest"
    d="$(dirname "$d")"
  done
  real="$(cd "$d" && pwd -P)/$rest"
  fp="$real"
  [ -n "$1" ] || return 0
  case "$real" in "$1"/*) rel="${real#"$1"/}" ;; esac
  case "/$rel/" in */../*|*/./*) rel="" ;; esac
  return 0
}

# run_id from audit/progress.md (first "run_id:" line).
progress_run() {
  sed -n 's/^run_id:[[:space:]]*//p' "$1/audit/progress.md" 2>/dev/null | head -n 1 \
    | sed 's/[[:space:]]#.*$//' | tr -d "\"'\r" | sed 's/[[:space:]]*$//'
}

# mval <file> <key>: all values of key= lines, trimmed.
mval() { trim < "$1" | sed -n "s/^$2=//p"; }

# marker_errors <file> <repo>: prints why the marker text is not valid, one
# reason per line; nothing if it is valid.
marker_errors() {
  local f="$1" r="$2" first run pr n
  first="$(head -n 1 "$f" | trim)"
  [ "$first" = "$MARK1" ] || echo "first line is not \"$MARK1\""
  run="$(mval "$f" run | head -n 1)"
  pr="$(progress_run "$r")"
  [ -n "$run" ] || echo "no run= line"
  [ -n "$pr" ] || echo "no run_id in audit/progress.md"
  [ -n "$run" ] && [ -n "$pr" ] && [ "$run" != "$pr" ] && echo "run=$run is not the run_id $pr in audit/progress.md"
  [ -n "$(mval "$f" item | head -n 1)" ] || echo "no item= line"
  [ -n "$(mval "$f" base | head -n 1)" ] || echo "no base= line"
  n="$(mval "$f" file | grep -c .)"
  [ "$n" -gt 0 ] || echo "no file= line"
}

note() {
  local tag=""
  case "${rel##*/}" in ty-dolla-design-selftest-*) tag=" selftest" ;; esac
  printf '%s %s run=%s item=%s%s %s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$mode" \
    "${m_run:-?}" "${item:-?}" "$tag" "$1" >> "$root/audit/hook-log.txt" 2>/dev/null
}

deny() {
  [ -n "$root" ] && note "deny ${rel:-$fp}: $1"
  echo "ty-dolla-design: blocked. $1. Go back to the procedure (reference/rules.md, \"Fixing\")." >&2
  exit 2
}

one_line() { printf '%s' "$1" | tr '\n' ';' | sed 's/;*$//; s/;\([^ ]\)/; \1/g'; }

# ---------------------------------------------------------------- no marker
if [ -z "$root" ]; then
  [ "$mode" = pre ] || exit 0
  # Only a write of a new marker is checked here.
  read_path "" || exit 0
  case "$fp" in */audit/fixing.txt) ;; *) exit 0 ;; esac
  r="$(git -C "$(dirname "$(dirname "$fp")")" rev-parse --show-toplevel 2>/dev/null)" || exit 0
  r="$(cd "$r" && pwd -P)" || exit 0
  [ "$fp" = "$r/audit/fixing.txt" ] || exit 0
  root="$r"
  rel=audit/fixing.txt
  tool="$(jfield '.tool_name // empty' 'd.get("tool_name") or ""')"
  [ "$tool" = Write ] || deny "Write the marker audit/fixing.txt whole, with the Write tool"
  tmp="$(mktemp)" || deny "The hook could not make a temporary file"
  trap 'rm -f "$tmp"' EXIT
  jfield '.tool_input.content // empty' 'd.get("tool_input", {}).get("content") or ""' > "$tmp" \
    || deny "The hook could not read the marker content (it needs jq or python3)"
  errs="$(marker_errors "$tmp" "$root")"
  m_run="$(mval "$tmp" run | head -n 1)"
  item="$(mval "$tmp" item | head -n 1)"
  base="$(mval "$tmp" base | head -n 1)"
  head="$(git -C "$root" rev-parse HEAD 2>/dev/null)"
  if [ -n "$base" ] && [ "$(git -C "$root" rev-parse -q --verify "$base^{commit}" 2>/dev/null)" != "$head" ]; then
    errs="$errs
base=$base is not HEAD ${head:0:12}"
  fi
  sides="$(mval "$tmp" side)"
  dirty=""
  while IFS= read -r -d '' rec; do
    p="${rec:3}"
    case "$p" in audit/*) continue ;; esac
    ok=0
    while IFS= read -r s; do
      [ -n "$s" ] || continue
      case "$p" in "$s"*) ok=1 ;; esac
    done <<< "$sides"
    [ $ok = 1 ] || dirty="$dirty $p"
  done < <(git -C "$root" -c core.quotepath=off status --porcelain -z --untracked-files=all 2>/dev/null)
  [ -z "$dirty" ] || errs="$errs
the tree is not clean outside audit/ and the side= paths:$dirty (a side-effect path left from earlier stages needs its side= line)"
  if [ -z "$(printf '%s' "$errs" | grep .)" ]; then
    if [ ! -f "$gate" ]; then
      errs="the gate script is missing: $gate"
    elif ! gout="$(cd "$root" && bash "$gate" fix "$item" 2>&1)"; then
      errs="$(printf '%s\n' "$gout" | grep -E '^(FAIL|gate)' | head -n 20)"
    fi
  fi
  if [ -n "$(printf '%s' "$errs" | grep .)" ]; then
    deny "Marker refused: $(one_line "$(printf '%s' "$errs" | grep .)")"
  fi
  git -C "$root" hash-object --no-filters -- "$tmp" > "$root/audit/fixing.ok"
  note "marker accepted, gate passed"
  exit 0
fi

# ------------------------------------------------------------ marker exists
marker="$root/audit/fixing.txt"
m_run="$(mval "$marker" run | head -n 1)"
item="$(mval "$marker" item | head -n 1)"
base="$(mval "$marker" base | head -n 1)"
files="$(mval "$marker" file)"
sides="$(mval "$marker" side)"
merrs="$(marker_errors "$marker" "$root")"
if [ -z "$merrs" ]; then
  h="$(git -C "$root" hash-object --no-filters -- "$marker" 2>/dev/null)"
  grep -qx "$h" "$root/audit/fixing.ok" 2>/dev/null \
    || merrs="the marker was not written through the gate (Write, after scripts/gate.sh passed)"
fi

in_files() {
  local f
  while IFS= read -r f; do
    [ -n "$f" ] && [ "$1" = "$f" ] && return 0
  done <<< "$files"
  return 1
}

in_sides() {
  local s
  while IFS= read -r s; do
    [ -n "$s" ] || continue
    case "$1" in "$s"*) return 0 ;; esac
  done <<< "$sides"
  return 1
}

guarded_name() {
  case "${1##*/}" in PRODUCT.md|DESIGN.md) return 0 ;; esac
  return 1
}

if [ "$mode" = pre ]; then
  read_path "$root" || deny "The hook could not read the file path from its input (it needs jq or python3)"
  [ -n "$rel" ] || deny "$fp is outside the site repository $root"
  case "$rel" in
    audit/fixing.txt) deny "The marker is not edited while it exists. Remove it with rm at the end of the item, then Write a new one" ;;
    audit/fixing.ok|audit/hook-log.txt|audit/hook-last.txt) deny "$rel is written only by the hooks" ;;
  esac
  case "$rel" in audit/*) exit 0 ;; esac
  [ -z "$merrs" ] || deny "The marker is not valid: $(one_line "$merrs"). Remove it with rm and Write it again"
  guarded_name "$rel" && deny "PRODUCT.md and DESIGN.md are not changed in stages 5 and 6"
  in_files "$rel" && exit 0
  in_sides "$rel" && { note "side $rel"; exit 0; }
  deny "$rel is not one of the files of item $item (it may change only: $(one_line "$files"))"
fi

# post-edit and post-bash
if [ "$mode" = post-edit ]; then
  # No note for the skill's own records under audit/.
  if read_path "$root" && case "$rel" in audit/*) true ;; *) false ;; esac; then
    exit 0
  fi
fi

cd "$root" || exit 0
problems=""
summary=""
[ -z "$merrs" ] || problems=" marker not valid: $(one_line "$merrs");"

if ! git rev-parse -q --verify "$base^{commit}" >/dev/null 2>&1; then
  problems="$problems base commit $base of the marker is not found;"
else
  while IFS= read -r -d '' rec; do
    IFS=$'\t' read -r a r p <<< "$rec"
    [ -n "$p" ] || continue
    if in_sides "$p" && ! guarded_name "$p"; then
      summary="$summary $p +$a -$r (side);"
      continue
    fi
    summary="$summary $p +$a -$r;"
    if guarded_name "$p" || ! in_files "$p"; then
      problems="$problems out of scope: $p;"
    fi
  done < <(git -c core.quotepath=off diff --no-renames --numstat -z "$base" -- . 2>/dev/null)

  while IFS= read -r -d '' p; do
    [ -n "$p" ] || continue
    if in_sides "$p" && ! guarded_name "$p"; then
      summary="$summary $p new (side);"
      continue
    fi
    summary="$summary $p new, $(wc -l < "$p" | tr -d ' ') lines;"
    if guarded_name "$p" || ! in_files "$p"; then
      problems="$problems out of scope: $p (new);"
    fi
  done < <(git -c core.quotepath=off ls-files -z --others --exclude-standard 2>/dev/null)

  if ! git merge-base --is-ancestor "$base" HEAD 2>/dev/null; then
    problems="$problems HEAD is no longer on top of base $base;"
  else
    while IFS= read -r s; do
      [ -n "$s" ] || continue
      case "$s" in
        "$item:"*|"Revert \"$item:"*) ;;
        *) problems="$problems commit not made for $item: \"$s\";" ;;
      esac
    done < <(git log --format=%s "$base..HEAD" 2>/dev/null)
  fi
fi

[ -n "$summary" ] || summary=" no change since base;"

if [ -n "$problems" ]; then
  last="$root/audit/hook-last.txt"
  if [ "$mode" = post-bash ] && [ "$(cat "$last" 2>/dev/null)" = "$problems" ]; then
    exit 0
  fi
  printf '%s' "$problems" > "$last"
  note "problem:$problems"
  echo "ty-dolla-design, item $item, since ${base:0:7}:$summary PROBLEM:$problems Undo what is out of scope from the item start point before anything else, or restore the whole item and hold it (reference/rules.md, \"Fixing\")." >&2
  exit 2
fi
rm -f "$root/audit/hook-last.txt"

if [ "$mode" = post-edit ]; then
  note "note:$summary"
  msg="ty-dolla-design, item $item, since ${base:0:7}:$summary Normal note, not an error. Compare this with the approved row now."
  if [ $have_jq = 1 ]; then
    jq -cn --arg m "$msg" '{hookSpecificOutput: {hookEventName: "PostToolUse", additionalContext: $m}}'
  else
    esc="$(printf '%s' "$msg" | sed 's/\\/\\\\/g; s/"/\\"/g' | tr -d '\000-\037')"
    printf '{"hookSpecificOutput":{"hookEventName":"PostToolUse","additionalContext":"%s"}}\n' "$esc"
  fi
fi
exit 0
