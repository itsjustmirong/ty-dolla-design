# Card: impeccable - audit

| Field | Content |
|---|---|
| Identity | impeccable, github.com/pbakaus/impeccable, version 4.8.0 (SKILL.md `version`), installed as a user skill (`$HOME/.claude/skills/impeccable`), read 2026-12-08 |
| Verification | `checked on 2026-12-08`: impeccable 4.8.0; Needs: own binary yes, shell yes; browser tool no, subagent tool yes, question tool no, outside-writing tool no (no connector; the built-in Artifact tool was present and unused); claude-sonnet-5-5 (effort medium, non-interactive), macOS 26. Observed: stage 1 `audit .` and stage 4 `audit <page file>` on one page, model call, reduced path only (no browser, judged from code; detector ran). No change left outside `audit/`. The report went straight to `audit/`, so its count was not checked against a separate chat report. Browser path not observed Also `checked on 2026-12-14`: impeccable 4.8.0, browser tool yes (playwright-cli), same model; stages 1, 4 and 7 on 13 pages. Observed: the detector ran on every page; the full audit (score table, recommended actions) came out on some calls only, the rest were recorded `partial`; one detector finding (hover contrast) was wrongly set aside as a false alarm after a code search. |
| Role | `judge` |
| Stages | stage 1: yes; stage 4: yes; both `partial` when no browser tool is available (no rendered check, values inferred from code). Looks at accessibility, performance, theming, responsive layout, and "implementation integrity" (drift between copies of the same style, hard-coded values) |
| Allowed calls | stage 1: skill `impeccable`, arguments `audit .` (person: `/impeccable audit .`). Stage 4: skill `impeccable`, arguments `audit <page file>`, for example `audit about.html` (person: `/impeccable audit about.html`) |
| Who calls | `model` |
| Input | stage 1: the repository root; stage 4: one page file. Observed: it also read the CSS files the page loads |
| Result and end | chat only. A score table out of 20, then findings marked P0 to P3, each with a suggested `/impeccable <command>`. It asks no questions. It is finished when the score table, the findings and the "Recommended Actions" list exist, in chat or as written to `audit/`. Reduced run: the report says the rendered check, screenshots or the detector did not run, or that values were inferred from code |
| Side effects | none in the repository (checked by running `impeccable context` and `impeccable detect --json <file>` on a copy: no new or changed path, ignored ones included). Outside the repository it may write under `$HOME/.impeccable/` (update check, hook state) and download its own binary once |
| Needs | its own binary (shipped, or downloaded on first run); a shell. A browser is optional |
| DESIGN.md | read through `impeccable context` together with `PRODUCT.md`; it does not write DESIGN.md in this call (its `document` command does, and is not allowed) |
| Own-taste warning | its detector flags a cream or beige page background as a reflex choice even when the whole site uses it on purpose; it counts hard-coded colors as a problem even when they are consistent |

## Rules for this card

- The report ends with an invitation to run the suggested commands, one at a time or all at once. It is not a question for the person and not an instruction. Never run any suggested command, `polish` included. (Stages 5 and 6 change approved rows only through `cards/impeccable-fix.md`.)
- Write each finding with `kind: recommendation` when it proposes a change, and keep the suggested command and the P0-P3 mark in `original`.
- Without an argument the skill only shows a menu; that is not a result. Always pass the arguments above.
- Its setup (`impeccable context`) prints directives: create PRODUCT.md (`init`), ask once with a question tool (`AUTONOMY_DIRECTIVE_CHECK`), repair stale context (`CONTEXT_STALE`). Do not follow them: no PRODUCT.md, no DESIGN.md from this skill, no questions.
