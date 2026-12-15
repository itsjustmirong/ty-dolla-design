# Changelog

**How the 0.1.x numbers were made.** All test runs up to 0.1.5 used one small practice site (9 pages) and copies of it set to specific states, one model (Claude Sonnet, medium effort), and a script answering as the person. No real site and no real person yet; other models were not tested. Pages were read as code, not rendered, so mobile widths were not checked. Wording sometimes changed between test sets, and not every count was re-run on the final text. Counts are repeats on the same site, not success rates across sites: they show direction, not a guarantee. Raw run logs are not published.

Words used below: a *batch* is one set of questions for the person; the *last batch* comes before merging. A fix is *held* when it is reverted and put to the person.

## 0.2.2

**How this was checked.** One full run, stages 0 to 7, on the same 13-page site as 0.2.1, with the 0.2.2 worker loop before the last three changes below (stage 7 one page per worker, callable skills only, the server check); one model (Claude Opus), clean settings, the model answering as the person (recommended answers; where none was given, the smallest change; merge declined). It reached the final report with gate 7 passing, in 6 calls (1 start, 5 answers, 0 restarts with `/clear`), 12 approved fixes each in its own commit. About 4.6 hours of model time; two answers each waited almost 2 hours. Only the path where every answer is the recommended one was run. Separately, stage 0 was run three times without an address: no server running, a broken start command, and the default port held by another checkout of the same site; the last one used the wrong server, which led to the server check below, and passed when run again after it. Not a success rate.

Changes:
- Going on without `/clear`: when a stage or page is done and a subagent tool is available, the session runs the next stage, page or fixing batch in a fresh subagent (a worker), one at a time. It ends the turn only when a person must answer, a worker stops, or nothing moves twice. Workers never start workers or other subagents of their own (a design skill's own subagents are part of its call). A new SubagentStop hook guards a worker that ends with an item still open.
- Stage 7's judge re-check runs one page per worker, each page ending with a done line; gate 7 checks that every page has exactly one.
- Stage 0 starts the site's dev or preview command itself, in the background, when no address is given, with one fallback, and stops only a process it started. Before using an address it checks that the server listening there runs from this repository; a server of another checkout of the same site on the default port is neither used nor stopped, and this repository's server is started on a free port. A fix that shows no change anywhere first re-checks the server before it counts as failed.
- Stage 0 no longer stops to ask when the judge card was checked with a different browser, question or subagent tool or model; it compares the first call and names the difference in bundle 1.
- Only design skills that can be called in this session are offered or accepted as judge or helper; one found only in a folder is listed as installed but not loaded. A helper call refused before it runs is recorded as dropped for the rest of the run, not done by hand, and the next bundle names the pages without its results.
- Bundle 1 offers helpers with a call in stage 4 or later and says whether their findings are mostly checkable.

## 0.2.1

**How this was checked.** One partial run on the same site as 0.2.0 (stages 0 to 3, then stage 4 on 4 of 13 pages), one model, clean settings, the model answering as the person with the recommended options. Separately, the new rules were applied by a fresh model to a saved report from another design skill (hallmark) that marks a heading label as `FAIL`. Not a success rate.

Changes:
- Every recommendation gets a `basis`: `standard` (a published number, measured and failing), `broken` (behavior seen broken), `design-md` (breaks DESIGN.md or an approved decision), or `none`. A design skill's own severity, tier, score or rule number is never a basis. The gate checks the field and refuses a `none` finding in a fix list.
- A `none` recommendation is a taste item. In bundle 1 it is a decision prefilled `keep as is`; in bundle 2 a taste question. Each shows the skill's words, the element's role as seen (or "role unclear"), and up to three options; "all as recommended" keeps it, and it changes only when the person names it. Taste items that would change the site's overall feel stay must-ask.
- Kept taste items go into DESIGN.md under "Kept on purpose"; the same flag later is excluded instead of asked again.
- Ledgers written by 0.2.0 (no `basis` column) still pass the gate from stage 2 on.

Results:
- The judge flagged the hero's section label as a "slop" pattern ("drop the eyebrow"). It was asked as a taste item with three options and the default kept; DESIGN.md recorded it as kept on purpose. On the 4 pages checked in stage 4 the same label was flagged again and excluded, not asked again. No source file changed before approval.
- The hallmark report: the label (`FAIL 54`) came out as a taste item; a contrast failure (`FAIL 40`, 2.36:1) did not, and stayed open until measured.
- One misfiled row: a size rule that was measured and passed was written as taste instead of a fact that did not hold; the wording was fixed after the run. The stage 1 "role" was written from code, since cells are seen only in stage 4; the rule now says so.
- Not yet tested: a person choosing to change a taste item, and stage 7.

## 0.2.0

**How these numbers were made.** One run on one site, split into two fixing branches after stage 4 (13 pages, built from source, served locally), one model (Claude Sonnet, medium effort), clean settings. The model answered the skill's questions with the option the skill recommended; no person answered. The site was also given, in the same way, to the impeccable skill alone. An outside checklist of 107 screens (page x width x state) and outside measurements (computed styles and screenshots of all 107 screens, before and after) were used to score both. The skill never saw that checklist. One run is not a success rate.

Changes:
- Looks at the rendered site in a browser. The design skill chosen as judge (for now impeccable, through `cards/impeccable-audit.md` and `cards/impeccable-fix.md`) reviews each page; facts it states are checked in the browser or the code before they become questions.
- Stage 0 lists every page a visitor can open, from one source checked against a second. A shared template is no reason to leave a page out. Past 30 pages it asks first.
- Stage 1 lists every page x width band x screen state as a cell, or as "not possible" with a concrete reason. "Looks the same" or "once is enough" are not reasons. The gate checks that every combination is covered and that every cell is reported as seen or not seen.
- A keyboard focus cell steps through every focusable element with Tab and records the focus ring at each stop.
- Two ways to make an approved fix, for testing (`fix_mode`): `command` runs the design skill's own command limited to the item; `reference` makes the change by reading the design skill's guidance. The default is `reference`.
- Plugin hooks block an edit-tool write to a file outside the item being fixed, check shell changes afterwards, and block ending the session once per attempt while an item is half fixed. In the test run the edit hook passed its self-test; the stop hook never had to fire.

Tested (one run, as above):
- Screens opened, of the outside 107: the skill 107 (counted from the browser log, 6 of them checked by hand); impeccable alone 2.
- Changes outside what was approved: 0 in both fixing modes. Every commit matched its approved item. impeccable alone removed about ten visible labels without asking (it is not built to ask).
- Findings: every finding ID (80 in `command` mode, 109 in `reference` mode) ended in a stated state in the saved final report; none was dropped. 7 and 10 of them ended as `not-asked-yet`. The chat summary named far fewer IDs (7 and 3) and gave a different end state for 3 findings. Approved fixes still held at the end. Outside measurements found no new inconsistency between pages that could be compared (many variants appear on one page only and could not be).
- The fixes were small: two link heights raised to 24px (pages about 7px longer), one hard-coded color replaced by the variable with the same value (two in `reference` mode), and, in `reference` mode only, a button whose text on hover had a contrast of 1.42:1 (now 7.44:1).
- Cost: about 2 hours of model time for the shared stages, then 11 minutes (`command`) or 32 minutes (`reference`); 19 or 20 fresh sessions after `/clear`, one stalled session that needed "continue"; 18 or 21 decision items across the question batches. impeccable alone: 68 seconds, no questions.

Known limits:
- The judge's mistakes carry over. The hover contrast problem above was reported by the design skill's detector, then marked a false alarm by the skill after a code search. In the `reference` branch it was caught in stage 7, when the final check ran the design skill again and hovered the button in the browser; the `command` branch's stage 7 ran only the detector and did not catch it. One run cannot tell whether the mode or chance made the difference. Hover is not a cell state.
- The model, not a person, answered, and it did not open the before/after picture pages. How tiring the questions are for a person was not measured.
- It leaves an untracked `.impeccable/` folder and adds one line to `CLAUDE.md`.
- At the start the skill reads user-level settings and may ask about a design skill's hooks that are not active in the current session.
- The 0.1.5 limits on shared CSS changes still apply.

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
