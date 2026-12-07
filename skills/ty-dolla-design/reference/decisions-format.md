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
      "source": "observation",
      "prefill": "recommended",
      "must_ask": null,
      "choice": "unset",
      "different_text": "",
      "status": "prefilled"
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
- `must_ask`: `null`, or one of:
  - `not-knowable-from-site`: the site alone cannot tell (for example, which brand color is official).
  - `big-mood-change`: the change would shift the site's overall feel.
  Must-ask items left unanswered become `keep` ("leave as is").
  Prefilled items left unanswered take their prefill (`recommended` or `keep`). "All as recommended" also copies each prefilled item's `prefill` into `choice`.
- `choice`: `unset` | `recommended` | `keep` | `different`.
- `different_text`: the person's words for `different`, kept as written.
- `status`: `prefilled` | `must-ask` | `approved`.
- `keep` on an item whose current values differ means "not unified": DESIGN.md records the current values as allowed and does not pick one.

## Counting

Prefilled items are proposals, not questions. Only must-ask items count as questions. Ask-backs for unclear `different` items (stage 2) are counted separately.
