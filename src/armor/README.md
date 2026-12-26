# Armor

You start without an armor vest and buy level 1, 2 and 3 at the armor wallbuy. In the Cursed modes,
and in standard and Survival with the option "Armor - CVP rework in Standard".

## Files

Each name below starts with `cursed_vanilla_plus_`. The namespace of a script is `cvp_` and its name.

| File | Holds |
|---|---|
| `scripts/` `armor_main.gsc` | Starts all the others |
| `scripts/` `armor_no_starting_vest.gsc` | You spawn without a vest, and keep every vest you get later |
| `scripts/` `armor_prices.gsc` | The prices of level 1, 2 and 3 |
| `scripts/` `armor_wallbuys.gsc` | Finds every armor wallbuy of the map |
| `scripts/` `armor_wallbuy_title.gsc` | The title the wallbuy gives a player without a vest |
| `scripts/` `armor_wallbuy_chalk_colors.gsc` | Blue, purple, orange or gold chalk, by the vest for sale |
| `scripts/` `armor_hide_hud_plates.gsc` | No armor plates on the HUD while you own no vest |
| `scripts/` `armor_players_vest_check.gsc` | Which player owns which vest? Only answers, changes nothing |
| `scripts/` `armor_old_saves.gsc` | A match saved without a vest stays playable with the armor option off |
| `ui/` `armor_level_1_title_post.lua` | Writes "Level I Armor Vest" on the purchase prompt during a match |

The main file calls only `cvp_armor_main::start()` and, in a standard or Survival match with the option off,
`cvp_armor_old_saves::start()`.

## Functions: `cursed_vanilla_plus_armor_main.gsc`

| Function | Does |
|---|---|
| `start()` | Called once, by the main file or by `armor_old_saves`. Starts the parts, before the game makes the walls |
| `cvp_start_without_vest()` | Registers the spawn callback, starts the vest, price and chalk parts; runs our spawn code for players already there |
| `cvp_on_player_spawned( params )` | Starts the player's two match-long threads once (chalk and HUD plates), and has the vest taken away |

## Functions: `cursed_vanilla_plus_armor_no_starting_vest.gsc`

| Function | Does |
|---|---|
| `start()` | Registers the purchase callback |
| `take_vest_at_spawn()` | Per player, at every spawn: takes the vest away; when a saved match loads, only checks it |
| `cvp_check_saved_vest()` | Saved match: logs the vest that came back; at level 0 removes the room for armor points |
| `cvp_take_unearned_vest()` | Takes the vest every 0.1 s until round 1 starts, and once more 1 s later |
| `cvp_take_vest_if_unearned()` | Takes vest, armor points and plates, unless the player owns a vest that is not the starting one |
| `cvp_remove_armor_points()` | 0 points out of 0, which the game sees as full |
| `cvp_on_armor_purchased( params )` | Remembers that the player bought a vest |

## Functions: `cursed_vanilla_plus_armor_prices.gsc`

| Function | Does |
|---|---|
| `cvp_choose_vest_prices()` | Settings: the prices with and without Mister Peeks Mayhem |
| `start()` | Starts the function below |
| `cvp_set_vest_prices()` | Waits for the game's price list, then sets our prices of level 1, 2 and 3 |
| `cvp_set_vest_price( vest_level, price )` | Puts our own entry in the price list. The repair price is the game's, but never more than buying |

## Functions: `cursed_vanilla_plus_armor_wallbuys.gsc`

| Function | Does |
|---|---|
| `start()` | The list of walls, and the game's callback for new ones |
| `cvp_on_wall_created( params )` | The game's callback for each new wall: remembers it |
| `is_armor_wall( interactable )` | True for an armor wall |
| `remember_walls_in_game_list()` | Second way to find walls: the game's list `level.interacts` |
| `remember_wall( armor_wall, found_by )` | Adds a wall to `level.cvp_armor_walls`, once. Gives it our text function if it has another one |
| `position_to_text( position )` | "x y" for the log |

## Functions: `cursed_vanilla_plus_armor_wallbuy_title.gsc`

| Function | Does |
|---|---|
| `start()` | Our text function in a level field, for `armor_wallbuys`, then the thread below |
| `cvp_give_new_walls_our_text()` | Puts our text function in the one place where the game gets it for every new armor wall. Once, before any wall exists |
| `cvp_wall_text( armor_wall, player )` | Calls the game's function first; without a vest, changes only the title |

## Functions: `cursed_vanilla_plus_armor_wallbuy_chalk_colors.gsc`

| Function | Does |
|---|---|
| `start()` | Constants and the look of the walls |
| `send_vest_number_for_wall()` | Per player, every 0.25 s: the vest number for the chalk near a wall, the real one elsewhere |
| `cvp_vest_number_near_wall()` | The level the wall sells next; 3 for gold |
| `cvp_real_vest_number()` | What the game itself would send |
| `cvp_is_near_a_wall()` | Within 1000 units of an armor wall |
| `cvp_keep_wall_look_right()` | Every 0.25 s: looks for walls we don't know yet, then the look all walls should have |
| `cvp_is_orange_needed()` | True while level 3 is for sale, or after level 3 in a match without gold |
| `cvp_set_wall_look( look )` | Changes only walls that show something else now |

## Functions: `cursed_vanilla_plus_armor_hide_hud_plates.gsc`

| Function | Does |
|---|---|
| `hide_without_vest()` | Per player: shows the HUD plates only with a vest. Leaves it to the gold-only relic while that is on |
| `cvp_show_hud_armor( is_shown )` | The two steps that switch the plates on the player card |

## Functions: `cursed_vanilla_plus_armor_players_vest_check.gsc`

| Function | Does |
|---|---|
| `has_no_vest()` | True when this player has vest level 0 and no gold |
| `has_gold_vest()` | Reads the game's gold flag of the player |
| `is_anyone_without_vest()` | True when a player has vest level 0 and no gold |
| `everybody_has_vest_level( vest_level )` | True when every player has at least this level |
| `is_gold_only_relic_on()` | Reads the game's flag of the relic that removes all armor except gold |

## Functions: `cursed_vanilla_plus_armor_old_saves.gsc`

| Function | Does |
|---|---|
| `start()` | Called by the main file in standard and Survival with the option off. Writes down new walls and starts the watch |
| `cvp_note_wall( params )` | Writes a new wall down, in case the armor part starts later |
| `cvp_watch_for_saved_player_without_vest()` | In the first two minutes of round play: when a living player has vest level 0, starts `armor_main` so the wall sells level I |
| `cvp_remember_noted_walls()` | Hands the walls written down to `armor_wallbuys` |
| `cvp_log_vests_of_players()` | Logs what vest each player has |

## Settings, variables and game names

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
| `level.cvp_our_wall_text` | Our own one (`armor_wallbuy_title`), so `armor_wallbuys` can give it to a wall that misses it |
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

## Rules to keep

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
