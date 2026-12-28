# Proposal

## Why

At the bottom right of the map selection the game has a box with the rewards of a map: Intel, quest rewards, challenges. In the real game every mode has it. In Kronos it is missing in Rogue Run, Starting Room, Cursed Survival and five Survival maps, so a player cannot see what there is to earn (the user, 2026-12-28).

## What Changes

- **The box shows in Rogue Run too,** with the game's own rewards of that map.
- **No box in Survival and Cursed Survival,** also not on the three maps that have one today (the user, 2026-12-28: "Hidden"). We have nothing to unlock there.
- **Two new switches, the "CVP Unlocks",** in a category of their own in the settings' Debug Options: Unlock Rogue Run Rewards and Unlock Zombies Intel. On at first, as the mod works today (the user, 2026-12-28).
  - On: the rewards show as completed.
  - Off: they show as not completed. Intel shows the real progress, because Kronos counts it. Those of Rogue Run stay empty: Kronos does not count them.
- **Rogue Run Rewards can be mixed** (the user, 2026-12-28): Off, On or Custom, with a switch per permanent upgrade under Show More, as the game's HUD Widget Visibility.
- **The switches count in matches too** (the user, 2026-12-28): with Intel off, the Intel you have not found lies on the maps again. With Rogue Run off, you start without the eight permanent upgrades.
- **No box in Starting Room either,** as in Kronos (the user, 2026-12-28): the same case as Survival, we have nothing to unlock there.
- **Not in this first draft:** counting the progress of the other rewards ourselves, and handing out rewards.
- **Nothing is written into the player's save,** as decided before.

## Capabilities

### New Capabilities
- `map-rewards-box`: in which modes the box shows, and what it shows with the unlock switches on and off.
- `cvp-unlocks`: the two switches, where they are, and what they do in matches.

### Modified Capabilities

- `rogue-run-upgrades`: the upgrades follow the switch.

## Impact

- A new menu file in `src/menus/lobby/` for the box itself.
- The CVP OPTIONS file gets the two switches, since it already saves such settings. The Debug Options page file shows them.
- `src/cursed_vanilla_plus.gsc` and the game mode rules: start the Intel and Rogue Run parts only when their switch is on.
- `src/menus/intel/ui/cursed_vanilla_plus_intel_unlocked_in_menus_post.lua`: its fixed settings follow the switches.
- `tools/reward_table_reader/`: a new tool that writes the game's reward table to the log. Changes nothing.
- README, `docs/DECISIONS.md`, `docs/FEATURES.md`, `docs/NOTES.md`, `docs/TESTING.md`.
