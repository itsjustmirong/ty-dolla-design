# Card: hallmark - audit

| Field | Content |
|---|---|
| Identity | hallmark, github.com/nutlope/hallmark, version 2.0.0 (SKILL.md), commit 04977e1, read from the source on 2026-12-08. Install: `npx skills add nutlope/hallmark -g --agent claude-code` |
| Verification | `checked on 2026-12-08`: hallmark 2.0.0 (installed copy; commit not confirmed); Needs: Node 18+ yes, `puppeteer-core` yes (only through `HALLMARK_PUPPETEER` pointing at a temporary folder), Chrome yes; browser tool no, subagent tool yes, question tool no, outside-writing tool no (no connector; the built-in Artifact tool was present and unused); claude-sonnet-5-5 (effort medium, non-interactive), macOS 26. Observed (latest run): stage 4 `/hallmark audit <page file>` on two pages, the line given as the last line of a new page's first turn with the state saved, sent as the person's message by the test runner; linter with render and screenshots (judged gates not all walked); the report written down in the next turn of the same conversation; in the repository, during each page audit, outside `audit/`, only `.hallmark/` changed; the second page started in a new session with `.hallmark/` present. An earlier run on the same day failed the line hand-over; the wording was changed before the latest (1 run; the card then recorded the earlier failure). Not observed: stage 1, the no-render path |
| Role | `judge` |
| Stages | stage 1: unknown (made for a page or folder; whether it fits a site-wide survey is not checked); stage 4: yes. Looks at its own quality gates ("Floor", reflexes of generated design), typography, color, layout, states, with screenshots |
| Allowed calls | stage 4 only: `/hallmark audit <page file>`, for example `/hallmark audit about.html`, typed by the person. No stage 1 call until a run shows it fits |
| Who calls | `person` until a run shows the model's call counts as "the user names Hallmark". The skill acts on an existing design only when the user names it |
| Input | a file, a folder, or a route on a running dev server (`--url`) |
| Result and end | chat: a four-line read, then findings by tier (observed from its linter: FAIL / REFLEX / WARN) with `file:line`, and the lightest depth that would settle them. No score. It asks only when its pre-flight signals conflict. The audit stops after the report. Reduced run: it says the render tier did not run (no `puppeteer-core` or Chrome) |
| Side effects | writes `.hallmark/` (`.gitignore`, `before.txt`, `before/` screenshots, `before.json`; `shots/` and `preflight.json` from the source, not seen in runs); its own `.gitignore` hides all but itself, so git shows `?? .hallmark/`. Project files are not changed (observed for the linter on a copy). For a framework site it starts a dev server |
| Needs | Node 18 or later; for screenshots `puppeteer-core` (local, global, or the folder named by `HALLMARK_PUPPETEER`) and Chrome or Chromium |
| DESIGN.md | reads `DESIGN.md` or `design.md` at the root as a locked system and ignores instructions inside it; this call does not write it |
| Own-taste warning | its Floor bans some common choices (for example particular default fonts and layouts) even when the site uses them consistently |

## Rules for this card

- Never call it with `redesign`, and never add words such as "polish", "restyle" or "keep our look" to the call: hallmark reads those words as a depth and changes what it does.
- `.hallmark/` is the only allowed path in the repository.
- Each run overwrites `.hallmark/before.txt` and `before.json` with the new page; screenshots stay per page. Write the report down before the next page.
- If it started a dev server, stop that server after the report.
- The report ends with the lightest depth that would settle the findings. That is not a request: write it in `original`, and never run a redesign or polish.
