# Core

What every feature needs: the settings, the rules for which mode gets what, the debug logs,
and the shared code of the menu fixes. Nothing here changes the game by itself.

## Files

| File | Holds |
|---|---|
| `scripts/cursed_vanilla_plus_debug_log_game.gsc` | The debug log only (namespace `cvp_debug_log_game`). Changes nothing in the game |
| `scripts/cursed_vanilla_plus_mister_peeks_mayhem_enabled.gsc` | One question, for the armor, the ammo prices and the box Wonder Weapons: is Mister Peeks Mayhem on? Also asked by the starting equipment. (`cvp_mister_peeks_mayhem_enabled::is_on()`) |
| `scripts/cursed_vanilla_plus_game_mode_rules.gsc` | Which mode is this, which mode gets what, and the CVP OPTIONS (namespace `cvp_game_mode_rules`) |
| `scripts/cursed_vanilla_plus_settings.gsc` | Every setting of the game scripts, except the armor and ammo prices (namespace `cvp_settings`) |
| `ui/cursed_vanilla_plus_debug_log_menu_post.lua` | The debug log of all Lua parts. Changes nothing in the game |
| `ui/cursed_vanilla_plus_menu_fixes_loader_post.lua` | What all menu fixes share: hooks the game function of each fix |
| `scripts/game_names.gsc` | The 118 names of the game (hashes) that our scripts and tools use, each with a label and what it is. Not installed: `build.ps1` writes them into the scripts |
| `ui/shared_game_names.lua` | The 33 names of the game (hashes) that two or more menu and HUD files use. Not installed: `build.ps1` writes them into the files |

## Functions: `cursed_vanilla_plus_debug_log_game.gsc`

Called from the main file as `cvp_debug_log_game::<name>`. The private ones are
only used inside this file.

| Function | Line | Does |
|---|---|---|
| `start_if_enabled()` | 17 | Called once by `init()`. Sets the log constants and an empty log; if `level.cvp_debug` is on, registers the Pack-a-Punch callback and starts the saving thread |
| `add_line( message )` | 52 | Adds `"t<ms> <message>"` to `level.cvp_log_lines` (max 200 lines) |
| `on_pack_a_punch( params )` | 65 | private. Logs the weapon, PaP level and its attachment list |
| `log_pack_a_punch_after_callbacks( params )` | 76 | private. One frame later logs the list again, after every PaP callback ran |
| `save_every_second()` | 88 | private. Every second, if there are unsaved lines: writes `count` and `l000`.. to store `cursed_vanilla_plus`, file `level.cvp_log_file` |
| `notice_saved_match()` | 38 | private. In the first second: a saved match gets the file `debug_<gametype>_resumed`, so it does not write over the first part's log |
| `pad_to_three_digits( number )` | 109 | private. `7` → `"007"` (keys sort in order) |
| `to_text( value )` | 127 | Any value → text (`undefined`, `[array n]`) |
| `list_to_text( list )` | 141 | Array → `"a,b,c,"`, skipping `"none"` |

## Functions: `cursed_vanilla_plus_mister_peeks_mayhem_enabled.gsc`

| Function | Line | Does |
|---|---|---|
| `is_on()` | 12 | True in the mode Mister Peeks Mayhem, and in Cursed Survival with its rules on. Survival keeps its own mode name, so we read a rule: the Pack-a-Punch machine takes your gun |

## Functions: `cursed_vanilla_plus_game_mode_rules.gsc`

Only answers questions; changes nothing in the game.

| Function | Does |
|---|---|
| `start()` | Called by `init()` before anything asks. Sets the names of the modes and reads the current one into `level.cvp_gametype` |
| `is_zombies_mode()` | True when the gametype has `zm_` in its name (every Zombies mode; `zm_rb` is the standard one) |
| `is_cursed_mode()` | True in Cursed, Cursed Survival and Mister Peeks Mayhem |
| `is_standard_or_survival()` | True in the two modes the CVP OPTIONS page is about |
| `hud_option_decides()` | True in standard, Survival, Rogue Run and Starting Room: the modes where the HUD option counts |
| `shows_our_hud()` | True in the Cursed modes, and in standard, Survival, Rogue Run and Starting Room with the HUD option on. `cvp_hud_switches::start()` puts it in the dvar `cvp_our_hud` |
| `shows_game_hud()` | True in Directed, and in standard, Survival, Rogue Run and Starting Room with the HUD option off |
| `wunderfizz_waits_for_our_round()` | True in Cursed, and in standard and Starting Room with the option `cvpwunderfizz`. Not in Cursed Survival and Mister Peeks Mayhem |
| `zombies_drop_no_equipment()` | True in the Cursed modes, and in standard and Survival with the option `cvpdrops`. Never in Directed, Rogue Run and Starting Room |
| `is_intel_unlocked()`, `are_rogue_run_rewards_unlocked()` | The CVP Unlocks: yes unless the player turned the switch off |
| `is_rogue_run_reward_unlocked( place )` | One of the eight permanent upgrades, 0 to 7 in the order of the menu: with Custom from the saved mix `cvproguemix` |
| `option( name )` | An option of the CVP OPTIONS page, or a CVP Unlock, as the match sees it: "1", "0" or "none" |
| `is_loading_saved_round()` | True while a saved match is being loaded. Asked by the debug log, the starting pistol and melee, and the armor |

## Functions: `cursed_vanilla_plus_settings.gsc`

| Function | Does |
|---|---|
| `set_all()` | Called first by `init()`. Sets every setting, and the constants that several files use |

What each setting does: the table in the main [README](../../README.md#settings).

## Functions: `cursed_vanilla_plus_debug_log_menu_post.lua`

Lua files of a mod cannot include each other (no `#using`), so this one puts
its function in a global table, `CursedVanillaPlusMenuLog`, and the menu
part looks it up every time it writes. The load order does not matter, except
that the first line (`menu part ready`) is missing if this file loads last.

| Function | Does |
|---|---|
| `add_line( message )` | Writes `[cvp] <message>` to `cod25/poi_reg.log`, unless `DEBUG_LOG` at the top is `false` |

## Functions: `cursed_vanilla_plus_menu_fixes_loader_post.lua`

A menu fix changes what one game function answers. Each fix file puts a table in the global
`CursedVanillaPlusMenuFixes`, under its name. This file hooks them all. So a new menu fix is
one small file with its settings and its change, and nothing about hooks.

It does not run the fixes one after the other. At game start it connects each fix to its own game
function, and from then on a fix only runs when the game calls that function:

```
game start   the fix files put themselves in CursedVanillaPlusMenuFixes
             the loader wraps the game function of each one ("ready" in the log)
later        you open Map Selection     -> the game asks for its maps      -> map order
             you open the operators     -> the game asks for its operators -> operators
             you open Camos             -> the game builds its tiles       -> camo categories
                                        -> just before the tab is built    -> camo order
             back from a camo category  -> just before the tab function    -> camo order (open tab)
             (operator screen)          -> the game builds its tiles       -> operator backgrounds
```

| Field of a fix | Meaning |
|---|---|
| `module_name` | The game module the function is in, such as `Lobby` |
| `function_hash` or `function_name` | The name of the function: as a hash, or as text for the few that have one |
| `only_for` | Optional hash. Calls with another first argument are left alone; needed for functions the game uses everywhere |
| `change_answers( answers, log_line, ... )` | Optional. Changes the list `answers`, which holds all the function returned. `...` is what the game gave the function |
| `before_call( log_line, ... )` | Optional. Runs just before the game function, with what the game gave it |
| `change_inputs( inputs, log_line )` | Optional. Changes the list of what the game function is given; `before_call` and `change_answers` still see what the game gave |
| `own_answer( log_line, ... )` | Optional. When it returns something, the game gets that and its own function is not called |
| `game_hash` | Filled in by the loader, see below |

| Function | Does |
|---|---|
| `game_hash( kind, name )` | The game's hash of a name: `PushXHash` for functions, `PushXHashAsset` for files. Fixes get it as `fix.game_hash` |
| `new_log( fix_name )` | A log function that writes each message once; the game asks for its lists many times |
| `hook_fix( fix_name, fix, log_line )` | Wraps the game function. The fix changes a copy of the answers, so a failing fix changes nothing |
| `keep_trying_to_hook()` | Tries again until the game's modules exist. Always looks twice: a fix may load after this file |
| `hook_waiting_fixes()`, `state.hook_now()` | Hooks every fix not hooked yet. `hook_now` is public: a fix file that loads after this one calls it so its fixes are hooked at once, not a second later (2026-12-21, the hidden parts) |
| `state.stop()` | Undoes everything when the file is loaded again |

Rules to keep:

1. **Wrap once, never again.** Kronos wraps some of the same functions and goes back on top
   whenever it sees another wrapper there. Two parts doing that would never stop.
2. **Look the fix up on every call.** Its file may have been loaded again in the meantime.
3. **Step aside.** An error in a fix, or a game function that is gone, means the game's own answer.
   The function is looked for during 2 minutes; then the log says "gave up" and what was missing.
