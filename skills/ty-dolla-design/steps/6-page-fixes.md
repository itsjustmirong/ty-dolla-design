# Stage 6: Page fixes

## Input
- Approved items left in the fix table of `audit/pages/<page>.md`.

## Do
1. One page at a time, one item at a time, with the same steps, marker, `fix_mode` and check as stage 5 ("Fixing" in `rules.md`).
2. Do not touch shared components. If an item looks like a shared problem, do not fix it: set it `looks-common`.
3. Set the page `fix: fixed`, or `held` if any item is held.

## Stop when
- Same as stage 5.

## Evidence of done
- Every item `fixed`, `held` with reason, or `looks-common`, each fixed or held one with its line in `audit/fix-log.md`.
- No `audit/fixing.txt` left.
- `gate:` with the result of `scripts/gate.sh 6`.
