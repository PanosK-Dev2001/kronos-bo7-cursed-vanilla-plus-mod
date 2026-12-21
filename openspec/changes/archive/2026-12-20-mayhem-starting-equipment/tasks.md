# Tasks

## 1. Build

- [x] 1.1 Search the public scripts for quests that use the starting Frags; list the result in `design.md`
- [x] 1.2 Give the loadout's lethal and tactical after the game's hand-out; verify with the compile check
- [x] 1.3 Open the two cards while Mister Peeks Mayhem is chosen; verify with the offline test

## 2. In the game

- [x] 2.1 Cursed with Mister Peeks Mayhem: choose both in the menu; verify in the match and in the log (`EQUIPMENT` lines)
- [x] 2.2 Switch Mister Peeks Mayhem off again; verify that the cards are locked and the match starts with two Frags
- [x] 2.3 Cursed Survival with Mister Peeks Mayhem; verify the same as 2.1
- [x] 2.4 Save and quit, then resume; verify that the saved equipment stays

## 3. Documentation

- [x] 3.1 Update README, feature list, code guide, notes, devlog and `CLAUDE.md`

First test (2026-12-20, Mister Peeks Mayhem, map `zm_sat_mantis`): the menu log shows every slot open with Mister Peeks Mayhem and locked without it.
After the resume our script gave nothing, as planned. The fresh start is not proven: the resumed match wrote over its log. The save of round 5 had Frag x2 and Smoke Grenade x3.
Since then a resumed match has a log of its own, `debug_<mode>_resumed.json`.
The user confirmed starting that match with the chosen lethal (2026-12-20). No log of it.
Also confirmed by the user: the resumed match kept its equipment and counts, and without Mister Peeks Mayhem the start is two Frags and no tactical.
Cursed Survival with Mister Peeks Mayhem (2.3), confirmed by the user and in the log: a fresh start, hand-out at 1312 ms, ours at 1408 ms, then `equip_frag` x1 and `equip_smoke` x1, both the loadout's picks.
The lethal slot's earlier content printed as "undefined" without a count, unlike the empty tactical slot ("undefined xundefined"): probably the game's Frags under a hashed name.
The picked lethal was a Frag, so no log shows another lethal. A picked Frag comes as 1, the game's normal count; the hand-out of plain Cursed gives 2.
