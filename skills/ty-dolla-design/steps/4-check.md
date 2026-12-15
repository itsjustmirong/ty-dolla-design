# Stage 4: Check pages (bundle 2, read-only)

## Input
- `DESIGN.md`, `audit/progress.md`, `audit/targets.md`, the judge's card, and the kinds in `reference/lists-format.md` (to set each row's `kind`).
- One page per session: the page named in the argument, or else the first page whose `check` is `pending`.

## Do
1. Open every cell of the page in the browser, as `reference/rules.md` ("Screens") says, and fill its row in `audit/targets.md` with the six items. A cell you cannot make or see stays `unseen` with the reason. Never mark a cell from the code alone.
   - A state or band found now that is not in the list: add it to "States" or "Bands", add a cell or a "Not possible" row for it on every page and band, and set each page already `checked` that gets a new cell back to `pending`.
2. Run the judge's stage 4 call for the page against DESIGN.md, the same way as stage 1 (a `person` card: the person-call rule in `reference/rules.md`), then each helper that runs in stage 4 (see "Cards" in `reference/rules.md`). Reduced runs and menu-only results: "Cards" in `reference/rules.md`. The page is not `checked` until every planned call has its result written down (a helper dropped for a call refused before it ran is no longer planned: `reference/rules.md`, "Cards").
3. Write each result to `audit/pages/<page>.md` in the findings format, with the cell it was seen on, in the same session, before the next call.
4. Check the facts, in the browser where the cell was seen. Mark findings that contradict DESIGN.md `conflict-excluded`, objections to the standard `standard-change-proposal`, and findings on a `standard-unsettled` rule `standard-unsettled`. Set `basis` on each recommendation (`reference/findings-format.md`, "Facts and taste"); a `none` one is `taste-question`, never a fix row, unless DESIGN.md lists the element under "Kept on purpose": then it is `conflict-excluded`.
5. Questions from the skill go to `questions.md`, word for word. Do not stop the page for them.
6. Set the page `checked` once every cell of it is `seen` or `unseen` with a reason, or `awaiting-answer` if a required question is open. Update the `targets` counts. Keep stage 4 `in-progress`, set `next` to the next page (its id only, never a design skill's line), and end the session ("Page <id> done ...").
7. When every page is `checked` or `awaiting-answer`, prepare bundle 2 (`reference/lists-format.md`):
   - `audit/common.md`: problems on two or more pages, or in a shared component.
   - The fix table in each page file: what is left for that page.
   - For every fix row, its `kind` from "Kinds" in `reference/lists-format.md`, and its `visibility` measured in the browser as `reference/rules.md` says ("Visible and not-visible changes").
   - For every visible row, its before and after pictures (`reference/pictures.md`).
   - Run `scripts/gate.sh 4`. Send nothing until it passes.
8. Send bundle 2 as one message: questions and standard change proposals first; then taste questions, grouped by kind of element across pages, each in the four lines of `steps/2-decide.md` with its `F-` IDs; then the visible fixes (common, then pages) with pictures, or listed for "ask first" as `ask_visible` says, `measure-failed` ones among them and marked; then the not-visible list; then any group a card marks optional. If `targets.confirmed` is `no`, say once that the target list was not confirmed by the person. Save the message in `audit/sent/`, add this round to each row's `asked_in`. Set bundle 2 `sent`, stage 4 `waiting-for-person`, and end the turn.

## When the answer comes
1. Questions and proposals first. Each answered taste question becomes a decision in `decisions.json` (`reference/decisions-format.md`, `asked_in`): kept (by name or by "all as recommended") is `choice: keep`; a picked option or other words is `choice: different`, and an unclear `different` is asked back once as in `steps/2-decide.md`. Its findings are set `to-decision`, and stage 3 is redone for these decisions, so kept ones are written under "Kept on purpose". A taste question the reply does not cover stays `taste-question`. After stage 3, recheck the pages a changed taste decision touches: where the site now breaks DESIGN.md, that is a finding with basis `design-md` and a fix row, sent in the next bundle 2 round for approval before stage 5 fixes it. If a decision changes, update `decisions.json`, redo stage 3 for the affected rules, and show only the affected rules, pages and fixes.
2. Pages that got answers are checked again; only new items go into a new bundle 2.
3. Mark approved fix items `approved` (with `approved_in`), and the others `declined` or `no-answer`, as "Answers and no answer" in `reference/rules.md` says (what "as recommended" covers, and that a message with no answer at all changes nothing, are there). Set bundle 2 as it says. With "ask first", pictures the person asked for are sent and their items asked again in the same way; that send is saved too.
4. Approved items are fixed (stages 5 and 6) before any resend. A page still `awaiting-answer` keeps its open questions for the resend; when an answer lets it be checked, set stage 4 `in-progress` for that page and go on as above.

## Stop when
- Anything outside `audit/` and the card's side-effect paths changed.

## Evidence of done
- One file per page, every page `checked` or `awaiting-answer` (its required questions sent in bundle 2); every cell `seen` or `unseen` with a reason.
- `bundles."2": answered` (`reference/rules.md`, "Answers and no answer"), and the approved items listed.
- `gate:` with the result of `scripts/gate.sh 4` (the hook runs it again before each item).
