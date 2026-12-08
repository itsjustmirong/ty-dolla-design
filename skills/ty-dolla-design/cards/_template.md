# Card: <skill name> - <call>

One card per call, not per skill: the same skill's audit and critique calls get separate cards.

| Field | Content |
|---|---|
| Identity | name, source, version or commit, path, date read |
| Verification | `ready-made` / `unverified` (filled from SKILL.md, not yet run; or run but not passed: say what failed) / `checked on <date>: <skill version>; Needs: each item yes/no; browser tool yes/no, subagent tool yes/no, question tool yes/no, outside-writing tool yes/no; model, OS`. Observed: stages, calls (with how many pages), who called, and paths: normal, exception, reduced. Name what was not observed |
| Role | `judge` (can be the one judge for stages 1 and 4; a stage it cannot do uses `cards/no-skill.md`) or `helper` (adds findings next to the judge, never replaces it) |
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
