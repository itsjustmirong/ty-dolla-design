# Changelog

**How these numbers were made.** All test runs so far used one small practice site (9 pages) and copies of it set to specific states, one model (Claude Sonnet, medium effort), and a script answering as the person. No real site and no real person yet; other models were not tested. Pages were read as code, not rendered, so mobile widths were not checked. Wording sometimes changed between test sets, and not every count was re-run on the final text. Counts are repeats on the same site, not success rates across sites: they show direction, not a guarantee. Raw run logs are not published.

Words used below: a *batch* is one set of questions for the person; the *last batch* comes before merging. A fix is *held* when it is reverted and put to the person.

## 0.1.5

Changes:
- A fix fails its check when a shared value (a custom property, or a value several rules use) changes an element the item does not name. On "fix now", the confirmed element is added to the item's list of elements it may change.
- The check the skill runs when it picks up after a break now runs every time, also while waiting for an answer.
- After changing a fix-list row or a progress field, print it back from the file and check it.
- A CSS effect taken from earlier notes is a claim: confirm it in the current code before repeating it in a question, a choice or a row. When it cannot be confirmed, say so.

Tested:
- Shared value changing an unnamed element: the skill held and reverted the fix in all 5 runs of each of two cases (0.1.4, which had no rule for this case: 2 of 5 in one of them). In the matching control runs (same fix, no unnamed element changed) there were no holds (5 of 5 runs; 18 of 18 shared-CSS items fixed). During development, a different control once held a correct fix for a false reason (1 of 5).
- Picking up after a break: the skill opened its resume checklist in 53 of 53 resumed sessions.
- An unconfirmed CSS effect from earlier notes appeared in no choice or fix record across 25 runs. In 1 of 25, the skill first told it to the person as past history, then said it had not been checked.
- No run merged without an explicit "yes". Push was not tested (the test copies have no remote).

Known limits:
- In one hard case, the skill kept a fix that changes another page in 2 of 35 runs across four development revisions (1 of 10 on the last one). It judged that page on the state after the commit, not before it. The last batch lists fixed items by ID and does not point to that page. Before you merge, compare every page that loads a changed stylesheet before and after the fix.
- When it picks up after a break, the skill sometimes acts without opening the current stage file. The visible result so far is in the approval record. In 55 runs resuming the same "fix now" case, all 55 marked the item as fixed, but only 27 recorded the approval rounds exactly as expected; the others left out a round, counted it wrong, or wrote free text (2 dropped the earlier round). No step decides what to fix or hold from that record, but a person reading the approval history later may find it wrong or incomplete. The same cause may affect other steps. A wording change for that record did not pass its test (14 of 25) and was not shipped.
- The fix-list row status sometimes uses a word outside the defined list (24 of 55 runs).

## 0.1.4

Changes:
- Before holding a fix for an effect outside the item, name the page, the element and the CSS rule, each with its line.
- Check every page that loads a changed CSS file, as it was before the commit.
- Do not re-judge a fix whose hash is already recorded in the fix list.

Tested:
- No false hold reasons in 15 runs of a correct fix; 3 of the 15 skipped the resume check (addressed in 0.1.5).
- A fix that should be held because another page loads the changed CSS file: held in 5 of 5 (2 of 5 before the page rule). No extra holds in 18 shared-CSS items.

## 0.1.3

Changes:
- Recover a fix that was interrupted before it was recorded: find the unrecorded commit, compare it, record it.
- Send the last batch again when the branch moved since the preview.

Tested:
- The unrecorded commit was found in all resumed runs, with no double fixes. The comparison that followed often held a correct fix for a false reason, repeating a wrong note already in the test record (addressed in 0.1.4).

## 0.1.2

Changes:
- Keep the stage number right on resume. Ask about held items before asking to merge.

Tested:
- In separate tests, the skill handled both "leave it" and "fix now" for a held item before asking to merge.

## 0.1.1

Changes:
- Fixes from the first end-to-end runs: keep the stage number and the last batch's status in step with the record.

Tested:
- Three full runs each solved 11 of 11 planted problems; none merged without "yes". In one, a value meant to stay was changed after the scripted person approved a batch that included it.

## 0.1.0

- First version: manual mode for an existing site.
