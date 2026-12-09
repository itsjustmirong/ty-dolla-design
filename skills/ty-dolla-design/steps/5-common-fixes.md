# Stage 5: Common fixes

## Input
- Approved items in `audit/common.md`, `DESIGN.md`, `decisions.json`.
- `fix_mode` and `fixing` in `progress.md`, the fix card `fixing.card`, and the fix cards `fixing.kinds` borrows from.

## Do
1. Confirm bundle 2 is `answered`. Otherwise stop.
2. Take one approved item. Fix it with the steps of "Fixing" in `rules.md`, in order: start point and marker, the change with the guidance for the row's kind ("Which guidance" in `rules.md`) as its fix card says for `fix_mode`, compare before committing, commit it alone, measure in the browser, revert and hold if needed, the fix-log line, then remove the marker. For the first item of the session, test the hooks right after writing the marker.
3. After the check:
   - Held: set `held` with the reason, hold entangled items, and go to the next independent item.
   - Fixed: set `fixed` with its hash. Set page items it removed to `solved-in-common`. A problem it newly reveals is a new item that needs approval in the next bundle.
4. Next item, one at a time, in order. Only `approved` items are fixed; never `declined` or `no-answer` ones.
5. If an edit hook kept on adds remarks (impeccable's own hook included), write them as new findings; do not act on them.

## Stop when
- The site breaks, or you cannot tell whether two items are entangled.
- The hook test shows the hooks are off.

## Evidence of done
- Every approved item `fixed` with its commit, or `held` with its reason and revert (or `none (restored before commit)`), each with its line in `audit/fix-log.md`.
- No `audit/fixing.txt` left.
- `gate:` with the result of `scripts/gate.sh 5`, and the hook self-test result.
