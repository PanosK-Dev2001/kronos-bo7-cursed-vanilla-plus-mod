# Proposal

## Why

Totenreich, Kowakujo and Rex Infernus have ultra rarity guns that come from the Mystery Box, with strength close to a Wonder Weapon. Ashes of the Damned, Astra Malorum and Paradox Junction, the first three maps, never got one. The user wants one for each of them, taken from Black Ops 6 (the user's decision, 2026-12-21).

## What Changes

- **One new ultra gun per map, only from the Mystery Box:**

  | Map | Gun |
  |---|---|
  | Ashes of the Damned | XM4 |
  | Astra Malorum | Krig C |
  | Paradox Junction | Maelstrom |

- **Only with Kronos's Carry Forward on.** The BO6 guns are not in the game without it. With it off, these maps stay exactly as they are: no other gun takes the place (the user's decision).
- **The gun:** ultra rarity, no attachments, can be Pack-a-Punched, and as strong as the ultra guns of the other maps.
- **The chance** follows the game's own box tables for map-only guns: 1 spin in 100 up to round 15, 2 up to round 35, 3 after that.
- **Modes:** standard, Directed, Cursed, Mister Peeks Mayhem and Starting Room.
- **Not changed:** Survival and Cursed Survival, also with Mister Peeks Mayhem (proposed, the user can still change it); Rogue Run, which has no box; the three later maps; Multiplayer.
- **Not part of this:** hiding BO6 guns from the weapon lists. With Carry Forward on, the normal XM4, Krig C and Maelstrom can still be picked in the loadout. Only the ultra version is special.

## Capabilities

### New Capabilities
- `ultra-box-weapons`: which map's Mystery Box gives which ultra gun, when, how often, and what that gun is like.

### Modified Capabilities

None. `mystery-box-wonder-weapons` keeps its rules: the new guns are not Wonder Weapons, and the chance for a Wonder Weapon stays the game's own.

## Impact

- New script `mod/cursed_vanilla_plus/scripts/cursed_vanilla_plus_ultra_box_weapons.gsc`, started from `init()` in `cursed_vanilla_plus.gsc`, with its settings there.
- `tools/test_tools`: a new switch that makes every spin give the map's ultra gun.
- Needs Kronos's Carry Forward, which turns parties off: no co-op with these guns for now.
- README, `docs/FEATURES.md`, code guide, notes, devlog, the testing list and the scope lines of `CLAUDE.md`.
