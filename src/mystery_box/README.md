# Mystery Box

What the box can give: the map's own Wonder Weapon before its quest, the ultra guns of the first
three maps, and in Cursed the same weapon list as in standard.

## Files

| File | Holds |
|---|---|
| `scripts/cursed_vanilla_plus_mystery_box_wonder_weapons.gsc` | The map's own Wonder Weapon in the Mystery Box before its quest, in every Zombies mode (namespace `cvp_mystery_box_wonder_weapons`), started by `init()` |
| `scripts/cursed_vanilla_plus_mystery_box_standard_weapons.gsc` | In Cursed the standard box weapons, no Ballistic Knife (namespace `cvp_mystery_box_standard_weapons`), started by `init()` in the Cursed modes |
| `scripts/cursed_vanilla_plus_paradox_junction_wonder_weapon_quest.gsc` | On Paradox Junction, holding its Wonder Weapon from the box starts its upgrade (namespace `cvp_paradox_junction_wonder_weapon_quest`), started by `init()` |
| `scripts/cursed_vanilla_plus_mystery_box_ultra_guns.gsc` | An ultra rarity BO6 gun in the Mystery Box on the first three maps, with Carry Forward on (namespace `cvp_mystery_box_ultra_guns`), started by `init()` in every Zombies mode; it picks its modes itself |
| `ui/cursed_vanilla_plus_ultra_gun_names_post.lua` | The names of the ultra box guns on the HUD and on their prompt, and the red prompt; reads the dvars `cvp_ultra_gun_names` and `cvp_ultra_gun_carried` |

## Functions: `cursed_vanilla_plus_mystery_box_wonder_weapons.gsc`

The Mystery Box leaves the map's own Wonder Weapon out while one switch is on, `level.GAME_BOX_HIDES_MAP_WONDER_WEAPON`
(set with `magicbox::GAME_HIDE_MAP_WONDER_WEAPON( 1 or 0 )`): then its Wonder Weapon roll uses the general list (Ray
Guns) and the spin leaves the map's weapon out. Every map's Wonder Weapon quest turns it on about 1 s into the
match and off when the quest is done. We turn it off again whenever it is on, with the game's own function. The
box's limits (how many of a weapon may exist at once) stay the game's: none blocks a map's own weapon. In every
Zombies mode. In Survival the other way round: the switch is kept **on**, so the box gives only the Ray Guns; not with
Mister Peeks Mayhem on (`cvp_mister_peeks_mayhem_enabled::is_on()`, asked every second).

| Function | Does |
|---|---|
| `start()` | Called once by `init()` in every Zombies mode, if `level.cvp_box_map_wonder_weapons` is 1. Sets the constants, notes whether this is Survival (with `level.cvp_box_survival_only_ray_guns` on) and starts the watch |
| `cvp_watch_the_box()` | Every second, the whole match: Ray Guns only = Survival and not Mister Peeks Mayhem (logged when it changes); turns the switch off when it is on (with Ray Guns only: on when it is off), logs each time, and logs the switch and the limits when they change |
| `limits_text()` | Log only: every box limit as `<weapon>=<in use>/<limit>` |
| `cvp_weapon_label( item_entry )` | Log only: the name of a map's own Wonder Weapon entry (`zm_sat_item_weapon_ww_<map>`), else `other` |
| `value_text( value )` | Text for the log: only text and numbers are written out, never a hashed name |

## Functions: `cursed_vanilla_plus_mystery_box_standard_weapons.gsc`

In the Cursed modes the box gives the same weapons as in the standard mode. Cursed has its own box,
whose weapon list is the standard one plus the Ballistic Knife. The box reads its list from
`level.GAME_BOX_WEAPON_LIST` at every spin; we put the standard list in, `level.weaponmetadata[ "magicbox_settings" ].weaponitemspawnlist`.

| Function | Does |
|---|---|
| `start()` | Called once by `init()` in the Cursed modes. Sets its constant and, if `level.cvp_box_same_weapons_as_standard` is 1, starts the list watch |
| `cvp_keep_standard_weapon_list()` | Every second, the whole match: once the box's list and the standard one are there, logs whether they are the same (once), and puts the standard one in whenever the box's is another |

## Functions: `cursed_vanilla_plus_paradox_junction_wonder_weapon_quest.gsc`

Holding the map's Wonder Weapon from the box starts its upgrade, in two stages: see the top of the file. Log lines: `BOX Paradox Junction ...`.

| Function | Does |
|---|---|
| `start()` | Called once by `init()` in every Zombies mode. Starts the watch on Paradox Junction (not Directed), with `level.cvp_box_map_wonder_weapons` and `level.cvp_box_weapon_starts_paradox_upgrade` on |
| `cvp_watch_paradox_quest()` | Paradox Junction, not Directed, if `level.cvp_box_weapon_starts_paradox_upgrade` is 1: every second the three checks below, until `level.cvp_paradox_quest_handled` is 1. Every stage writes its log line before the next one runs |
| `cvp_look_at_paradox_quest()` | Logs the quest when it changed: there, started, done, special zombies, weapon built, building off |
| `cvp_paradox_charges()` | How many special zombies charged the workbench, 0 to 3 |
| `cvp_look_at_players_weapons()` | Sets `level.cvp_paradox_weapon_held`; logs the players' weapons when they changed while one holds the Wonder Weapon |
| `cvp_look_at_own_weapons()` | self = a player: adds their primary weapons to the log text, and notes a `sat_ww_mantis_zm`, upgraded or not |
| `cvp_do_next_paradox_stage()` | Quest done by the game -> stop. Weapon held -> stage 1, sets the flag the upgrade waits for. Three special zombies dead and nobody building -> stage 2 |
| `cvp_paradox_weapon_is_being_built()` | 1 while stage 2 must wait: the weapon is being built or lies ready, or a player is at the workbench (10 s at most) |
| `cvp_paradox_workbench()` | The workbench in the future Nuketown, or undefined |
| `cvp_switch_workbench_to_upgrading()` | Stage 2: completes every step not done yet as skipped (`zm_quest::GAME_COMPLETE_STEP_AS_SKIPPED`, as the game does), then the three functions below, and logs the result |
| `cvp_switch_building_off_if_needed()` | When every part was found already the game leaves building on: takes the prompt and the opening away and sets the flag the upgrade's last step waits for |
| `cvp_close_paradox_workbench()` | Closes the workbench when it was left open |
| `cvp_remove_parts_on_workbench()` | Takes away the parts that lie on it |
| `cvp_skip_paradox_quest_step( step )` | One step: counts it as done before, or completes it as skipped |
| `cvp_flag_text( flag_name )` | A level flag as `1`, `0`, or `-` when the map has no such flag |

## Functions: `cursed_vanilla_plus_mystery_box_ultra_guns.gsc`

How the box, the item notes and the damage work: `docs/NOTES.md`, "Ultra guns in the Mystery Box". The XM4 below
stands for each of the three guns.

| Function | Does |
|---|---|
| `start()` | Called once by `init()` in every Zombies mode. Stops unless `level.cvp_ultra_box_weapons` is 1, the mode has ultra guns and the map has one; then starts `cvp_add_the_gun_to_the_box` |
| `cvp_mode_has_ultra_guns()` | True in standard, Directed, Cursed, Mister Peeks Mayhem and Starting Room |
| `cvp_choose_gun_for_this_map()` | Sets the gun, its box item, its two names and its damage number for this map; false on other maps |
| `cvp_add_the_gun_to_the_box()` | Waits up to 10 s for the gun to load (Carry Forward) and checks its box item exists, then registers the spin, item, pickup, swap and drop hooks, the carried-gun watch and the damage function |
| `cvp_gun_is_in_the_game()` | False when the gun comes back as "none", so Carry Forward is off |
| `cvp_on_spin( player, forced_rarity, is_respin )` | The box asks it before it chooses: no roll if you carry the gun or something else decides the spin; on a hit it forces our item, and with a normal XM4 held answers with the box's own list |
| `cvp_box_has_forced_item()` | True when a quest, event or test already decides the spin |
| `cvp_roll_hits( round )` | One roll against the chance of the round. Also given to the test tool as `level.cvp_ultra_roll_function` |
| `cvp_round_now()`, `cvp_chance_for_round( round )` | The round, and the chance in percent: 3, 4 or 5 (settings `level.cvp_ultra_chance_...`) |
| `cvp_follow_the_spin( player )`, `cvp_gun_lies_in_the_box()` | Clears the forced item a frame later and logs whether the gun lay in the box |
| `cvp_on_item_announced( params )` | Before the game makes an item of the gun: the plain gun instead of the Zombie Build, and rarity 5 for the prompt |
| `cvp_is_box_with_the_gun()` | True for the box, a gun knocked out of it, or our own drop |
| `cvp_make_item_ultra( item, player, where )` | Writes rarity 5 and no attachments into the item's notes |
| `cvp_on_weapon_pickup( item, weapon )` | Wraps the game's pickup function; keeps the gun ultra |
| `cvp_set_the_damage()`, `cvp_damage_of_a_hit( hit )` | Puts our function in the game's per-gun damage list; multiplies bullet hits of the ultra one by `level.cvp_ultra_damage`, after any earlier function |
| `cvp_watch_the_swap( new_weapon )`, `cvp_drop_the_gun_if_it_is_gone(...)`, `cvp_make_the_dropped_gun(...)`, `cvp_on_gun_dropped( params )` | A swapped-away gun the game made no item for is put on the ground by us, Pack-a-Punch kept |
| `cvp_on_upgrade_bought( params )` | The player paid at the Pack-a-Punch machine. Only where the machine takes the gun (Mister Peeks Mayhem) and only for the ultra one: remembers it and lowers its rarity to legendary, so that the game can make an item of it |
| `cvp_is_item_of_the_machine( spawnoptions )`, `cvp_make_machine_item_look_right( spawnoptions )` | The item in the machine: red look, and the packed gun if the machine has an empty weapon |
| `cvp_is_our_gun_from_the_machine( item, weapon )`, `cvp_take_the_gun_from_the_machine( item, weapon )` | At the pickup from the machine: rarity 5 again, and the packed gun if the item is empty |
| `cvp_packed_gun( pap_level )`, `cvp_is_empty_weapon( weapon )` | The plain gun packed by the game's own function; true for the weapon "none" |
| `cvp_follow_the_carried_gun()`, `cvp_tell_the_screen()` | Writes the name of the carried ultra gun to the dvar `cvp_ultra_gun_carried` |
