# Economy

What you earn and what you pay, in the Cursed modes: the prices at the ammo crate, and the
Essence for a critical melee kill. The armor prices are in `armor/`.

## Files

| File | Holds |
|---|---|
| `cursed_vanilla_plus_ammo_crate_prices.gsc` | Our prices at the ammo crate (namespace `cvp_ammo_crate_prices`), started by `init()` as `cvp_ammo_crate_prices::start()` |
| `cursed_vanilla_plus_melee_critical_kill_essence.gsc` | 150 Essence for a critical melee kill (namespace `cvp_melee_critical_kill_essence`), started by `init()` |

## Functions: `cursed_vanilla_plus_ammo_crate_prices.gsc`

Only the ammo crate, not ammo bought from a weapon on the wall. The crate picks the price and sells;
we only replace the numbers it reads.

| Function | Line | Does |
|---|---|---|
| `start()` | 18 | Called once by `init()`. Starts the thread that sets the prices |
| `cvp_choose_ammo_prices()` | 26 | Settings: the prices with and without Mister Peeks Mayhem |
| `cvp_set_ammo_prices()` | 54 | Waits for the game's crate settings, logs its prices, then puts ours in |
| `cvp_log_ammo_prices( whose )` | 86 | Log only: all ten prices |

| Setting | With Mister Peeks Mayhem, also in Survival | Cursed, Cursed Survival |
|---|---|---|
| `level.cvp_ammo_price_not_upgraded` | `500` | `1000` |
| `level.cvp_ammo_price_pap_1` | `1000` | `2500` |
| `level.cvp_ammo_price_pap_2` | `2500` | `5000` |
| `level.cvp_ammo_price_pap_3` | `5000` | `7500` |
| `level.cvp_ammo_price_pap_4` | `10000` | `10000` |
| `level.cvp_ammo_price_wonder_weapon` | `10000` | `10000` |

`level._ammo_cache_info` is the game's crate settings. Its price fields have hashed names; the table
above `cvp_set_ammo_prices()` says which is which.

## Functions: `cursed_vanilla_plus_melee_critical_kill_essence.gsc`

Cursed gives 130 for every melee kill, critical or not. The game's last "change the points" step
(the shared function `"zombie"` / `hash_f2c6034e2393f380`, below "the slot") runs after Double Points and
has room for one function. Ours sits there and adds 20 (times Double Points) to a critical melee kill.
Ashes of the Damned puts its own function in the slot about 1 s into the match, for the bear quest reward
(double Essence for melee kills). It keeps nothing, so we put ours back on top and call the map's after ours.

| Function | Line | Does |
|---|---|---|
| `start()` | 28 | Called once by `init()`. Constants, registers the game's callback `on_zombie_ai_killed`, starts `cvp_keep_our_points_change_installed()` |
| `cvp_on_zombie_killed( kia_params )` | 52 | Runs before the game's own kill callback (log). For a melee kill by a player: notes in `level.cvp_melee_kill_...` the time, the player, critical, 10-point kind, special / elite / boss. Logs the kill |
| `cvp_is_ten_point_kind()` | 84 | `self.kiastring` is one of the four mission kinds the game always pays 10 for |
| `cvp_is_special_elite_or_boss()` | 99 | `self.aicategory` is `special`, `elite`, `hvt` or `boss` (their own amounts, 250 and up) |
| `cvp_has_melee_macchiato()` | 108 | Log only: asks the game whether the player has the Melee Macchiato augment |
| `cvp_points_multiplier()` | 119 | `self.zombie_point_scalar`, 1 while undefined (before the first Double Points) |
| `cvp_text_if_text( value )` | 130 | Log only: text as it is, a hash never joined to text |
| `cvp_keep_our_points_change_installed()` | 159 | Puts ours in the slot (saving what was there as the earlier one), then every second `cvp_put_ours_back_if_replaced()`; stops after 5 put-backs |
| `cvp_put_ours_back_if_replaced()` | 182 | Reads the slot into a level field (twice if the first read is empty). A function that is not ours: it becomes the earlier one and ours goes back on top. Never acts on an empty read |
| `cvp_points_change( score_event_info, points )` | 208 | The function in the slot. Adds the 20 if `cvp_is_critical_melee_kill_to_raise()`, then calls the earlier function (the map's) with that amount. A guard stops it from going round more than once |
| `cvp_is_melee_event( score_event_info )` | 245 | `smeansofdeath` is `MOD_MELEE` |
| `cvp_is_critical_melee_kill_to_raise( score_event_info, points )` | 257 | All must hold: a melee kill noted by our callback for this player in this same moment; critical; not a 10-point kind, not special / elite / boss; the amount is at least 130 times Double Points |
