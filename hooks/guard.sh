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
#   attempt=<1 or 2>
#   file=<repo-relative path the item may change>
#   side=<repo-relative path prefix a card may write as a side effect>
# Trailing spaces, CR and trailing empty lines are ignored.
#
# Writing the marker (PreToolUse on Write of audit/fixing.txt, no marker yet):
# allowed only if the content is well formed, run= matches progress.md, base=
# is HEAD, the tree is clean apart from audit/ and the side= paths, and
# scripts/gate.sh passes for "fix <item> <marker>" (stage 4 records complete,
# bundle 2 answered, the item approved, file= the row's files, side= paths
# from progress.md). Then the content's hash and the session go to
# audit/fixing.ok. A marker whose hash is not there (for example one written
# by a shell command), or one written in another session, counts as not
# written through the gate.
#
# Modes:
#   pre        PreToolUse on Edit/Write: deny paths outside the item's files.
#   post-edit  PostToolUse on Edit/Write: logs "write <path>" (the file this
#              event wrote, the only proof of origin the resume check uses),
#              short note of changed files and lines (exit 0 with
#              additionalContext); problems with exit 2.
#   post-bash  PostToolUse on Bash: speak only if something is out of scope
#              (exit 2), and not twice in a row for the same problem.
#   stop       Stop (and substop, SubagentStop, logged under its own name so
#              the parent's Stop still blocks once after a worker's): if a valid marker of this session is still there when the
#              turn would end, block once (exit 2) and send the model back to
#              the item steps. Once per run, item and attempt (a "stop block"
#              line in audit/hook-log.txt), and never while stop_hook_active.
# Edits under audit/ get no note and no problem report.
#
# Needs bash, git, awk and sed. The hook input is read with jq, else python3
# -I, else scripts/json-read.awk. If the input cannot be read at all, pre
# denies, with the reason, while a marker exists or when the input names the
# marker.

mode="$1"
input="$(cat)"
here="$(cd "$(dirname "$0")" && pwd -P)"
scripts="$here/../skills/ty-dolla-design/scripts"
gate="$scripts/gate.sh"
MARK1="ty-dolla-design fixing 1"

have_jq=0; have_py=0
command -v jq >/dev/null 2>&1 && have_jq=1
command -v python3 >/dev/null 2>&1 && have_py=1

# jfield <path>: prints the string at a dotted path of the input (for
# example tool_input.file_path), raw; empty if it is not there. Returns 1 if
# the input is not JSON.
jfield() {
  local v rc
  if [ $have_jq = 1 ]; then
    printf '%s' "$input" | jq -e . >/dev/null 2>&1 || return 1
    printf '%s' "$input" | jq -j --arg p "$1" 'getpath($p | split(".")) | strings' 2>/dev/null
  elif [ $have_py = 1 ]; then
    printf '%s' "$input" | python3 -I -c '
import json, sys
d = json.load(sys.stdin)
for k in sys.argv[1].split("."):
    d = d.get(k) if isinstance(d, dict) else None
sys.stdout.write(d if isinstance(d, str) else "")' "$1" 2>/dev/null
  else
    printf '%s' "$input" | LC_ALL=C awk -v want="$1" -f "$scripts/json-read.awk" 2>/dev/null
    rc=$?
    [ $rc = 2 ] && return 1
    return 0
  fi
}

trim() { tr -d '\r' | sed 's/[[:space:]]*$//'; }

# norm_hash <file>: hash of the text with CR, trailing spaces and trailing
# empty lines removed, so a missing or extra final newline does not matter.
norm_hash() {
  trim < "$1" | awk '{ a[NR] = $0; if ($0 != "") last = NR } END { for (i = 1; i <= last; i++) print a[i] }' \
    | git hash-object --stdin
}

json_ok=1
cwd="$(jfield cwd)" || json_ok=0
session="$(jfield session_id)"

# Finds the site repo: the repo of the first of cwd, CLAUDE_PROJECT_DIR, PWD
# that is inside one. Sets root (physical path) if that repo has a marker,
# else leaves it empty. Another repo's marker never applies.
root=""
for start in "$cwd" "${CLAUDE_PROJECT_DIR:-}" "$PWD"; do
  [ -n "$start" ] && [ -d "$start" ] || continue
  r="$(git -C "$start" rev-parse --show-toplevel 2>/dev/null)" || continue
  r="$(cd "$r" && pwd -P)" || continue
  [ -f "$r/audit/fixing.txt" ] && root="$r"
  break
done

# read_path <repo>: reads the edited path into fp (physical) and rel
# (relative to <repo>, empty if outside it). Returns 1 if it cannot be read.
read_path() {
  fp="$(jfield tool_input.file_path)" || return 1
  [ -n "$fp" ] || fp="$(jfield tool_input.notebook_path)" || return 1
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
  case "$(mval "$f" attempt | head -n 1)" in 1|2) ;; *) echo "no attempt= line with 1 or 2" ;; esac
  n="$(mval "$f" file | grep -c .)"
  [ "$n" -gt 0 ] || echo "no file= line"
}

note() {
  local tag=""
  case "${rel##*/}" in ty-dolla-design-selftest-*) tag=" selftest" ;; esac
  printf '%s %s run=%s item=%s attempt=%s%s %s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$mode" \
    "${m_run:-?}" "${item:-?}" "${attempt:-?}" "$tag" "$1" >> "$root/audit/hook-log.txt" 2>/dev/null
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
  if ! read_path ""; then
    if [ $json_ok = 0 ]; then
      case "$input" in *fixing.txt*) deny "The hook could not read its input as JSON, and it names the marker; the marker was not checked" ;; esac
    fi
    exit 0
  fi
  case "$fp" in */audit/fixing.txt) ;; *) exit 0 ;; esac
  r="$(git -C "$(dirname "$(dirname "$fp")")" rev-parse --show-toplevel 2>/dev/null)" || exit 0
  r="$(cd "$r" && pwd -P)" || exit 0
  [ "$fp" = "$r/audit/fixing.txt" ] || exit 0
  root="$r"
  rel=audit/fixing.txt
  tool="$(jfield tool_name)"
  [ "$tool" = Write ] || deny "Write the marker audit/fixing.txt whole, with the Write tool"
  tmp="$(mktemp)" || deny "The hook could not make a temporary file"
  trap 'rm -f "$tmp"' EXIT
  jfield tool_input.content > "$tmp" || deny "The hook could not read the marker content from its input"
  errs="$(marker_errors "$tmp" "$root")"
  m_run="$(mval "$tmp" run | head -n 1)"
  item="$(mval "$tmp" item | head -n 1)"
  base="$(mval "$tmp" base | head -n 1)"
  attempt="$(mval "$tmp" attempt | head -n 1)"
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
    elif ! gout="$(cd "$root" && bash "$gate" fix "$item" "$tmp" 2>&1)"; then
      errs="$(printf '%s\n' "$gout" | grep -E '^(FAIL|gate)' | head -n 20)"
      # A gate that failed without its usual lines still refuses, with what it printed.
      [ -n "$(printf '%s' "$errs" | grep .)" ] || errs="scripts/gate.sh failed: $(printf '%s\n' "$gout" | grep . | tail -n 3)"
    fi
  fi
  if [ -n "$(printf '%s' "$errs" | grep .)" ]; then
    deny "Marker refused: $(one_line "$(printf '%s' "$errs" | grep .)")"
  fi
  printf '%s %s\n' "$(norm_hash "$tmp")" "${session:--}" > "$root/audit/fixing.ok"
  note "marker accepted, gate passed"
  exit 0
fi

# ------------------------------------------------------------ marker exists
marker="$root/audit/fixing.txt"
m_run="$(mval "$marker" run | head -n 1)"
item="$(mval "$marker" item | head -n 1)"
base="$(mval "$marker" base | head -n 1)"
attempt="$(mval "$marker" attempt | head -n 1)"
files="$(mval "$marker" file)"
sides="$(mval "$marker" side)"
merrs="$(marker_errors "$marker" "$root")"
if [ -z "$merrs" ]; then
  h="$(norm_hash "$marker" 2>/dev/null)"
  okline="$(grep -m 1 "^$h " "$root/audit/fixing.ok" 2>/dev/null)"
  oks="${okline#* }"
  if [ -z "$okline" ]; then
    merrs="the marker was not written through the gate (Write, after scripts/gate.sh passed)"
  elif [ -n "$session" ] && [ "$oks" != "-" ] && [ "$oks" != "$session" ]; then
    merrs="the marker was written in another session ($oks)"
  fi
fi
[ $json_ok = 1 ] || merrs="${merrs:+$merrs; }the hook could not read its input as JSON"

if [ "$mode" = stop ] || [ "$mode" = substop ]; then
  # An invalid marker or one from another session is for the resume check.
  [ -z "$merrs" ] || exit 0
  printf '%s' "$input" | grep -Eq '"stop_hook_active"[[:space:]]*:[[:space:]]*true' && exit 0
  grep -qF " $mode run=$m_run item=$item attempt=$attempt stop block" "$root/audit/hook-log.txt" 2>/dev/null && exit 0
  note "stop block"
  if [ "$mode" = substop ]; then
    echo "ty-dolla-design: item $item is still being fixed (audit/fixing.txt exists). If you are the ty-dolla-design worker fixing it, finish its steps in reference/rules.md, \"Fixing\" (every file of the row, the compare, the commit, the browser check, the fix-log line, then rm -- audit/fixing.txt), or stop as you are if those steps told you to stop and ask the person. If a design skill started you for one task, do not touch the marker or commit: just return your result." >&2
    exit 2
  fi
  echo "ty-dolla-design: item $item is still being fixed (audit/fixing.txt exists). Finish its steps in reference/rules.md, \"Fixing\": every file of the row, the compare, the commit, the browser check, the fix-log line, then rm -- audit/fixing.txt. If those steps told you to stop and ask the person, stop as you are. If you are the parent that only starts workers (SKILL.md, \"Going on without /clear\"), start the next worker instead; its resume check handles the marker." >&2
  exit 2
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
  read_path "$root" || deny "The hook could not read the file path from its input (not JSON)"
  [ -n "$rel" ] || deny "$fp is outside the site repository $root"
  case "$rel" in
    audit/fixing.txt) deny "The marker is not edited while it exists. Remove it with rm at the end of the item, then Write a new one" ;;
    audit/fixing.ok|audit/hook-log.txt|audit/hook-last.txt) deny "$rel is written only by the hooks" ;;
  esac
  case "$rel" in audit/*) exit 0 ;; esac
  [ -z "$merrs" ] || deny "The marker is not valid: $(one_line "$merrs"). Remove it with rm and Write it again, or, if the item was cut off, run the resume check"
  guarded_name "$rel" && deny "PRODUCT.md and DESIGN.md are not changed in stages 5 and 6"
  in_files "$rel" && exit 0
  in_sides "$rel" && { note "side $rel"; exit 0; }
  deny "$rel is not one of the files of item $item (it may change only: $(one_line "$files"))"
fi

# post-edit and post-bash
if [ "$mode" = post-edit ]; then
  # No note for the skill's own records under audit/.
  if read_path "$root"; then
    case "$rel" in audit/*) exit 0 ;; esac
    # The file this event wrote: the proof of origin for the resume check.
    [ -n "$rel" ] && note "write $rel"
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
