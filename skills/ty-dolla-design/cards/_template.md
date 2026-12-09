# Card: <skill name> - <call>

One card per call, not per skill: the same skill's audit and critique calls get separate cards.

| Field | Content |
|---|---|
| Identity | name, source, version or commit, path, date read |
| Verification | `ready-made` / `unverified` (filled from SKILL.md, not yet run; or run but not passed: say what failed) / `checked on <date>: <skill version>; Needs: each item yes/no; browser tool yes/no, subagent tool yes/no, question tool yes/no, outside-writing tool yes/no; model, OS`. Observed: stages, calls (with how many pages), who called, and paths: normal, exception, reduced. Name what was not observed |
| Role | `judge` (can be the one judge for stages 1 and 4; a stage it cannot do uses `cards/no-skill.md`), `helper` (adds findings next to the judge, never replaces it), or `fixer` (a fix card: changes one approved row in stages 5 and 6) |
| Stages | stage 1: yes / partial / no / unknown; stage 4: same. What it looks at (color, spacing, accessibility, ...) |
| Allowed calls | the exact call string, with arguments. Nothing else is used, and no free text is added |
| Who calls | `model` (the skill tool can call it) or `person` (`disable-model-invocation`, or it must be named by the person) |
| Input | unit (page, folder, screenshot, URL) and what must be given |
| Result and end | chat or file (path); when it asks questions; how you know it finished; the signs of a reduced run |
| Side effects | paths it writes, servers, hooks. These become the allowed paths in the git comparison |
| Needs | node, python, browser, subagents, network |
| DESIGN.md | reads it? must it be passed in? does it write or overwrite it? file name |
| Own-taste warning | one or two rules of its own it flags even when the site is consistent |

A card the model filled stays `unverified` until one page was run and the card matched what happened. Choosing the skill does not make it verified.

## Fixing (fix cards only)

A fix card (`<skill>-fix.md`, Role `fixer`) says how stages 5 and 6 can use this skill's guidance to change one approved row. Add it only after reading the skill's files; until one page was fixed with it, its Verification is `unverified`.

| Field | Content |
|---|---|
| Command possible | `yes`: which commands fix one item, and how the scope is passed (the fixed call form); `no`: `fix_mode: command` falls back to reference mode for this skill |
| Reference possible | `yes`: the files to read; `no`: kinds fall to borrowed guidance or `cards/no-skill.md`. A kind with a command but no reference counts as no guidance (`reference/rules.md`, "Which guidance") |
| Side effects | paths the commands or the reading write (these become the marker's `side=` lines), questions they ask, subagents they start |

One row per kind of "Kinds" in `reference/lists-format.md`, in that order; what each kind covers is defined there, not here. A kind with no guidance says `none` in both columns. In the command column, write `(nearest)` after a command that was not made for that kind. How reference mode is used is in `reference/rules.md`, "Which guidance"; write here only what is particular to this skill.

| kind | command | reference (file: section) | conflicting guidance, and how it is ignored | side effects |
|---|---|---|---|---|
| `type` | | | | |
| `color` | | | | |
| `layout` | | | | |
| `finishing` | | | | |
| `edge-case` | | | | |
| `naming` | | | | |
| `copy` | | | | |
| `accessibility` | | | | |
| `motion` | | | | |
| `none` | | | | |
