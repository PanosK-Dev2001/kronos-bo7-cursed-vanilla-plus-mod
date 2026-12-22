# Smoke Grenade

The Smoke Grenade in every Zombies mode: from loot, at the workbench, in the loadout menu, and
its medal.

## Files

| File | Holds |
|---|---|
| `cursed_vanilla_plus_smoke_grenade.gsc` | The Smoke Grenade from random loot and the workbench, and its medal, in every Zombies mode (namespace `cvp_smoke_grenade`), started by `init()` |
| `cursed_vanilla_plus_menu_smoke_grenade_post.lua` | The Smoke Grenade in the tactical list of the Zombies loadout, with our description |
| `cursed_vanilla_plus_menu_smoke_medal_post.lua` | "Smoked Out" on the Medal Collection screen |
| `cursed_vanilla_plus_smoke_workbench_post.lua` | The Smoke Grenade's tile at the workbench |

## Functions: `cursed_vanilla_plus_smoke_grenade.gsc`

| Function | Does |
|---|---|
| `start()` | Constants and the two callbacks, unless `level.cvp_smoke_grenade` is 0 |
| `cvp_on_item_drop( params )` | Random loot only: an item with a count is a quest's or a player's, left alone. A common tactical becomes smoke with `level.cvp_smoke_drop_percent` |
| `cvp_on_workbench_purchase( channel, number )` | Our tile's number: the game's own Stun Grenade purchase, with the Smoke Grenade as the item |
| `cvp_number_of_stun_grenade( menu_name )` | Finds that purchase in the game's workbench list |
| `cvp_bring_back_smoked_out_medal()` | Waits for the game's medal list and adds "Smoked Out", which standard and Cursed leave out |

Its three Lua files use the fix runner; the comment at the top of each says which game functions it hooks and why.
