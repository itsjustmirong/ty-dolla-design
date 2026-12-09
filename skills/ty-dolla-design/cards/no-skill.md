# Card: no skill (general model)

| Field | Content |
|---|---|
| Identity | none; the judge is the model running this skill |
| Verification | `ready-made` |
| Role | `judge` |
| Stages | stage 1: partial; stage 4: partial |
| Allowed calls | none; the model judges directly |
| Who calls | `model` |
| Input | the site files |
| Result and end | written straight to `audit/`; no skill questions |
| Side effects | none outside `audit/` |
| Needs | nothing extra |
| DESIGN.md | read in stage 4 |
| Own-taste warning | the model's taste is not fixed and may change between sessions |

## Rules for this card

- Only when the general model is the judge for the whole run: in `progress.md` set `judge.skill: none` and `judge.card: cards/no-skill.md`. When it only stands in for one stage, leave `judge` as it is and write the stand-in in that stage's evidence. In every finding the model makes itself, write `source: general model`; findings from helper cards keep their own source.
- When it is the judge, tell the person in bundle 1: "No design skill is judging. The criteria may not be consistent between sessions."
- Base findings on what the site itself shows: counts, inconsistencies inside the same use, broken approved rules. Do not bring in outside style preferences as problems.

## Fixing without guidance (stages 5 and 6)

Used for a kind whose `fixing.kinds` entry is `none`, and for every kind when no installed skill has a fix card (`reference/rules.md`, "Which guidance").

- Command possible: no. Reference possible: no. Side effects: none. Its kind table is the list of "Kinds" in `reference/lists-format.md`, with `none` in the command and reference columns for every kind.
- Change only the approved row, with Edit or Write, to the approved value, using general knowledge of CSS and HTML only for how to write it, never for how far to go.
- The fix-log says `guidance: no guidance`, `command: none`, `mode: reference`, `called or read: none`, in both fix modes.
- Do not add outside style preferences: if the row's value looks wrong to you, fix it as approved and write a new finding.
