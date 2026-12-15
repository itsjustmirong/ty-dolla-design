# Stage 2: Decide (bundle 1, read-only)

## Input
- `audit/design-system.md`, `audit/questions.md`, `audit/progress.md`.

## Do
1. Turn each topic needing a decision into one item in `audit/decisions.json` (`reference/decisions-format.md`), with the finding IDs it comes from; set those findings `to-decision`. Prefill by the rules there.
2. Write `audit/decisions.md`: one row per item with ID, title, current value and frequency, proposal, prefill, and evidence. Group by topic.
3. Send bundle 1 as one message:
   - The judge: the skill or general model chosen in stage 0, why, and its weakness. If the general model stood in for the judge in a stage, say which stage. Any helper, with why, and the helper cards that could be added (`steps/0-setup.md`, step 6), each with what it adds; the answer `helper <card> yes` adds one, and a helper added here runs from stage 4 on. Say in one line that, whatever the judge, every fact it states is measured again in the browser before it becomes a question. A card not yet `checked on ...` in this environment is named as such. With the general model, say: "No design skill is judging. The criteria may not be consistent between sessions." Offer the other choices: install a skill, or the person decides from the stage 1 tables.
   - Each hook found in stage 0 (never this plugin's own): "you turn it off yourself during fixing" or "keep it on; its remarks only become new findings". Say that with no answer the skill changes nothing, so it stays on, and that this is recorded as no answer, not as a choice.
   - The page list: the count, the page addresses (grouped by route pattern when there are many), `pages_source`, and `pages_left_out` with reasons. A page the person names as missing: add it to `progress.md`, make its stage 1 values and target rows, and run `scripts/gate.sh 1` again.
   - The target list from `audit/targets.md`: the counts by page, width band and state, the "Bands" and "States" tables with their sources, the cells in a short list, and the "Not possible" rows grouped by state and reason with how many pages and bands each covers (the full table stays in the file). Ask the person to confirm it or name what is missing. A cell the person asks to drop, `default` and `keyboard focus` included, becomes a "Not possible" row with the reason "person removed (bundle 1)"; dropping a whole page, band or state means one such row for each of its cells. Say that without an answer it is used as it is and marked "not confirmed by the person".
   - Where fixing guidance comes from, one line per kind from `fixing.kinds`: the judge's fix card, a borrowed installed skill (named), "no guidance: the general model fixes it", or for `none-no-card` "no guidance: <skills> are installed but this build has no fix card for them". One skill per item, never mixed. Say that a borrowed skill is used only with a yes to this list.
   - How visible fixes will be asked in bundle 2: with before and after pictures, all in one message (the default), or "ask first" (`reference/rules.md`). One line.
   - Must-ask items first, then taste items, then other prefilled items, by topic. Each taste item in four lines: what was flagged (the skill's words) and where; its role as seen (or "role unclear"); the options, marked as the model's proposals; "Default: keep as is. 'All as recommended' keeps it; to change it, name it (`D04 option 2` or `D04 different: <words>`)." A taste item that is also `big-mood-change` is must-ask: instead of that last line, say it is not covered by "all as recommended".
   - Open skill questions from `questions.md`, word for word, with a plain-words note.
   - "all as recommended": what it covers, as `reference/rules.md` ("Answers and no answer") says.
   - How to answer: one item per line, `D01 recommended`, `D02 keep`, `D03 different: <words>`, `D04 option 2`.
4. Save the message in `audit/sent/`. Set bundle 1 `sent`, stage 2 `waiting-for-person`, and end the turn.

## When the answer comes
1. Apply "Answers and no answer" in `reference/rules.md`. A message with no answer at all changes nothing here: resend as that section says. In a reply, save each choice in `decisions.json` and add this round to `asked_in`; an item it does not cover, must-ask or prefilled, is `no-answer`, never approved by default. The judge and the guidance list: `judge.approved` and `fixing.approved` are `true`, or `no-answer` if not covered; stages that need them wait for the resend's reply. If that reply again leaves them out, the judge used in stage 1 is kept, marked `no-answer`; the guidance list stays `no-answer`, and borrowed kinds wait for an answer as "Answers and no answer" says. A hook not covered stays on, because the skill never changes settings; its `choice` is `no-answer` and it acts like `on-remarks-as-findings`. A hook that writes files or acts outside, or whose effect is unknown, is confirmed before the first edit in stage 5. A target list not covered: use it as made, `targets.confirmed: no`. After any change to the target list, run `scripts/gate.sh 1` again and fix the list until it passes, before stage 4 starts. An answer about how visible fixes are asked goes into `ask_visible`; none keeps `together`. Each `helper <card> yes` adds the card to `helpers` in `progress.md`, with `stages` set to the stages from 4 on for which its card has a call; a helper not named stays out.
2. For each `different` item: if it is hard to decide what to change from the person's words alone, or if following those words would require changing a keep item or another decision, do not guess. Write one question for it in `questions.md`, a question whose answer changes what you would fix. Send all such questions in one message, save it in `audit/sent/`, set bundle 1 `ask-back-sent`, and end the turn. Ask back once only.
3. Save the answers in `questions.md` and as decisions. Show a short text summary of the `different` items only and ask for confirmation. No answer: as in step 1.
4. Do not make patches or change source here. Fixes are made in stage 5.

## Stop when
- A reply line does not map to an item ID. Ask once, quoting the line.

## Evidence of done
- `decisions.json` with every `choice` set (`no-answer` counts) and no `unset` left. Stage 2 can end with `no-answer` items; they are not fixed.
- `bundles."1": answered` (or `resent`, waiting for its reply; `reference/rules.md`, "Answers and no answer"), `judge.approved` and `fixing.approved` `true` or `no-answer`, every hook's `choice` set, `targets.confirmed` `yes` or `no`. The evidence `observed` says whether the judge, the guidance list, each hook choice and the target list came from an answer or were left unanswered.
- Every finding behind a decision has status `to-decision`.
- `gate:` with the result of `scripts/gate.sh 2`.
