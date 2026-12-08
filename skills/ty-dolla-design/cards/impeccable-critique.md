# Card: impeccable - critique

| Field | Content |
|---|---|
| Identity | impeccable, github.com/pbakaus/impeccable, version 4.8.0 (SKILL.md `version`), installed as a user skill (`$HOME/.claude/skills/impeccable`), read 2026-12-08 |
| Verification | `unverified`. Run on 2026-12-08, not passed only on questions (below): impeccable 4.8.0; Needs: subagent tool yes, own binary yes; browser tool no, subagent tool yes, question tool no, outside-writing tool no (no connector; the built-in Artifact tool was present and unused); claude-sonnet-5-5 (effort medium, non-interactive), macOS 26; the design-review subagent ran on opus. Observed: stage 4 `critique <page file>` on two pages, model call, normal path (two subagents, design review and detector, each with a result), `.impeccable/critique/<date>__<page>.md` written and the next page went on. Questions: not asked (no question tool); three per page written to `questions.md` with options; first page: the report's "Questions to Consider" reworded, so not word for word (failed); second page: written straight from the subagent's questions, no separate original to compare. Browser path, live-server and DEGRADED path not observed |
| Role | `helper` |
| Stages | stage 1: no (not used site-wide here, by design); stage 4: yes. Looks at usability (Nielsen's 10 heuristics), hierarchy, and whether the design looks generic |
| Allowed calls | stage 4: skill `impeccable`, arguments `critique <page file>`, for example `critique about.html` (person: `/impeccable critique about.html`) |
| Who calls | `model` |
| Input | one page file. With a browser tool it also opens the served page |
| Result and end | chat, plus an archive file under `.impeccable/critique/`. Score: 4 points per heuristic that applies (40, or less when some are n/a), and P0-P3 issues. With 3 or more priority issues it must end with 2 to 4 targeted questions, each with 2 or 3 options; with fewer it may print `Questions skipped: <reason>` instead. Without one of the two the run is not finished. Normal run: two subagents ran, one design review and one detector run, each with a result. Reduced run: the first line is `⚠️ DEGRADED: single-context (<reason>)`. Neither: the run failed. Either way the detector must have been tried, with its result or why it failed |
| Side effects | writes `.impeccable/critique/` in the repository, and a temporary body file it should put outside the repository. Runs two subagents. If a browser tool is present it opens new tabs and may start `impeccable live-server --background`; it must end it with `live-server stop --keep-inject`, never a bare `stop`, which edits the page's entry HTML |
| Needs | a subagent tool (else reduced); its own binary; a browser tool is optional |
| DESIGN.md | read through `impeccable context`; not written |
| Own-taste warning | it judges "AI slop" and generic looks, so it may flag a consistent, plain choice as a problem; persona checks can ask for features the site never had |

## Rules for this card

- The skill tells you to ask its questions with a question tool and wait. Do not: copy each question and its options word for word into `audit/questions.md` (`required: no`, since the questions choose what to improve next) and go on. Its questions never approve a fix.
- In bundle 2, put these questions last, as one optional group. Unanswered, they become `no-answer`.
- `.impeccable/critique/` is the only allowed path in the repository. Leave the archive file in place; note its path in the page file. If the skill cannot make a storage name, it goes on without the archive file; that is not an error.
- After the run, check that no `live-server` process it started is still running; if one is, stop it with `live-server stop --keep-inject`.
- Never run `polish` or any other command the report suggests.
