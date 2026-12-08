# Stage 2: Decide (bundle 1, read-only)

## Input
- `audit/design-system.md`, `audit/questions.md`, `audit/progress.md`.

## Do
1. Turn each topic needing a decision into one item in `audit/decisions.json` (`reference/decisions-format.md`), with the finding IDs it comes from. Prefill by the rules there.
2. Write `audit/decisions.md`: one row per item with ID, title, current value and frequency, proposal, prefill, and evidence. Group by topic.
3. Send bundle 1 as one message:
   - The judge: the skill or general model chosen in stage 0, why, and its weakness. If the general model stood in for the judge in a stage, say which stage. Any helper, with why, and the helper cards that could be added. A card not yet `checked on ...` in this environment is named as such. With the general model, say: "No design skill is judging. The criteria may not be consistent between sessions." Offer the other choices: install a skill, or the person decides from the stage 1 tables.
   - Each hook found in stage 0: "you turn it off yourself during fixing" or "keep it on; its remarks only become new findings". Say that with no answer the skill changes nothing, so it stays on, and that this is recorded as no answer, not as a choice.
   - The target list from `audit/targets.md`: the counts by page, width band and state, and the cells in a short list. Ask the person to confirm it or name what is missing.
   - How visible fixes will be asked in bundle 2: with before and after pictures, all in one message (the default), or "ask first" (`reference/rules.md`). One line.
   - Must-ask items first, then prefilled items, by topic.
   - Open skill questions from `questions.md`, word for word, with a plain-words note.
   - "all as recommended" (prefilled items only).
   - How to answer: one item per line, `D01 recommended`, `D02 keep`, `D03 different: <words>`.
4. Save the message in `audit/sent/`. Set bundle 1 `sent`, stage 2 `waiting-for-person`, and end the turn.

## When the answer comes
1. Save each choice in `decisions.json`. An unanswered item, must-ask or prefilled, is `no-answer`; it is never approved by default. If the answer gives a general instruction for the rest (for example "leave the rest as it is", or "all as recommended"), that instruction is an answer for those items. If the judge is not answered, keep using it, and write `judge.approved: no-answer`. An unanswered hook stays on, because the skill never changes settings; write its `choice` as `on-remarks-as-findings` and note "no answer" in the evidence. A hook that writes files or acts outside, or whose effect is unknown, is confirmed before the first edit in stage 5. An unanswered target list: use it as made, and note "not confirmed" in the evidence. An answer about how visible fixes are asked goes into `ask_visible`; none keeps `together`.
2. For each `different` item: if it is hard to decide what to change from the person's words alone, or if following those words would require changing a keep item or another decision, do not guess. Write one question for it in `questions.md`, a question whose answer changes what you would fix. Send all such questions in one message, save it in `audit/sent/`, set bundle 1 `ask-back-sent`, and end the turn. Ask back once only.
3. Save the answers in `questions.md` and as decisions. Show a short text summary of the `different` items only and ask for confirmation. No answer: `no-answer`.
4. Do not make patches or change source here. Fixes are made in stage 5.

## Stop when
- A reply line does not map to an item ID. Ask once, quoting the line.

## Evidence of done
- `decisions.json` with every `choice` set (`no-answer` counts) and no `unset` left. Stage 2 can end with `no-answer` items; they are not fixed.
- `bundles."1": answered`, `judge.approved: true` or `no-answer`, every hook's `choice` set. The evidence `observed` says whether the judge, each hook choice and the target list came from an answer or were left unanswered.
