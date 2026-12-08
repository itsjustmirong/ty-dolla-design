# Card: design plugin - design-system audit

| Field | Content |
|---|---|
| Identity | `design` plugin by Anthropic, version 1.2.0 (`plugin.json`), skill `design:design-system`, read 2026-12-08 |
| Verification | `checked on 2026-12-08`: design plugin 1.2.0; browser tool no, subagent tool yes, question tool no, outside-writing tool no (no connector; the built-in Artifact tool was present and unused); claude-sonnet-5-5 (effort medium, non-interactive), macOS 26. Observed: stage 1 `audit .`, model call, judged from code. Path with a wiki or design tool connected not observed |
| Role | `helper` |
| Stages | stage 1: partial; stage 4: no (system-wide only). Looks at naming, token coverage (hard-coded colors, spacing, type), and component states and variants. It assumes a design system exists, so on a site without one most findings say "no tokens" |
| Allowed calls | stage 1: skill `design:design-system`, arguments `audit .` (person: `/design-system audit .`) |
| Who calls | `model` |
| Input | the repository root. The skill does not say what to read; the model reads the CSS and HTML |
| Result and end | chat only: a summary with a score out of 100, then tables for naming, token coverage, component completeness, and priority actions. No questions. Finished when "Priority Actions" is printed |
| Side effects | none in the repository. If a knowledge-base tool (wiki) is connected it publishes documentation there; if a design tool is connected it reads from it |
| Needs | nothing extra |
| DESIGN.md | not read, not written |
| Own-taste warning | it treats every hard-coded value as a gap, even values that are the same on every page; its component score expects documented states for every component |

## Rules for this card

- Before calling, look at the tools you can call in this session. If one can publish to a knowledge base (wiki), stop: this skill may publish documentation there.
- On a site without a design system most of its findings repeat "no tokens"; say so when listing it as a possible helper.
- Its "Priority Actions" are recommendations. Do not act on them.
