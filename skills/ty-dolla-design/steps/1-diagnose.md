# Stage 1: Diagnose (read-only)

## Input
- `audit/progress.md`: pages, judge, card.

## Do
1. Collect observed values across all pages, without judging: colors, fonts and sizes, spacing, corner radius, shadows, buttons, cards, and anything shared. For each value, count where it is used. Write the table to `audit/design-system.md`, section "Observed".
2. Get the judge's view:
   - The person ran the skill already: write down that result; do not call it again.
   - The person chose to decide from the tables (`judge.skill: person`): skip to step 5; there are no findings.
   - `cards/no-skill.md`: judge yourself, following that card.
   - Otherwise use the stage 1 call exactly as the card's "Allowed calls" says. If the card's "Who calls" is `model`, call it. If it is `person`, give the person one complete line and say "Paste this line as it is." Nothing to understand, only copy.
3. In the same session, write the result into `audit/design-system.md`, section "Findings", in the format of `reference/findings-format.md`.
4. For each finding, check the facts against the "Observed" table.
5. Mark items that would change the overall feel of the site as `big-mood-change`.
6. Pass any question the skill asked to `audit/questions.md` (`reference/lists-format.md`), word for word.

## Stop when
- Anything outside `audit/` and the card's side-effect paths changed.
- The skill only printed a menu, a greeting or a suggestion instead of a result: the call is not done.
- The skill reports it ran with reduced ability (for example, no rendering): write "partial" and tell the person.

## Evidence of done
- `audit/design-system.md` with "Observed" and "Findings".
- The git comparison is clean.
- The number of open skill questions.
