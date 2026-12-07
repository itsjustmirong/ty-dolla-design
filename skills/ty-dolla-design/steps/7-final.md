# Stage 7: Final check (bundle 3, read-only)

## Input
- The branch `ty-dolla-design`, `progress.md`, held items, `looks-common` items.

## Do
1. If any item is `looks-common`: move it to `common.md`, send it for approval as a new bundle 2, and go back to stage 5. Come back here when it is done.
2. Give the person a preview address or the exact command to open each page, including mobile width, and record the commit (`HEAD`) being previewed.
3. Send bundle 3 as one message:
   - What was fixed, by item ID.
   - Each held item and why, with a choice: fix now / leave as is.
   - Merge to the default branch, asked only when no item is `held`.
   Set bundle 3 `sent`, stage 7 `waiting-for-person`, and end the turn.
4. "Fix now": set stage 7 back to `pending` and go to stage 5 for that item; then come back, preview the new `HEAD`, and send bundle 3 again as in step 3 (bundle 3 `sent`, stage 7 `waiting-for-person`, `progress.md` written). "Leave as is": set `left-as-is`.
5. Push and merge only after an explicit "yes" to that exact action.
6. An answer with no explicit yes or no to merge (for example only "all as recommended") does not finish bundle 3: record the held-item choices it gives, keep bundle 3 `sent` and stage 7 `waiting-for-person`, set `next` to the merge question, and ask only that question.

## Stop when
- No explicit yes for push or merge.

## Evidence of done
- `bundles."3": answered`, the previewed commit, and the merge commit or the person's "do not merge".
