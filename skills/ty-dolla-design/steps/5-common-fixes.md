# Stage 5: Common fixes

## Input
- Approved items in `audit/common.md`, `DESIGN.md`, `decisions.json`.

## Do
1. Confirm bundle 2 is `answered`. Otherwise stop.
2. Take one approved item. Make only that change, fresh against the current branch, as `rules.md` says. Commit it alone.
3. Compare the diff with the item's row at once (`rules.md`, "Fixing").
   - Failure: revert, set `held` with the reason, hold entangled items, and go to the next independent item.
   - Success: set `fixed` with its hash. Set page items it removed to `solved-in-common`. A problem it newly reveals is a new item that needs approval in the next bundle.
5. Next item, one at a time, in order.
6. If an edit hook kept on adds remarks, write them as new findings; do not act on them.

## Stop when
- The site breaks, or you cannot tell whether two items are entangled.

## Evidence of done
- Every approved item `fixed` with its commit, or `held` with its reason and revert.
