#!/bin/bash
# ty-dolla-design test build (b-test): scope guard for stages 5 and 6.
#
# Does nothing unless <site repo>/audit/fixing.txt exists and its first line is
# "ty-dolla-design fixing 1". The skill writes that marker when it starts an
# approved item and removes it after the common check (reference/rules.md).
#
# Marker lines (one key=value per line; file= and side= may repeat):
#   run=<run id>  item=<item id>  base=<commit at item start>
#   file=<repo-relative path the item may change>
#   side=<repo-relative path prefix a card may write as a side effect>
#
# Modes:
#   pre        PreToolUse on Edit/Write: deny paths outside the item's files.
#   post-edit  PostToolUse on Edit/Write: short note of changed files and lines
#              (none for edits under audit/ unless something is out of scope).
#   post-bash  PostToolUse on Bash: speak only if something is out of scope.
#
# Needs bash and git. The edited path is read from the hook input JSON with jq,
# or with python3 if jq is missing; if neither works, pre denies while a marker
# exists, and post-edit gives its note anyway.
# Messages go to stderr with exit code 2, so no JSON has to be written.

mode="$1"
input="$(cat)"

start="${CLAUDE_PROJECT_DIR:-$PWD}"
root="$(git -C "$start" rev-parse --show-toplevel 2>/dev/null)" || exit 0
marker="$root/audit/fixing.txt"
[ -f "$marker" ] || exit 0
[ "$(head -n 1 "$marker")" = "ty-dolla-design fixing 1" ] || exit 0
root="$(cd "$root" && pwd -P)" || exit 0
marker="$root/audit/fixing.txt"

val() { sed -n "s/^$1=//p" "$marker"; }
item="$(val item | head -n 1)"
base="$(val base | head -n 1)"
files="$(val file)"
sides="$(val side)"
log="$root/audit/hook-log.txt"

note() {
  printf '%s %s item=%s %s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$mode" "$item" "$1" >> "$log"
}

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

one_line() { printf '%s' "$1" | tr '\n' ' ' | sed 's/ *$//'; }

deny() {
  note "deny ${rel:-$fp}: $1"
  echo "ty-dolla-design: blocked. $1. Item $item may change only: $(one_line "$files"). Go back to the procedure: change only the approved row; anything else becomes a new finding." >&2
  exit 2
}

# Reads the edited path from the hook input into fp and rel (repo-relative,
# empty if outside the repository). Returns 1 if the input cannot be read.
read_path() {
  fp=""
  rel=""
  if command -v jq >/dev/null 2>&1; then
    fp="$(printf '%s' "$input" | jq -r '.tool_input.file_path // .tool_input.notebook_path // empty' 2>/dev/null)" || return 1
  elif command -v python3 >/dev/null 2>&1; then
    fp="$(printf '%s' "$input" | python3 -I -c '
import json, sys
d = json.load(sys.stdin).get("tool_input") or {}
print(d.get("file_path") or d.get("notebook_path") or "")' 2>/dev/null)" || return 1
  else
    return 1
  fi
  [ -n "$fp" ] || return 1
  case "$fp" in /*) ;; *) fp="$root/$fp" ;; esac
  local d rest real
  d="$(dirname "$fp")"
  rest="$(basename "$fp")"
  while [ ! -d "$d" ]; do
    rest="$(basename "$d")/$rest"
    d="$(dirname "$d")"
  done
  real="$(cd "$d" && pwd -P)/$rest"
  case "$real" in "$root"/*) rel="${real#"$root"/}" ;; esac
  case "/$rel/" in */../*|*/./*) rel="" ;; esac
  return 0
}

if [ "$mode" = pre ]; then
  read_path || deny "The hook could not read the file path from its input (it needs jq or python3)"
  [ -n "$rel" ] || deny "$fp is outside the site repository"
  [ "$rel" = audit/fixing.txt ] && deny "The marker file is changed only by the procedure, not while an item is open"
  guarded_name "$rel" && deny "PRODUCT.md and DESIGN.md are not changed in stages 5 and 6"
  case "$rel" in audit/*) exit 0 ;; esac
  in_files "$rel" && exit 0
  deny "$rel is not one of the files of item $item"
fi

# post-edit and post-bash
cd "$root" || exit 0
problems=""
summary=""

if ! git rev-parse -q --verify "$base^{commit}" >/dev/null 2>&1; then
  problems="base commit $base of the marker is not found."
else
  while IFS=$'\t' read -r a r p; do
    [ -n "$p" ] || continue
    summary="$summary $p +$a -$r;"
    if guarded_name "$p" || { ! in_files "$p" && ! in_sides "$p"; }; then
      problems="$problems out of scope: $p;"
    fi
  done < <(git diff --numstat "$base" -- . 2>/dev/null)

  while IFS= read -r p; do
    [ -n "$p" ] || continue
    summary="$summary $p new, $(wc -l < "$p" | tr -d ' ') lines;"
    if guarded_name "$p" || { ! in_files "$p" && ! in_sides "$p"; }; then
      problems="$problems out of scope: $p (new);"
    fi
  done < <(git ls-files --others --exclude-standard 2>/dev/null)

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
  note "problem:$problems"
  echo "ty-dolla-design, item $item, since ${base:0:7}:$summary PROBLEM:$problems Undo what is out of scope from the item start point before anything else, or restore the whole item and hold it (reference/rules.md, Fixing)." >&2
  exit 2
fi

if [ "$mode" = post-edit ]; then
  # No note for the skill's own records under audit/.
  if read_path && case "$rel" in audit/*) true ;; *) false ;; esac; then
    exit 0
  fi
  note "note:$summary"
  echo "ty-dolla-design, item $item, since ${base:0:7}:$summary Compare this with the approved row now." >&2
  exit 2
fi
exit 0
