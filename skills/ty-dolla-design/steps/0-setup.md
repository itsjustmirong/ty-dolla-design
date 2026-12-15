# Stage 0: Setup (read-only)

## Input
- The site repository.
- The design skills installed on this machine.

## Do
1. Check that this is a git repository and the working tree is clean. Find the default branch (`main` or `master`). Create `ty-dolla-design` from it, or switch to it. If `audit/` does not exist, create it with a file `audit/.gitignore` that contains the single line `*`. If it exists and holds this skill's `progress.md`, keep its files and only check `.gitignore`. This keeps the untracked records ignored by git. Do not edit files under `.git/` or the repository's own `.gitignore` for this.
2. List every page: id, file or route, and address. Widths and states are listed in stage 1.
   - A page is an address a visitor can open. A route pattern (for example `/product/:id`) is listed once for each of its addresses, taken from the catalog, data or another concrete source. A page that shares a template or layout with another is still its own page; "same template" or "same layout" is never a reason to leave one out. Error pages count when they have an address that opens them (a 404 through an unknown address).
   - Find the list from one source (the build output folder, the router file, the sitemap) and cross-check it with a second where one exists (for example the internal links reached from the home page). Write both in `pages_source`, with any mismatch.
   - HTML that is not a page a visitor opens (redirect stubs, partials, vendored or docs HTML, email templates) and error pages without an address: write them in `pages_left_out`, each with its reason. Never skip one without a word.
   - More than 30 pages: do not narrow the list yourself. Ask in one line, with numbered choices, whether to check all of them or a part the person chooses (by pattern or by name). Save it as `audit/sent/stage-0-<round>.md`, set stage 0 `waiting-for-person`, put the question in `next`, and end the turn. Pages the person leaves out go in `pages_left_out` with the reason `person removed (stage 0)`, and the run is reported as partial coverage. Set `run_id` (the UTC time now), and `fix_mode` as `reference/progress-format.md` says.
   Find out who serves the site: an address the person gave or a server already running, or else start the project's own dev or preview command yourself, from the shell in the background (a preview or browser-pane launcher may run without access to the project's files). If the address does not answer within a minute, stop that process (only a process this run started), try the other way once (the other of shell and preview launcher), and only then ask the person for an address. Write `site.url` and `site.served_by`.
3. Check the environment, separately from the skills, and write what you find to `progress.md`:
   - Hooks in user, project and plugin settings that run on edits, other than this plugin's own (`hooks/hooks.json` of ty-dolla-design). Their handling is asked in bundle 1. This plugin's hooks are part of the procedure: never list them as a choice, never offer to turn them off; stage 5 tests that they work. Do not change settings yourself.
   - Connected tools that can write outside (tickets, wikis, chat, issues): the tools you can call in this session; not tools a plugin only lists, and not ones that need a sign-in first.
   - Whether you can call a browser tool, a subagent tool and a question tool in this session (`browser_tool`, `subagent_tool`, `question_tool`).
   - The browser, one thing at a time, on the site itself: open the address; set a real width and read `innerWidth` back; click; press Tab and see focus move; scroll; run a script in the page; read computed values and element rects; add a style to the page, read it, remove it and confirm it is gone; get a picture or values back; save a screenshot as a file (`reference/pictures.md`). Write each as `yes` or `no` under `environment.browser`. Also whether a tool can publish a private artifact page (`artifact_tool`).
   - If any browser item is `no` (not `artifact_tool`: without it, pictures are attached or given by path): say at once what cannot be done and which cells it will leave unseen (without scripts or values, every fix is also asked as visible), and ask in one line, with numbered choices, whether to go on. Save it as `audit/sent/stage-0-<round>.md`, set stage 0 `waiting-for-person`, put the question in `next`, and end the turn. Going on means those cells stay `unseen` with that reason.
   - The model and OS in use. With a non-Claude model, require stricter evidence at every stage.
   - What the chosen card needs (node, python, browser). Missing needs make that judge unavailable.
4. Find design skills: the skill list you can see, plus the skill folders (`$HOME/.claude/skills`, the project's `.claude/skills`, installed plugins), because skills with `disable-model-invocation: true` are hidden from you.
5. A skill can be used only through a card in `cards/` for that exact call. List installed skills without a card as "no card yet in this version". Read the installed version where the card's Identity says; if it differs from the card, the card is not checked for this environment. A card whose "Needs" are missing, or whose rules say to stop because of a tool listed in step 3, is not available; say why.
6. Choose:
   - If the person named a skill or card, turn the name into one card. A `helper` card stays a helper. If the skill has more than one `judge` card, ask which.
   - If no judge was named, recommend the available `judge` card that covers stage 1 and stage 4 (`yes` or `partial`) and is called by `model`; if none, the general model (`cards/no-skill.md`). Say why and its weakness in plain words.
   - Helpers run only with the person's yes. Bundle 1 offers each available helper card that has a call in stage 4 or later, with what it adds and whether its findings are mostly checkable (`reference/findings-format.md`, "Facts and taste"); one whose findings are mostly checkable (for example accessibility) is offered as recommended, one that adds design opinions is offered without a recommendation, because two judges of taste double the taste questions.
   - A judge card not `checked on ...` for this environment only because the browser tool, the question tool, the subagent tool or the model differs is not a reason to stop and ask: use it, compare its first call as `reference/rules.md` ("Cards") says, and name the difference in bundle 1, where the judge is approved. Ask before stage 1, as below, if the card's version differs from the installed skill's, or the connected tool that writes outside differs (the compare cannot see writes outside the repository).
   - When asking: one line, with numbered choices (use it, or the general model). Save it as `audit/sent/stage-0-<round>.md`, set stage 0 `waiting-for-person`, put the question in `next`, and end the turn. With the answer, write `judge`, then go on with step 7; stage 0 is `done` only after it.
   The person approves or changes the judge and helpers in bundle 1. Changing the judge then means redoing stage 1.
   If the person already ran a skill or named it, that counts as approved.
7. Set where fixing guidance will come from (`reference/rules.md`, "Which guidance"): `fixing.card` is the judge's fix card (`cards/<skill>-fix.md` with Role `fixer`), or `cards/no-skill.md` if it has none. For each kind in `fixing.kinds` (the kinds of `reference/lists-format.md`): `judge` if that card names a reference for it (a command alone does not count); else `borrowed:<skill>` for one installed skill whose fix card names a reference for it (if several, the one whose card lists the fewest conflicting rules for that kind; say which); else `none-no-card:<skills>` when installed design skills have no fix card in this build (they may have guidance this build cannot use), or `none` when no installed skill could have any. Write `side_paths`: the "Side effects" paths inside the repository of the judge's, helpers' and fix cards. Bundle 1 shows the guidance list for approval.

## Stop when
- Not a git repository, or the working tree is not clean.
- The chosen skill would use a connected tool that writes outside.
- No pages can be found.
- `git ls-files -- audit/` is not empty, the branch to switch to tracks files under `audit/`, or `audit` exists but is not this skill's (a file, a link, or a folder without `progress.md`). Ask the person.

## Evidence of done
- `audit/progress.md` with pages, `run_id`, `fix_mode`, `fixing`, `side_paths`, site, judge, card, version, helpers, environment with each browser item.
- `gate:` with the result of `scripts/gate.sh 0`.
- The branch exists, `git check-ignore -q audit/progress.md` succeeds, `git ls-files -- audit/` is empty, and `git status --porcelain` is empty.
