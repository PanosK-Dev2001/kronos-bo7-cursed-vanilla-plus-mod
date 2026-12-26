# Starting loadout

What you hold when a Cursed match begins: your own pistol and melee instead of the 1911 and
knife, and with Mister Peeks Mayhem your own lethal and tactical. Also the menu part that lets
you pick them right before the match.

## Files

| File | Holds |
|---|---|
| `cursed_vanilla_plus_starting_lethal_and_tactical.gsc` | Your own lethal and tactical at the start, only with Mister Peeks Mayhem (namespace `cvp_starting_lethal_and_tactical`), called at every spawn in the Cursed modes |
| `cursed_vanilla_plus_starting_pistol_and_melee.gsc` | You start with your own pistol and melee instead of the 1911 and knife (namespace `cvp_starting_pistol_and_melee`), started by `init()` in the Cursed modes |
| `cursed_vanilla_plus_loadout_unlock_slots_post.lua` | The menu part: opens the pistol and melee slots before a Cursed match. Kronos runs every `lua/*_post.lua` of a `"type": "ui"` mod in the menus |

## Functions: `cursed_vanilla_plus_starting_lethal_and_tactical.gsc`

| Function | Does |
|---|---|
| `give_after_hand_out()` | Called by the main file at every spawn it arms. Stops unless `level.cvp_mayhem_starting_equipment` is 1 and Mister Peeks Mayhem is on |
| `cvp_wait_and_give()` | Waits for `self.cvp_hand_out_seen`, which the main file sets when the game builds the knife, then two frames. Never seen (a saved match): gives nothing |
| `cvp_give( slot, ref )` | The game's `giveequipment` with the loadout's pick; an empty slot stays as it is. Logs what was there and what is there now |
| `cvp_slot_text( slot )` | "equip_frag x2", for the log |

## Functions: `cursed_vanilla_plus_starting_pistol_and_melee.gsc`

### Setup

| Function | Does |
|---|---|
| `start()` | Called once by `init()` in the Cursed modes. Sets the weapon names, registers the `player_spawned` callback and starts the two hook threads |
| `cvp_is_pistol( weapon_name )` | Name contains `sat_pi_` or `t10_pi_`, and not `raygun` |
| `cvp_is_melee( weapon_name )` | Name contains `sat_me_` or `t10_me_`, and not `fists` |
| `cvp_mp_name( weapon_name )` | Adds `_mp` (built weapons and Zombie Build lookups use it) |

### 1. Remember the loadout picks

| Function | Does |
|---|---|
| `cvp_hook_loadout_built_callback()` | Waits 2 frames (Kronos sets the callback in an autoexec), saves the old callback in `level.cvp_previous_loadout_built_callback`, installs `cvp_on_loadout_built` |
| `cvp_on_loadout_built( loadout_struct )` | Calls the previous callback **first** (Kronos may rewrite BO6 slots), then stores the pick on the player. Pistol: `loadoutPrimary` if it is a pistol, else the 1911 (with its Zombie Build). Melee: `loadoutTertiary` if it is a melee, else the knife. Also keeps the loadout's built weapons as a fallback |

### 2. Arm the swap at spawn

| Function | Does |
|---|---|
| `cvp_on_player_spawned( params )` | Only when the mode forces starting weapons and no saved round is loading: sets the one-time flags `cvp_pistol_swap_pending` / `cvp_melee_swap_pending` and starts the 5 s window |
| `cvp_mode_forces_starting_weapons()` | Reads the game's hashed "forced starting weapons" flag |
| `cvp_is_loading_saved_round()` | Asks the game whether a saved round is loading |
| `cvp_cancel_swap_after_window()` | After 5 s clears both flags (logs if the hand-out never came), so no later 1911 / knife (Box, wall-buy) is ever swapped |

### 3. Swap the 1911 / knife

| Function | Does |
|---|---|
| `cvp_hook_add_base_attachments()` | Waits for `level.addbaseattachments` (max 600 frames), then wraps it so ours sees the 1911 / knife first |
| `cvp_on_add_base_attachments( requested_weapon )` | The hook. If a flag is armed and the weapon is the 1911 / knife: **cancel the flag first**, then return `cvp_swap_weapon(...)`. Otherwise, or if the swap failed: pass to the previous hook |
| `cvp_swap_weapon( slot, weapon_name, loadout_weapon )` | Tries the Zombie Build, then the loadout's built weapon (must have the same name); on failure returns `undefined` |
| `build_with_zombie_build( weapon_mp_name )` | Calls the game's Zombie Build function. Also used by the picked-up weapons file, through `level.cvp_build_with_zombie_build_function` |
| `cvp_is_usable_weapon( candidate_weapon )` | Defined, a weapon, and not the "no weapon" placeholder |

## Functions: `cursed_vanilla_plus_loadout_unlock_slots_post.lua`

Runs in the menus, before the match. Independent of the scripts: it only lets
the player edit the normal Zombies loadout, which the scripts read later.
Offline test: `test_menu_loadout.lua` (21 checks).

| Function | Does |
|---|---|
| `log_line( message )` | Passes a line to the log file's `add_line`, if that file is there |
| `get_field`, `call_method`, `run_safely` | Helpers: read or call things without ever throwing into the game |
| `is_screen_in_list( screen_name, names )` | Screen names arrive as text or as a hash; compares both |
| `keep_all_results( ... )` | Keeps everything a game function returned, not only the first value |
| `was_called_from( game_file )` | Is this game file among the callers? |
| `find_widget( start_widget, wanted_id )` | Searches down from a screen or card |
| `new_timer`, `run_later`, `keep_trying_on_screen` | Timers of our own; stop when the screen is gone |
| `find_game_function`, `call_game_function`, `wrap_game_function` | Find a game function by its hash, call it, or wrap it (once) |
| `answer_lock_check( is_locked, controller )` | The lock: lifted, except when the tactical / lethal card's file asks and Mister Peeks Mayhem is off. Also how we know it is Cursed |
| `is_mayhem_chosen( controller )` | Asks the game if Mister Peeks Mayhem is chosen in the lobby, for Cursed and Cursed Survival |
| `show_padlocks( screen )` | Switches on the padlock icon of both cards; not with Mister Peeks Mayhem |
| `answer_class_check`, `answer_weapon_check` | While the picker is open: restrict everything but pistols and melee. |
| `equipped_primary_class( controller )` | Class of the equipped primary, such as `weapon_assault` |
| `list_the_pistols( picker, picker_data )` | With a non-pistol equipped: gives the PISTOLS tab focus once, so the game lists the pistols. Never touch the tab after that: the game reuses it for BUILDS |
| `is_weapon_picker( screen_name )`, `is_picker_below_popup()` | Is this the weapon picker? Is it the full screen below the popups now? Then the picker still counts as open, and stays pistols only |
| `before_screen_is_built`, `after_screen_is_built`, `hook_build_menu`, `keep_trying_to_hook` | The hook on `MenuBuilder.buildMenu`; tries again until `MenuBuilder` exists |
| `state.stop()` | Undoes everything when the file is loaded again |

Constants (top of the file):

| Constant | Meaning |
|---|---|
| `LOADOUT_SCREENS`, `WEAPON_PICKER_SCREEN`, `SCREENS_AFTER_LEAVING` | The screens we act on, and those that mean the player has left them |
| `IS_LOADOUT_LOCKED`, `IS_WEAPON_CLASS_RESTRICTED`, `IS_WEAPON_RESTRICTED` | Hashes of the three game functions whose answer we change |
| `GET_EQUIPPED_WEAPON`, `GET_WEAPON_CLASS` | Hashes of the two game functions we only ask |
| `EQUIPMENT_CARD_FILE` | Game file of the tactical and lethal cards; when it asks, the lock stays |
| `EQUIPMENT_CARD_IDS`, `PADLOCK_ICON_ID`, `FIRST_TAB_ID` | Ids of the widgets we look for |
| `PRIMARY_SLOT` | `0`, the pistol slot in the picker's data (melee is 2) |
| `ALLOWED_WEAPON_CLASSES`, `ALLOWED_WEAPON_KINDS` | What the picker may show, by class and by the middle part of a weapon name |
| `SEARCH_RETRY_MS`, `MAX_SEARCH_TRIES`, `MAX_SEARCH_DEPTH` | How often, how many times and how deep to look for a widget |
| `FOCUS_TAB_AFTER_MS` | Pause before the PISTOLS tab gets focus |
| `HOOK_RETRY_MS`, `MAX_HOOK_TRIES` | How often and how many times to look for `MenuBuilder` at game start |

State (the `state` table, also the global `CursedVanillaPlusMenu`):

| Field | Meaning |
|---|---|
| `active` | `false` once a newer copy of the file took over |
| `wrapped_functions` | The game functions we wrapped, by hash, to undo them |
| `screens_built` | Goes up with every screen, so a timer knows its screen is gone |
| `in_loadout_menus` | Confirm Loadout, Edit Loadout or a screen opened from them |
| `is_cursed` | The game said "locked" on the latest loadout screen |
| `picker_open` | The weapon picker is open, in Cursed |

Rules to keep:

1. **Wrap, call the original first, pass everything on.** All results, not
   only the first.
2. **Only act in Cursed.** The game itself says so: its lock check answers
   "locked" while the loadout screen is built. Other modes never get there.
3. **`was_called_from` sees a fixed number of callers.** Adding or removing a
   call between it and the wrapper (also `return f()`) shifts that number, so
   retest the tactical / lethal lock after such a change.
4. **Never read screen texts to decide something.** They differ per language.
