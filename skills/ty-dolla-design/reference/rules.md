# Rules for every stage

## What this skill does and does not do

- It records the direction, hands decisions to the person, checks facts (values, places, counts) in a design skill's report against the site and against approved decisions, fixes only approved items, and remembers progress across sessions.
- It does not set the first direction, redesign, or judge taste. If a design skill's opinion and DESIGN.md disagree, DESIGN.md wins.
- A design skill's taste (a recommendation with no checkable criterion, `reference/findings-format.md`, "Facts and taste") is passed to the person with the element's observed role and the options, and kept as is unless the person names a change. Describing what was seen is not judging taste.
- Never run a design skill's redesign, restyle or "fix it for me" commands. Use only the calls a card lists under "Allowed calls", with their arguments exactly as written. Do not add free text to a call. One exception, in stages 5 and 6 with `fix_mode: command`: the command call of the fix card (`fixing.card` in `progress.md`), in its fixed scope form, filled from the approved row only.

## Cards

- If the judge's card says `no` or `unknown` for the current stage, that stage uses `cards/no-skill.md`; write so in the stage's evidence.
- A helper runs in a stage only if that stage is in its `helpers[].stages` in `progress.md` and its card has a call for that stage. If a helper's call is refused before it runs because the skill cannot be called (for example "Unknown skill"), do not stop and do not apply its rules by hand or record anything as its result: write the call as `not done` with the error for that page, keep its `helpers` entry and add `dropped: <page>, <error>`, and from then on its calls are no longer planned. Earlier results stay. The next bundle, before any fix is asked, names the pages with and without its results. This is an exception to "gave no result" below, which still applies to a call that ran. The judge has no such exception: a failed judge call stops as below.
- "This environment" means the same skill version, the same yes/no for each item in the card's "Needs", and the same yes/no for each of these in the current session (count a tool only if you can call it here; one that needs a sign-in first does not count): a browser tool, a subagent tool, a question tool, a connected tool that writes outside (tickets, wikis, chat, issues). Model and OS are written down but need not match. A card's `checked on` line lists all of these, with the stages, calls and paths that were observed; a stage, call or path it does not list is not checked.
- A worker (`SKILL.md`, "Going on without `/clear`") takes these values from `environment` in `progress.md`, not from its own session. A card that is not `checked on ...` for this environment and this call: compare its first call in each stage with the card, and write "first call compared (browser yes/no, subagent yes/no, question yes/no, outside-writing yes/no)" in the evidence. A later session with different values compares again. Stop and tell the person if the skill wrote outside the card's "Side effects" paths, asked a question the card does not mention, ran another command, or gave no result. (A fix card's call in stages 5 and 6 follows "Fix-card calls" under "Fixing" instead.)
- A result that shows a card's sign of a reduced run is `partial`: write `partial` and the sign in the page or stage file and in the stage's evidence, and tell the person in the end-of-turn summary. A result that is only a menu, a greeting or a suggestion is not a result: the call is not done.
- Git command for every comparison in this file: `HEAD`, and `git status --porcelain --ignored --untracked-files=all` saved to a file under `audit/` and compared with `diff`, not printed whole. Right before and right after each call, only `audit/` and that card's "Side effects" paths may change (a fix card's call may also change its item's files).
- A card whose "Who calls" is `person`, in the turn that starts the call (for stage 4, the first turn of the page; the turn that finishes a page ends with the done phrase as usual, and its `next` names only the next page, never a design skill's line): save `HEAD` and the git state to `audit/before-<page>.txt` (keep an existing one only if `next` already holds this line), then write the exact line in `next`, keep the stage `in-progress` and the page `pending`, then say "Paste this line as it is, then run `/ty-dolla-design` again here, without `/clear`." Nothing to understand, only copy. Put every other word before it: the design skill's line is the last line of the turn, with nothing after it.
- When `/ty-dolla-design` runs again after such a line: first compare `HEAD` and git state with `audit/before-<page>.txt`; a missing file, a moved `HEAD`, or any change outside `audit/` and the card's paths means stop. Never make a missing file from the current state. Then, if this conversation holds the skill's report for that line and it meets the card's "Result and end", write it down. If not, give the same line once more and add "asked again" to `next`; if it is missing a second time, stop. If the person and the skill exchanged a question in that turn, copy it to `audit/questions.md` as `answered`.

## Branch, git and `audit/`

- Work on one branch, `ty-dolla-design`, made from the default branch (`main` or `master`). Never commit to the default branch.
- `audit/` is never committed. Stage 0 creates `audit/.gitignore` containing the single line `*`, so git ignores `audit/` and that file. Do not edit files under `.git/` or the repository's own `.gitignore` for this. Never run `git add -f`, `git clean -x` or `-X`, or `git stash -a` / `--all`: they would commit or remove the records. Before any commit or merge, `git ls-files -- audit/` must be empty.
- Push and merge to the default branch only after an explicit "yes" to that exact action in bundle 3.
- The "Side effects" paths in the repository of the cards in `progress.md` (listed in its `side_paths`, for example `.impeccable/`) are left as they are: never commit them (stage only the files of the item; never `git add -A` or `git add .`), and in bundle 3 tell the person they are still there. A change under such a path is recorded, never counted as out of scope, in both fix modes.
- Read-only stages (0, 1, 2, 4, 7): before the stage, the working tree must be clean apart from `audit/` and those paths. Save `HEAD` and the git state, with the command from "Cards". After the stage, compare both again; any new or changed path outside `audit/` and the card's "Side effects" paths, a line for a path under `audit/` that is not `!!` (ignored), or a moved `HEAD`, means stop and tell the person what changed. Limit: changes inside files that were already ignored before the stage are not seen.

## Stage gates

- Before a stage is set `done`, run `bash <this skill's folder>/scripts/gate.sh <stage>` from the site repository root and write its last line in that stage's evidence as `gate:`. On a fail, do the missing work or fix the record, then run it again. Never write `pass` without running it.
- The plugin hook runs `gate.sh fix <item> <marker>` itself before it lets the marker `audit/fixing.txt` be written, so fixing cannot start while stage 4's records are incomplete or the item is not approved.
- The gate and the hooks need only bash, git and awk, sed, grep. They use jq, python3 or a YAML library when one is there, and say so in a `note:` line when one is missing; a record they cannot read is a fail with the reason, never a pass.
- Limit: the gate reads only the records. It cannot tell whether a record is true, and nothing forces it to run except the marker hook. A stage without a `gate:` line shows that it was not run.

## Screens (browser first)

- A cell is one screen to look at: `page | width band | state`. Stage 1 lists the cells in `audit/targets.md` (`reference/lists-format.md`).
- A cell is `seen` only with all six, written in its row:
  1. the cell name;
  2. the address that actually opened (`location.href`);
  3. the actual width (`innerWidth`); outside the band, the cell is `unseen` with the reason `width`;
  4. the actions that made the state: what was clicked, typed, and which keys; keyboard focus is made with the real Tab key, not by a script;
  5. the check that the state is really there (for example the menu is open and visible);
  6. the observation that came back to you: a picture or values. Without one, the cell is not seen. For a `keyboard focus` cell: the number of focusable elements on the page, and for each Tab stop the element and its focus-ring values; the stops must reach every focusable element, or the cell names the ones not reached.
- Never set a cell `seen`, or a page `checked`, from reading code. A cell that could not be seen stays `unseen` with its reason, and the final report lists it.

## Visible and not-visible changes

Before a bundle asks about a fix row, measure it in the browser on every cell where its rules apply: read the computed values and element rects, add the row's change to the page as a temporary style, read them again, then remove the style and confirm the page is as before. Do not change files for this.

- `not-visible` only if all of these hold on every such cell:
  - Colors, by CIEDE2000, after blending any transparency with what is behind: text under 18px ΔE < 5; other text, and lines 2px or thinner, ΔE < 3; anything else (backgrounds, large areas, thicker borders, icons) ΔE < 2, and no edge appears or disappears against a neighbour (a surface that matched its neighbour's color no longer does, or the other way round).
  - The rect of every visible element, and the page height, move less than 1px.
  - No other computed property changes (weight, font, letter spacing, underline, opacity, shadow, radius, ...).
- `visible`: anything else, and always: a change to a hover, focus, pseudo-element or other-width rule (the cell's computed values do not show it); a change in wrapping, clipping or the focus ring, even under 1px; an HTML or script change other than the renaming below; anything unsure.
- `measure-failed`: it could not be measured. Ask it like a visible item, marked as such; never put it in the not-visible batch.
- Renaming only (a class, id or custom property renamed in HTML and CSS together, no script uses the old name, and no computed value or rect changes on any cell) is `not-visible`, "no screen difference". If a script, or a selector outside the row, uses the old name, it is `visible`. A row on several cells takes its most visible result.
- Write the result, the values before and after, the ΔE and the largest move in the row (`reference/lists-format.md`).

## The three bundles

Questions for the person are collected into bundles. Do not ask one at a time. A bundle can repeat. One exception: the one-line judge question of stage 0.

| Bundle | When | What it asks for at once |
|---|---|---|
| 1 | Before anything is changed | The judge (skill or general model) + hook handling + the target list + how visible changes are asked + where fixing guidance comes from for each kind + every stage 2 decision |
| 2 | When every page is `checked` or `awaiting-answer` | Skill questions + standard change proposals + common fix list + page fix list, each fix split into visible and not-visible |
| 3 | After all fixes | Final check, held items, then merge |

- Group each bundle by topic: color, type, spacing, shape, copy.
- Each bundle offers "all as recommended". What it covers is in "Answers and no answer" below, and only there.
- Something already approved is not asked again, unless its scope or the standard changed since. Then show only what changed.
- While waiting for bundle 2, read-only checking may continue. Source changes may not start.
- Visible fixes: by default (`ask_visible: together`), each with a before and after picture of the changed part at actual size, all in one message, made and shown as `reference/pictures.md` says. With `ask_visible: ask-first`, list them without pictures and ask which to see first; then send those pictures.
- Not-visible fixes: one list in the same message, one line each: ID, target, what changes (property: current -> approved), and its effect even when the screen looks the same (for example "text contrast now passes 4.5:1", "two roles now share one value"). One answer can approve the list; the person can leave items out (`C03 out`) or ask to see one. Must-ask items and standard change proposals never go in this list.
- Save every message sent to the person (bundles, ask-backs, resends, the stage 0 question) word for word in `audit/sent/`, one file per round, before ending the turn (`reference/lists-format.md`). When something is shown again, show the latest saved text of it.

### Answers and no answer

- An item the person names gets that answer. Any general instruction for the rest (for example "leave the rest as it is") is an answer for those items.
- "As recommended" (or "all as recommended") answers every item the bundle lists with a recommendation: prefilled decisions (a taste item stays `keep`), taste questions (kept), the guidance list, and every fix row, visible and not-visible, including visible rows the person chose not to look at with `ask_visible: ask-first`. It does not cover a visible row whose picture could not be shown (`measure-failed`, or `picture: not saved` or a page that failed, `reference/pictures.md`): such a row is answered only by naming it, and stays `no-answer` until then. It never covers must-ask items, a design skill's questions (`audit/questions.md`), standard change proposals, push, or merge.
- `declined`: the person said no to the item, or left it out of a list they approved (`C03 out`). `no-answer`: a reply that did not mention it and no general instruction covered it. A `no-answer` item is not approved, never fixed, and makes no rule in DESIGN.md; it is not `declined` and not `held` (`reference/findings-format.md`, "End states").
- A reply with any answer in it sets that bundle `answered`; sending its open items again sets it `resent`; the reply to the resend sets it `answered` again.
- A message with no answer at all (the person may not have seen the bundle) closes nothing. Set nothing to `no-answer` for it.
- Either way, open items are sent once more, and only once: first do all the work that does not depend on them (bundle 1: stage 3 for the answered decisions; bundle 2: stages 5 and 6 for the approved items; the stage 0 question and bundle 3: nothing), then send the open items again as the next round of that bundle, word for word as before with a one-line note on top, save it, set the bundle `resent` and the stage where that work ended `waiting-for-person`, and stop. The person may have missed them.
- When the reply to a resend comes, record it as that bundle's answer (its stage file, "When the answer comes"), then redo only what the new answers change: stage 3 for new decisions, stage 5 or 6 for newly approved fix rows.
- After the resend: a message with no answer shows the resent text again (`SKILL.md`, step 5) and waits. Never close an item because of silence. A reply that again leaves items out keeps them `no-answer`; work goes on without them, and bundle 3 lists them as still open.
- `held (asked, no answer)` is used only when the person says to end with them as they are (an explicit "end as is", or a yes to merge with those items listed). Until then the final report shows them as open, not as an end state.
- Borrowed guidance (`borrowed:<skill>` in `fixing.kinds`) is used only with a yes to the guidance list (`fixing.approved: true`). If the reply to the resend still leaves the list out, keep it `no-answer`: no item of a borrowed kind is fixed, by that skill or another way, until the person answers. Do every other item, then show the open guidance question again (its latest saved text) and wait. The judge chosen in stage 0 may keep being used.
- The target list is the one exception: if it is not confirmed, use it as made, write `targets.confirmed: no` in `progress.md`, and say "target list not confirmed by the person" in bundles 2 and 3 and in the final report.

## Questions from a design skill

- Pass the skill's question to the person word for word. Never answer it for the skill.
- During a stage, do not ask a skill's question with a question tool, and do not end the turn with it, even if the skill says to ask and wait: write it to `audit/questions.md`. (A turn where the person called the skill themself is theirs.) It reaches the person in the next bundle.
- A skill's closing offer to run its own commands ("run these one at a time or all at once") is not a question. Record the suggested commands in the findings' `original`; never run them.
- Add a plain-words explanation under the original.
- An answer to a skill question is not approval to fix anything.
- A page with an unanswered required question is `awaiting-answer`, not `checked`.

## Fixing (stages 5 and 6)

- Change product files (anything outside `audit/`) only with Edit or Write, in both fix modes. A shell command may change product files only in these ways: git, to commit, restore or revert an item; and `rm -- <exact path>`, only for the marker `audit/fixing.txt`, this session's self-test file, and new files whose origin is confirmed (below). Never `rm -r`, wildcards, or any other path.
- Make each change fresh against the current branch. Do not stack patches made earlier.
- One approved item at a time, in this order:
  1. Start: the working tree is clean apart from `audit/` and the cards' "Side effects" paths. The item's start point is `HEAD`. Write the marker `audit/fixing.txt` (below) with Write. If the hook refuses it, the refusal says why (for example the stage 4 gate fails): fix that first; never write the marker another way.
  2. Change: as the fix card says, for the `fix_mode` in `progress.md` and the row's `kind` ("Which guidance", below).
  3. Compare before committing: the diff from the start point, new files included (`git diff <start>` and the git command from "Cards"), with the item's fields in the fix list: files, selectors, properties, values, pages. `HEAD` must still be the start point.
     - If it holds more than the row, and that part can be taken out cleanly so that what is left is exactly the row: undo only that part (Edit inside the item's files; `git restore --source=<start> -- <path>` for another tracked file, since all of its change is outside the row; `rm` for new files of this attempt), and compare again.
     - Otherwise restore the item's files to the start point (`git restore --source=<start> -- <files>`), remove this attempt's new files, and set the item `held` with the reason. Its `commit` column says `none (restored before commit)`.
  4. Commit only the item's files, with the item ID first in the message (`C03: ...`). One approved item, one commit.
  5. Measure in the browser ("Screens"): every cell where the changed rules apply shows the approved value, and the visibility it was approved with still holds (a `not-visible` item that turns out visible fails). Each earlier `fixed` item's approved values still show, on its cells and on every other page that uses the same value, and the states of those cells still work (a menu still opens and closes, focus still shows). Reading the diff does not stand in for this.
  If step 5 shows the old value on every cell, first check that the address still serves this repository at the current commit (stage 0's check; rebuild or restart a server this run started if needed); a wrong or stale server is not a failed attempt.
  6. If step 5 fails, undo it with `git revert --no-edit <hash>` (history stays) and record both hashes. An item gets two attempts from its start point. After a second failure, or at once when the cause is a change outside the row, set it `held` with the reason. Before a second attempt: write the first attempt's line in `audit/fix-log.md`, `rm -- audit/fixing.txt`, and Write the marker again with `attempt=2` (the gate runs again), so the hook log and the resume check name the right attempt.
  7. Write one line in `audit/fix-log.md` for each attempt, as it ends (`reference/lists-format.md`): the first attempt's line is written before the second attempt starts. Then remove the marker with `rm -- audit/fixing.txt`. The marker is removed only here, after the check has ended in `fixed` or `held` and the tree is clean again, or before a second attempt (step 6).
- "New files whose origin is confirmed": a file that did not exist at the item's start point (the tree was clean then, so any untracked path outside `audit/` and the "Side effects" paths is new) and that a `write <path>` line in `audit/hook-log.txt` names under this run, item and attempt (the hook writes it for the file an Edit or Write event wrote). A path that only appears in a note or problem line was seen, not made by this attempt. Anything else: do not remove it; stop and ask the person.
- A changed CSS file acts on every page that loads it, not only the item's `pages`. On each such page, check what the changed lines did before this change; a changed element on a page outside `pages` fails the comparison.
- Before holding for an effect outside `affects`, identify a page, an element on it, and the CSS rule that shows how this diff changes that element, each with its line.
- A CSS effect taken from `audit/`, a commit message or an earlier session is a claim to check. Before you repeat it in a bundle, a choice or a fix-list row, confirm in the current code that applying this item's fix would change that element: the element with its page and line, and the rule whose selector matches it, with its line. Never put an unconfirmed effect in a choice or a row. To the person, also when telling the history of an earlier hold or revert, say once that it was recorded earlier and could not be confirmed; do not state it as what happened.
- A changed shared value (a custom property, or a value several rules use) can change every element that uses it. If an element's own styling changes through that value and the item's `change`, `selectors` or `affects` does not name the element, the comparison fails, even if the change looks harmless; name that element in the hold reason. The value's name alone does not name an element, and neither does an ancestor selector.
- Also hold every item whose "affects" overlaps a held item's. If you cannot tell, stop.
- Continue with the other items. Held items go to the next bundle.

### Which guidance

The fix card is the judge's fix card, named in `progress.md` as `fixing.card` (for example `cards/impeccable-fix.md`); `cards/no-skill.md` when the judge has none. For each `kind`, `fixing.kinds` names the one source of guidance, set in stage 0 and approved in bundle 1:

1. The judge's fix card, if its table has guidance (a command or a reference) for that kind.
2. Otherwise one other design skill installed on this machine whose fix card in `cards/` has guidance for that kind: borrowed. One skill per item; never mix two skills' guidance in one item.
3. Otherwise none: you fix it as the general model, as `cards/no-skill.md` says, and the fix-log says `no guidance`.

A card has guidance for a kind only if its table names a reference for it: a command alone is not enough, since reference mode and borrowing need something to read. `fix_mode: command` uses a command only where the judge's own fix card has a command for the row's kind. Everywhere else, also for borrowed guidance, the change is made in reference mode, and the fix-log says so in the same words in both fix modes.

Reference mode, with any card:

1. Right before each edit, read the references the card names for the row's kind. Write the files and sections read in the fix-log.
2. Follow what they say about doing the change well. Do not follow what they say about how far to go (the card's conflicting guidance column): whole screens or flows, removing unused styles or dead code, passing on to other commands, subagents. The approved row alone sets the scope.
3. A question they tell you to ask goes to `audit/questions.md` for the next bundle; do not ask it now. If the row cannot be done well without the answer, hold the item.
4. Change only the approved row, with Edit or Write.

### Fix-card calls

This is the one place that says how a fix card's call is judged. For it, the general card rules under "Cards" and "Stop at once" are replaced by these:

- A change to the approved row's files is the expected result, not a reason to stop.
- A change under a "Side effects" path of the card is recorded, not out of scope.
- The call asks a question instead of finishing, stops, commits by itself, or changes something outside the row that the compare step cannot take out cleanly: restore the item to its start point (revert its own commits with `git revert --no-edit`), write its question word for word to `audit/questions.md`, and hold that item. Go on with the next item. Never fix that item another way instead.
- Stop everything and tell the person only when the item cannot be brought back to its start point (restore or revert fails, files outside the repository changed, data would be lost), the site breaks and restoring does not bring it back, or the skill would write to an outside service.

### The marker and the hooks

The marker `audit/fixing.txt` holds one `key=value` per line:

```
ty-dolla-design fixing 1
run=<run_id from progress.md>
item=<item ID>
base=<start point hash>
attempt=<1 or 2>
file=<one line for each path in the item's files column>
side=<one line for each path in side_paths of progress.md>
```

- Fill `base=` by running `git rev-parse HEAD` just before writing the marker and copying its whole output. Never write a hash from memory, from `audit/`, or a placeholder.
- Write it with the Write tool, whole, when no marker exists. The hook refuses it unless `run` is the `run_id` in `progress.md`, `base` is `HEAD`, the tree is clean apart from `audit/` and the `side=` paths (a side-effect path left from an earlier stage, such as `.impeccable/critique/`, needs its `side=` line), and `gate.sh fix <item> <marker>` passes: among others, the `file=` lines are exactly the row's files, and each `side=` is in `side_paths` and covers no tracked file. A marker written any other way, or in another session, blocks edits until it is removed (the resume check, for a cut-off item) and written again with Write.
- While it exists, the plugin hooks deny Edit and Write outside the item's files and the `side=` paths (`audit/` excepted; the marker itself, `audit/fixing.ok` and `audit/hook-log.txt` not), and always on PRODUCT.md and DESIGN.md. After each edit they add a short normal note of the changed files and line counts (not an error). After a shell command they speak only when something is out of scope or a commit is not for this item; that is a problem to handle at once. A denial, a note or a problem is a prompt to go back to these steps, not the check: the check is steps 3 and 5. If the turn would end while this session's marker is still there, the Stop hook blocks it once for that item and attempt: finish the item steps, or, if they told you to stop and ask the person, stop as you are.
- The hooks find the site repository from the session's working folder. A run that is copied or split (for example a test runner splitting B1 and B2) starts each session at the root of its own copy.
- Copy every line for the item and attempt from `audit/hook-log.txt` (denials, problems, normal notes, `write` and `side` lines) into the fix-log line of that attempt. Lines marked `selftest` are not the item's; leave them out.
- Once per session in stages 5 and 6, right after writing the first marker, test the hooks: pick a file name at the repository root that does not exist, `ty-dolla-design-selftest-<run_id>-<4 random letters>.txt`, check that it does not exist, and Write it. They are on only if the denial says the file "is not one of the files of item". If the file gets written, or the denial gives another reason (the hooks may be broken), they are not working as they should: `rm` that file if it was written, `rm` the marker, write this and the denial text in the evidence, stop and tell the person. Write the result in the evidence, also when they are on.

## Stop at once

Do not collect these into a bundle. Stop and tell the person:
- The site breaks (build fails, a page does not render), or data would be deleted.
- A design skill writes outside its card's "Side effects" paths, changes source during a read-only stage, or commits by itself. (In stages 5 and 6, a fix card's call follows "Fix-card calls" above.)
- A design skill would write to an outside service (ticket, wiki, chat, issue) through a connected tool.
- Anything that is hard to undo.

## Evidence, not claims

- A stage is `done` only with evidence in `progress.md`: result file paths, the observed state, the number of open questions, commit hashes, and the `gate:` line.
- Each time you change a fix-list row or a field in `progress.md`, print every row and field you changed from the file, in the same command or the next one, and check that each holds what you meant, commit hashes included. A status written on the way to `fixed` counts too. An edit that matched nothing changed nothing and says nothing. If a row is not what you meant, correct it before anything else, then correct `progress.md` from the row.
- Use only the status words that `reference/` defines for each field.
- Keep a skill's own scores and severity marks as written. Do not convert them to a common scale.
