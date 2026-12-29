# Code guide

What all files share: the naming rules, what happens during a match and when, the variables, and the
rules any rewrite must keep.

**What each file and function does** is explained next to the code: every folder in `src/` has a README.
Start at [src/README.md](../src/README.md), which lists the folders.

## The start: `cursed_vanilla_plus.gsc`

| Function | Does |
|---|---|
| `__init__system__()` | `autoexec`: registers the system so `init()` runs during level load |
| `init()` | Settings, mode, HUD dvars off. Stops outside Zombies. Then starts the debug log and the lists below |
| `cvp_start_in_every_zombies_mode()` | What runs in every Zombies mode |
| `cvp_start_in_rogue_run()` | What runs only in Rogue Run |
| `cvp_start_in_cursed_modes()` | What runs only in Cursed, Cursed Survival and Mister Peeks Mayhem |
| `cvp_start_armor_in_standard_modes()` | In the standard mode and Survival: starts the armor part when the armor option is on; with it off, only for a match saved without a vest |

## Naming rules

The bar: someone who knows Black Ops 7 and basic coding should understand
every name without knowing the engine.

- **File names** say the thing first, then what is special about it: `armor_no_starting_vest`,
  `ammo_crate_prices`. The rules: `src/README.md`, "Names".
- **Our names** use `snake_case` and full words, and start with `cvp_`
  (Cursed Vanilla Plus; `sld_` in the diagnostic tool), so they never
  clash with the game or other mods on the shared `level` / player objects.
- **Constants** (mode names, weapon names, timings) are `level.cvp_...` fields
  set once: settings in `cvp_settings::set_all()`, mode names in `cvp_game_mode_rules::start()`,
  the rest in the `start()` of the file that uses them. GSC has no `const` keyword that we've seen
  compile, so this is the substitute: change a value there, nowhere else.
- **Names we can't change** (the game's, Kronos's, and
  hashed `var_...` / `function_...` names). A hashed one gets a label, `GAME_...`, in `src/core/scripts/game_names.gsc`:
  the scripts write the label, and the build fills in the hash. The others get a comment saying what
  they are in plain terms. The tables below list them all.
- **The Lua files** follow the same rules. Their names are `local`, so they
  need no `cvp_`; constants are `UPPER_CASE` at the top of the file. The list
  at the top of the menu file explains the game functions it uses.

## Timeline of one match

```
t = 0       init()                              settings, mode names, HUD dvars off; Zombies check: debug log, cvp_start_in_every_zombies_mode(); then Rogue Run, the Cursed modes, or the armor option in standard
t = 0       cvp_starting_pistol_and_melee::start()       Cursed modes: weapon names, spawn callback, the two hook threads below
t = 0       cvp_weapon_pickup_zombie_builds::start()   every Zombies mode: our function goes into the game's empty pickup slot
t = 0       cvp_mystery_box_drop_zombie_builds::start()   every Zombies mode: listens for items the game is about to make
t = 0       cvp_mystery_box_wonder_weapons::start()     every Zombies mode: starts the box watch below
t = 0       cvp_zombie_drops::start()                every Zombies mode: our function goes in the place of the game's before a zombie's loot is rolled (Cursed modes, or the option)
t ≈ 1 s     cvp_watch_the_box()                 the map's quest has turned the box switch on -> we turn it off (then every 1 s)
later       cvp_do_next_paradox_stage()         Paradox Junction: a player holds its Wonder Weapon -> its upgrade can start; third special zombie dead -> the workbench upgrades instead of builds
t ≈ 0.1 s   cvp_hook_loadout_built_callback()   wraps the game's "loadout built" callback
t ≈ 0.1 s   cvp_hook_add_base_attachments()     wraps level.addbaseattachments
t ≈ 0.2 s   cvp_on_loadout_built()              game builds the loadout -> remember pistol + melee
t ≈ 0.2 s   cvp_on_player_spawned()             player spawns -> arm the one-time swap (5 s window)
t ≈ 1.2 s   cvp_on_add_base_attachments()       game builds the 1911 / knife
                -> cvp_swap_weapon() -> build_with_zombie_build()   return the chosen weapon instead
t = 0       cvp_melee_critical_kill_essence::start()          our points change function goes into the game's slot
t ≈ 1 s     cvp_put_ours_back_if_replaced()     Ashes of the Damned: the map's function takes the slot -> ours back on top (then every 1 s)
t = 0       cvp_gobblegum_power_up_drops::start()          checks every 1 s: each of the six GobbleGums gets our function once its entry is there
t ≈ 1 s     cvp_change_gum_if_there()           Who's Keeping Score and Power Keg appear and get ours
t = 0       cvp_mystery_box_standard_weapons::start()   Cursed: starts the list watch below
t ≈ 1 s     cvp_keep_standard_weapon_list()     the box has filled in Cursed's own weapon list -> we put the standard one in (then every 1 s)
later       cvp_on_zombie_killed()              melee kill -> note critical / kind; then the game's callback ->
                cvp_points_change()             +20 (times Double Points) for a critical melee kill, then the map's function
later       cvp_drop_power_up()                 a power-up GobbleGum is used -> the game's drop in front of the player
later       cvp_on_item_announced()             a weapon is knocked out of the Mystery Box -> it lies there with the build of the player who opened the box
later       cvp_on_weapon_pickup()              a weapon picked up from the ground -> the player's full build, unless it must stay as it is
t ≈ 1.3 s   cvp_starting_lethal_and_tactical: cvp_wait_and_give()   Mister Peeks Mayhem: two frames after the knife -> your own lethal and tactical
t = 0       cvp_smoke_grenade_drops, _workbench, _medal::start()   every Zombies mode: listen for loot and workbench purchases, wait for the medal list
later       cvp_on_item_drop()                  random loot gives a common tactical -> one in four becomes a Smoke Grenade
t = 0       cvp_mystery_box_ultra_guns::start()      the first three maps, with Carry Forward on: waits up to 10 s for the BO6 gun, then hooks the box, items, pickup, swaps and damage
later       cvp_on_spin()                       a box spin -> our roll; on a hit the box gives the map's ultra gun
later       cvp_damage_of_a_hit()               a bullet of the ultra gun hits a zombie -> times level.cvp_ultra_damage
later       cvp_debug_log_game::on_pack_a_punch()    Pack-a-Punch -> log only
every 1 s   cvp_debug_log_game::save_every_second()  writes the debug log if anything changed
```

## Variables

### Constants (set once)

Settings are set in `cvp_settings::set_all()`, mode names in `cvp_game_mode_rules::start()`, weapon names in
`cvp_starting_pistol_and_melee::start()`. The others say where.

| Variable | Value | Meaning |
|---|---|---|
| `level.cvp_debug` | `1` | Setting: 1 = write the debug log |
| `level.cvp_critical_melee_kill_essence` | `150` | Setting: Essence for a critical melee kill, before Double Points |
| `level.cvp_power_up_gums_drop_in_front` | `1` | Setting: 1 = six GobbleGums drop their power-up in front of you |
| `level.cvp_picked_up_weapons_use_zombie_build` | `1` | Setting: 1 = a weapon picked up from the ground gets your full Zombie Build (every Zombies mode) |
| `level.cvp_box_drops_use_zombie_build` | `1` | Setting: 1 = a weapon you knock out of the Mystery Box lies on the ground with your Zombie Build (every Zombies mode) |
| `level.cvp_box_map_wonder_weapons` | `1` | Setting: 1 = the Mystery Box can give the map's own Wonder Weapon before its quest is done (every Zombies mode) |
| `level.cvp_box_survival_only_ray_guns` | `1` | Setting: 1 = in Survival the box keeps the map's own Wonder Weapon out (Ray Guns only), not with Mister Peeks Mayhem |
| `level.cvp_box_same_weapons_as_standard` | `1` | Setting: 1 = in Cursed the box gives the same weapons as in the standard mode (no Ballistic Knife) |
| `level.cvp_box_weapon_starts_paradox_upgrade` | `1` | Setting: 1 = on Paradox Junction, a player holding its Wonder Weapon (from the box) starts its upgrade, and the workbench builds until the third special zombie is dead (not in Directed) |
| `level.cvp_paradox_charges_needed`, `level.cvp_paradox_max_seconds_bench_in_use` | `3`, `10` | Special zombies until stage 2, and how long stage 2 waits for a player at the workbench (set in the Paradox Junction quest file) |
| `level.cvp_paradox_map`, `level.cvp_paradox_wonder_weapon` | `"zm_sat_mantis"`, `"sat_ww_mantis_zm"` | Paradox Junction and its Wonder Weapon (set in the Paradox Junction quest file) |
| `level.cvp_seconds_until_paradox_check` | `5` | Seconds between finishing the Paradox quest and the log line that checks it (set in the Paradox Junction quest file) |
| `level.cvp_seconds_between_list_checks` | `1` | How often we look at the box's weapon list (set in the box standard weapons file) |
| `level.cvp_seconds_between_box_checks` | `1` | How often we look at the box switch (set in the box file) |
| `level.cvp_seconds_between_paradox_checks` | `1` | How often we look at the Paradox Junction quest (set in its file) |
| `level.cvp_survival_mode_marker` | `"survival"` | In the name of the Survival gametypes (`zm_rb_survival`, `zm_rb_r_mod_survival`) (set in the box file) |
| `level.cvp_zombies_mode_marker` | `"zm_"` | In the name of every Zombies gametype, in no Multiplayer one |
| `level.cvp_max_pickups_logged` | `40` | Pickups logged per match at most (set in the picked-up weapons file) |
| `level.cvp_seconds_between_gum_checks` | `1` | How often we look for the GobbleGum entries (set in the GobbleGum file) |
| `level.cvp_melee_means_of_death` | `"MOD_MELEE"` | The game's name for a melee kill (set in the melee file) |
| `level.cvp_cursed_melee_kill_essence` | `130` | What Cursed gives for every melee kill (set in the melee file) |
| `level.cvp_melee_macchiato` | `#"m_mod_closing_argument"` | The Melee Macchiato augment (set in the melee file) |
| `level.cvp_seconds_between_points_change_checks` / `level.cvp_max_points_change_rewraps` | `1` / `5` | How often we check the slot, and how often at most we put ours back (set in the melee file) |
| `level.cvp_mode_cursed` | `"zm_rb_r_mod"` | Cursed |
| `level.cvp_mode_cursed_survival` | `"zm_rb_r_mod_survival"` | Cursed Survival |
| `level.cvp_rogue_run_all_upgrades` | `1` | Setting: 1 = every player owns the eight permanent upgrades of Rogue Run |
| `level.cvp_rogue_run_no_perk_machines` | `1` | Setting: 1 = in Rogue Run a perk machine that switches itself on again is switched off |
| `level.cvp_seconds_after_game_turns_shops_off` / `level.cvp_seconds_between_perk_machine_checks` | `5` / `0.5` | When the Rogue Run perk machine checks start, and how often they run (set in the Rogue Run shops file) |
| `level.cvp_perk_machines_switched_off_again` | `0` and up | How many times a perk machine was switched off again, for the log (set in the Rogue Run shops file) |
| `level.cvp_rogue_run_perk_machine_checks_running` | `1` once running | The perk machine checks have started (set in the Rogue Run shops file, read by the power file) |
| `level.cvp_rogue_run_power_on_at_start` | `1` | Setting: 1 = Rogue Run on Ashes starts with all three generators on (needs `level.cvp_rogue_run_no_perk_machines`) |
| `level.cvp_wunderfizz_round` | `25` | Setting: the round Der Wunderfizz comes in; 0 = the game's own rule |
| `level.cvp_wunderfizz_perks_out_of_reach` | `100` | Bought perks (plus one per player) that would bring it early. Never 0: the game then stops counting them for the saved match |
| `level.cvp_zombie_drops_no_equipment` | `1` | Setting: 1 = killed zombies drop no lethals, tacticals and scorestreaks in the Cursed modes, elsewhere with the option |
| `level.cvp_stopped_drops_to_salvage_percent` | `50` | Setting: how many in 100 of the stopped drops become a salvage pile |
| `level.cvp_stop_this_drop` | `0` / `1` | 1 = the item that is about to drop is stopped. Written for every item (set in the zombie drops file, read by the Smoke Grenade drops file) |
| `level.cvp_ultra_box_weapons` | `1` | Setting: 1 = an ultra BO6 gun in the box on the first three maps, with Carry Forward on |
| `level.cvp_ultra_chance_early_rounds`, `_middle_rounds`, `_later_rounds` | `3`, `4`, `5` | Setting: how often a spin gives the ultra gun, in percent: rounds 1 to 15, 16 to 35, and from 36 |
| `level.cvp_ultra_damage_commando`, `_unbalanced`, `_galils_wrath` | `2` | Setting: times the game's own damage of each ultra gun; 2 = about 2.5 times legendary |
| `level.cvp_ultra_weapon`, `_item_name`, `_gun_name`, `_gun_name_packed`, `_damage` | per map | The map's ultra gun, set by `cvp_choose_gun_for_this_map` |
| `level.cvp_ultra_roll_function` | function | Our roll, for the test tool |
| `level.cvp_ashes_map` / `level.cvp_max_seconds_waiting_for_power_quest` / `level.cvp_seconds_until_power_check` | `"zm_sat_firefly"` / `60` / `10` | Ashes of the Damned, how long to wait for its power quest, and when the second power log line comes (set in the power file) |
| `level.cvp_mode_rogue_run` | `"zm_rb_echo"` | Rogue Run: follows the HUD option, never the armor option |
| `level.cvp_mode_starting_room` | `"zm_rb_startroom"` | Starting Room: follows the HUD and Wunderfizz options, never the armor and zombie drops options |
| `level.cvp_mode_directed` | `"zm_guided"` | Directed: always the game's own HUD |
| `level.cvp_mode_standard`, `level.cvp_mode_survival` | `"zm_rb"`, `"zm_rb_survival"` | Standard and Survival: the armor part only with the armor option of CVP OPTIONS |
| `level.cvp_mode_mister_peeks_mayhem` | `"zm_rb_rh_mod"` | Mister Peeks Mayhem |
| `level.cvp_weapon_1911` | `"sat_pi_alcor"` | The forced pistol |
| `level.cvp_weapon_knife` | `"sat_me_knife"` | The forced melee |
| `level.cvp_pistol_prefix_bo7` / `_bo6` | `"sat_pi_"` / `"t10_pi_"` | Pistol name prefixes |
| `level.cvp_melee_prefix_bo7` / `_bo6` | `"sat_me_"` / `"t10_me_"` | Melee name prefixes |
| `level.cvp_not_a_pistol` | `"raygun"` | Wonder Weapon, never a pistol pick |
| `level.cvp_not_a_melee` | `"fists"` | Never a melee pick |
| `level.cvp_swap_window_seconds` | `5` | Swap only within this long after spawning |
| `level.cvp_max_frames_waiting_for_game_hook` | `600` | How long to wait for a function or value of the game to exist (several files use it) |
| `level.cvp_seconds_per_script_frame` | `0.05` | The shortest wait of a game script |
| `level.cvp_rarity_legendary`, `level.cvp_rarity_ultra` | `4`, `5` | Rarities of a weapon, the game's own numbers |
| `level.cvp_bo6_setting_name`, `level.cvp_bo6_setting_count` | `"kronos_bo6_zmb"`, `40` | The settings in which Kronos keeps BO6 Zombie Builds, and our lobby options |
| `level.cvp_ultra_early_rounds_end`, `level.cvp_ultra_middle_rounds_end` | `15`, `35` | The last round with `level.cvp_ultra_chance_early_rounds`, and the last with `level.cvp_ultra_chance_middle_rounds` (set in the ultra gun file) |
| `level.cvp_debug_store` | `"cursed_vanilla_plus"` | Debug log folder under `cod25/kronos/` (set in the debug log file) |
| `level.cvp_debug_max_lines` | `200` | Debug log size cap (set in the debug log file) |

### Level (shared, one per match)

| Variable | Set by | Meaning |
|---|---|---|
| `level.cvp_gametype` | `cvp_game_mode_rules::start` | Current gametype string |
| `level.cvp_log_lines`, `level.cvp_log_has_unsaved_lines` | `cvp_debug_log_game::add_line` | Debug lines, "needs writing" flag |
| `level.cvp_previous_loadout_built_callback` | `cvp_hook_loadout_built_callback` | Loadout callback we wrapped (Kronos's) |
| `level.cvp_previous_add_base_attachments` | `cvp_hook_add_base_attachments` | `addbaseattachments` we wrapped (Cursed's or stock) |
| `level.cvp_melee_kill_time`, `_player`, `_is_critical`, `_is_ten_point_kind`, `_is_special` | `cvp_on_zombie_killed` | The note about the last melee kill, read by `cvp_points_change` in the same moment |
| `level.cvp_earlier_points_change` | `cvp_keep_our_points_change_installed` / `cvp_put_ours_back_if_replaced` | The function that was in the slot before ours (the map's), called after ours |
| `level.cvp_points_change_in_slot` | `cvp_put_ours_back_if_replaced` | The last read of the slot. A level field on purpose, see rule 10 |
| `level.cvp_points_change_rewraps`, `level.cvp_points_change_empty_reads` | the same | How often ours was put back; how often a first read was empty (log) |
| `level.cvp_in_points_change` | `cvp_points_change` | Set while we call the earlier function, so we never go round twice |
| `level.cvp_game_gum_use[ name ]` | `cvp_change_gum_if_there` | The game's own function of each GobbleGum we changed |
| `level.cvp_gum_left_alone[ name ]` | the same | 1 once something else (Z-Tron) changed that GobbleGum after us and we logged it |
| `level.cvp_gum_drop_power_up` | `cvp_keep_power_up_gums_changed` | The game's drop function. A level field on purpose, see rule 10 |
| `level.cvp_earlier_pickup_function` | `cvp_weapon_pickup_zombie_builds::start` | A function another mod put in the pickup slot before us (called first), or `undefined` |
| `level.cvp_build_with_zombie_build_function` | `init` | `cvp_starting_pistol_and_melee::build_with_zombie_build`, for the picked-up weapons file and the box drops file |
| `level.cvp_pickups_logged` | `cvp_on_weapon_pickup` | Pickups logged so far |
| `level.cvp_box_switch_seen`, `level.cvp_box_limits_seen` | `cvp_watch_the_box` | The switch and limits as last logged (log only) |
| `level.cvp_box_weapon_list_checked` | `cvp_keep_standard_weapon_list` | 1 once the box's list was compared with the standard one (log once) |
| `level.cvp_box_is_survival` | `cvp_mystery_box_wonder_weapons::start` | 1 in Survival when the setting is on |
| `level.cvp_box_keep_map_weapon_out` | `cvp_watch_the_box` | 1 = keep the switch on (Survival, not Mister Peeks Mayhem), 0 = keep it off |
| `level.cvp_box_switch_turned_off`, `level.cvp_box_switch_turned_on` | `cvp_watch_the_box` | How often we turned the switch off, or on in Survival (log) |
| `level.cvp_paradox_steps_done_before`, `level.cvp_paradox_steps_skipped` | `cvp_skip_paradox_quest_step` | Paradox quest steps already done, and completed by us (log) |
| `level.cvp_paradox_quest_handled`, `level.cvp_paradox_weapon_held` | the Paradox watch | 1 = nothing more to watch; 1 = a player holds the Wonder Weapon |
| `level.cvp_paradox_quest_seen`, `level.cvp_paradox_weapons_seen`, `level.cvp_paradox_weapons_now` | the Paradox watch | The quest and the weapons as last logged, and the weapons of this check (log) |
| `level.cvp_paradox_upgrade_started`, `level.cvp_paradox_seconds_bench_in_use` | the Paradox watch | 1 = stage 1 is done; how long a player has been at the workbench |

### Player (`self.`, one set per player)

| Variable | Meaning |
|---|---|
| `cvp_pistol_name`, `cvp_melee_name` | Weapon names to hand out, without `_mp` |
| `cvp_pistol_loadout_weapon`, `cvp_melee_loadout_weapon` | The loadout's own built weapons (fallback; undefined for the 1911 / knife defaults) |
| `cvp_pistol_swap_pending`, `cvp_melee_swap_pending` | One-time "swap the next 1911 / knife" flags, armed at spawn, cleared on use or after 5 s |

### Game names used (can't be renamed)

Names in capitals (`GAME_...`) are our labels for hashed names: `src/core/scripts/game_names.gsc` has all of them, with the hash.

| Name | What it is |
|---|---|
| `level.addbaseattachments` | The "add base attachments" hook: called for every weapon build, returns the weapon to use |
| `level.GAME_GUN_DAMAGE_FUNCTIONS` | Gun name -> function that changes its damage to zombies (the Ray Gun uses it too); our ultra gun's goes in |
| `self.GAME_BOX_FORCED_MAP_ONLY_GUN` | The box's own field for a map-only gun; we write our item into it for one frame |
| `item.GAME_ITEM_GUN_NOTES` | An item's notes about its gun (rarity, attachments, camo); we write rarity 5 |
| `level.GAME_ON_LOADOUT_BUILT` | "Loadout built" callback (`self` = player, arg = loadout struct) |
| `loadoutPrimary`, `loadoutTertiary` | Loadout struct: starting weapon and melee names |
| `loadout_struct.GAME_LOADOUT_STARTING_WEAPON` | Loadout's built primary weapon |
| `loadout_struct.GAME_LOADOUT_MELEE` | Loadout's built tertiary (melee) weapon |
| `level.zm_mode_modifiers.GAME_MODE_FORCES_STARTING_WEAPONS` | True when the mode forces the starting weapons |
| `self.favoriteweapons[ "<weapon>_mp" ]` | The player's saved Zombie Builds |
| `weaponmetadata::GAME_BUILD_FROM_ZOMBIE_BUILD( name )` | Build `name` from the player's Zombie Build (`undefined` if none) |
| `"on_add_pap_attachments"` | Callback run when a weapon is Pack-a-Punched |
| `"on_zombie_ai_killed"` | Callback when a zombie dies (`self` = the zombie; `eattacker`, `smeansofdeath`). Ours runs before the game's |
| `"zombie"` / `GAME_POINTS_CHANGE` | Shared function: the last change of the points, after Double Points (`self` = player; args: score event info, points) |
| `"zombie"` / `GAME_HAS_AUGMENT` | Shared function: does the player have this augment |
| `self.last_dmg_struct.biscritical`, `.shitloc` | The zombie's last hit: critical (head and neck hits), body part |
| `self.aicategory`, `self.kiastring` | The zombie's kind (`normal`, `special`, `elite`, `hvt`, `boss`); the kind of kill (a hash; mission kinds pay 10) |
| `self.zombie_point_scalar` | The player's points multiplier, 2 during Double Points |
| `self.GAME_QUEST_DOUBLE_MELEE_ESSENCE` | Ashes of the Damned bear quest reward: double Essence for melee kills |
| `level.bgb[ "<name>" ].GAME_GUM_USE_FUNCTION` | A GobbleGum's use function (`self` = player, no arguments) |
| `"bgb"` / `GAME_DROP_POWER_UP` | Shared function: drop a power-up (power-up name, place, safe). No place and safe = in front of the player, or at once |
| `"on_gobblegum_activated"` | Callback after a GobbleGum is used (`self` = player, `params.name`) |
| `"favorite_builds"` / `GAME_WHICH_WEAPON_TO_PICK_UP` | Shared function slot the weapon pickup asks ( item, weapon ) -> `[ item, weapon ]`. Empty in the game |
| `item.GAME_ITEM_GUN_NOTES` | What the game keeps of a dropped weapon (box knock-outs too); missing on a weapon a script put down |
| `item.GAME_PAP_LEVEL`, `item.pap_owner` | The item's Pack-a-Punch level; set on a weapon from the Pack-a-Punch machine |
| `item.from_quest`, `item.GAME_IS_CAROUSEL_WEAPON` | Quest weapon; Cursed carousel weapon (set by the Cursed script) |
| `level.weapon_relic` | Astra Malorum's relic challenge weapon (the item, then its weapon) |
| `weapon.charmscriptbundle.charmref` | The weapon's charm (`cos_sat_327_beckcat` ...) |
| `getweaponcamoname( weapon )`, `favoriteweapons[...].camoref` | A weapon's camo; the build's camo |
| `level.GAME_BOX_HIDES_MAP_WONDER_WEAPON` | The Mystery Box switch: 1 = the map's own Wonder Weapon is left out (the Wonder Weapon roll uses the general list) |
| `level.GAME_BOX_WEAPON_LIST` | The box's normal weapon list, read at every spin; set while the map loads from the box's own list (Cursed: `magicbox_sat_zm_r_mod`) or else the standard one |
| `level.weaponmetadata[ "magicbox_settings" ].weaponitemspawnlist` | The standard box weapon list (from the game's weapon data) |
| `magicbox::GAME_HIDE_MAP_WONDER_WEAPON( value )` | Sets that switch; the quests use it too |
| `level.GAME_BOX_LIMITS[ item ].itemmax`, `.spawneditems` | The box's limit per item, and the copies it put out; at the limit (players holding one count too) the box rolls again from the normal weapons |
| `itemspawnentry:zm_sat_item_weapon_ww_<map>` | A map's own Wonder Weapon as a box item (Ashes of the Damned, Kowakujo, Totenreich, Paradox Junction, Astra Malorum, Rex Infernus) |
| `level.gametypebundle.GAME_WUNDERFIZZ_WAITS` | Rule of the mode: Der Wunderfizz waits. Without it, it stands from the start |
| `level.gametypebundle.GAME_WUNDERFIZZ_ROUND` | Rule of the mode: the round it comes in (20) |
| `level.gametypebundle.GAME_WUNDERFIZZ_PERKS` | Rule of the mode: bought perks that bring it earlier, plus one per player (3) |
| `level.GAME_ENOUGH_PERKS_BOUGHT`, `level.GAME_PERKS_BOUGHT` | Enough perks were bought (the Rex Infernus boss rush sets it too); how many the team bought. Both are saved with the match |
| `level.mapname` | The map, such as `zm_sat_mantis` |
| `nengine_store_set` / `nengine_store_save` | Kronos's storage functions (our log channel) |

## Rules any rewrite must keep

1. **Wrap, don't replace.** Both hooks save the previous function and call it.
   Kronos's BO6 loadout code lives in the loadout callback.
2. **Loadout callback: previous first.** Read the struct *after* Kronos's
   callback ran, or BO6 picks are missed.
3. **Early `addbaseattachments` hook.** It must be installed before ~1 s after
   spawn, when the game builds the 1911 / knife.
4. **Cancel before building.** Building a weapon calls `addbaseattachments`
   again; the flag must already be off, or we recurse.
5. **One-time and time-limited.** Only the first 1911 / knife after a spawn is
   swapped, and never after 5 s.
6. **Fail safe.** Any failure returns `undefined` → the request continues
   unchanged, so the worst case is the normal 1911 / knife.
7. **Mode gate.** Nothing is installed outside the three Cursed modes. The menu fixes and the
   GobbleGum HUD fixes are the exception: they only touch menus and the HUD, and work everywhere. So are
   picked-up weapons, weapons knocked out of the box, the box Wonder Weapons and the power-up
   GobbleGums (the user's decisions): every Zombies mode, never Multiplayer (`cvp_game_mode_rules::is_zombies_mode()`).
8. **Never lose the map's points change function.** Never store ours as the earlier one, and never act on
    an empty read of the slot. Keep what you read from the slot in a `level.` field, not in a local variable
    (one read as "not a function" while the slot held ours), and never name a variable `function_...`
    (the compiler takes it for a hashed name). Breaking this cost the Ashes of the Damned quest reward.
11. **Leave a GobbleGum alone once something else changed it.** Change its function only while it
    holds the game's own one: the Z-Tron arcade game gives GobbleGums its own functions.
12. **Only dropped weapons get the build, and the pickup always gets an item and a weapon back.** A weapon
    a script put on the ground (a quest, a challenge, a wallbuy) may be remembered as that exact weapon:
    Astra Malorum's relic challenge does. On any doubt, give back what came in.
13. **Only the box switch changes, never a quest** (off, or on in Survival). Turn it off with the game's own function, and set no
    quest flag and no limit: every quest still turns the switch on and off, raises its limit and gives its
    reward. Main quests, upgrades and Easter eggs check the Wonder Weapon by name, so a box copy counts.

## Debug log format

File: `cod25/kronos/cursed_vanilla_plus/debug_<gametype>.json`. Keys `l000` ..
`l<count-1>` are this run; the store can still hold older keys above `count`.
The messages are the same as in v0.1, so old and new logs compare line by line.

| Prefix | Written by | Example |
|---|---|---|
| `INIT` | `init` | `INIT mode=zm_rb_r_mod` (every Zombies mode) |
| `WUNDERFIZZ` | the Wunderfizz file | `WUNDERFIZZ limits, ours: waits=1 round=25 perks=100`, `WUNDERFIZZ is there: round=25 perks bought=6 ...` |
| `DROPS` | the zombie drops file | `DROPS no lethals, tacticals and scorestreaks from zombies, 50 % of them become salvage`, `DROPS special zombie: killstreak rcxd became salvage`, `DROPS total: 25 stopped, 12 of them became salvage` |
| `HOOK` | `cvp_hook_add_base_attachments` | `HOOK installed` |
| `LOADOUT` | `cvp_on_loadout_built` | `... -> pistol=sat_pi_timir melee=sat_me_ballisticknife` |
| `SPAWN` | `cvp_on_player_spawned` | `SPAWN <name> armed pistol=1 melee=1` |
| `ARMOR` | the armor files | `ARMOR <name> bought level 1 for 2500` |
| `SWAP` | `cvp_swap_weapon` | `SWAP pistol -> sat_pi_timir_mp (zombie build)` or `(loadout weapon)` |
| `EXPIRE` | `cvp_cancel_swap_after_window` | hand-out not seen within 5 s |
| `PAP` | `cvp_debug_log_game::on_pack_a_punch` / `..._after_callbacks` | weapon, level and attachment list before / after callbacks |
| `MELEE KILL` | `cvp_on_zombie_killed` | `MELEE KILL <name> critical=1 category=normal body_part=head ten_point_kind=0 macchiato=1 multiplier=1 quest_double_melee=1` |
| `MELEE POINTS` | `cvp_points_change` | `MELEE POINTS <name> in=140 added=20 out=320` (out after the map's function) |
| `MELEE points change` | the slot functions | `ours installed, earlier one there=0`, `another function took the place, ours is back on top and calls it` |
| `PICKUP` | the picked-up weapons file | `PICKUP sat_sm_otter_mp build=1 camo=camo_none build_camo=... attachments=... source=... pap(item)=- ...`, then `PICKUP sat_sm_otter_mp -> your build: camo=...` or `PICKUP sat_pi_orion_mp left alone: no build for it` |
| `BOX DROP` | the box drops file | `BOX DROP <weapon>_mp -> your build: attachments=...` or `BOX DROP <weapon>_mp left alone: no build for it` |
| `BOX` | the box Wonder Weapons, standard weapons and Paradox Junction quest files | `BOX weapon list the same as standard=0`, `BOX weapon list: the standard one now, no Ballistic Knife`, `BOX map=zm_sat_mantis survival=1`, `BOX Ray Guns only=1 (survival=1, Mister Peeks Mayhem=0)`, `BOX Survival: map's Wonder Weapon kept out, Ray Guns only (time 1)`, `BOX map's Wonder Weapon hidden=1`, `BOX map's Wonder Weapon shown again (time 1)`, `BOX limits 9: ... mantis_ww=0/1 locust_ww=0/1 ruby_ww=0/2 hornet_ww=0/1` |
| `GUMS` | the GobbleGum file | `GUMS at the start: kill_joy=1 whos_keeping_score=0 ...`, `GUMS kill_joy now drops its power-up`, `GUMS <name> used kill_joy: insta_kill dropped (or started, if no safe spot)`, `GUMS game started a GobbleGum: slaylist` |
