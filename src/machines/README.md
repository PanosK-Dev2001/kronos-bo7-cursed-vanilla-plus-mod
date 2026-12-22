# Machines

The machines on the map: the round Der Wunderfizz comes in, and a bug fix for Pack-a-Punch.

## Files

| File | Holds |
|---|---|
| `cursed_vanilla_plus_pack_a_punch_fix.gsc` | Fixes a bug of the game: no second gun from the Pack-a-Punch machine (namespace `cvp_pack_a_punch_fix`), started by `init()` |
| `cursed_vanilla_plus_wunderfizz_round.gsc` | Der Wunderfizz comes at round 25, in Cursed and in standard with its option (namespace `cvp_wunderfizz_round`), started by `init()` in every Zombies mode, where it otherwise only writes the log |

## Functions: `cursed_vanilla_plus_pack_a_punch_fix.gsc`

With Mister Peeks Mayhem the machine takes your gun and you pick it up again. The game forgets to take
akimbo pistols that you hold as one pistol, so you ended up with two guns. We take the old one.

| Function | Line | Does |
|---|---|---|
| `start()` | 23 | Called once by `init()`. Registers the game's callback `on_pap_machine_purchase` |
| `cvp_on_upgrade_bought( params )` | 31 | Does nothing for a gun in its normal version. Else starts `cvp_take_old_gun()` |
| `cvp_machine_takes_the_gun()` | 48 | The same rule as in the ammo prices: `level.gametypebundle.var_2a42ba6a1a4e260d` |
| `cvp_take_old_gun( held_gun )` | 54 | One frame later, if the player still has the gun: asks the game's own function to take it. Still there: takes it directly. Logs the weapons after each step |
| `cvp_ask_game_to_take( gun )` | 82 | The same request the machine makes |
| `cvp_find_gun( gun )` | 93 | Looks for the gun in the player's weapon list, in either version. Not with `hasweapon()`, see `NOTES.md` |
| `cvp_log_weapons( moment )` | 113 | Log only: every weapon of the player |

## Functions: `cursed_vanilla_plus_wunderfizz_round.gsc`

How the game brings the machine: `docs/NOTES.md`, "Der Wunderfizz".

| Function | Does |
|---|---|
| `start( use_our_round )` | Called once by `init()` in every Zombies mode. Logs the game's own limits; with 1 it changes them, unless `level.cvp_wunderfizz_round` is 0 |
| `cvp_set_our_limits()` | Puts our round and a number of perks nobody reaches into the rules of the mode. Does nothing in a mode where the machine does not wait |
| `cvp_log_limits( whose )` | Log only: the limits as the match has them now |
| `cvp_log_when_it_comes()`, `cvp_log_new_machines()` | Log only: the round, the bought perks and the place of each Der Wunderfizz that comes |
| `cvp_round_text()` | Log only: the round |
