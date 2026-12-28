# Zombies Intel

All intel is open in the menus, so none lies on the maps any more. The script is the second half:
it works during a match, but belongs to the same feature.

Both work only while "Unlock Zombies Intel" is on (Debug Options page of the settings; On until the player turns it off).

## Files

| File | Holds |
|---|---|
| `scripts/cursed_vanilla_plus_intel_remove_from_maps.gsc` | No Zombies Intel on the maps, in every Zombies mode (namespace `cvp_intel_remove_from_maps`), started by `init()` |
| `ui/cursed_vanilla_plus_intel_unlocked_in_menus_post.lua` | All Zombies Intel open in the menus |

## Functions: `cursed_vanilla_plus_intel_remove_from_maps.gsc`

How the game places intel: `docs/NOTES.md`, "Zombies Intel".

| Function | Does |
|---|---|
| `start()` | Called once by `init()` in every Zombies mode; acts if `level.cvp_no_intel_on_maps` is 1 |
| `cvp_take_over_question()` | Waits until the game registered its shared function `get_intel_collected`, puts `cvp_has_intel` in its place and empties the game's list of places for intel |
| `cvp_has_intel( intel_name )` | "Does this player have this piece?": always yes |

## Functions: `cursed_vanilla_plus_intel_unlocked_in_menus_post.lua`

One fix with only an `own_answer`: the game's `ZMIntelUtils[0x22db6014e3035dfc]()`, "is all intel unlocked?", always says
no; we say yes. `ZMIntelUtils[0xfca24e6bb4f19e9e]( saved, name )`, which the Intel screens ask for each piece, starts with
that question. Nothing is written.

`show_as_complete( place_name, place, full_values_for )` makes the three fixes of the reward box in one place: no lock, a full
bar, 100 percent (`MAP_REWARD`). Each game function gives back the function the box calls for its value; we put ours around that one.
There are two places: `INTEL_SCREEN` (no map chosen yet: the game's own value) and `CHALLENGES_PANEL`, the panel at map selection
and in the lobby. Every other kind of reward keeps the game's values; those of Rogue Run are in
`src/menus/lobby/cursed_vanilla_plus_map_rewards_box_post.lua`. Offline test: `test_intel_unlocked_in_menus.lua` (17 checks).
