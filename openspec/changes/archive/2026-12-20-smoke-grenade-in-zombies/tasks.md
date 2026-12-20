# Tasks

## 1. Is it possible?

- [x] 1.1 Add a Smoke Grenade test to `tools/test_tools` that logs whether `equip_smoke` is in the Zombies equipment table, its weapon name and slot; verify with the compile check and one Cursed match
- [x] 1.2 Let the tool give the player two Smoke Grenades; verify that they can be held and thrown, with the right model, smoke, sound, HUD icon and count
- [x] 1.3 Stand in the smoke with zombies nearby; verify that they lose the player, and that the log shows `ignoreme` on and off
- [x] 1.4 Walk over the dropped pickup; verify its model and prompt, and that the count goes up
- [x] 1.5 Write the result in the notes and choose the way in `design.md`; stop here if the weapon does not load
- [x] 1.6 Run the test in a standard match too; verify that the log shows the same entry as in Cursed
- [x] 1.7 Let the tool show the medals "Popcorn" and "Smoked Out", the second one before and after the repair; verify which of them appear, in Cursed and in standard
- [x] 1.8 Log every equipment item that lands on the ground; verify that a zombie's drop can be told from a player's

## 2. Into the mod

- [x] 2.1 Add the script file for every Zombies mode; verify with the compile check
- [x] 2.2 Search the public scripts for quests and Easter eggs that use the tactical slot, dropped equipment or `ignoreme`; list them in `design.md` and test one
- [x] 2.3 Check maximum count, pickup of another tactical, Max Ammo and going down; verify each in-game
- [x] 2.4 Get five kills from inside one smoke in a standard match; verify the "Smoked Out" medal (Cursed shows no medals)

## 3. Getting it

- [x] 3.1 Read how the workbench menu gets its items; verify that the list can be extended
- [x] 3.2 Add the Smoke Grenade there; verify the Stun Grenade's price, icon, name, and that a full player pays nothing
- [x] 3.4 Let zombies drop it as often as the Stun Grenade; verify in the log that about one common tactical in four becomes smoke
- [x] 3.5 Add it to the loadout menu's tactical list; verify that a standard match starts with it, and that another tactical is kept
- [x] 3.6 Check the Vulture Aid augment Picky Eater and the Mule Kick augments (Buy One Get One, Fully Equipped, Free Throw) with it; verify each in-game
- [x] 3.7 Let all random loot give it (crystals, dig sites, barnacles, Easter egg rewards, Vulture Aid), with the same chance; verify in the log that such loot becomes smoke, also "by name"
- [x] 3.8 Use a description of its own in Zombies; verify it in the loadout and at the workbench
- [x] 3.9 Show "Smoked Out" on the Medal Collection screen; verify its picture, name and count
- [x] 3.3 Play with the HUD mods SOE, Giant and BO3; verify that each shows the grenade

## 4. Whole check

- [x] 4.1 Play Cursed, Cursed Survival, Mister Peeks Mayhem, standard, Survival, Directed and Rogue Run, on at least two maps; verify that the grenade works in each
- [x] 4.2 Update README, feature list, code guide, notes, devlog and the list of every-mode features in `CLAUDE.md`; verify that they name the new setting and the test results

Results of 2026-12-20, all confirmed by the user. In the logs 4 of 20 common tacticals became smoke (1 in 7 and 3 in 13; about 1 in 4 expected). They do not say what gave the item.
The logs have Smoke Grenade lines from standard, Cursed, Cursed Survival and Rogue Run. Survival, Directed and Mister Peeks Mayhem have no log newer than the feature.
