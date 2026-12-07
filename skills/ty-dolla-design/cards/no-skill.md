# Card: no skill (general model)

| Field | Content |
|---|---|
| Identity | none; the judge is the model running this skill |
| Verification | `ready-made` |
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

- In `progress.md` set `judge.skill: none` and `judge.card: cards/no-skill.md`. In every finding, write `source: general model`.
- Tell the person in bundle 1: "No design skill is judging. The criteria may not be consistent between sessions."
- Base findings on what the site itself shows: counts, inconsistencies inside the same use, broken approved rules. Do not bring in outside style preferences as problems.
