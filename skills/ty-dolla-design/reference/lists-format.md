# Fix lists, the question list, and other records

The lists below are Markdown tables, one row per item, columns in this order. Tools read the table rows.

## `audit/common.md` and the fix table in `audit/pages/<page>.md`

| Column | Content |
|---|---|
| id | `C01`, `C02` ... in `common.md`; `P-<page>-01` ... in page files |
| decision | the decision ID (`D07`) or DESIGN.md rule it enforces; `none` if it only fixes a real problem |
| finding | the finding IDs it comes from |
| files | files that may change |
| selectors | selectors or components that may change |
| change | property: current value -> approved value |
| kind | `type` / `color` / `layout` / `finishing` / `edge-case` / `naming` / `copy` / `none`; set when the row is written, before any fixing (`cards/impeccable-fix.md`) |
| visibility | `visible` / `not-visible` / `measure-failed` (`reference/rules.md`), with the values before and after, the ΔE and the largest move |
| pages | pages affected |
| affects | tokens, selectors and source rules it touches; used to hold entangled items |
| approved_in | the bundle and round that approved it (`2.1`; after "fix now" also the bundle 3 round, `2.1, 3.1`), or empty |
| status | `pending` / `approved` / `declined` / `no-answer` / `fixed` / `held` / `left-as-is` / `solved-in-common` / `looks-common` |
| commit | commit hash once fixed; for `held`, the commit and its revert, or `none (restored before commit)` |

`declined`: the person said no, or left it out of the not-visible list. `no-answer`: asked and not answered; never fixed.

## `audit/questions.md`

| Column | Content |
|---|---|
| id | `Q01`, `Q02` ... |
| from | skill name and call, or `ty-dolla-design` for an ask-back |
| page | page id or `site` |
| original | the question word for word |
| plain | a plain-words explanation |
| required | `yes` if the page cannot be `checked` without it |
| answer | the person's answer word for word, or empty |
| status | `open` / `answered` / `closed` / `no-answer` |

## `audit/targets.md`

The cells to look at (`reference/rules.md`, "Screens"). Stage 1 writes the first five columns; stage 4 fills the rest.

| Column | Content |
|---|---|
| cell | `<page> \| <width band> \| <state>`, for example `home \| <=720 \| menu open` |
| how | how to make the state: what to click, type or press |
| check | what shows the state is really there |
| roles | the roles on this cell to compare across pages in stage 7 (for example "primary button", "body link") |
| source | where the band or state came from: the media query or script, with its line |
| status | `pending` / `seen` / `unseen` |
| href | `location.href` that opened |
| width | `innerWidth` |
| actions | what was clicked, typed and pressed |
| state | the result of the check |
| observation | the picture path or the values that came back |
| reason | for `unseen`, why |

## `audit/fix-log.md`

One line per attempt at an item in stages 5 and 6.

| Column | Content |
|---|---|
| item | the fix-list ID |
| mode | `command` or `reference`; `reference (no command)` when the kind has no command |
| called or read | `command`: the exact Skill call; `reference`: the reference files read before the edit |
| hooks | each denial and problem note from `audit/hook-log.txt` for this item, or `none` |
| files | files changed |
| check | the result of steps 3 and 5 of "Fixing" in `reference/rules.md`: `fixed`, `part undone: <what>`, `restored`, `reverted`, `interrupted`, with the cells measured |

## `audit/sent/`

One file per message sent to the person, word for word, named by bundle and round: `bundle-1-1.md`, `bundle-1-1-ask-back.md`, `bundle-2-1.md`, `stage-0.md`.
