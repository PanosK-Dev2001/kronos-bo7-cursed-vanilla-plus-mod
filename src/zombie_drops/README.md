# Zombie drops

Killed zombies drop no lethals, tacticals and scorestreaks, so the floor stays readable. Half of the drops we
stop become a salvage pile. Always in the Cursed modes; in standard and Survival with the option
"Zombie drops - CVP rework in Standard"; never in Directed, Rogue Run and Starting Room.

## Files

| File | Holds |
|---|---|
| `cursed_vanilla_plus_zombie_drops.gsc` | Everything (namespace `cvp_zombie_drops`), started by `init()` in every Zombies mode, where it otherwise only writes the log |

How the game drops things, and what we counted in a match: `docs/NOTES.md`, "What zombies drop". The settings are
`level.cvp_zombie_drops_no_equipment` and `level.cvp_stopped_drops_to_salvage_percent`.

## Functions: `cursed_vanilla_plus_zombie_drops.gsc`

| Function | Does |
|---|---|
| `start( no_equipment )` | Called once by `init()`, before the Smoke Grenade part. With 1: constants, three callbacks and the function below |
| `cvp_on_zombie_killed( params )` | Notes in a list of ours where the zombie died, what it is (normal, special, elite) and whether a boss fight or a quest gave it a drop list of its own. When its loot is rolled, the game has cleared all that from the zombie |
| `cvp_find_dead_zombie_note( spawnoptions )` | Finds that note by the place where the zombie died |
| `cvp_mark_zombie_loot()` | Waits for the game's function that runs just before a zombie's loot is rolled, and puts ours in its place |
| `cvp_before_zombie_loot( spawnoptions, players, origin )` | Calls the game's function, then marks the loot in `spawnoptions` |
| `cvp_go_first_before_second_rolls()`, `cvp_before_second_rolls( params )` | The GobbleGum Dead Drop makes the game roll a zombie's list again, without our mark. Ours is asked just before, and notes the moment |
| `cvp_kind_of_zombie_loot( params )` | The kind of zombie of a marked drop, or of a second roll: same moment, place of a dead zombie, no count |
| `cvp_keeps_the_games_drops( note )` | No mark for a zombie with a drop list of its own, and during a challenge that unlocks a relic |
| `cvp_on_item_drop( params )` | Every item, just before it lands. A zombie's random loot of one of the three types: a salvage pile instead, or `level.cvp_stop_this_drop` = 1 |
| `cvp_is_item_allowed( params )` | The game asks right after: no when `level.cvp_stop_this_drop` is 1 |
| `cvp_log_stopped_drop( ... )` | Log only: the first 25 stopped drops, then a total after every 25 |
