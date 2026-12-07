# Card: <skill name> - <call>

One card per call, not per skill: the same skill's audit and critique calls get separate cards.

| Field | Content |
|---|---|
| Identity | name, source, version or commit, path, date read |
| Verification | `ready-made` / `unverified` (filled from SKILL.md, not yet run) / `checked on <model, OS, version>`; which paths were observed: normal, exception, reduced |
| Stages | stage 1: yes / partial / no / unknown; stage 4: same. What it looks at (color, spacing, accessibility, ...) |
| Allowed calls | the exact call string, with arguments. Nothing else is used, and no free text is added |
| Who calls | `model` (the skill tool can call it) or `person` (`disable-model-invocation`, or it must be named by the person) |
| Input | unit (page, folder, screenshot, URL) and what must be given |
| Result and end | chat or file (path); when it asks questions; how you know it finished |
| Side effects | paths it writes, servers, hooks. These become the allowed paths in the git comparison |
| Needs | node, python, browser, subagents, network |
| DESIGN.md | reads it? must it be passed in? does it write or overwrite it? file name |
| Own-taste warning | one or two rules of its own it flags even when the site is consistent |

A card the model filled stays `unverified` until one page was run and the card matched what happened. Choosing the skill does not make it verified.
