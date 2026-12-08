# Card: design plugin - design-critique

| Field | Content |
|---|---|
| Identity | `design` plugin by Anthropic, version 1.2.0 (`plugin.json`), skill `design:design-critique`, read 2026-12-08 |
| Verification | `checked on 2026-12-08`: design plugin 1.2.0; browser tool no, subagent tool yes, question tool no, outside-writing tool no (no connector; the built-in Artifact tool was present and unused); claude-sonnet-5-5 (effort medium, non-interactive), macOS 26. Observed: stage 4 `<page file>` on two pages, model call, judged from code. Path with Figma or a feedback tool connected not observed |
| Role | `helper` |
| Stages | stage 1: no (one design per run); stage 4: partial. Looks at first impression, usability, visual hierarchy, consistency, accessibility. It is made for Figma links and screenshots; given a page file it judges the code, not the rendered page, so layout and color as seen stay unchecked |
| Allowed calls | stage 4: skill `design:design-critique`, arguments `<page file>`, for example `about.html` (person: `/design-critique about.html`) |
| Who calls | `model` |
| Input | one page file (the skill reads the first argument as a file) |
| Result and end | chat only, in a fixed template: overall impression, usability table, hierarchy, consistency table, accessibility, what works well, priority recommendations. Severity marks 🔴 🟡 🟢, no score. It asks for a design only if none was given. Finished when "Priority Recommendations" is printed |
| Side effects | none in the repository. If a design tool (Figma) or user-feedback tool is connected it reads from it |
| Needs | nothing extra |
| DESIGN.md | not read, not written. Pass nothing else; compare its findings with DESIGN.md yourself |
| Own-taste warning | general usability advice (add a call to action, shorten copy) can come up even when the page follows DESIGN.md |

## Rules for this card

- Write "judged from code, not rendered" in each finding's `evidence` where the finding depends on how the page looks.
- It was not told who the page is for or what stage it is in. Findings that rest on a guess about the audience or purpose are marked so in `evidence`.
- If it answers "please share your design" instead of a critique, the call is not done.
