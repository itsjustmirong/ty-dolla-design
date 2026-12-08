# Stage 0: Setup (read-only)

## Input
- The site repository.
- The design skills installed on this machine.

## Do
1. Check that this is a git repository and the working tree is clean. Find the default branch (`main` or `master`). Create `ty-dolla-design` from it, or switch to it. If `audit/` does not exist, create it with a file `audit/.gitignore` that contains the single line `*`. If it exists and holds this skill's `progress.md`, keep its files and only check `.gitignore`. This keeps the untracked records ignored by git. Do not edit files under `.git/` or the repository's own `.gitignore` for this.
2. List the pages: id, file or route, and the representative state of each (for example, logged out, cart empty). Mobile width is a separate check. Screens you cannot open stay `unchecked`; do not guess them.
3. Check the environment, separately from the skills, and write what you find to `progress.md`:
   - Hooks in user, project and plugin settings that run on edits. Their handling is asked in bundle 1. Do not change settings yourself.
   - Connected tools that can write outside (tickets, wikis, chat, issues): the tools you can call in this session; not tools a plugin only lists, and not ones that need a sign-in first.
   - Whether you can call a browser tool, a subagent tool and a question tool in this session (`browser_tool`, `subagent_tool`, `question_tool`).
   - The model and OS in use. With a non-Claude model, require stricter evidence at every stage.
   - What the chosen card needs (node, python, browser). Missing needs make that judge unavailable.
4. Find design skills: the skill list you can see, plus the skill folders (`$HOME/.claude/skills`, the project's `.claude/skills`, installed plugins), because skills with `disable-model-invocation: true` are hidden from you.
5. A skill can be used only through a card in `cards/` for that exact call. List installed skills without a card as "no card yet in this version". Read the installed version where the card's Identity says; if it differs from the card, the card is not checked for this environment. A card whose "Needs" are missing, or whose rules say to stop because of a tool listed in step 3, is not available; say why.
6. Choose:
   - If the person named a skill or card, turn the name into one card. A `helper` card stays a helper. If the skill has more than one `judge` card, ask which.
   - If no judge was named, recommend the available `judge` card that covers stage 1 and stage 4 (`yes` or `partial`) and is called by `model`; if none, the general model (`cards/no-skill.md`). Say why and its weakness in plain words.
   - Helpers only when the person asks for them. In bundle 1, list the available helper cards in one line.
   - If the recommended judge is a skill card that is not `checked on ...` for this environment (`reference/rules.md`) and the person did not name it, ask in one line before stage 1, with numbered choices (use it, or the general model). Set stage 0 `waiting-for-person`, put the question in `next`, and end the turn. With the answer, write `judge` and set stage 0 `done`.
   The person approves or changes the judge and helpers in bundle 1. Changing the judge then means redoing stage 1.
   If the person already ran a skill or named it, that counts as approved.

## Stop when
- Not a git repository, or the working tree is not clean.
- The chosen skill would use a connected tool that writes outside.
- No pages can be found.
- `git ls-files -- audit/` is not empty, the branch to switch to tracks files under `audit/`, or `audit` exists but is not this skill's (a file, a link, or a folder without `progress.md`). Ask the person.

## Evidence of done
- `audit/progress.md` with pages, judge, card, version, helpers, environment.
- The branch exists, `git check-ignore -q audit/progress.md` succeeds, `git ls-files -- audit/` is empty, and `git status --porcelain` is empty.
