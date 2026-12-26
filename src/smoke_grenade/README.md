# Smoke Grenade

The Smoke Grenade in every Zombies mode: from loot, at the workbench, in the loadout menu, and
its medal.

## Files

| File | Holds |
|---|---|
| `scripts/cursed_vanilla_plus_smoke_grenade_drops.gsc` | One in four common tacticals from random loot is a Smoke Grenade |
| `scripts/cursed_vanilla_plus_smoke_grenade_workbench.gsc` | Sells the Smoke Grenade at the workbench |
| `scripts/cursed_vanilla_plus_smoke_grenade_medal.gsc` | Gives the medal "Smoked Out" |
| `ui/cursed_vanilla_plus_smoke_grenade_loadout_post.lua` | The Smoke Grenade in the tactical list of the Zombies loadout, with our description |
| `ui/cursed_vanilla_plus_smoke_grenade_medal_tile_post.lua` | Shows "Smoked Out" on the Medal Collection screen |
| `ui/cursed_vanilla_plus_smoke_grenade_workbench_tile_post.lua` | The Smoke Grenade's tile at the workbench |

The three scripts are started by `init()` in every Zombies mode, unless `level.cvp_smoke_grenade` is 0. The namespace is `cvp_` and the file name.

## Functions: `cursed_vanilla_plus_smoke_grenade_drops.gsc`

| Function | Does |
|---|---|
| `start()` | Constants and the callback for items on the ground |
| `cvp_on_item_drop( params )` | Random loot only: an item with a count is a quest's or a player's, left alone. So is a zombie's drop that `zombie_drops` has stopped. A common tactical becomes smoke with `level.cvp_smoke_drop_percent` |

## Functions: `cursed_vanilla_plus_smoke_grenade_workbench.gsc`

| Function | Does |
|---|---|
| `start()` | Constants and the callback for purchases |
| `cvp_on_workbench_purchase( channel, number )` | Our tile's number: the game's own Stun Grenade purchase, with the Smoke Grenade as the item |
| `cvp_number_of_stun_grenade( menu_name )` | Finds that purchase in the game's workbench list |

## Functions: `cursed_vanilla_plus_smoke_grenade_medal.gsc`

| Function | Does |
|---|---|
| `start()` | Starts the function below |
| `cvp_bring_back_smoked_out_medal()` | Waits for the game's medal list and adds "Smoked Out", which standard and Cursed leave out |

## The UI files

The three Lua files use the menu fixes loader; the comment at the top of each says which game functions it hooks and why.
