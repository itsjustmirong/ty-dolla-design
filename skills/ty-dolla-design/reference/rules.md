# Rules for every stage

## What this skill does and does not do

- It records the direction, hands decisions to the person, checks facts (values, places, counts) in a design skill's report against the site and against approved decisions, fixes only approved items, and remembers progress across sessions.
- It does not set the first direction, redesign, or judge taste. If a design skill's opinion and DESIGN.md disagree, DESIGN.md wins.
- Never run a design skill's redesign, restyle or "fix it for me" commands. Use only the calls a card lists under "Allowed calls", with their arguments exactly as written. Do not add free text to a call.

## Cards

- If the judge's card says `no` or `unknown` for the current stage, that stage uses `cards/no-skill.md`; write so in the stage's evidence.
- A helper runs in a stage only if that stage is in its `helpers[].stages` in `progress.md` and its card has a call for that stage.
- "This environment" means the same skill version, the same yes/no for each item in the card's "Needs", and the same yes/no for each of these in the current session (count a tool only if you can call it here; one that needs a sign-in first does not count): a browser tool, a subagent tool, a question tool, a connected tool that writes outside (tickets, wikis, chat, issues). Model and OS are written down but need not match. A card's `checked on` line lists all of these, with the stages, calls and paths that were observed; a stage, call or path it does not list is not checked.
- A card that is not `checked on ...` for this environment and this call: compare its first call in each stage with the card, and write "first call compared (browser yes/no, subagent yes/no, question yes/no, outside-writing yes/no)" in the evidence. A later session with different values compares again. Stop and tell the person if the skill wrote outside the card's "Side effects" paths, asked a question the card does not mention, ran another command, or gave no result.
- A result that shows a card's sign of a reduced run is `partial`: write `partial` and the sign in the page or stage file and in the stage's evidence, and tell the person in the end-of-turn summary. A result that is only a menu, a greeting or a suggestion is not a result: the call is not done.
- Git command for every comparison in this file: `HEAD`, and `git status --porcelain --ignored --untracked-files=all` saved to a file under `audit/` and compared with `diff`, not printed whole. Right before and right after each call, only `audit/` and that card's "Side effects" paths may change.
- A card whose "Who calls" is `person`, in the turn that starts the call (for stage 4, the first turn of the page; the turn that finishes a page ends with the done phrase as usual, and its `next` names only the next page, never a design skill's line): save `HEAD` and the git state to `audit/before-<page>.txt` (keep an existing one only if `next` already holds this line), then write the exact line in `next`, keep the stage `in-progress` and the page `pending`, then say "Paste this line as it is, then run `/ty-dolla-design` again here, without `/clear`." Nothing to understand, only copy. Put every other word before it: the design skill's line is the last line of the turn, with nothing after it.
- When `/ty-dolla-design` runs again after such a line: first compare `HEAD` and git state with `audit/before-<page>.txt`; a missing file, a moved `HEAD`, or any change outside `audit/` and the card's paths means stop. Never make a missing file from the current state. Then, if this conversation holds the skill's report for that line and it meets the card's "Result and end", write it down. If not, give the same line once more and add "asked again" to `next`; if it is missing a second time, stop. If the person and the skill exchanged a question in that turn, copy it to `audit/questions.md` as `answered`.

## Branch, git and `audit/`

- Work on one branch, `ty-dolla-design`, made from the default branch (`main` or `master`). Never commit to the default branch.
- `audit/` is never committed. Stage 0 creates `audit/.gitignore` containing the single line `*`, so git ignores `audit/` and that file. Do not edit files under `.git/` or the repository's own `.gitignore` for this. Never run `git add -f`, `git clean -x` or `-X`, or `git stash -a` / `--all`: they would commit or remove the records. Before any commit or merge, `git ls-files -- audit/` must be empty.
- Push and merge to the default branch only after an explicit "yes" to that exact action in bundle 3.
- The "Side effects" paths of the cards in `progress.md` (for example `.impeccable/critique/`) are left as they are: never commit them (stage only the files of the item; never `git add -A` or `git add .`), and in bundle 3 tell the person they are still there.
- Read-only stages (0, 1, 2, 4, 7): before the stage, the working tree must be clean apart from `audit/` and those paths. Save `HEAD` and the git state, with the command from "Cards". After the stage, compare both again; any new or changed path outside `audit/` and the card's "Side effects" paths, a line for a path under `audit/` that is not `!!` (ignored), or a moved `HEAD`, means stop and tell the person what changed. Limit: changes inside files that were already ignored before the stage are not seen.

## The three bundles

Questions for the person are collected into bundles. Do not ask one at a time. A bundle can repeat. One exception: the one-line judge question of stage 0.

| Bundle | When | What it asks for at once |
|---|---|---|
| 1 | Before anything is changed | The judge (skill or general model) + hook handling + every stage 2 decision |
| 2 | When every page is `checked` or `awaiting-answer` | Skill questions + standard change proposals + common fix list + page fix list |
| 3 | After all fixes | Final check, held items, then merge |

- Group each bundle by topic: color, type, spacing, shape, copy.
- Each bundle offers "all as recommended". It applies only to prefilled items. It never covers: must-ask items, standard change proposals, push, or merge.
- Something already approved is not asked again, unless its scope or the standard changed since. Then show only what changed.
- While waiting for bundle 2, read-only checking may continue. Source changes may not start.

## Questions from a design skill

- Pass the skill's question to the person word for word. Never answer it for the skill.
- During a stage, do not ask a skill's question with a question tool, and do not end the turn with it, even if the skill says to ask and wait: write it to `audit/questions.md`. (A turn where the person called the skill themself is theirs.) It reaches the person in the next bundle.
- A skill's closing offer to run its own commands ("run these one at a time or all at once") is not a question. Record the suggested commands in the findings' `original`; never run them.
- Add a plain-words explanation under the original.
- An answer to a skill question is not approval to fix anything.
- A page with an unanswered required question is `awaiting-answer`, not `checked`.

## Fixing (stages 5 and 6)

- Make each change fresh against the current branch. Do not stack patches made earlier.
- One approved item, one commit, with the item ID first in the message (`C03: ...`). Instruct the change narrowly, for example: "Decision D07: only the underline style of text links, to the approved value. Affected pages: news, team."
- Right after each commit, before the next item, compare the diff with the item's fields in the fix list: files, selectors, properties, values, pages.
- A changed CSS file acts on every page that loads it, not only the item's `pages`. On each such page, check what the changed lines did before this commit; a changed element on a page outside `pages` fails the comparison.
- Before holding for an effect outside `affects`, identify a page, an element on it, and the CSS rule that shows how this diff changes that element, each with its line.
- A CSS effect taken from `audit/`, a commit message or an earlier session is a claim to check. Before you repeat it in a bundle, a choice or a fix-list row, confirm in the current code that applying this item's fix would change that element: the element with its page and line, and the rule whose selector matches it, with its line. Never put an unconfirmed effect in a choice or a row. To the person, also when telling the history of an earlier hold or revert, say once that it was recorded earlier and could not be confirmed; do not state it as what happened.
- A changed shared value (a custom property, or a value several rules use) can change every element that uses it. If an element's own styling changes through that value and the item's `change`, `selectors` or `affects` does not name the element, the comparison fails, even if the change looks harmless; name that element in the hold reason. The value's name alone does not name an element, and neither does an ancestor selector.
- If the comparison fails, undo it with `git revert --no-edit <hash>` (history stays), set the item to `held` with the reason, and record both hashes.
- Also hold every item whose "affects" overlaps a held item's. If you cannot tell, stop.
- Continue with the other items. Held items go to the next bundle.

## Stop at once

Do not collect these into a bundle. Stop and tell the person:
- The site breaks (build fails, a page does not render), or data would be deleted.
- A design skill writes outside its card's "Side effects" paths, changes source during a read-only stage, or commits by itself.
- A design skill would write to an outside service (ticket, wiki, chat, issue) through a connected tool.
- Anything that is hard to undo.

## Evidence, not claims

- A stage is `done` only with evidence in `progress.md`: result file paths, the observed state, the number of open questions, commit hashes.
- Each time you change a fix-list row or a field in `progress.md`, print every row and field you changed from the file, in the same command or the next one, and check that each holds what you meant, commit hashes included. A status written on the way to `fixed` counts too. An edit that matched nothing changed nothing and says nothing. If a row is not what you meant, correct it before anything else, then correct `progress.md` from the row.
- Use only the status words that `reference/` defines for each field.
- Keep a skill's own scores and severity marks as written. Do not convert them to a common scale.
