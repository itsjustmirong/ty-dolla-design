# ty-dolla-design

A Claude skill that records the design direction a design skill set for an existing website, and keeps later work consistent with it.

It is a procedure, not a designer. A design skill or a person decides what is good. This skill keeps the order of work, collects decisions into a few batches of questions, writes the approved decisions into `DESIGN.md`, checks each page against it, and changes only what a person approved, one commit per item.

**Status: 0.1, early.** Manual mode for an existing site. It has not yet been tested end to end.

## Use

Install it as a Claude Code plugin from this repository, or copy `skills/ty-dolla-design/` into a skills folder. In a site's git repository, run:

```
/ty-dolla-design
```

When installed as a plugin, the full name is `/ty-dolla-design:ty-dolla-design`; the short form works when no other skill has the same name.

Run it again after each `/clear`. The skill reads `audit/progress.md` and continues from where it stopped. Its working notes live in `audit/`, which it keeps out of git.

## Stages

0 setup, 1 diagnose, 2 decide, 3 write DESIGN.md, 4 check pages, 5 fix common problems, 6 fix pages, 7 final check. Questions for the person come in three kinds of batches: before anything changes, after all pages are checked, and before merging. A batch can repeat.

## Not for

Redesigns, new designs from scratch, or one or two small fixes.

## License

No license yet. You may view and fork this repository under the GitHub Terms of Service; no other rights are granted.
