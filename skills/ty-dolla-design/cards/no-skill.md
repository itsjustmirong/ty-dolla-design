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
