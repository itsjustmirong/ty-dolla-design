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
| kind | `type` (typography) / `color` / `layout` / `finishing` / `edge-case` / `naming` (names and tokens) / `copy` / `accessibility` / `motion` / `none`; set in stage 4 when the row is written, before any fixing, from the "covers" column of the fix card's kind table (`fixing.card`) |
| visibility | `visible` / `not-visible` / `measure-failed` (`reference/rules.md`), with the values before and after, the ΔE and the largest move |
| pages | pages affected |
| affects | tokens, selectors and source rules it touches; used to hold entangled items |
| asked_in | every bundle round that asked it (`2.1`; after a resend `2.1, 2.2`), or empty if never sent |
| approved_in | the bundle and round that approved it (`2.1`; after "fix now" also the bundle 3 round, `2.1, 3.1`), or empty |
| status | `pending` / `approved` / `declined` / `no-answer` / `fixed` / `held` / `left-as-is` / `solved-in-common` / `looks-common` |
| commit | commit hash once fixed; for `held`, the commit and its revert, or `none (restored before commit)` |

`declined`: the person said no, or left it out of the not-visible list. `no-answer`: in a reply that did not cover it (`reference/rules.md`, "Answers and no answer"); never fixed. One finding can lead to several rows; each row has its own status.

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

One line per attempt at an item in stages 5 and 6, written when the attempt ends. The same words in both fix modes.

| Column | Content |
|---|---|
| item | the fix-list ID |
| attempt | `1` or `2` (an `interrupted` attempt counts) |
| kind | the row's kind |
| guidance | where the guidance came from: `judge: <skill>`, `borrowed: <skill>`, or `no guidance` (`reference/rules.md`, "Which guidance") |
| command available | `yes` if that fix card has a command for this kind, else `no` |
| mode | what was used: `command` or `reference` |
| scope | the scope line built from the row, the same in both modes: `only <selectors>; <property>: <current> -> <approved>; pages: <pages>` |
| called or read | `command`: the exact Skill call; `reference`: the reference files and sections read before the edit; `no guidance`: `none` |
| hooks | each denial and problem line from `audit/hook-log.txt` for this attempt (not `selftest` lines), or `none` |
| files | files changed, side-effect paths marked `(side)` |
| check | the result of steps 3 and 5 of "Fixing" in `reference/rules.md`: `fixed`, `part undone: <what>`, `restored`, `reverted`, `interrupted`, `held: <reason>` |
| measured | for each cell measured in step 5: `<cell>: <property> <value before> -> <value after>`; `not measured: <why>` if it was not |
| commit | the commit, and the revert if any, or `none` |

## `audit/sent/`

One file per message sent to the person, word for word, named by bundle and round, never overwritten: `bundle-1-1.md`, `bundle-1-1-ask-back.md`, `bundle-1-2.md` (the resend), `bundle-2-1.md`, `bundle-3-2.md`, `stage-0-1.md`, `stage-0-2.md`. The stage 0 question counts as resent once `stage-0-2.md` exists. Pictures sent with a message are listed at its end by path (`audit/shots/...`) and, if published, by link.
