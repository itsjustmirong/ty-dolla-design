---
name: ty-dolla-design
description: Tidies the design consistency of an existing website over several sessions. Records the direction a design skill set, turns approved decisions into DESIGN.md, checks pages against it, and fixes only what a person approved. Use when an existing site's colors, type, spacing or components have drifted apart. Not for redesigns, new designs from scratch, or one or two small fixes.
argument-hint: "[stage] [page]"
---

# ty-dolla-design

A procedure skill. It keeps the order of work, the records, and the safety rules. It does not judge whether a design is good: that judgment comes from the chosen design skill, from DESIGN.md, or from the person.

Status: 0.2.2, manual mode for an existing site. It looks at the rendered site in a browser, uses a design skill as the judge when one is installed (tested end to end with impeccable), and checks its records with a stage gate. `fix_mode` (`reference/progress-format.md`) stays a test setting; the default is `reference`. Automatic mode and the new-site path come later.

## Language

Reply in the language the user writes in. Inside `audit/`, write prose in that language too, but keep field names, IDs and status words in English exactly as `reference/` defines them, so files stay machine-readable. Tools should read `audit/`, not the chat.

## Every run, in this order

1. Read `reference/rules.md`. It applies to every stage.
2. Read `audit/progress.md` in the site repository. If it is missing, start at stage 0. A `DESIGN.md` that already exists is treated as a draft.
3. Open `reference/progress-format.md` and run its resume check, whatever the current stage's status, `waiting-for-person` included. It also handles a marker `audit/fixing.txt` left by a cut-off fix. If evidence for a `done` stage is missing, set that stage back to `in-progress` and say so.
4. Say in one line where things stand: "Stage N: <name>. Next: <one action>."
5. If, after the resume check, the current stage is still `waiting-for-person` and the message holds no answer: if that bundle (or the stage 0 question) is not yet `resent`, do what "Answers and no answer" in `reference/rules.md` says: the work that does not depend on the answer, then one resend. If it is already `resent`, show again its latest saved text in `audit/sent/`, word for word, and wait. If a CSS effect in it can no longer be confirmed in the current code (`reference/rules.md`), add a note after the text; do not change the text. Keep what the resume check changed, and change no other file or state. Never close a question because no answer came.
6. Open only the current stage file from the table below and the cards named in `progress.md` (and `cards/no-skill.md` when a rule says this stage uses it; in stages 5 and 6 also the fix card `fixing.card` and the fix cards that `fixing.kinds` borrows from). Do not open other stage files, with one exception: when the message answers a bundle or question sent from another stage (a resend), also open that stage's file for its "When the answer comes".
7. Do the stage. Before setting a stage `done`, run its gate (`reference/rules.md`, "Stage gates") and write the result line in its evidence. Write `audit/progress.md` last.
8. If the stage or page is done (not stage 7), `environment.subagent_tool` is `yes`, and this run was not itself started as a worker by "Going on without `/clear`", do not end the turn: go on as that section says. A worker never starts another worker: it ends with the done phrase or message below and returns. Otherwise end the turn with exactly one of the following. A done phrase is the last line, even after a long summary; it may be translated into the user's language if `/clear` and the stage number or page id stay as they are. Tools read `audit/`, not this phrase.
   - Stage done: "Stage N done. Run `/clear`, then run this skill again."
   - Part of a stage done (stage 4 page, stage 7 judge page, stage 5 or 6 item batch): "Page <id> done. Run `/clear`, then run this skill again."
   - A person must answer: the bundle message, and nothing after it.
   - A person must paste a line for a design skill: how to come back, then that line as the last line. Nothing after it, no done phrase.
   - A stop: what happened, and what the person can do.

## Going on without `/clear`

The person should not have to type `/clear` and run the skill again after every stage. When a stage or page is done and a subagent tool is available, the session the person talks to (the parent) runs what comes next in a fresh subagent (a worker), one at a time:

- Brief it with only: "You are a worker of the ty-dolla-design skill. Run the skill in <repository path>, from `SKILL.md` step 1, for one stage, one page or one fixing batch, then stop and return; never start a worker or any other subagent yourself: make every skill call and browser check in this session (subagents that a design skill's own call starts, as its card's "Side effects" say, are part of that call). Return: what was done, the gate line if a stage ended, and the path of the file in `audit/sent/` if you sent a message." It reads `audit/` for everything else.
- Before starting it, note: `git rev-parse HEAD`; in `audit/progress.md`, `stage:`, the stage statuses, `next`, and each page's `check`; the line count of `audit/fix-log.md` if it exists; and the number of `judge re-check` lines in `audit/final-check.md` if it exists. Read nothing else of `audit/` yourself, except the file named below.
- When it returns, take the same notes again. In this order:
  1. A stage is `waiting-for-person`, or the worker stopped, or `next` asks the person to paste a line: end the turn. Show the latest file in `audit/sent/` for that bundle or question word for word (not the worker's summary), or the worker's stop message, or the paste line as the last line, after at most one line of your own. The person answers here; on the answer, run this skill here as usual (step 1), not in a worker.
  2. Stage 7 is `done` or its final report was given: end the turn with that report. This also holds when you, not a worker, just handled bundle 3's answer: end with the report, start no worker.
  3. Something moved (a stage became `done` and its gate line is there, a stage status, a page's `check`, `HEAD`, the fix-log count or the number of `judge re-check` lines changed): say in one line what was done and start the next worker.
  4. Nothing moved: start one more worker. If it also moves nothing, end the turn: say where it stalled and give the done phrase below.
- `audit/fixing.txt` still there when a worker returned without a stop (cut off, or its context ran out): start one more worker; its resume check handles the marker. If that worker stops, honor its stop as in 1 and leave the marker.
- A card whose "Who calls" is `person` cannot be run in a worker, and its pages are not run one after another here: for each such page end the turn as step 8 says for a line to paste, and after the page is done end with the done phrase (`/clear`), as `steps/4-check.md` keeps one page per session.
- `environment` in `progress.md` describes the parent's session; workers do not change it, and use it, not their own tool list, for the comparisons in `reference/rules.md` ("Cards"). A worker that lacks a tool `environment` says `yes` to (for example a browser tool) stops and says so. Workers never ask the person directly: questions go into bundles.
- With no subagent tool, end the turn with the done phrase as step 8 says.

## Stages

| Stage | File | Changes source? |
|---|---|---|
| 0 Setup | `steps/0-setup.md` | No |
| 1 Diagnose | `steps/1-diagnose.md` | No |
| 2 Decide (bundle 1) | `steps/2-decide.md` | No |
| 3 Standard | `steps/3-standard.md` | DESIGN.md and CLAUDE.md only |
| 4 Check pages (bundle 2) | `steps/4-check.md` | No |
| 5 Common fixes | `steps/5-common-fixes.md` | Yes, approved items only |
| 6 Page fixes | `steps/6-page-fixes.md` | Yes, approved items only |
| 7 Final check (bundle 3) | `steps/7-final.md` | No |

## Arguments

- No argument: continue from `progress.md`.
- `4 home`: run stage 4 for the page `home` only. Refuse a stage whose earlier stages are not `done`, and say which one is missing.

## Files

- `reference/rules.md`: rules for every stage.
- `reference/progress-format.md`: the progress record and the resume check.
- `reference/decisions-format.md`: the decision list (`audit/decisions.json`).
- `reference/lists-format.md`: fix lists and the question list.
- `reference/findings-format.md`: how to write down what a design skill reported.
- `reference/pictures.md`: before and after pictures of a visible change, and how to show them.
- `cards/`: one card per design skill call. `cards/no-skill.md` is used when no design skill judges or guides. A fix card (`<skill>-fix.md`, for now only `cards/impeccable-fix.md`) says how stages 5 and 6 fix an item with that skill's guidance, in each `fix_mode`. `cards/_template.md` is the form for new cards.
- `scripts/`: `gate.sh` (stage gates, with `yaml-read.awk` and `json-read.awk`), `shot-region.sh` and `shots-page.sh` (pictures). They need only bash, git and awk, sed, grep.
- `../../hooks/` (plugin root): hooks that keep edits inside the item being fixed, and let the marker `audit/fixing.txt` be written only after the gate passes. They do nothing else unless that marker exists (`reference/rules.md`, "Fixing").
