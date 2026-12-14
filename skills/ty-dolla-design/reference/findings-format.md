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
| basis | what makes a recommendation checkable: `standard`, `broken`, `design-md`, or `none` ("Facts and taste" below); `-` for an observation; empty only while the row is `open` |
| source | skill name and call, or `general model` |
| original | the skill's own wording, score or severity mark, unchanged |
| status | `open` / `fact-mismatch` / `conflict-excluded` / `standard-change-proposal` / `standard-unsettled` / `taste-question` / `to-decision` / `to-fix-list` / `no-action` |

## Checking facts

- Check every fact (value, place, count) against the code. If it does not match, keep the row, add "fact did not match: <what the code shows>", and set status `fact-mismatch`. It does not enter a fix list unless the corrected fact still supports it.
- `standard-unsettled` findings stay out of fix lists until the rule is decided.
- If a finding contradicts DESIGN.md, keep it and mark it `conflict-excluded`. Do not delete it.
- If a skill objects to the standard itself, mark it `standard-change-proposal`. It goes to bundle 2 and does not enter a fix list unless the person adopts it.
- If a skill flags a choice used consistently across the site, note "skill-specific note on a consistent choice" and show the frequency. The default decision is `keep`.
- A real problem on the same element (clipped text, low contrast) is a separate finding. Keeping a style does not approve the problem.

## Facts and taste

Set `basis` on every recommendation, after its facts are checked. A recommendation whose criterion cannot be measured at all ("too many sections", "cut the label") is `none` at once; it does not wait for its observation rows:

- `standard`: a published number the finding names (text contrast 4.5:1, target size 24px), measured on the cell it was seen on and failing there. A suspected failure not yet measured stays `open` until it is measured; it is never `none`. Measured and passing, it keeps basis `standard` and is `fact-mismatch`.
- `broken`: behavior seen broken on a cell: clipped or overlapping text, overflow, a control that does not open or close, a missing focus mark.
- `design-md`: it breaks DESIGN.md or an approved decision (before stage 3: a decision a person wrote in the repository).
- `none`: nothing above. Words such as "AI pattern", "noise", "generic", "bland", "too many", "make it bolder" are judgments, not criteria.

A design skill's own severity, tier, score, rule number or ban list (`FAIL`, `REFLEX`, `P0`, "gate 54", "banned pattern") is never a basis: it says how much that skill dislikes something, not that a criterion above is met. Example: `FAIL 54 index.html:37 eyebrow "..." before <h1> | fix: Cut it; the heading already says this` is two rows: an observation (a label above the heading repeats it, `index.html:37`) and a recommendation "cut it" with basis `none`.

One finding can hold both. "Eight font sizes, too many" is two rows: the count is an observation, "too many" is a recommendation with basis `none`, unless DESIGN.md or a decision gives the limit. "Hierarchy unclear" is a `none` recommendation; its observation row names which styles coincide.

A recommendation with basis `none` is a taste finding. The skill never fixes it on its own judgment or on the design skill's:

- Stage 1: it becomes a decision with `taste` (`reference/decisions-format.md`), status `to-decision`.
- Stage 4 and stage 7: status `taste-question`; bundle 2 asks it (`steps/4-check.md`). Any answer to it, keep or change, becomes a decision (`reference/decisions-format.md`), and the finding is set `to-decision`.
- An element DESIGN.md already records as kept (stage 3, "Kept on purpose") is `conflict-excluded` when flagged again, at any stage, not asked again, unless the scope or the standard changed.
- The element's role in the question is what was seen on a cell: where it sits, what it aligns with, whether it is the only accent in its section, what moves when it is hidden (measured). In stage 1, before cells are seen, write what the code shows (where it is used, how often, its spacing) and mark it "from code, not yet seen on a cell". With nothing seen, write "role unclear". Never write what anyone intended, except what the person said.
- One question per kind of element: the same flag on several places (every section label) is one item listing where.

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
| `taste-question` | not in any saved bundle 2: `not-asked-yet`; in a saved bundle 2 but not answered: "asked, still open", or `held (asked, no answer)` once the person says to end as is. An answered one is `to-decision` |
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
