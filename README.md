# ty-dolla-design

A Claude skill that records the design direction a design skill set for an existing website, and keeps later work consistent with it.

It is a procedure, not a designer. A design skill or a person decides what is good. This skill keeps the order of work, collects decisions into a few batches of questions, writes the approved decisions into `DESIGN.md`, checks each page against it, and commits only items a person approved, one commit per item.

**Status: 0.2.2, early.** Manual mode for an existing site. It needs a browser tool (it uses `playwright-cli` from Bash, or the browser tools you already have) and works best with a design skill installed as the judge. Only impeccable has been tested end to end as judge and fixer; other skills have judge cards that were checked once on 0.1.x. Install it as a plugin: copying only the skill folder leaves out the hooks, and stage 5 stops without them. The site must be a clean git checkout. Without a browser it says so at the start and lists every screen it could not open in the final report.

**What 0.2.2 adds.** After a stage or page is done, the session goes on by itself in fresh subagents, one at a time, and stops only when a person must answer; `/clear` between stages is no longer needed when a subagent tool is available. The skill starts the site's own dev server when no address is given. Only design skills that can be called in the current session are offered as judge or helper. Update an existing install: the plugin cache is kept per version.

**What 0.2.1 adds.** A design skill's taste is no longer treated as a defect. Each recommendation says what makes it checkable: a published number measured and failing, behavior seen broken, or a break with DESIGN.md. A recommendation with none of these ("AI pattern", "noise", "too many", or the skill's own FAIL or P-level alone) is asked as a taste item: the skill's words, what the element does on the page, and options, with "keep as is" as the default. Kept items are written into DESIGN.md under "Kept on purpose", so the next check does not raise them again.

**What 0.2.0 does that 0.1.5 did not.** Before checking, it lists every page a visitor can open and every page x screen width x screen state (menu open, search with and without results, keyboard focus, and so on) as a cell to check, or as "not possible" with a reason. A gate script refuses to go on while a combination is missing from that list. At the end, every cell is reported as seen or not seen, with a reason for each one not seen. Hover is not a cell state; hover styles are checked in the code and only sometimes in the browser.

**Tested once, on one 13-page site** (details in [CHANGELOG.md](CHANGELOG.md)): it opened all 107 screens of an outside checklist that it had not seen; a design skill alone opened 2. It changed only the items it was told to, one commit each. It is much slower: two to two and a half hours of model time over about 20 sessions (it asks for `/clear` after each stage and page) against about one minute, and its batches held 18 to 21 decision items where the design skill alone asked none. Its fixes on that site were small.

**Known limits.** One run on one site, with the model, not a person, answering its questions. The design skill used as judge can be wrong, and the skill can repeat that mistake: in the test, one real hover contrast problem was first marked a false alarm, and only one of the two fixing branches caught it, in its final browser check. Read the saved final report (`audit/sent/bundle-3-*.md`), not only the chat summary: the chat lists fewer findings. A shared CSS change can still affect a page the item does not name; compare pages before you merge. Test results and limits for each version are in [CHANGELOG.md](CHANGELOG.md).

## Use

Install it as a Claude Code plugin (copying only the skill folder leaves out the hooks):

```
claude plugin marketplace add itsjustmirong/ty-dolla-design
claude plugin install ty-dolla-design@ty-dolla-design
```

Restart Claude Code. Then, in a site's git repository with no uncommitted changes, run:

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
