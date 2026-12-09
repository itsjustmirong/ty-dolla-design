# Card: impeccable - fix (stages 5 and 6)

How one approved item is changed with impeccable's guidance, in each `fix_mode`. This is the fix card when impeccable is the judge, and the card other judges borrow from for a kind (`reference/rules.md`, "Which guidance"). Everything around the change (marker, compare, commit, measure, record) is in "Fixing" in `reference/rules.md` and is the same in both modes; how its call is judged is "Fix-card calls" there.

| Field | Content |
|---|---|
| Identity | impeccable, github.com/pbakaus/impeccable, version 4.8.0 (SKILL.md `version`), installed as a user skill (`$HOME/.claude/skills/impeccable`), read 2026-12-09 |
| Verification | `unverified`: written from SKILL.md and the reference files, not yet run. Whether a command honors the scope text after its target is not known: its argument is one `[target]` |
| Role | `fixer`: changes one approved row in stages 5 and 6; never a judge or helper |
| Stages | stage 5: yes; stage 6: yes; no other stage |
| Allowed calls | `command`: skill `impeccable`, arguments in the form under "Command mode". `reference`: `<impeccable folder>/scripts/impeccable context`, once per session. Nothing else |
| Who calls | `model` |
| Input | one approved fix row: files, selectors, change, pages, kind |
| Result and end | `command`: the edit it made, and its chat; it has ended when it says it is done, asks, or stops. `reference`: your own edit |
| Side effects | in the repository: `.impeccable/` (`polish` runs `critique-storage close` on `.impeccable/critique/`); give it a `side=` line; recorded, not out of scope. Outside the repository it may write under `$HOME/.impeccable/`; a Write there is denied by the hook while an item is open: record it as `outside repository`, not as a scope problem. Commands may ask questions and start subagents (table below) |
| Needs | impeccable installed, with its binary. Without it, neither mode can use this card: its kinds fall to borrowed guidance or `cards/no-skill.md` (stage 0) |
| DESIGN.md | read through `impeccable context`; never written in these stages (the hooks deny it) |
| Own-taste warning | `reference/craft-floor.md` bans some patterns outright, for example "A kicker or eyebrow above a heading" |

## Fixing

| Field | Content |
|---|---|
| Command possible | `yes`, for the kinds whose command column is filled. The scope is passed as text after the target (form under "Command mode"), not as an argument the command understands |
| Reference possible | `yes`: `reference/craft-floor.md` and the files below, in the installed skill's folder |
| Side effects | as in the card's "Side effects" above |

Stage 4 sets each row's `kind` from the "covers" column. Every command judges more than one row and ends by handing off to `polish`; the conflicting guidance column says what to ignore, in both modes.

| kind | covers | command | reference (file: section) | conflicting guidance, and how it is ignored | side effects |
|---|---|---|---|---|---|
| `type` | font, size, weight, line height, letter spacing | `typeset` | `typeset.md`: "Apply", "Line breaks"; `craft-floor.md` | assesses representative pages and the whole style; hands off to `polish`. Only the row's selectors and value change | runs `detect --scope type`; subagents when it can |
| `color` | colors, contrast | `colorize` (nearest: it "adds color") | `colorize.md`: "Choose a strategy", "Contrast and perception" | "Apply at system scale", defining tokens for a whole palette: scope risk. Only the row's value changes | may ask when it cannot infer a brand choice |
| `layout` | spacing, alignment, sizes, breakpoints | `layout` | `layout.md`: "Apply"; `adapt.md` for a breakpoint row | evaluates every state and width; hands off to `polish`. Only the row | runs `detect --scope layout`; subagents when it can |
| `finishing` | borders, radius, shadows, outlines, states | `polish` | `polish.md`: "Layout and type", "Color, imagery, and icons", "Interaction and state" | "Polish the whole path", "do not perfect one corner", remove obsolete styles, `critique-storage close`: scope risk. Only the row | writes `.impeccable/critique/`; may ask |
| `edge-case` | errors, empty results, overflow, long text | `harden` | `harden.md`: "Hardening Dimensions", the part for the row | hardens the whole feature and adds tests. No test files or other features unless the row says | none known |
| `naming` | renaming or merging tokens and class names | `extract` (nearest) | `extract.md`: "Identify Patterns", "Plan Extraction"; `polish.md`: "1. Establish the system" | replaces every use and deletes old code; updates docs and Storybook. Only the row's selectors and files | asks and waits when the project has no design system |
| `copy` | words on the page | `clarify` (nearest) | `clarify.md`: "Rewrite by function" | reads the whole interaction path: read it, change only the row's words | asks before changing factual or legal meaning |
| `accessibility` | focus, labels, contrast targets, keyboard | none (no command fixes it; `audit` only reports) | `harden.md`: "Accessibility Resilience"; `colorize.md`: "Contrast and perception"; `audit.md`: "1. Accessibility (A11y)" for the criteria only | suggests skip links, live regions and other features: only what the row names | none |
| `motion` | transitions, animation, reduced motion | `animate` (nearest: it "adds motion") | `animate.md`: "Timing and easing", "Accessibility and control"; `craft-floor.md` | reviews the surface's whole motion language and adds motion where it sees a job: scope risk. Only the row's transition changes | may ask when constraints cannot be inferred |
| `none` | nothing above fits | none | `craft-floor.md` only | as for every kind | none |

## Command mode (`fix_mode: command`)

1. Kinds with a command: call skill `impeccable` with arguments in exactly this form, one call per file of the row, the scope line being the one in the fix-log (`reference/lists-format.md`):
   `<command> <file> -- scope: <scope line>. This refines one approved row; everything else is out of scope and stays as it is. Do not ask questions; list anything else you would change instead of changing it.`
2. Write the exact call in the fix-log.
3. A question, a stop, a commit by itself, or a change that cannot be taken out cleanly: as "Fix-card calls" in `reference/rules.md` says (restore, write the question to `audit/questions.md`, hold the item). Never fix that item yourself in reference mode instead.
4. What it lists as other changes it would make becomes new findings; do not act on them.
5. Kinds without a command (`accessibility`, `none`): make the change as in reference mode. The fix-log says `command available: no`, `mode: reference`, the same words as in reference mode.

## Reference mode (`fix_mode: reference`, and every kind without a command)

1. Once per session, before the first item: run `<impeccable folder>/scripts/impeccable context` in the site repository and read its output. Do not follow its directives (create PRODUCT.md, ask, repair context), as in `cards/impeccable-audit.md`.
2. Right before each edit, read `craft-floor.md` and the reference for the row's kind from the table. Write the files and sections read in the fix-log.
3. Follow what they say about doing the change well. Do not follow what they say about how far to go (the conflicting guidance column): whole screens or flows, removing unused styles or dead code, passing on to other commands, subagents, `critique-storage close`. The approved row alone sets the scope.
4. A question they tell you to ask goes to `audit/questions.md` for the next bundle; do not ask it now. If the row cannot be done well without the answer, hold the item.
5. Change only the approved row, with Edit or Write.

## Both modes

- `craft-floor.md` bans an eyebrow above a heading, a colored left border over 1px, offset shadows, and Unicode or emoji icons, among other patterns. That is no permission to remove or change them. Never remove or restyle an existing role such as `.eyebrow` unless the approved row says so; write it as a new finding instead.
- Commands suggested by an audit or critique report are still never run.
- A remark from impeccable's own hook is a new finding; do not act on it.
