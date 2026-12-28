---
name: add-feature
description: Add or change a feature or fix in Cursed Vanilla Plus, from the question which modes get it to the docs. Use when the user asks for new behaviour in matches, menus or the HUD, or for a change to an existing feature.
---

# Add or change a feature

1. **Which modes?** Read `docs/DECISIONS.md`. If the request does not say which modes get it, ask. Directed stays as standard.

2. **What else uses this?** For anything in a match, look the mechanic up in `docs/game/WHAT_TOUCHES_WHAT.md`, then search the public game scripts (`docs/NOTES.md` says where they are)
   for quests and Easter eggs that use the same function, callback or field. Name what you checked.

3. **Prove the engine fact first.** If the idea rests on something we have not seen the game do, write a log line or use a tool in `tools/`, and let the user test that alone.

4. **Larger than a few files?** Make an OpenSpec plan (`openspec-propose`) and let the user approve it.

5. **Branch** from an up-to-date `main`: `feature/...` or `fix/...`.

6. **Write it**, by "Adding something" and "Names" in `src/README.md`:
   - its feature's folder; a new script also needs its `#using` line and `start()` call in `src/cursed_vanilla_plus.gsc`
   - an on/off setting in `cursed_vanilla_plus_settings.gsc`; a rule about modes in `cursed_vanilla_plus_game_mode_rules.gsc`
   - every number and every name of the game gets a readable name
   - wrap what the game has, never replace it; when something is missing, leave the game as it is and write a log line

7. **Check it:** the `check-mod` skill, with a test for a new Lua file.

8. **Docs, in the same commit:**

   | File | Add |
   |---|---|
   | README of the feature's folder | The file and its functions |
   | `docs/FEATURES.md` | One line for players |
   | `docs/DECISIONS.md` | The modes, the date, what must stay |
   | `docs/TESTING.md` | A section with its tests |
   | `README.md` | How it works for players, and its settings |
   | `docs/DEVLOG.md` | How we got there, and the pitfalls |

9. **Test in the game:** the `deploy-and-read-logs` skill.

10. Commit, push and open the pull request: the `open-pull-request` skill, only when the user says so.
