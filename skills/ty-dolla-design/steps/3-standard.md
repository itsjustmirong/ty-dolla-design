# Stage 3: Standard

## Input
- `audit/decisions.json` (the source of truth).

## Do
1. Write `DESIGN.md` at the repository root from the decisions. A decision with `choice: no-answer` makes no rule and is left out; it is not asked again here.
   - If the project already has a design document format, follow it.
   - Otherwise use the smallest form: for each rule, the rule, where it applies, and exceptions.
   - An existing DESIGN.md is a draft. Keep only what the decisions support.
   - Each `keep` decision with `taste` goes in a section "Kept on purpose": the element and where, what was flagged (the skill's words), and the person's reason if they gave one (otherwise "kept by 'all as recommended'"). A later flag of the same element is `conflict-excluded` (`reference/findings-format.md`, "Facts and taste").
2. Add one line to the project's CLAUDE.md (create it if missing): "Design work follows DESIGN.md."
3. Compare both ways: every decision except `no-answer` appears in DESIGN.md, and every rule in DESIGN.md comes from a decision. Where they differ, fix DESIGN.md.
4. Where two decisions conflict, or a topic needs a rule but has no decision: do not settle it. Write the rule as `standard-unsettled: <what is open>` and add a question to `questions.md` for bundle 2.
5. Commit DESIGN.md and CLAUDE.md as one commit on `ty-dolla-design`.

## Stop when
- Anything other than DESIGN.md, CLAUDE.md and `audit/` changed.

## Evidence of done
- The commit hash.
- Counts: decisions, rules, `standard-unsettled` rules.
- `gate:` with the result of `scripts/gate.sh 3`.
