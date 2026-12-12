# Progress record: `audit/progress.md`

The progress record is the skill's memory. Read it first, write it last. The file starts with one fenced `yaml` code block; tools read only that block. Notes for people go below it.

The block is YAML, kept to a small subset so that any machine can read it without a YAML library (`scripts/yaml-read.awk`):

- Two spaces per indent level, no tabs. One `key: value` per line; no value spans two lines.
- A key with no value opens what is indented under it: more keys, or list items `- value` or `- key: value` (the item's other keys two spaces further in than the dash).
- Short lists may be written `[a, b]`, of plain or quoted words only. No `{...}`, no `|` or `>` text blocks, no anchors, tags or `---`.
- Put a value in single quotes when it holds `: ` or ` #`, or starts with a character YAML treats specially; inside single quotes write `'` as `''`. Never put a double quote inside a double-quoted value. Comments start with ` #`.

After each write, run `bash <this skill's folder>/scripts/gate.sh progress` from the site repository root. It reads the block with that subset reader, and also as YAML with ruby or python3 when either has a YAML library. Fix a block that fails before anything else.

```yaml
format: 1
mode: manual                     # manual (automatic mode comes later)
run_id: 20261209T0900Z           # set once in stage 0 (UTC time); used in the fixing marker
fix_mode: reference              # command | reference; a test setting, see below
fixing:                          # where stages 5 and 6 get guidance (reference/rules.md, "Which guidance")
  card: cards/impeccable-fix.md  # the judge's fix card; cards/no-skill.md if the judge has none
  kinds:                         # one source per kind: judge | borrowed:<skill> | none | none-no-card:<skill>,<skill>
    type: judge
    color: judge
    layout: judge
    finishing: judge
    edge-case: judge
    naming: judge
    copy: judge
    accessibility: judge
    motion: judge
  approved: false                # true after bundle 1; no-answer if still unanswered after the resend (no borrowed kind is fixed then)
side_paths:                      # the "Side effects" paths in the repository of the cards in use; set in stage 0; the marker's side= lines
  - .impeccable/
ask_visible: together            # together | ask-first; how visible fixes are asked (reference/rules.md)
stage: 2                         # the stage being worked on or waited on, 0..7; always a number
next: "Wait for the bundle 1 answer" # one action
branch: ty-dolla-design
base_branch: main                # the default branch the work branch was made from
site:
  url: ""                        # the address the browser opens
  served_by: ""                  # who serves it: the person, or the command this skill started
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
  skill: impeccable              # skill name, none (general model), or person (decides from the tables)
  card: cards/impeccable-audit.md  # cards/no-skill.md for none
  version: 4.8.0                    # version or commit of the skill; fixed until the end
  approved: false                # true after bundle 1; no-answer if still unanswered after the resend
helpers: []                      # each item: skill, card, version, stages ([1, 4]), one key per line; helper cards add findings next to the judge
environment:
  model: ""
  os: ""
  browser_tool: no               # yes | no, for "this environment" in reference/rules.md
  browser:                       # each tried in stage 0: yes | no
    open_url: no
    set_width: no                # innerWidth really changes
    click: no
    keyboard: no                 # a real Tab key moves focus
    scroll: no
    run_script: no
    read_values: no              # computed values and element rects
    temp_style: no               # add a style to the page and remove it again
    observation: no              # a picture or values come back to you
    save_picture: no             # a screenshot can be saved as a file (reference/pictures.md)
  artifact_tool: no              # a tool that publishes a private artifact page
  subagent_tool: no
  question_tool: no
  hooks: []                      # other edit hooks, never this plugin's own; each item: name, runs_on, choice (off-during-fixing | on-remarks-as-findings | no-answer | pending)
  outside_writers: []            # connected tools that can write outside (tickets, wikis, chat)
pages_source: "dist/ (13 html files); cross-check: links from home, no mismatch"   # how the page list was found (steps/0-setup.md)
pages_left_out: []               # each item: name (address, file or pattern), reason; "person removed (stage 0)" when the person left it out
pages:
  - id: home
    path: index.html
    check: pending               # pending | checked | awaiting-answer; its cells are in audit/targets.md
    fix: pending                 # pending | fixed | held | none
targets:                         # counts of the cells in audit/targets.md
  total: 0
  seen: 0
  unseen: 0
  confirmed: pending             # yes | no (used as made, not confirmed by the person) | pending
bundles:
  "1": sent                      # pending | sent | ask-back-sent | resent | answered (reference/rules.md, "Answers and no answer")
  "2": pending
  "3": pending
evidence:
  - stage: 0
    files: [audit/progress.md]
    commits: []
    open_questions: 0
    observed: "clean tree on ty-dolla-design; pages listed"
    gate: "gate 0: pass"         # the last line of scripts/gate.sh for this stage
```

`fix_mode` decides only how stages 5 and 6 make a change (the fix card in `fixing.card`); everything else is the same. `command` takes effect only where that card has a command for the row's kind; elsewhere the change is made in reference mode (`reference/rules.md`, "Which guidance"). It is a test setting: take it from the person's first message or the skill argument (`fix_mode: command` or `fix_mode: reference`), else `reference`. A test runner may also set it in this file before stage 5. Never ask about it and never change it yourself.

A test runner that splits one run into two before stage 5 copies the site repository at the same commit, the whole `audit/` folder, and every `side_paths` folder that exists (for example `.impeccable/`, whose critique records `polish` reads) with it: git ignores or does not track them, so a checkout or worktree alone does not carry them. It checks that both copies hold the same `audit/` fix rows and the same files under `side_paths` (for example with `diff -r`), and starts each copy's sessions at that copy's root.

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
- Stages 5 and 6: every `fixed` item has its commit; every `held` item has its revert commit, or `none (restored before commit)`; every `fixed` or `held` item has its line in `audit/fix-log.md`.

Whatever the stage and its status, first look for the marker `audit/fixing.txt`. If it exists, an item was cut off:
- Check that its `run` is this run's `run_id`, its `base` is an ancestor of `HEAD`, and every commit after it starts with the marker's item ID (or `Revert "<ID>:`). If not, stop and tell the person.
- Restore only what is confirmed to come from the cut-off attempt: uncommitted changes to the item's files; changes to other tracked files and new files only if a `write <path>` line in `audit/hook-log.txt` names them under this run, item and attempt (a note or problem line only shows the path was seen). Restore tracked files to `HEAD` with git, and remove those new files with `rm -- <path>`. Anything else that changed: leave it, stop and tell the person what it is.
- Remove the marker with `rm`. Add a line to `audit/fix-log.md`: the item, the marker's attempt, `interrupted`, and what was restored. An interrupted attempt counts as one of the item's two attempts. A commit of the item, if any, is handled by the next check.

For stages 5 and 6, whatever their status, before anything else: for every item in `common.md` and the page fix tables, find the latest fix commit (not a revert) whose message starts with its ID.
- If its hash is in the item's `commit` column, the item is already recorded: do not compare it again. The row's `commit` column decides, not `progress.md`; if `progress.md` disagrees with the row, correct `progress.md` from the row.
- If its hash is not in the column and a later commit already reverts it, record the item `held` with both hashes.
- An item recorded `held` with `none (restored before commit)` has no fix commit; nothing to compare.
- If its hash is not in the column and nothing reverts it, it is an unrecorded fix: compare it now and record the result (`fixed`, or revert and `held`), whatever the item's status was.

Never apply an item twice. If the second or third case applied to any item, set that stage to `in-progress` and `stage:` to its number; if stage 7 was `waiting-for-person`, set stage 7 and bundle 3 back to `pending`, so the new `HEAD` is previewed and bundle 3 is sent again.

If stage 7 is `waiting-for-person` and no `previewed HEAD` in stage 7's `observed` is the tip of the work branch, set stage 7 and bundle 3 back to `pending` and do not apply any answer to the old bundle 3; preview the tip and send bundle 3 again.

If any check fails, set that stage to `in-progress`, say what is missing, and redo only the missing part.

Last, check `stage:` against `stages`. If it names a stage that is `done` while a later stage is not `done`, set it to the first stage that is not `done`. Say so only if that stage is not `pending`.
