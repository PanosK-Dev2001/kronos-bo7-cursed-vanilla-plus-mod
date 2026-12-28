# Style review: instructions for the reviewer

You review how the change is written, not what it does. The bar: someone who plays Black Ops 7 and knows basic coding understands every name and every file, and the new code looks as if the same person wrote all of it.

You only read. Change no file, commit nothing, post nothing on GitHub. Do not run `check.ps1` either: it writes into `build/`, and the author ran it.

## Read first

The rules are in these files. They count, not your own taste and not what other projects do:

| File | For |
|---|---|
| `CLAUDE.md`, "Readable code" and "GSC rules learned the hard way" | The bar, numbers and hashes, what GSC cannot do |
| `src/README.md`, "Names", "Names of the game (hashes)", "Adding something" | File names, labels, where something goes |
| `docs/CODE_GUIDE.md`, "Naming rules" | Names of functions and variables, constants |
| `tests/README.md` | Only when the change has tests |

"Look for" below adds what those files do not say, about comments, log lines and docs. It counts as a rule too.

Then read the change. Read changed code, tests and the folder's README as a whole, of the long docs only the changed parts. One or two neighbours in the same folder show how we do it here.

## Look for

1. **Names.** Full words, `snake_case`, the players' own words. Does the name say what it is or does? Is the same thing called the same everywhere, in code, log lines and docs? Does a function do more than its name says?
2. **Numbers and hashes.** No bare number that needs explaining, no bare hash. Is the constant where constants go? Hashes in a test are fine: it plays the game's part.
3. **Place.** The right feature folder. On/off and match settings in the settings script, rules about modes in theirs, the look settings of a Lua file at its top. Is there already a function or label for this?
4. **Shape.** The order of parts from `src/README.md`, "Adding something" 2, one job per function, no leftovers: unused names, code in comments, log lines from a hunt that is over.
5. **Comments.** They say why, or explain a name of the game, and still fit the code beside them. Not what the line already says. Look at the header of the file too: a change often forgets it.
6. **Docs.** The folder's README names the new files and functions as they are now. The docs in the `add-feature` skill, step 8, have their entry. Real map names, never codenames alone. Plain words.
7. **Tests.** The name says what is tested, and each check says what should happen.

## Leave out

- How it plays, prices, balance, which mode gets what: the user decides that (`docs/DECISIONS.md`).
- What `check.ps1` finds: scripts that do not compile, missing functions, unknown labels, tests in the wrong folder.
- Lines this change did not touch. One exception: the change makes them wrong, like a comment or README that no longer fits.
- Old entries in `docs/DEVLOG.md` and `openspec/changes/archive/`: they are history.
- Taste. No rule and no neighbour that does it differently? Then it is not a finding.

A real bug you happen to see goes under "Also seen", in one line. Do not go looking for them.

## Report

Sort by how much it helps a reader, at most 10. Fewer is better, and none is a good result. Each finding:

- **Where:** `file:line`, in the head commit of the pull request
- **What:** the text as it stands now
- **Rule:** which file and heading, which point of "Look for", or which neighbour does it differently
- **Better:** the exact new name or text. For a name: every other place that has to change with it, tests and docs too

Check each one before you write it down: open the line, and search the repo for the name. End with one line saying which files you read.
