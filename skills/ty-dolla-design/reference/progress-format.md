# Progress record: `audit/progress.md`

The progress record is the skill's memory. Read it first, write it last. The file starts with one fenced `yaml` code block; tools read only that block. Notes for people go below it.

```yaml
format: 1
mode: manual                     # manual (automatic mode comes later)
stage: 2                         # the stage being worked on or waited on, 0..7; always a number
next: "Wait for the bundle 1 answer" # one action
branch: ty-dolla-design
base_branch: main                # the default branch the work branch was made from
pictures: off                    # decision screen pictures: off in 0.1 (a test condition)
stages:                          # one entry per stage
  "0": done                      # pending | in-progress | waiting-for-person | done
  "1": done
  "2": waiting-for-person
  "3": pending
  "4": pending
  "5": pending
  "6": pending
  "7": pending
judge:
  skill: none                    # skill name, none (general model), or person (decides from the tables)
  card: cards/no-skill.md
  version: ""                    # version or commit of the skill; fixed until the end
  approved: false                # true after bundle 1
helpers: []                      # each: {skill, card, version, stages: [1, 4]}; helper cards add findings next to the judge
environment:
  model: ""
  os: ""
  browser_tool: no               # yes | no, for "this environment" in reference/rules.md
  subagent_tool: no
  question_tool: no
  hooks: []                      # each: {name, runs_on, choice: off-during-fixing | on-remarks-as-findings | pending}
  outside_writers: []            # connected tools that can write outside (tickets, wikis, chat)
pages:
  - id: home
    path: index.html
    states: [default]            # representative states looked at
    mobile: unchecked            # checked | unchecked
    unchecked_reason: ""         # why a state or mobile could not be looked at
    check: pending               # pending | checked | awaiting-answer
    fix: pending                 # pending | fixed | held | none
bundles:
  "1": sent                      # pending | sent | ask-back-sent | answered
  "2": pending
  "3": pending
evidence:
  - stage: 0
    files: [audit/progress.md]
    commits: []
    open_questions: 0
    observed: "clean tree on ty-dolla-design; pages listed"
```

Set `stage:` when a stage starts, also when one session goes on into the next stage or goes back to an earlier one. Whenever a bundle or an ask-back is sent, that stage's entry in `stages` is `waiting-for-person` until the answer is recorded; then it goes back to `in-progress`.

## Write order

1. Write result files (`audit/...`).
2. Commit, if the stage commits.
3. Write `progress.md` last, with the evidence of steps 1 and 2.

If a session ends between 1 and 3, the resume check finds the gap.

## Resume check

For each stage marked `done`:
- Every path in its `evidence.files` exists and is not empty.
- Every hash in its `evidence.commits` exists on the branch.
- `open_questions` matches the `open` entries in `audit/questions.md`.
- Stages 5 and 6: every `fixed` item has its commit; every `held` item has its revert commit.

For stages 5 and 6, whatever their status, before anything else: for every item in `common.md` and the page fix tables, find the latest fix commit (not a revert) whose message starts with its ID.
- If its hash is in the item's `commit` column, the item is already recorded: do not compare it again. The row's `commit` column decides, not `progress.md`; if `progress.md` disagrees with the row, correct `progress.md` from the row.
- If its hash is not in the column and a later commit already reverts it, record the item `held` with both hashes.
- If its hash is not in the column and nothing reverts it, it is an unrecorded fix: compare it now and record the result (`fixed`, or revert and `held`), whatever the item's status was.

Never apply an item twice. If the second or third case applied to any item, set that stage to `in-progress` and `stage:` to its number; if stage 7 was `waiting-for-person`, set stage 7 and bundle 3 back to `pending`, so the new `HEAD` is previewed and bundle 3 is sent again.

If stage 7 is `waiting-for-person` and no `previewed HEAD` in stage 7's `observed` is the tip of the work branch, set stage 7 and bundle 3 back to `pending` and do not apply any answer to the old bundle 3; preview the tip and send bundle 3 again.

If any check fails, set that stage to `in-progress`, say what is missing, and redo only the missing part.

Last, check `stage:` against `stages`. If it names a stage that is `done` while a later stage is not `done`, set it to the first stage that is not `done`. Say so only if that stage is not `pending`.
