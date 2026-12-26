# Tasks

## 1. Count the drops as they are, and prove the mark

- [x] 1.1 Get `feature/cvp-options-below-challenges` into this branch (merged to `main` first), so a deploy from here does not take the button's new place out of the game. Verify with `git log` that its commits are in this branch
- [x] 1.2 Add a switch to `tools/test_tools` that wraps the game's function before a zombie's loot roll, marks the drop, and counts every item by type and source (zombie: normal, special, elite; player; with a count; other), without changing any drop. Verify that the script compiles with `acts.exe gscc`
- [x] 1.3 The user plays one Cursed match with Vulture Aid and Picky Eater, past the first special and elite zombies. Verify in the log that marked drops show their item type, that Vulture Aid and Picky Eater drops have no mark, and that the chances are near those in `design.md`. (Done to round 20 with 4 special zombies and no elite one; elite zombies, scorestreaks and the suppressor are checked in 2.3 and 2.5)
- [x] 1.4 Write the counts and the hashed names in `docs/NOTES.md`, with how much of the floor comes from Vulture Aid. Verify that they name the log file. If the mark or a type is missing, correct `design.md` before going on

## 2. Zombies without equipment, in the Cursed modes

- [x] 2.1 Add `src/zombie_drops/cursed_vanilla_plus_zombie_drops.gsc` with its README, the two settings and the rule `zombies_drop_no_equipment()`, and start it before the Smoke Grenade part. Verify that all scripts compile
- [x] 2.2 Let `cursed_vanilla_plus_smoke_grenade_drops.gsc` leave a stopped drop alone, and update its README. Verify that it compiles and that its log has no line for a stopped drop
- [x] 2.3 Verify in-game in Cursed: no lethals, tacticals or scorestreaks from normal, special and elite zombies; salvage, plates and ammo still fall; the log shows at least one stopped scorestreak, one elite zombie, and that the note made at the kill is found when the loot is rolled; in the log about half of the stopped drops became salvage
- [x] 2.4 Verify in the same match: Picky Eater still drops the held equipment, and crystals still give equipment
- [x] 2.5 Let the drop counter ask the game itself whether the weapon is silenced, not the names of its attachments. Verify in-game in Cursed with a suppressor on the weapon: the log counts the extra salvage piles apart from the others, about 3 in 100 kills, also with the rework on
- [x] 2.6 Update `docs/FEATURES.md`, `docs/NOTES.md`, `docs/DEVLOG.md`, `src/README.md` and add a section with all scenarios to `docs/TESTING.md`. Verify that each names the modes, and that `docs/TESTING.md` has every result so far
- [x] 2.7 Stop the equipment of Dead Drop's second roll too. Verify that the scripts compile, and in-game in Cursed: during Dead Drop no equipment from zombies, more salvage, and lines "second roll" in the log

## 3. The options

- [x] 3.1 Add the row to `OPTION_ROWS`, write the option in the log's start line, and extend the offline Lua test of the page. Verify that all offline Lua tests pass and that the entries of the other options stay untouched
- [ ] 3.2 Verify in-game: four rows on the page with mouse and controller, the new one Off at first, the others as they were, and still On after closing and starting the game
- [x] 3.3 Verify in-game in standard: with the option Off zombies drop equipment, with it On they do not
- [x] 3.4 Let the Wunderfizz rule count in Starting Room, name Starting Room in that option's description, and bring the comments of the rule and of the Wunderfizz script up to date. Verify that the scripts compile and the offline Lua test passes
- [x] 3.5 Starting Room: the Wunderfizz option counts there, the zombie drops option does not (the user, 2026-12-27; it did at first and was played that way). Not tested in-game any more at the user's word; verify that `docs/TESTING.md` lists both as untested
- [x] 3.6 Update README, `docs/FEATURES.md`, `docs/TESTING.md`, `src/machines/README.md` and the scope lines of `CLAUDE.md`. Verify that they name for the drops: Cursed always, standard and Survival with the option, Directed, Rogue Run and Starting Room never; and for Der Wunderfizz: standard and Starting Room with its option

## 4. Quests and the other modes

- [x] 4.1 Astra Malorum in Cursed: kill Oscar. Verify that he leaves his special Death Machine
- [x] 4.2 Astra Malorum: the Bongo side quest, if the user can reach it. Verify that Oscar leaves the trinket; if it can't be reached, write it in the untested list
- [x] 4.3 The relic challenge "only explosive kills", if the user can start it. Verify that zombies drop equipment during it and none after it; otherwise write it in the untested list
- [ ] 4.4 Cursed Survival and Mister Peeks Mayhem: verify in the log that the part is on, and with the user that the workbench is there to buy equipment
- [ ] 4.5 Directed and Rogue Run with both options On: verify in the log that the drops part is off and the Wunderfizz limits are the game's in each
- [x] 4.6 Starting Room: ask the user whether a workbench is in reach. No map has one at spawn (the user, 2026-12-27), so the zombie drops option leaves this mode alone; verify that the rule, the option's description and the docs say so

The open ones (3.2, 4.4, 4.5) were skipped at the user's word on 2026-12-27; `docs/TESTING.md` lists them, and 4.3, as untested.

## Workflow follow-up

- Ask the user whether the share of salvage (50) feels right after some matches.
- Archive the change once the user has confirmed it in-game and it is merged.
