# Card: design plugin - accessibility-review

| Field | Content |
|---|---|
| Identity | `design` plugin by Anthropic, version 1.2.0 (`plugin.json`), skill `design:accessibility-review`, read 2026-12-08 |
| Verification | `checked on 2026-12-08`: design plugin 1.2.0; browser tool no, subagent tool yes, question tool no, outside-writing tool no (no connector; the built-in Artifact tool was present and unused); claude-sonnet-5-5 (effort medium, non-interactive), macOS 26. Observed: stage 4 `<page file>` on one page, model call, judged from code; a file argument worked as input. Path with a project tracker connected not observed |
| Role | `helper` |
| Stages | stage 1: no (one design per run); stage 4: partial, accessibility only (WCAG 2.1 AA: contrast, keyboard, touch target size, screen reader). Given a file, keyboard order and screen reader output are judged from code, not tried |
| Allowed calls | stage 4: skill `design:accessibility-review`, arguments `<page file>`, for example `about.html` (person: `/accessibility-review about.html`) |
| Who calls | `model` |
| Input | one page file. The skill text names "Figma URL, URL, or description"; whether it reads a file argument as a file is to be observed |
| Result and end | chat only: summary with issue counts, findings by Perceivable / Operable / Understandable / Robust with severity 🔴 🟡 🟢, contrast table, keyboard order, screen reader notes, priority fixes. No questions. Finished when "Priority Fixes" is printed |
| Side effects | none in the repository. If a project tracker is connected it creates a ticket for each finding |
| Needs | nothing extra |
| DESIGN.md | not read, not written |
| Own-taste warning | it lists 44 by 44 px touch targets as AA, but that size is WCAG 2.1 AAA (2.5.5); record such a finding as a recommendation, not an AA failure |

## Rules for this card

- Before calling, check the connected tools. If a project tracker (Linear, Asana, Jira and the like) is connected, stop: this skill would file tickets.
- Contrast ratios it reports are facts to check against the code like any other value.
- Write "judged from code, not tried" in the `evidence` of keyboard and screen reader findings.
