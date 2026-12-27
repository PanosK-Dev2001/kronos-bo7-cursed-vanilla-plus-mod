# Machines

The machines on the map: the round Der Wunderfizz comes in, and two fixes for Pack-a-Punch.

## Files

| File | Holds |
|---|---|
| `cursed_vanilla_plus_pack_a_punch_mayhem_fixes.gsc` | Two fixes for the Pack-a-Punch machine of Mister Peeks Mayhem: no second gun, and your other gun in your hands instead of the melee weapon (namespace `cvp_pack_a_punch_mayhem_fixes`), started by `init()` |
| `cursed_vanilla_plus_wunderfizz_spawn_round.gsc` | Der Wunderfizz comes at round 25, in Cursed, and in standard and Starting Room with its option (namespace `cvp_wunderfizz_spawn_round`), started by `init()` in every Zombies mode, where it otherwise only writes the log |

## Functions: `cursed_vanilla_plus_pack_a_punch_mayhem_fixes.gsc`

With Mister Peeks Mayhem the machine takes your gun and you pick it up again. The game forgets to take
akimbo pistols that you hold as one pistol, so you ended up with two guns. We take the old one.
After the knuckle crack it also could not find the last gun you held (it is in the machine) and often gave you the melee weapon. We name your other gun.

| Function | Line | Does |
|---|---|---|
| `start()` | 29 | Called once by `init()`. Registers the game's callback `on_pap_machine_purchase` |
| `cvp_on_upgrade_bought( params )` | 40 | Starts `cvp_name_other_gun_as_last()`. For an alternate version also `cvp_take_old_gun()` |
| `cvp_machine_takes_the_gun()` | 58 | The same rule as in the ammo prices: `level.gametypebundle.GAME_MACHINE_TAKES_YOUR_GUN` |
| `cvp_take_old_gun( held_gun )` | 64 | One frame later, if the player still has the gun: asks the game's own function to take it. Still there: takes it directly. Logs the weapons after each step |
| `cvp_ask_game_to_take( gun )` | 92 | The same request the machine makes |
| `cvp_find_gun( gun )` | 103 | Looks for the gun in the player's weapon list, in either version. Not with `hasweapon()`, see `NOTES.md` |
| `cvp_log_weapons( moment )` | 123 | Log only: every weapon of the player |
| `cvp_name_other_gun_as_last( sold_gun )` | 137 | For 4 s: keeps the last gun held (`self.lastdroppableweaponobj`) set to the other gun, so the game switches to that one. Log lines `PAP SWITCH` |
| `cvp_must_name_other_gun( other_gun )` | 165 | True during the knuckle crack, when the game writes its bare hands into that field, and when the gun it names is gone |
| `cvp_last_gun_name()` | 178 | Log only: what the field names now |
| `cvp_find_other_gun( sold_gun )` | 190 | The first gun that is not the sold one, melee or bare fists. Two guns of the same kind count as the sold one: then the game chooses |

## Functions: `cursed_vanilla_plus_wunderfizz_spawn_round.gsc`

How the game brings the machine: `docs/NOTES.md`, "Der Wunderfizz".

| Function | Does |
|---|---|
| `start( use_our_round )` | Called once by `init()` in every Zombies mode. Logs the game's own limits; with 1 it changes them, unless `level.cvp_wunderfizz_round` is 0 |
| `cvp_set_our_limits()` | Puts our round and a number of perks nobody reaches into the rules of the mode. Does nothing in a mode where the machine does not wait |
| `cvp_log_limits( whose )` | Log only: the limits as the match has them now |
| `cvp_log_when_it_comes()`, `cvp_log_new_machines()` | Log only: the round, the bought perks and the place of each Der Wunderfizz that comes |
| `cvp_round_text()` | Log only: the round |
