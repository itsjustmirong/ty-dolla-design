# Writing down what a design skill reported

Most design skills answer only in chat. Write their result into `audit/` in the same session, before `/clear`. If the skill also wrote a file, add its path.

One finding per row:

| Field | Content |
|---|---|
| id | `F-<stage>-<page>-<n>`, for example `F-4-home-03` |
| where | file and line, selector, or page and element |
| what | what was found, in plain words |
| evidence | the value or text seen in the code |
| kind | `observation` (a fact) or `recommendation` (a suggestion) |
| source | skill name and call, or `general model` |
| original | the skill's own wording, score or severity mark, unchanged |
| status | `open` / `fact-mismatch` / `conflict-excluded` / `standard-change-proposal` / `standard-unsettled` / `to-fix-list` / `no-action` |

## Checking facts

- Check every fact (value, place, count) against the code. If it does not match, keep the row, add "fact did not match: <what the code shows>", and set status `fact-mismatch`. It does not enter a fix list unless the corrected fact still supports it.
- `standard-unsettled` findings stay out of fix lists until the rule is decided.
- If a finding contradicts DESIGN.md, keep it and mark it `conflict-excluded`. Do not delete it.
- If a skill objects to the standard itself, mark it `standard-change-proposal`. It goes to bundle 2 and does not enter a fix list unless the person adopts it.
- If a skill flags a choice used consistently across the site, note "skill-specific note on a consistent choice" and show the frequency. The default decision is `keep`.
- A real problem on the same element (clipped text, low contrast) is a separate finding. Keeping a style does not approve the problem.
