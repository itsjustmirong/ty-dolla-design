# Stage 4: Check pages (bundle 2, read-only)

## Input
- `DESIGN.md`, `audit/progress.md`, the judge's card.
- One page per session: the page named in the argument, or else the first page whose `check` is `pending`.

## Do
1. Run the judge's stage 4 call for the page against DESIGN.md, the same way as stage 1 (a `person` card: the person-call rule in `reference/rules.md`), then each helper that runs in stage 4 (see "Cards" in `reference/rules.md`). Reduced runs and menu-only results: "Cards" in `reference/rules.md`. The page is not `checked` until every planned call has its result written down.
2. Write each result to `audit/pages/<page>.md` in the findings format, in the same session, before the next call.
3. Check the facts. Mark findings that contradict DESIGN.md `conflict-excluded`, objections to the standard `standard-change-proposal`, and findings on a `standard-unsettled` rule `standard-unsettled`.
4. Questions from the skill go to `questions.md`, word for word. Do not stop the page for them.
5. Set the page `checked`, or `awaiting-answer` if a required question is open. Record which states and widths were actually looked at, and why any could not be. Keep stage 4 `in-progress`, set `next` to the next page (its id only, never a design skill's line), and end the session ("Page <id> done ...").
6. When every page is `checked` or `awaiting-answer`, prepare bundle 2 (`reference/lists-format.md`):
   - `audit/common.md`: problems on two or more pages, or in a shared component.
   - The fix table in each page file: what is left for that page.
7. Send bundle 2 as one message: questions and standard change proposals first, then the common list, then page lists, then any group a card marks optional. Set bundle 2 `sent`, stage 4 `waiting-for-person`, and end the turn.

## When the answer comes
1. Questions and proposals first. If a decision changes, update `decisions.json`, redo stage 3 for the affected rules, and show only the affected rules, pages and fixes.
2. Pages that got answers are checked again; only new items go into a new bundle 2.
3. Mark approved fix items `approved`.

## Stop when
- Anything outside `audit/` and the card's side-effect paths changed.

## Evidence of done
- One file per page, every page `checked`.
- `bundles."2": answered`, and the approved items listed.
