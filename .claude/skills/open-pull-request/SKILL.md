---
name: open-pull-request
description: The steps for every pull request of Cursed Vanilla Plus - check, commit, push, open it, and let a fresh sub-agent review the coding style. Use when a change is ready for a pull request, when the user says "open a PR", "push it" or "review the style", and again after larger changes to an open pull request.
---

# Open a pull request, with a style review

The repo is public. Push, open and merge only when the user says so; each needs its own yes.

1. **Ready?** On a branch of its own, not on `main`. The `check-mod` skill passes. The docs are in the same change (`add-feature` skill, step 8), and `docs/TESTING.md` says what was tested in the game and what was not.

2. **Commit** with `git commit -F <file>`: what changed, in the words players use, and why.

3. **Push and open it** against `main`. The text has these parts:

   | Part | Says |
   |---|---|
   | What changed | What a player notices |
   | Why | The problem, and its cause |
   | For the reviewer | The files and functions that matter, and what is unusual |
   | Tests | `check.ps1`, then every test in the game with `[x]` or `[ ]`. Never tick what nobody tested |

4. **Start the style review** right after it is open: one new sub-agent (Agent tool, `general-purpose`), in the background. New, because whoever wrote the code reads over its own habits.
   Do not tell it what you think of the code. Its prompt:

   > Review the coding style of pull request <number> of this repo. The checkout is <folder>, the change is `git diff <base commit>...<head commit>`.
   > Read `.claude/skills/open-pull-request/style_review.md` in that folder first and follow it. Change nothing, post nothing on GitHub.

5. **Check each finding yourself** in the code. Drop what is wrong or only taste, and say what you dropped and why.

6. **Tell the user** in plain words: what the reviewer found, what you want to change, and what you dropped. "Nothing found" is a good result, say that too.

7. **Fix** what the user agrees with, in the same pull request. Then the `check-mod` skill again. A new name in a script or Lua file changes the code: say whether it needs another look in the game.
   Did the fixes change more than names, comments and docs? Then review once more from step 4.

8. **Merge** only when the user says so. Then compare `main` with the mod in the game, and offer to delete the branch.

A rule that is missing or unclear in the review belongs in the doc that holds it (`style_review.md` lists them), so the next review knows it.
