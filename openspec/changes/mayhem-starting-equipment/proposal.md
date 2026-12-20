# Proposal

## Why

The Cursed modes take your lethal and tactical away and give everyone two Frags. With Mister Peeks Mayhem on, the user wants players to start with the lethal and tactical they chose (2026-12-20).

## What Changes

- In Cursed and Cursed Survival with Mister Peeks Mayhem on, you start with the lethal and tactical of your Zombies loadout.
- The two cards open in Confirm Loadout and Edit Loadout while Mister Peeks Mayhem is chosen.
- Without Mister Peeks Mayhem nothing changes: two Frags, no tactical, both cards locked.

## Capabilities

### New Capabilities
- `mayhem-starting-equipment`: which lethal and tactical a player starts with in the Cursed modes.

### Modified Capabilities

None.

## Impact

- New script `cursed_vanilla_plus_starting_equipment.gsc`, started from `cursed_vanilla_plus.gsc`.
- `lua/cursed_vanilla_plus_menu_loadout_post.lua`: the lock and the padlocks.
- README, feature list, code guide, notes and devlog.
