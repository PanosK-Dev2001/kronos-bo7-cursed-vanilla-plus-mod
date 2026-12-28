# Rogue Run

Only for the Rogue Run mode: all permanent upgrades from the first match, no perk machines that
sell, and the power on from the start on Ashes of the Damned.

## Files

| File | Holds |
|---|---|
| `cursed_vanilla_plus_rogue_run_disable_perk_machines.gsc` | No perk machine to buy from in Rogue Run: one that switches itself on again is switched off; logs every kind of shop once (namespace `cvp_rogue_run_disable_perk_machines`), started by `init()` in Rogue Run only |
| `cursed_vanilla_plus_rogue_run_power_on.gsc` | Rogue Run on Ashes of the Damned starts with the power on: completes the map's power quest as skipped (namespace `cvp_rogue_run_power_on`), started by `init()` in Rogue Run only |
| `cursed_vanilla_plus_rogue_run_all_upgrades.gsc` | Every permanent upgrade of Rogue Run from the first match (namespace `cvp_rogue_run_all_upgrades`), started by `init()` in Rogue Run only, while "Unlock Rogue Run Rewards" is on |

## Functions: `cursed_vanilla_plus_rogue_run_disable_perk_machines.gsc`

Why the game's own step is not enough: `docs/NOTES.md`, "The shops in Rogue Run".

| Function | Does |
|---|---|
| `start()` | Called once by `init()` in Rogue Run; acts if `level.cvp_rogue_run_no_perk_machines` is 1. Constants and the thread below |
| `cvp_keep_perk_machines_off()` | Waits for the game's flag `arsenal_ready` and `level.cvp_seconds_after_game_turns_shops_off` (5 s), logs the shops once, then calls the next function every `level.cvp_seconds_between_perk_machine_checks` (0.5 s) |
| `cvp_switch_off_perk_machines_that_are_on()` | Every normal machine in `level.a_s_perk_machines` that is on: `cvp_switch_off_perk_machine()` and a log line |
| `cvp_perk_machine_kind( perk_machine_spot )` | `"normal"`, `"Der Wunderfizz"` or `"choice"`: only normal ones are switched off, as in the game's own Paradox Junction fix |
| `cvp_is_perk_machine_on( perk_machine_spot )` | The machine's `base` part is not `power_off` (all the game checks before selling) |
| `cvp_switch_off_perk_machine( perk_machine_spot )` | Stops the machine's power loop (`<perk>_power_thread_end`), closes it with the game's own `perk_machines::GAME_CLOSE_PERK_MACHINE( spot )` (no power, unusable, no box) and puts the map icon on `idle` |
| `cvp_part_state( machine, part )` | A scriptable part's state as text, `-` when there is no such part, `none` when its state reads undefined |
| `cvp_perk_name( perk_machine_spot )` | The perk a machine sells, for the log: the machine's `script_notify`, else the spot's `script_noteworthy` |
| `cvp_log_shops()`, `cvp_flag_text( flag_name )` | Log only: power flags, the game's no box / ammo crate / Arsenal switches, wallbuy spots with a wall, and every perk machine |

`cvp_keep_perk_machines_off()` sets `level.cvp_rogue_run_perk_machine_checks_running` to 1 once the checks start: the power file waits for it.

## Functions: `cursed_vanilla_plus_rogue_run_power_on.gsc`

How the power quest works: `docs/NOTES.md`, "The power quest of Ashes of the Damned".

| Function | Does |
|---|---|
| `start()` | Called once by `init()` in Rogue Run; acts if `level.cvp_rogue_run_power_on_at_start` and `level.cvp_rogue_run_no_perk_machines` are 1, and only on Ashes (`level.mapname` `zm_sat_firefly`) |
| `cvp_turn_power_on()` | Waits up to 60 s for the perk machine checks and the power quest, completes each step not yet done with `zm_quest::GAME_COMPLETE_STEP_AS_SKIPPED( step )`, and logs it; 10 s later flips the switches (`cvp_flip_power_switches()`) and logs again |
| `cvp_flip_power_switches()` | For each generator that is on: gives its power switch (`power_switch_sbl`) the end state of the game's own flip: farm and Ashwood handle turned down with its light, switch unusable; lake cabin electrical box `on`; entity flag `on` on every switch. Returns how many it flipped |
| `cvp_power_text()`, `cvp_flag_text( flag_name )` | Log only: the three area power flags and how many generators are on |

## Functions: `cursed_vanilla_plus_rogue_run_all_upgrades.gsc`

How Rogue Run keeps its upgrades: `docs/NOTES.md`, "The permanent upgrades of Rogue Run".

| Function | Does |
|---|---|
| `start()` | Called once by `init()` in Rogue Run; acts if `level.cvp_rogue_run_all_upgrades` is 1. The eight names, the callbacks and the thread below |
| `cvp_on_player_connect( params )` | A player joins: `cvp_own_chosen_upgrades()`, and a log line |
| `cvp_choose_upgrades()` | Once at the start: which of the eight this match gives, by the choice in the debug options, in `level.cvp_rogue_run_upgrades` |
| `cvp_own_chosen_upgrades()` | Writes 1 for those in the game's own list on the player |
| `cvp_count_owned_upgrades()` | How many of the eight are owned, for the log |
| `cvp_stop_achievement_check()`, `cvp_clear_achievement_numbers()` | Waits for the game's list of upgrades and sets their achievement numbers to 0, so no answer can lock one again |
| `cvp_on_player_spawned( params )`, `cvp_log_upgrades_later()` | Log only: how many are owned 15 s after a spawn |
