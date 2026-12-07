# Stage 0: Setup (read-only)

## Input
- The site repository.
- The design skills installed on this machine.

## Do
1. Check that this is a git repository and the working tree is clean. Find the default branch (`main` or `master`). Create `ty-dolla-design` from it, or switch to it. If `audit/` does not exist, create it with a file `audit/.gitignore` that contains the single line `*`. If it exists and holds this skill's `progress.md`, keep its files and only check `.gitignore`. This keeps the untracked records ignored by git. Do not edit files under `.git/` or the repository's own `.gitignore` for this.
2. List the pages: id, file or route, and the representative state of each (for example, logged out, cart empty). Mobile width is a separate check. Screens you cannot open stay `unchecked`; do not guess them.
3. Check the environment, separately from the skills, and write what you find to `progress.md`:
   - Hooks in user, project and plugin settings that run on edits. Their handling is asked in bundle 1. Do not change settings yourself.
   - Connected tools that can write outside (tickets, wikis, chat, issues).
   - The model and OS in use. With a non-Claude model, require stricter evidence at every stage.
   - What the chosen card needs (node, python, browser). Missing needs make that judge unavailable.
4. Find design skills: the skill list you can see, plus the skill folders (`$HOME/.claude/skills`, the project's `.claude/skills`, installed plugins), because skills with `disable-model-invocation: true` are hidden from you.
5. In version 0.1, a skill can judge only if `cards/` has a ready-made card for it. List the others as "no card yet in this version".
6. Choose the judge without asking:
   - A skill with a ready-made card that is read-only and writes nothing outside: recommend it, with why and its weakness in plain words.
   - Otherwise: the general model (`cards/no-skill.md`).
   The person approves or changes it in bundle 1. Changing the judge then means redoing stage 1.
   If the person already ran a skill and named it, that counts as approved.

## Stop when
- Not a git repository, or the working tree is not clean.
- The chosen skill would use a connected tool that writes outside.
- No pages can be found.
- `git ls-files -- audit/` is not empty, the branch to switch to tracks files under `audit/`, or `audit` exists but is not this skill's (a file, a link, or a folder without `progress.md`). Ask the person.

## Evidence of done
- `audit/progress.md` with pages, judge, card, version, environment.
- The branch exists, `git check-ignore -q audit/progress.md` succeeds, `git ls-files -- audit/` is empty, and `git status --porcelain` is empty.
