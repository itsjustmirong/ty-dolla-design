# Stage 1: Diagnose (read-only)

## Input
- `audit/progress.md`: pages, judge, card.

## Do
1. Make the target list `audit/targets.md` (`reference/lists-format.md`). Every page × every width band × every state is either a cell or a "not possible" row with its reason. Nothing is left out without a row.
   - Width bands: from the CSS media query boundaries, with one width inside each band. Write them in the "Bands" table.
   - States: write them once for the whole site in the "States" table: `default`; `keyboard focus`; what scripts change (menu open, search with and without results, dialog open, sections expanded); what shows only after scrolling (for example a sticky bar); native or CSS-only states (an open `<details>`, a `:target` section).
   - Then go through every page and every band, one by one, and for each state write a cell, or a "not possible" row that says what is missing there (for example "no menu button at this width: style.css:654"). "Looks the same as another page", "once is enough" or "same component" is never a reason; the gate rejects them. `default` and `keyboard focus` are a cell on every page at every band; in a `keyboard focus` cell, Tab through every focusable element of that page.
   - For each cell, how to make it and what shows it is there. Count the cells in `progress.md`, `targets`. The person confirms the list in bundle 1.
2. Collect observed values across all pages, without judging: colors, fonts and sizes, spacing, corner radius, shadows, buttons, cards, and anything shared. For each value, count where it is used, and name the role it plays (for example "primary button", "body link"). Write the table to `audit/design-system.md`, section "Observed". Read the values in the browser where you can; say which came only from code.
3. Get the judge's view:
   - The person ran the skill already: write down that result; do not call it again.
   - The person chose to decide from the tables (`judge.skill: person`): skip to step 6; there are no findings.
   - `cards/no-skill.md`: judge yourself, following that card.
   - Otherwise use the stage 1 call exactly as the card's "Allowed calls" says, and follow the card's own rules. If the card's "Who calls" is `model`, call it. If it is `person`, follow the person-call rule in `reference/rules.md`.
   - Then each helper that runs in stage 1 (see "Cards" in `reference/rules.md`), the same way.
4. In the same session, write each result into `audit/design-system.md`, section "Findings", in the format of `reference/findings-format.md`, before the next call.
5. For each finding, check the facts against the "Observed" table, then set `basis` on each recommendation and split mixed findings (`reference/findings-format.md`, "Facts and taste"). A `standard` or `broken` basis needs a measurement in the browser; until then the finding stays `open`.
6. Mark items that would change the overall feel of the site as `big-mood-change`.
7. Pass any question the skill asked to `audit/questions.md` (`reference/lists-format.md`), word for word.

## Stop when
- Anything outside `audit/` and the card's side-effect paths changed.

## Evidence of done
- `audit/targets.md` with every cell, and its counts in `progress.md`.
- `audit/design-system.md` with "Observed" and "Findings".
- The git comparison is clean.
- The number of open skill questions.
