# Stage 2: Decide (bundle 1, read-only)

## Input
- `audit/design-system.md`, `audit/questions.md`, `audit/progress.md`.

## Do
1. Turn each topic needing a decision into one item in `audit/decisions.json` (`reference/decisions-format.md`). Prefill by the rules there.
2. Write `audit/decisions.md`: one row per item with ID, title, current value and frequency, proposal, prefill, and evidence. Group by topic.
3. Send bundle 1 as one message:
   - The judge: the skill or general model chosen in stage 0, why, and its weakness. If the general model stood in for the judge in a stage, say which stage. Any helper, with why, and the helper cards that could be added. A card not yet `checked on ...` in this environment is named as such. With the general model, say: "No design skill is judging. The criteria may not be consistent between sessions." Offer the other choices: install a skill, or the person decides from the stage 1 tables.
   - Each hook found in stage 0: "you turn it off yourself during fixing" or "keep it on; its remarks only become new findings". Say the default if there is no answer: keep it on.
   - Must-ask items first, then prefilled items, by topic.
   - Open skill questions from `questions.md`, word for word, with a plain-words note.
   - "all as recommended" (prefilled items only).
   - How to answer: one item per line, `D01 recommended`, `D02 keep`, `D03 different: <words>`.
4. Set bundle 1 `sent`, stage 2 `waiting-for-person`, and end the turn.

## When the answer comes
1. Save each choice in `decisions.json`. Unanswered must-ask items become `keep`; unanswered prefilled items take their prefill. If the judge is not answered, the recommended judge counts as approved. An unanswered hook becomes "keep it on; its remarks only become new findings", because the skill never changes settings. A hook that writes files or acts outside, or whose effect is unknown, is not defaulted: confirm it before the first edit in stage 5. If the answer gives a general instruction for unanswered items (for example "leave the rest as it is"), that instruction comes before these defaults.
2. For each `different` item: if it is hard to decide what to change from the person's words alone, or if following those words would require changing a keep item or another decision, do not guess. Write one question for it in `questions.md`, a question whose answer changes what you would fix. Send all such questions in one message, set bundle 1 `ask-back-sent`, and end the turn. Ask back once only.
3. Save the answers in `questions.md` and as decisions. Show a short text summary of the `different` items only and ask for confirmation. No answer: `keep`.
4. Do not make patches or change source here. Fixes are made in stage 5.

## Stop when
- A reply line does not map to an item ID. Ask once, quoting the line.

## Evidence of done
- `decisions.json` with every `choice` set and no `unset` left.
- `bundles."1": answered`, `judge.approved: true`, every hook's `choice` set. The evidence `observed` says whether the judge and each hook choice came from an answer or a default.
