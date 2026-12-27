---
name: check-mod
description: Check Cursed Vanilla Plus without starting the game - compile the scripts, find calls to missing functions, run the Lua tests. Use after every change to src/ or tests/, before a deploy or commit, or when asked whether the mod still works.
---

# Check the mod without the game

1. Run it from the repo folder:

   ```powershell
   powershell -ExecutionPolicy Bypass -File .\check.ps1
   ```

   While working on one Lua file, `-Only <part of the test's name>` is faster. Run it without `-Only` before you finish.

2. The last line must be `ALL CHECKS PASSED`. Otherwise read each `FAIL` line:

   | It says | Look at |
   |---|---|
   | `does not compile` | The line and column behind the file name, in `build/` (same lines as in `src/`) |
   | `calls ..., which does not exist` | A renamed or misspelled function, or a missing `#using` |
   | `test_<name>: <check>` | Did our file change on purpose? Then change the test. If not, the file is wrong: do not bend the test |
   | `test_<name> stopped` | The Lua file or the test hit an error; the message has the line |
   | `is read, but never set` | A misspelled `level.cvp_` constant, or one that needs its line in the `start()` of its file |
| `is not in game_names.gsc`, `... in shared_game_names.lua` | A label that is missing in one of the two lists in `src/core/` |
| `Give ... a label` | A hash written out in a script: add it to `src/core/scripts/game_names.gsc` |

3. A changed Lua file gets its test changed or added in the same commit. How a test is built: `tests/README.md`.

4. Say what ran and its result. These checks cannot show how the mod plays: name what still needs a match, and put it in `docs/TESTING.md`.
