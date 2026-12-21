# Testing list

What still needs a test in the game, and what already passed. One section per feature: what was
wrong, what we did, and a table with every test and its result.

**Marks:** ✅ works · ❌ does not work · ⬜ not tested yet

**After a test:** change the mark, write the result in a few words, and add the date.
**New feature or fix:** add a section here with its tests (copy the template at the end).
When everything in a section is ✅, move its line in the overview to "Finished".

## Overview

| Feature | Still to test | Pull request |
|---|---|---|
| [Der Wunderfizz at round 25](#der-wunderfizz-at-round-25) | A full Cursed match to round 25, saved match, modes that keep their machine, controller, co-op | 38 |
| [Paradox Junction Wonder Weapon quest](#paradox-junction-wonder-weapon-quest) | Building a second weapon, Easter eggs, saved match, Directed, co-op | 29 |
| [Rogue Run without shops](#rogue-run-without-shops) | The other maps, co-op | 28 |
| [Rogue Run power on Ashes](#rogue-run-power-on-ashes) | The three power switches, co-op | 28 |
| [Mission Tracker setting](#mission-tracker-setting) | Directed | 30 |
| [Zombies Intel](#zombies-intel) | Survival challenges shown as complete | 32 |
| [Zombies lobby menu](#zombies-lobby-menu) | A few controller steps, match lobby buttons | 33 |
| [Full player card in both lobbies](#full-player-card-in-both-lobbies) | Co-op | 37 |
| [Pistols only after renaming a build](#pistols-only-after-renaming-a-build) | Everything | 33 |
| [Operator order](#operator-order) | Everything | 33 |
| [HUD option in Starting Room](#hud-option-in-starting-room) | Option On and Off | 34 |
| [Start without an armor vest](#start-without-an-armor-vest) | Respawn, saved match, Cursed Survival, co-op | merged |
| [Self-revive icon](#self-revive-icon) | Buying a second one | merged |
| [CVP OPTIONS in co-op](#cvp-options-in-co-op) | Everything | merged |
| [Together with Cursed Reimagined](#together-with-cursed-reimagined) | Non-pistol start, armor and HUD | merged |

**Finished:** nothing moved here yet.

## Der Wunderfizz at round 25

**The problem:** Der Wunderfizz came at round 20, or much earlier: as soon as you had bought 4 perks alone, 5 with two players.

**The fix:** it comes at round 25, as in BO6, and bought perks don't matter. Always in Cursed; in standard with the option
"Wunderfizz - CVP rework in Standard". Every other mode is left as it is.

Tests marked "test build" use an installed copy set to round 5, so nobody has to play 25 rounds each time.

| Test | Status | Result |
|---|---|---|
| Cursed, test build: four perks bought before round 5, and no machine and no sound yet | ✅ | 5 perks bought, nothing came (user and log, Astra Malorum, 2026-12-21) |
| Cursed, test build: as round 5 begins, sound, effect and machine come together, and it sells perks | ✅ | Came in round 5 (user and log, Astra Malorum, 2026-12-21) |
| The option: still On after the game was closed and started again | ✅ | Menu log, 2026-12-21 |
| The option: third row, Off at first, the other two as they were; with a controller too | ⬜ | |
| Standard, option Off: four perks bring the machine at once | ✅ | User, 2026-12-21; the next match wrote over its log |
| Standard, option On, test build: four perks don't, round 5 does | ✅ | 5 perks bought, came in round 5 (user and log, Astra Malorum, 2026-12-21) |
| Standard, option On, with the real setting: the machine at round 25 | ✅ | Came in round 25 (user and log, Totenreich, 2026-12-21) |
| Cursed with the real setting: nothing at round 20, the machine at round 25 | ⬜ | |
| Resume a Cursed match saved between round 20 and 24: no machine before round 25 | ⬜ | |
| Rex Infernus, test build: Deadshot stays until the machine takes its place | ✅ | Cursed: 6 perks bought, came in round 5 (user and log, 2026-12-21) |
| Rex Infernus: the boss rush before round 25 has its machine | ✅ | Standard, option On: the boss rush brought it in round 1 (user and log, 2026-12-21) |
| Survival, Cursed Survival, Mister Peeks Mayhem, Directed with the option On: the machine stands from the start | ⬜ | |
| Co-op: the host's option counts | ⬜ | |

## Paradox Junction Wonder Weapon quest

**The problem:** you could get the map's Wonder Weapon from the Mystery Box, but its upgrade never
started. The upgrade waits until the game marks the weapon quest as done, and that only happened when
you built the weapon yourself.

**The fix, first version:** as soon as a player held the Wonder Weapon, the mod finished the whole weapon quest. That
worked, but nobody could build a second weapon at the workbench any more.

**The fix now:** holding the Wonder Weapon only starts the upgrade. The parts and the workbench keep working, so you
or a friend can still build one. When the third special zombie of the upgrade dies, the workbench switches from building
to upgrading, and parts left on it are gone. Directed is left as it is.

| Test | Status | Result |
|---|---|---|
| Box weapon in hand: the workbench still takes parts | ✅ | 3 parts lay on it at the switch (log, standard, 2026-12-21) |
| The special zombies come two rounds later, one per round (future Nuketown) | ✅ | All three came and charged the workbench (log, standard, 2026-12-21) |
| Build a second weapon before the third special zombie dies, then upgrade | ⬜ | |
| Don't build: after the third special zombie the workbench stops building and parts on it are gone | ✅ | Switched within a second of the third one, building off, 3 parts cleared (log, standard, 2026-12-21) |
| The weapon can be upgraded after that | ✅ | Upgraded weapon picked up 31 seconds later, then Pack-a-Punched (log, standard, 2026-12-21) |
| Collect all four parts, don't build, kill the third special zombie: the upgrade still works | ✅ | The same match: all parts were found, the mod switched building off itself (log, 2026-12-21) |
| Mannequin head Easter egg (past Nuketown, soul box): opens after building or the third special zombie | ⬜ | Worked in the first version, up to its reward (user, 2026-12-21) |
| Alchemy, cooking / bunker and scarf Easter eggs, the same | ⬜ | |
| Save and continue the match between the special zombies | ⬜ | |
| Standard mode | ✅ | "The perfect implementation" (user, 2026-12-21) |
| Cursed modes, this version | ⬜ | The first version worked in Cursed |
| Directed: the box weapon does not start the upgrade | ⬜ | |
| Co-op: a friend builds one while you kill the special zombies | ⬜ | |
| Co-op: both players can upgrade theirs | ⬜ | |

## Rogue Run without shops

**The problem:** in Rogue Run everything should come from the rewards. The game switches the perk machines
off once, but they switched themselves on again when their area got power, so you could buy perks.

**The fix:** the mod switches such a machine off again. Only the trash can and the map's traps sell something.

| Test | Status | Result |
|---|---|---|
| Ashes of the Damned: no perk machine sells | ✅ | Confirmed (user, 2026-12-20) |
| The other maps: no perk machine sells | ⬜ | |
| Traps and the trash can still sell | ⬜ | |
| Co-op | ⬜ | |

## Rogue Run power on Ashes

**The problem:** Rogue Run on Ashes of the Damned made you do the power quest first.

**The fix:** the mod finishes the power quest at the start, so all three generators are on. In the first test
the three power switches still looked off and could be used, so the mod now flips those too.

| Test | Status | Result |
|---|---|---|
| All three generators are on from the start | ✅ | 3 of 3 (log, 2026-12-20) |
| The three power switches look flipped and can't be used, about 10 seconds in | ⬜ | Look closely: the last log (2026-12-21) could not count the flipped switches, so this part may have stopped early |
| Co-op | ⬜ | |

## Mission Tracker setting

**The problem:** with Mission Tracker Off in the HUD settings, the quest tracker still showed. The intro at
the start of a match shows it without asking the setting.

**The fix:** the mod keeps the tracker and its pop-up hidden while the setting is Off. In Directed it always stays on.

| Test | Status | Result |
|---|---|---|
| Off: the tracker stays hidden | ✅ | Confirmed (user and log, 2026-12-21) |
| On again: it comes back; Off again: it hides | ✅ | Confirmed (log, 2026-12-21) |
| Directed with the setting Off: the tracker still shows | ⬜ | |

## Zombies Intel

**What we changed:** all Zombies Intel is open in the menus, and none lies on the maps. The three challenges of
every Survival map show as complete at map selection. This is only what the menus show: nothing is saved, and
no reward or XP is given.

| Test | Status | Result |
|---|---|---|
| Intel counts and reward boxes in the menus | ✅ | Confirmed (user, 2026-12-20) |
| No intel on the map | ✅ | Confirmed in Mister Peeks Mayhem |
| Survival maps: the three challenges show as complete | ⬜ | |

## Zombies lobby menu

**What we changed:** the tabs at the top are gone. SELECT MATCH, WEAPONS, OPERATORS, CAREER and CVP OPTIONS are one
list at the top left, and the bumpers no longer change the page. The lobby of a match about to begin has
WEAPONS (grey), OPERATORS and CAREER in the same place.

| Test | Status | Result |
|---|---|---|
| The list in the Zombies lobby; Back selects the button you came from | ✅ | Confirmed (user, 2026-12-20) |
| Match lobby: opens with your own name selected (controller) | ✅ | Confirmed (user, 2026-12-21) |
| Match lobby: OPERATORS and CAREER open, WEAPONS is grey | ⬜ | |
| The bumpers do nothing on WEAPONS, OPERATORS and CAREER | ⬜ | |
| Controller: Up on the top button stays there | ⬜ | It went to the player name before |
| Controller: Back from CVP OPTIONS selects CVP OPTIONS | ⬜ | |
| Controller: CAREER opens with its row selected | ⬜ | |

## Full player card in both lobbies

**The problem:** in the lobby of a match about to begin, your emblem and calling card lay on top of your level card:
we had made the box smaller, because the main Zombies lobby leaves that space empty.

**The fix:** the main lobby now shows the emblem, calling card, "Online" and "Party is closed" too, and both lobbies
use the game's full height.

| Test | Status | Result |
|---|---|---|
| Match lobby: emblem and calling card, the online lines, the level card, the showcase, nothing on top of each other | ✅ | Confirmed with the first version, same places (user, 2026-12-21) |
| Main Zombies lobby: looks the same as the match lobby, with your own emblem and calling card | ✅ | Confirmed (user, 2026-12-21) |
| Main Zombies lobby: nothing blinks after half a minute, or after coming back from CAREER | ✅ | Confirmed (user, 2026-12-21), the log shows no errors |
| Co-op: a party member's panel in the main lobby | ⬜ | |

## Pistols only after renaming a build

**The problem:** the Cursed loadout shows only pistols, as it should. After you opened the menu of a build (rename,
duplicate, reset), every weapon class was there again.

**The fix:** the mod took that small menu for leaving the weapon list. It now looks at the full screen below it.

| Test | Status | Result |
|---|---|---|
| Cursed loadout: rename a build, go back to the list: still only pistols | ⬜ | |
| The same after duplicate and reset | ⬜ | |

## Operator order

**What we changed:** on the operator screen Nick Cage is beside Doom Slayer, and Hunter Killer is last.

| Test | Status | Result |
|---|---|---|
| Both are in their new places | ⬜ | |

## HUD option in Starting Room

**What we changed:** Starting Room now follows the option "HUD - CVP rework in Standard", as Rogue Run does.
The armor option never touches it.

| Test | Status | Result |
|---|---|---|
| Option On: our HUD (area name, ammo in the weapon circle) | ⬜ | |
| Option Off: the game's own HUD | ⬜ | |

## Start without an armor vest

**What we changed:** in the Cursed modes you start without a vest and buy level 1, 2 and 3 at the armor walls.
Standard and Survival do the same with the option "Armor - CVP rework in Standard".

| Test | Status | Result |
|---|---|---|
| Cursed: no vest at the start, buy level 1, 2 and 3 | ✅ | 2500, 5000 and 10000 Essence (log) |
| Standard and Survival with the option On | ✅ | Confirmed (user and logs, 2026-12-18) |
| Cursed Survival: buy armor | ⬜ | |
| Die and respawn | ⬜ | |
| Continue a saved match: your vest is as you left it | ⬜ | |
| Co-op | ⬜ | See CVP OPTIONS in co-op |

## Self-revive icon

**What we changed:** the self-revive icon sits on your character portrait instead of beside the armor plates.

| Test | Status | Result |
|---|---|---|
| The icon is on the portrait | ✅ | Confirmed in-game |
| Use it, then buy a second one: the icon comes back | ⬜ | |

## CVP OPTIONS in co-op

**How it should work:** the host's options count for the whole match. We are not sure that the HUD option
reaches the other players' screens.

| Test | Status | Result |
|---|---|---|
| Armor option On at the host: every player starts without a vest | ⬜ | |
| HUD option On at the host: the other players see our HUD too | ⬜ | May fail |

## Together with Cursed Reimagined

**How it should work:** both mods can be on. Our armor part stays off then, because that mod has its own start without armor.

| Test | Status | Result |
|---|---|---|
| Your own pistol and melee at the start (Cursed Survival) | ✅ | Full build at spawn |
| A loadout whose first weapon is not a pistol | ⬜ | |
| Armor works their way, and our HUD still shows | ⬜ | |

## Template for a new section

```markdown
## Name of the feature

**The problem:** what went wrong, in one or two sentences.

**The fix:** what the mod does now.

| Test | Status | Result |
|---|---|---|
| What to do and what you should see | ⬜ | |
```
