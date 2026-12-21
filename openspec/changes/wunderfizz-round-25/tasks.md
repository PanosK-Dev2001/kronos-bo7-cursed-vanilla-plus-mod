# Tasks

## 1. Prove the two limits (Cursed only)

- [ ] 1.1 Add `cursed_vanilla_plus_wunderfizz_round.gsc` with the two settings and the debug log lines, started for Cursed. Verify that the scripts compile with `acts.exe gscc`
- [ ] 1.2 Test build with the round set to 3: a solo Cursed match on one map, buying nothing. Verify in `debug_zm_rb_r_mod.json` and with the user that nothing is heard before, and that the sound, effect and machine come together as round 3 begins; if they come a round late, correct the limit as the design says
- [ ] 1.3 Test build with the round set to 8: buy four perks before round 8. Verify that the machine does not come before round 8, and that perks can be bought from it afterwards
- [ ] 1.4 Write the results and the hashed names in `docs/NOTES.md`; verify that they name the log lines

## 2. The option for standard matches

- [ ] 2.1 Add the row to `OPTION_ROWS` and extend the offline Lua test. Verify that the test passes and that the entries of the other options stay untouched
- [ ] 2.2 Let `init()` start the part in standard with the option On. Verify that the scripts compile
- [ ] 2.3 Verify in-game: three rows on the page with mouse and controller, the new one Off at first, the other two as they were, and still On after closing and starting the game
- [ ] 2.4 Verify in-game in standard, with the test round: option Off and four perks brings the machine at once; option On and four perks does not

## 3. Documentation

- [ ] 3.1 Update README, `docs/FEATURES.md`, `docs/CODE_GUIDE.md`, `docs/DEVLOG.md` and the scope lines of `CLAUDE.md`; verify that each names Cursed always, standard with the option, and Survival never
- [ ] 3.2 Add a section to `docs/TESTING.md` (from the testing list pull request, not in `main` on 2026-12-21) with the tests and results of this change; verify that every untested scenario is listed

## 4. Whole check with round 25

- [ ] 4.1 A Cursed match with the real setting to round 25. Verify that nothing is heard at round 20 and that the machine comes at round 25
- [ ] 4.2 Resume a match saved between round 20 and 24. Verify that the machine is not there before round 25
- [ ] 4.3 Rex Infernus with a test round: Deadshot stays until the machine takes its place. Verify with the user
- [ ] 4.4 Nothing changes with the option On in Survival, Cursed Survival, Mister Peeks Mayhem and Directed. Verify that the machine is there from the start in each, and that Rogue Run and Starting Room have the game's own limits in the debug log
- [ ] 4.5 Quest case: the Rex Infernus boss rush before round 25, if the user can reach it. Verify that the machine is there; if it can't be reached, write it in the untested list

## Workflow follow-up

- Archive the change once the user has confirmed it in-game and it is merged.
