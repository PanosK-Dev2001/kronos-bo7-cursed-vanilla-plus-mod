# Zombie Builds

Where your saved Zombie Builds count: weapons picked up from the ground or knocked out of the Mystery Box, and the camos and
reticles of BO6 weapons.

## Files

| File | Holds |
|---|---|
| `scripts/cursed_vanilla_plus_bo6_zombie_build_reticles.gsc` | Puts the reticle on the player's BO6 Zombie Builds, in every Zombies mode (namespace `cvp_bo6_zombie_build_reticles`), started by `init()` |
| `scripts/cursed_vanilla_plus_weapon_pickup_zombie_builds.gsc` | Weapons picked up from the ground get the player's full Zombie Build, in every Zombies mode (namespace `cvp_weapon_pickup_zombie_builds`), started by `init()` |
| `scripts/cursed_vanilla_plus_mystery_box_drop_zombie_builds.gsc` | A weapon you knock out of the Mystery Box lies on the ground with your Zombie Build, in every Zombies mode (namespace `cvp_mystery_box_drop_zombie_builds`), started by `init()` |
| `ui/cursed_vanilla_plus_bo6_zombie_build_camos_and_reticles_post.lua` | Adds the camo and reticle to the BO6 Zombie Builds Kronos keeps, so BO6 weapons from the box and the ground have them |

## Functions: `cursed_vanilla_plus_bo6_zombie_build_reticles.gsc`

The match half of the reticles, in every Zombies mode. Kronos gives every BO6 build the reticle "none" and skips the `@r`
entries our menu file writes, so we write them into the builds (`favoriteweapons`), the way Kronos does with the camo.
The game builds the weapon you start with from the loadout; we swap that one for the build as soon as the builds
are there (about 4 seconds in). Settings: `level.cvp_bo6_build_reticles`, `level.cvp_bo6_starting_weapon_reticle`. Log lines: `RETICLE ...`. The loops keep their counters in `level.` fields and use no `foreach` (see the armor rules).

| Function | Does |
|---|---|
| `start()` | Called once by `init()`: constants, starts the loop |
| `cvp_read_reticles_if_changed()`, `cvp_read_reticles()`, `cvp_read_entry( entry )`, `cvp_setting_text( index )` | Read the `@r` entries of Kronos's 40 settings, again when they change |
| `cvp_keep_reticles_on_builds()`, `cvp_put_reticles_on_all_players()`, `cvp_put_reticles_on_builds()` | Every second (four times a second in the first 10 seconds): all players, all builds with a reticle |
| `cvp_put_reticle_on_build( weapon_mp_name )` | Writes the reticle into the build, nothing more |
| `cvp_check_starting_weapon()` | At every check, per player: waits for the builds, then swaps the starting weapon once per match |
| `cvp_find_starting_weapon()` | The first weapon you carry that has a saved reticle, in hand or not |
| `cvp_swap_starting_weapon()` | Takes the weapon and gives the build, with its ammo and rarity, as the game does in Kowakujo's Easter egg "roll" |
| `cvp_reason_not_to_swap( old_weapon, new_weapon )` | Leaves it alone when more than the reticle would change: charm, stickers, fewer attachments, akimbo, Pack-a-Punched |
| `cvp_is_usable_weapon( candidate_weapon )` | Helper |

## Functions: `cursed_vanilla_plus_weapon_pickup_zombie_builds.gsc`

Every pickup of a weapon runs `item_weapon::function_5be1bc100827adc7` on the player. Before it gives the weapon, it asks
the shared function `"favorite_builds"` / `GAME_WHICH_WEAPON_TO_PICK_UP` ( item, weapon ) and goes on with the item and weapon it gets
back. The game leaves that slot empty; we fill it. Pack-a-Punch level, rarity and ammo are put on the weapon after
that, from the item. A weapon that another player dropped, or knocked out of the Mystery Box, has that player's
attachments, so whoever picks it up gets their own full build instead. In every Zombies mode.

| Function | Line | Does |
|---|---|---|
| `start()` | 45 | Called once by `init()` in every Zombies mode, if `level.cvp_picked_up_weapons_use_zombie_build` is 1. Keeps a function another mod put in the slot (we call it first), puts ours in, logs it |
| `cvp_on_weapon_pickup( item, weapon )` | 63 | The slot function (`self` = player). Logs the pickup, asks `cvp_reason_to_leave_alone()`, builds the full build with `level.cvp_build_with_zombie_build_function` (the game's own build call if that is missing), and gives it back unless it could not be made, is already the weapon, or has an Easter egg charm. Always returns `[ item, weapon ]`: the game uses both |
| `cvp_reason_to_leave_alone( item, weapon )` | 135 | Why a weapon stays as it is: no build (Wonder Weapons have none), quest weapon, Astra Malorum relic weapon, not a dropped weapon (a quest's or a wallbuy's), from the Pack-a-Punch machine, Pack-a-Punched, carousel weapon, Easter egg charm. `undefined` = it may get the build |
| `has_easter_egg_charm( weapon )` | 179 | The weapon has one of the four charms the Kowakujo Easter egg "roll" counts. Also asked by the box drops |
| `cvp_log_pickup( item, weapon )` | 197 | Log only: one line with what the weapon on the ground carries |
| `cvp_value_text( value )` | 239 | Text for the log: only text and numbers are written out, never a hashed name |

## Functions: `cursed_vanilla_plus_mystery_box_drop_zombie_builds.gsc`

The weapon in the box and the one on the ground are two items of the game. Into the first it puts your build, into the second nothing, so that one got other attachments
and no camo. Just before the game makes an item it calls `"item_spawn_begin"` with the item's options. We put your build into `spawnoptions.weapon`, as the game does for the box.
Log lines: `BOX DROP ...`.

| Function | Does |
|---|---|
| `start()` | Called once by `init()` in every Zombies mode, if `level.cvp_box_drops_use_zombie_build` is 1. Adds our function to the callback |
| `cvp_on_item_announced( params )` | `self` = what makes the item. Only for a weapon that the box puts on the ground: builds the Zombie Build of the player who opened the box. Left alone: no build, an ultra gun, an Easter egg charm |

## Functions: `cursed_vanilla_plus_bo6_zombie_build_camos_and_reticles_post.lua`

Every 2 s in the menus. The text format of Kronos's settings is at the top of the file and in `docs/NOTES.md`.

| Function | Does |
|---|---|
| `log_once`, `key`, `setting_hash` | Helpers; hashes are made once and kept |
| `read_settings()`, `read_builds( texts )` | The 40 settings, and the same as a list of weapons with their entries |
| `PARTS` | What we add to a build: camo (`@c`) and reticle (`@r`), each with the game function that gives it |
| `read_saved_build( weapon, place, part )` | The camo or reticle the game keeps in a saved build; nil when that place holds another weapon |
| `fix_part( build, part )`, `fix_build( build )` | Adds, changes or removes the entry of one part, or of both; true when something changed |
| `settings_text( builds )`, `write_settings( old, new )` | Shares the builds out over the settings (900 characters each), writes the changed ones and tells Kronos's Lua to read again |
| `check_builds()`, `check_again()` | One round; if the game refuses the text, the old text goes back and the file stops |
