# Fix lists and the question list

All three are Markdown tables, one row per item, columns in this order. Tools read the table rows.

## `audit/common.md` and the fix table in `audit/pages/<page>.md`

| Column | Content |
|---|---|
| id | `C01`, `C02` ... in `common.md`; `P-<page>-01` ... in page files |
| decision | the decision ID (`D07`) or DESIGN.md rule it enforces; `none` if it only fixes a real problem |
| finding | the finding IDs it comes from |
| files | files that may change |
| selectors | selectors or components that may change |
| change | property: current value -> approved value |
| pages | pages affected |
| affects | tokens, selectors and source rules it touches; used to hold entangled items |
| approved_in | the bundle and round that approved it (`2.1`; after "fix now" also the bundle 3 round, `2.1, 3.1`), or empty |
| status | `pending` / `approved` / `fixed` / `held` / `left-as-is` / `solved-in-common` / `looks-common` |
| commit | commit hash once fixed; for `held`, the commit and its revert |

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
| status | `open` / `answered` / `closed` |
