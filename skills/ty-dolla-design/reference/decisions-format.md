# Decision list: `audit/decisions.json`

Stage 2 writes it. It is the source of truth: DESIGN.md is made from it, not the other way round.

```json
{
  "format": 1,
  "items": [
    {
      "id": "D01",
      "topic": "type",
      "title": "Heading letter spacing",
      "current": "0.02em on 3 pages, none on 9 pages",
      "frequency": {"0.02em": 3, "none": 9},
      "proposal": "No letter spacing on headings",
      "evidence": ["styles/news.css:8", "styles/team.css:21"],
      "findings": ["F-1-site-04"],
      "source": "observation",
      "prefill": "recommended",
      "must_ask": null,
      "taste": null,
      "choice": "unset",
      "different_text": "",
      "status": "prefilled",
      "asked_in": ["1.1"]
    }
  ]
}
```

## Fields

- `source`: `judge-skill` | `general-model` | `observation` | `person`.
- `topic`: `color` | `type` | `spacing` | `shape` | `copy`.
- `prefill`:
  - `recommended`: only when the evidence points one way (an approved standard is broken, or the same use has two values). Before stage 3, an "approved standard" means only a decision a person wrote down in the repository (for example in README); a value outside the token scale is not a broken standard by itself. Write the evidence location.
  - `keep`: when the current value is used consistently across the site, even if a skill objects or it is outside the token scale. Show the frequency.
  - `none`: for must-ask items.
  - A taste item (`taste` set) is prefilled `keep`, never `recommended`, so "all as recommended" changes nothing for it; it changes only when the person names it. If it is also `big-mood-change`, it is must-ask as usual: prefill `none`, and only the person's words decide it.
- `taste`: `null`, or for a taste finding (`reference/findings-format.md`, "Facts and taste"):
  `{"flagged": "<the design skill's words, unchanged>", "where": ["<every place, by cell or selector>"], "role": "<what was seen on a cell, or 'role unclear'>", "role_evidence": ["<cell id and measurement>"], "options": ["<at most three, the model's proposals>"]}`.
  The options always include "keep as is" and, where the flag asks for it, "remove". An option that removes something says what fills its place (spacing, alignment), measured where it can be.
  `proposal` for a taste item is "keep as is". The person picks an option with `D04 option 2`; that sets `choice: different` and copies the option into `different_text`.
- `must_ask`: `null`, or one of:
  - `not-knowable-from-site`: the site alone cannot tell (for example, which brand color is official).
  - `big-mood-change`: the change would shift the site's overall feel.
  "All as recommended" copies each prefilled item's `prefill` into `choice`. An item a reply does not cover takes no default: its `choice` is `no-answer` (`reference/rules.md`, "Answers and no answer"). A message with no answer at all changes no `choice`.
- `findings`: the finding IDs this decision comes from; `[]` for one made from observation only.
- `choice`: `unset` | `recommended` | `keep` | `different` | `no-answer`. A `no-answer` decision makes no rule in DESIGN.md and no fix.
- `different_text`: the person's words for `different`, kept as written.
- `reason`: the person's reason for a `keep` or `different`, word for word, if they gave one; otherwise empty.
- `status`: `prefilled` | `must-ask` | `approved`.
- `asked_in`: every round that asked it (`"1.1"`, then `"1.2"` for the resend). A decision made from a taste question answered in bundle 2 has that round (`"2.1"`), `source: person`, `findings` with its `F-` IDs, and `taste` copied from the question.
- `keep` on an item whose current values differ means "not unified": DESIGN.md records the current values as allowed and does not pick one.

## Counting

Prefilled items are proposals, not questions. Only must-ask items count as questions. Ask-backs for unclear `different` items (stage 2) are counted separately.
