# Stage 7: Final check (bundle 3, read-only)

## Input
- The branch `ty-dolla-design`, `progress.md`, held items, `looks-common` items, `audit/targets.md`, `DESIGN.md`, `decisions.json`, the judge's card.

## Do
1. If any item is `looks-common`: move it to `common.md`, send it for approval as a new bundle 2, set stage 5 `in-progress` and `stage:` to 5, and go back to stage 5. When it is done, set stage 5 `done` and `stage:` to 7, and come back here.
2. Recheck the result in the browser, and write it to `audit/final-check.md`:
   - The judge looks again at the rendered pages: its stage 4 call on each page, as in stage 4. Write the results as findings `F-7-<page>-<n>`, with `basis` (`reference/findings-format.md`, "Facts and taste"): a `none` one is `taste-question` (or `conflict-excluded` if DESIGN.md keeps that element on purpose) and goes into the new bundle 2 below as a taste question, never as a fix row.
   - Across pages: for each role in `audit/targets.md`, read the computed values of that role at the same width band and state on every page that has it. Compare them with each other and with DESIGN.md. Leave out differences the person chose to keep (`keep` decisions, `declined` and `left-as-is` items).
   - Every `fixed` item: its approved values still show on its cells and on every other page that uses the value, and the states of those cells still work.
   - A difference already recorded as a finding is not new. A new drift, or a fixed item that no longer holds, is a new finding. Send the new findings once as a new bundle 2 (visible and not-visible as usual). Approved common rows go to stage 5 as in step 1; approved page rows go to stage 6 the same way (set stage 6 `in-progress` and `stage:` to 6, then back to 7). Anything new found after that round goes into bundle 3 as `not-asked-yet`, without asking.
3. Give the person a preview address or the exact command to open each page, including mobile width, and record the commit being previewed in stage 7's evidence `observed` as `previewed HEAD <hash>`.
4. Write bundle 3 as one message and save it first as `audit/sent/bundle-3-<round>.md`. Run `scripts/gate.sh 7`; it checks that the saved text names every finding ID of the ledger and shows each `open` one as `not-asked-yet`. Until it is sent, rewrite that file until the gate passes (it is not yet a sent message); then send exactly that text and do not change the file again. It holds:
   - The final report: every finding ID with its end state, each ID written out on its own line with its end state (never a range such as `01..04`, never `F-4-*`) (`reference/findings-format.md`, "End states"); the cells left `unseen`, with reasons; the number of "Not possible" rows, and each `person removed` row by name; `pages_left_out` with reasons, and "partial coverage" if the person left pages out; "target list not confirmed by the person" if `targets.confirmed` is `no`; the `held` items, and apart from them the `held (asked, no answer)` ones.
   - Items still `no-answer` (decisions and fix rows): listed as "asked, still open", with a choice: answer them now, or end with them as they are.
   - What was fixed, by item ID.
   - Each held item and why, with a choice: fix now / leave as is.
   - Merge to the default branch, asked only when no item is `held`. Ask about the merge alone. Do not put push in the same question; if a push is wanted, ask it as its own question after the merge is done.
   Set bundle 3 `sent`, stage 7 `waiting-for-person`, and end the turn.
5. "Fix now": add to that item's `affects` each element and effect named in its latest hold reason, the one this answer is about, only if you can point to the line in the current code where this item's fix changes it. Do not add one from an earlier hold, one the fix does not change, or one it was held for only through another item's overlapping `affects`. Wording in a choice you offered approves nothing by itself. If no element qualifies, leave `affects` as it is and apply the fix again under the usual comparison. Set its status back to `approved` (the gate fixes only `approved` items, and a held one only with a new bundle 3 round). After what is already in its `approved_in`, add the bundle 3 round this answer replies to: `3.` and the number of times bundle 3 has been sent so far (the first sending is `3.1`, each resend adds one), numbers only, no note (for example `2.1, 3.1`). Set stage 7 back to `pending`, set the stage the item belongs to (5, or 6 for a page item) to `in-progress` and `stage:` to its number, and go there for that item. When the item is `fixed` or `held` again, set that stage `done` and `stage:` to 7; then preview the new `HEAD` as in step 3, and send bundle 3 again as in step 4 (bundle 3 `sent`, stage 7 `waiting-for-person`, `progress.md` written; these states are written with the result, at the end; a break in between is found by the resume check). "Leave as is": set that item `left-as-is` only if it is `held`. "End as is" for the still-open items: their rows and decisions stay `no-answer`, and their end state is now `held (asked, no answer)`. New answers to them are applied as in "Answers and no answer" in `reference/rules.md`.
6. Push and merge only after an explicit "yes" to that exact action. A "yes" to a question that named both is a yes to neither: ask each one alone.
7. An answer with no explicit yes or no to merge (for example only "all as recommended", or only held-item choices) does not finish bundle 3. Record the held-item choices it gives and do any "fix now" first (step 5). While an item is still `held`, ask only for that item's choice. Once no item is `held`, keep bundle 3 `sent` and stage 7 `waiting-for-person`, set `next` to the merge question, and ask only that question.
8. When stage 7 ends, give the final report in chat once more, with the end states as they are then.

## Stop when
- No explicit yes for push or merge.

## Evidence of done
- `audit/final-check.md`.
- `bundles."3": answered`, the previewed commit, and the merge commit or the person's "do not merge".
- The final report given in chat.
- `gate:` with the result of `scripts/gate.sh 7`.
