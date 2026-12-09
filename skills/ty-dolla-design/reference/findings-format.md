# Writing down what a design skill reported

Most design skills answer only in chat. Write their result into `audit/` in the same session, before `/clear`. If the skill also wrote a file, add its path.

One finding per row:

| Field | Content |
|---|---|
| id | `F-<stage>-<page>-<n>`, for example `F-4-home-03` |
| where | file and line, selector, or page and element |
| cell | the cell it was seen on (`audit/targets.md`), or `code` if it was found only in the code |
| what | what was found, in plain words |
| evidence | the value or text seen in the code |
| kind | `observation` (a fact) or `recommendation` (a suggestion) |
| source | skill name and call, or `general model` |
| original | the skill's own wording, score or severity mark, unchanged |
| status | `open` / `fact-mismatch` / `conflict-excluded` / `standard-change-proposal` / `standard-unsettled` / `to-decision` / `to-fix-list` / `no-action` |

## Checking facts

- Check every fact (value, place, count) against the code. If it does not match, keep the row, add "fact did not match: <what the code shows>", and set status `fact-mismatch`. It does not enter a fix list unless the corrected fact still supports it.
- `standard-unsettled` findings stay out of fix lists until the rule is decided.
- If a finding contradicts DESIGN.md, keep it and mark it `conflict-excluded`. Do not delete it.
- If a skill objects to the standard itself, mark it `standard-change-proposal`. It goes to bundle 2 and does not enter a fix list unless the person adopts it.
- If a skill flags a choice used consistently across the site, note "skill-specific note on a consistent choice" and show the frequency. The default decision is `keep`.
- A real problem on the same element (clipped text, low contrast) is a separate finding. Keeping a style does not approve the problem.

## End states

At the end every finding has one of four end states: `fixed`, `decided-not-to`, `held`, `not-asked-yet`. The final report shows each finding ID with its end state; `held` adds its reason, and `held (asked, no answer)` is shown apart from other holds. Items still `no-answer` before the person said to end as is are shown as "asked, still open", not as an end state (`reference/rules.md`, "Answers and no answer").

| Finding status | End state |
|---|---|
| `open` | `not-asked-yet` |
| `fact-mismatch` | `decided-not-to` (the fact did not match) |
| `conflict-excluded` | `decided-not-to` (contradicts the approved DESIGN.md) |
| `no-action` | `decided-not-to`, with its reason |
| `standard-change-proposal` | not sent yet: `not-asked-yet`; rejected: `decided-not-to`; `no-answer`: "asked, still open", or `held (asked, no answer)` once the person says to end as is; adopted: by its fix row |
| `standard-unsettled` | `held` until the rule is decided; then as the rule's decision |
| `to-decision` | by its decision, below |
| `to-fix-list` | by its fix rows, below |

| Fix row status | End state |
|---|---|
| `fixed` | `fixed` |
| `held` | `held` |
| `no-answer` | "asked, still open"; `held (asked, no answer)` once the person says to end as is |
| `declined`, `left-as-is` | `decided-not-to` |
| `solved-in-common` | the end state of the common row that solved it |
| `looks-common` | the end state of its row in `common.md`; `not-asked-yet` if it was never sent |
| `pending` | `not-asked-yet` |
| `approved` (not fixed by the end) | `held`, reason "approved, not fixed"; say so in the report |

A finding that led to a decision (`decisions.json`, `findings`) is set `to-decision` in stage 2. It ends as follows:

| Decision `choice` | End state |
|---|---|
| `keep` | `decided-not-to` |
| `no-answer` | `held (asked, no answer)` once the person says to end as is; until then "asked, still open" |
| `recommended` or `different`, with fix rows | by its fix rows |
| `recommended` or `different`, no fix row | `fixed`, reason "already as decided, nothing to change", only if stage 7 measured the decided value on every cell of the rule; otherwise `held`, reason "decided, no fix row made" |

A finding with several fix rows first reads each `solved-in-common` or `looks-common` row as the end state of its common row, then takes the first that applies, in this order: any row `held` (or `approved` and not fixed) gives `held`; else any row `no-answer` gives "asked, still open" (`held (asked, no answer)` once the person says to end as is); else any row `pending` or never sent gives `not-asked-yet`; else any row `fixed` gives `fixed`; else `decided-not-to`. The report lists each row's end state under the finding.
