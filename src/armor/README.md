# Armor

You start without an armor vest and buy level 1, 2 and 3 at the armor wall. In the Cursed modes,
and in standard and Survival with the option "Armor - CVP rework in Standard".

## Files

| File | Holds |
|---|---|
| `cursed_vanilla_plus_armor_main.gsc` | The start without an armor vest (namespace `cvp_armor_main`), started by `init()` as `cvp_armor_main::start()` |
| `cursed_vanilla_plus_armor_level_1_title_post.lua` | Writes "Level I Armor Vest" on the purchase prompt during a match |

## Functions: `cursed_vanilla_plus_armor_main.gsc`

Independent of the weapon swap. The main file calls only `cvp_armor_main::start()`
and, in a standard or Survival match with the option off, `cvp_armor_main::start_if_saved_without_vest()`.

| Function | Line | Does |
|---|---|---|
| `start()` | 38 | Called once. Constants, then the thread below |
| `start_if_saved_without_vest()`, `cvp_watch_for_saved_player_without_vest()` | With the armor option off: looks for a living player at vest level 0 in the first two minutes of round play, and then starts this part so the wall sells level I | Option off: looks for 30 s after a saved match is loaded, and calls `start()` when a player has no vest |
| `cvp_is_anyone_without_vest()` | 126 | True when a player has vest level 0 and no gold |
| `cvp_start_without_vest()` | 148 | Registers the spawn and purchase callbacks and starts the threads; runs our spawn code for players already there |
| `cvp_on_player_spawned( params )` | 173 | Starts the player's two match-long threads once, and takes the vest away (when a saved round loads: only checks it) |
| `cvp_is_loading_saved_round()` | 195 | Asks the game whether a saved round is loading |
| `cvp_check_saved_vest()` | 202 | Saved match: logs the vest that came back; at level 0 removes the room for armor points |
| `cvp_take_unearned_vest()` | 219 | Takes the vest every 0.1 s until round 1 starts, and once more 1 s later |
| `cvp_take_vest_if_unearned()` | 238 | Takes vest, armor points and plates, unless the player owns a vest that is not the starting one |
| `cvp_remove_armor_points()` | 261 | 0 points out of 0, which the game sees as full |
| `cvp_on_armor_purchased( params )` | 268 | Remembers that the player bought a vest |
| `cvp_choose_vest_prices()` | 282 | Settings: the prices with and without Mister Peeks Mayhem |
| `cvp_set_vest_prices()` | 305 | Waits for the game's price list, then sets our prices of level 1, 2 and 3 |
| `cvp_set_vest_price( vest_level, price )` | 325 | Puts our own entry in the price list. The repair price is the game's, but never more than buying |
| `cvp_give_new_walls_our_text()` | 351 | Puts our text function in the one place where the game gets it for every new armor wall. Once, before any wall exists |
| `cvp_on_wall_created( params )` | 370 | The game's callback for each new wall: remembers it |
| `cvp_is_armor_wall( interactable )` | 378 | True for an armor wall |
| `cvp_remember_walls_in_game_list()` | 385 | Second way to find walls: the game's list `level.interacts` |
| `cvp_remember_wall( armor_wall, found_by )` | 401 | Adds a wall to `level.cvp_armor_walls`, once. Gives it our text function if it has another one |
| `cvp_position_to_text( position )` | 421 | "x y" for the log |
| `cvp_wall_text( armor_wall, player )` | 427 | Calls the game's function first; without a vest, changes only the title |
| `cvp_send_vest_number_for_wall()` | 480 | Per player, every 0.25 s: the vest number for the chalk near a wall, the real one elsewhere |
| `cvp_vest_number_near_wall()` | 501 | The level the wall sells next; 3 for gold |
| `cvp_real_vest_number()` | 516 | What the game itself would send |
| `cvp_is_near_a_wall()` | 525 | Within 1000 units of an armor wall |
| `cvp_keep_wall_look_right()` | 538 | Every 0.25 s: looks for walls we don't know yet, then the look all walls should have |
| `cvp_is_orange_needed()` | 553 | True while level 3 is for sale, or after level 3 in a match without gold |
| `cvp_set_wall_look( look )` | 565 | Changes only walls that show something else now |
| `cvp_everybody_has_vest_level( vest_level )` | 585 | True when every player has at least this level |
| `cvp_has_gold_vest()` | 598 | Reads the game's gold flag of the player |
| `cvp_is_gold_only_relic_on()` | 605 | Reads the game's flag of the relic that removes all armor except gold |
| `cvp_hide_hud_armor_without_vest()` | 621 | Per player: shows the HUD plates only with a vest. Leaves it to the gold-only relic while that is on |
| `cvp_show_hud_armor( is_shown )` | 647 | The two steps that switch the plates on the player card |

| Setting / constant | Value | Meaning |
|---|---|---|
| `level.cvp_level_1_vest_price` | `2500`, with Mister Peeks Mayhem `2000` | Setting: price of the level 1 vest |
| `level.cvp_level_2_vest_price` | `5000`, with Mister Peeks Mayhem `4000` | Setting: price of the level 2 vest |
| `level.cvp_level_3_vest_price` | `10000`, with Mister Peeks Mayhem `8000` | Setting: price of the level 3 vest |
| `level.cvp_near_wall_distance` | `1000` | How close counts as "near a wall" |
| `level.cvp_max_frames_waiting_for_wall_text` | `600` | Wait for the game's wall text function |
| `level.cvp_max_seconds_waiting_for_prices` | `60` | Wait for the game's price list |
| `level.cvp_max_looks_per_wall` | `30` | Safety stop for changing a wall's look |

| Variable | Meaning |
|---|---|
| `self.cvp_has_earned_vest` | The player bought a vest, so don't take it |
| `self.cvp_is_starting_vest_gone` | The starting vest was taken (or a saved match gave its own back): from now on any vest is the player's to keep |
| `self.cvp_armor_threads_running` | The two match-long threads run already |
| `self.cvp_wanted_vest_number` | Vest number to send to the HUD now |
| `self.cvp_hud_armor_shown`, `self.cvp_wanted_hud_armor` | HUD plates: what we set last, and what they should be |
| `level.cvp_is_start_without_vest_on` | 1 once the start without a vest runs. Until then our wall text passes everything on |
| `level.cvp_armor_walls` | All armor walls of the map |
| `level.cvp_game_wall_text` | The game's text function for armor walls |
| `armor_wall.cvp_previous_wall_text` | Only for a wall that had another text function: that function |
| `armor_wall.cvp_is_remembered`, `armor_wall.cvp_had_our_text`, `armor_wall.cvp_showed_level_1` | The wall is in our list; it had our text from the start; it showed the level 1 title (log) |
| `armor_wall.cvp_looks_set` | How often we changed this wall's look |

| Game name | What it is |
|---|---|
| `player.platecarrierlevel` | Vest level, 0 to 3 |
| `player.armorhealth`, `player.maxarmorhealth` | Armor points |
| `player.var_a1faa64d8c07872e` | Owns gold |
| `level.var_139e91e252a2df0c` | Armor price list, by vest level |
| `level.zm_relic_tier` | 1 or more: gold is for sale after level 3 |
| `level.zm_mode_modifiers.var_2dc492758425fa76` | The gold-only relic is on |
| `ui_armor_current_level` | Vest number the HUD gets; the wall picks its chalk from it |
| `ui_show_armor_global`, `"toggle_squad_armor"` | The switch and the event behind the HUD plates |
| the wall's part `"wallbuy"` | Its look: `"universal"` (normal) or `"orange"` |

Rules to keep:

1. **Let the game sell.** We never give a vest or take Essence.
2. **Near a wall only.** The vest number also feeds the HUD, so away from walls
   the player gets the real one.
3. **Read the wall's look, don't remember it.** The gold-only relic changes it too.
4. **Only text names as a title** (`&"..."`), never plain text: a suspect in a crash.
5. **No local variable changed inside a loop** (`DEVLOG.md`): use `self.cvp_` /
   `level.cvp_` fields, or `return` from inside the loop. No
   `foreach` directly in a loop that waits either: put it in a function of its own.

## Functions: `cursed_vanilla_plus_armor_level_1_title_post.lua`

Runs during the match. Catches the purchase prompt when the game builds it, and
every 50 ms checks whether its title is the level 1 pickup text. If so it writes
the game's level 2 title with "II" changed to "I". When anything fails the prompt
says "Armor Vest: Lv1.".

| Function | Does |
|---|---|
| `log_once( message )` | Passes a line to the shared log, once per message |
| `to_hash`, `get_field`, `call_method`, `is_name`, `keep_all_results` | Helpers: read or call game things without ever throwing |
| `hook_widget_builder()` | Wraps `MenuBuilder.BuildRegisteredType` and keeps the prompt's `text` part |
| `read_title_source()` | The hash of the title the prompt shows |
| `make_level_1_title()` | Level 2 title with "II" changed to "I"; nothing in a language that doesn't write "II" |
| `show_level_1_title()` | Writes the title when needed |
| `state.stop()` | Undoes the wrapper when the file is loaded again |
