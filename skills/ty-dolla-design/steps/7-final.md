# Stage 7: Final check (bundle 3, read-only)

## Input
- The branch `ty-dolla-design`, `progress.md`, held items, `looks-common` items.

## Do
1. If any item is `looks-common`: move it to `common.md`, send it for approval as a new bundle 2, set stage 5 `in-progress` and `stage:` to 5, and go back to stage 5. When it is done, set stage 5 `done` and `stage:` to 7, and come back here.
2. Give the person a preview address or the exact command to open each page, including mobile width, and record the commit being previewed in stage 7's evidence `observed` as `previewed HEAD <hash>`.
3. Send bundle 3 as one message:
   - What was fixed, by item ID.
   - Each held item and why, with a choice: fix now / leave as is.
   - Merge to the default branch, asked only when no item is `held`.
   Set bundle 3 `sent`, stage 7 `waiting-for-person`, and end the turn.
4. "Fix now": add to that item's `affects` each element and effect named in its latest hold reason, the one this answer is about, only if you can point to the line in the current code where this item's fix changes it. Do not add one from an earlier hold, one the fix does not change, or one it was held for only through another item's overlapping `affects`. Wording in a choice you offered approves nothing by itself. If no element qualifies, leave `affects` as it is and apply the fix again under the usual comparison. After what is already in its `approved_in`, add the bundle 3 round this answer replies to: `3.` and the number of times bundle 3 has been sent so far (the first sending is `3.1`, each resend adds one), numbers only, no note (for example `2.1, 3.1`). Set stage 7 back to `pending`, set the stage the item belongs to (5, or 6 for a page item) to `in-progress` and `stage:` to its number, and go there for that item. When the item is `fixed` or `held` again, set that stage `done` and `stage:` to 7; then preview the new `HEAD` as in step 2, and send bundle 3 again as in step 3 (bundle 3 `sent`, stage 7 `waiting-for-person`, `progress.md` written; these states are written with the result, at the end; a break in between is found by the resume check). "Leave as is": set that item `left-as-is` only if it is `held`.
5. Push and merge only after an explicit "yes" to that exact action.
6. An answer with no explicit yes or no to merge (for example only "all as recommended", or only held-item choices) does not finish bundle 3. Record the held-item choices it gives and do any "fix now" first (step 4). While an item is still `held`, ask only for that item's choice. Once no item is `held`, keep bundle 3 `sent` and stage 7 `waiting-for-person`, set `next` to the merge question, and ask only that question.

## Stop when
- No explicit yes for push or merge.

## Evidence of done
- `bundles."3": answered`, the previewed commit, and the merge commit or the person's "do not merge".
