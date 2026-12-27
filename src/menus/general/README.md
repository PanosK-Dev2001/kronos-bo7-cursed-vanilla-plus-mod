# General menus

Fixes for menus of the whole game: the start in Black Ops 7, the home page of Call of Duty HQ, the
Debug Options page, and menu parts that are hidden.

## Files

| File | Holds |
|---|---|
| `cursed_vanilla_plus_boot_into_bo7_post.lua` | Starts the game in the Black Ops 7 menu instead of Call of Duty HQ (off with Vega Menu on) |
| `cursed_vanilla_plus_cod_hq_home_only_games_post.lua` | The home page of Call of Duty HQ: no FEATURED, no LAST PLAYED, and GAMES in the middle with only Black Ops 7 |
| `cursed_vanilla_plus_cod_hq_hide_store_and_battle_pass_post.lua` | Call of Duty HQ without the tabs STORE and BATTLE PASS, also in its side panel |
| `cursed_vanilla_plus_debug_options_page_post.lua` | The Debug Options page of the settings: the PATCH NOTES icon, no double Combat Roll Camera rows, and the category CVP UNLOCKS at the end |
| `cursed_vanilla_plus_menu_hide_parts_post.lua` | Hides the level widget in the menus' top bar, the mode box of the Black Ops 7 main menu and the XP tokens of the Zombies lobby, loading screens and pause menu |

## Functions: `cursed_vanilla_plus_boot_into_bo7_post.lua`

Once per game start, when Call of Duty HQ (menu `mainmenu`) is on top and its start-up popups are done, it uses the
game's own launch action for Black Ops 7 (menu `gamemainmenu`). It does nothing with Vega Menu on (Vega does the
same), or when the game is told to start in Multiplayer or Warzone. Coming back to Call of Duty HQ later is left alone.

| Function | Does |
|---|---|
| `log_once`, `to_hash`, `get_field`, `call_function`, `is_name` | Helpers, as in the other Lua files |
| `topmost_menu()` | The menu on top (`LUI.FlowManager.GetTopmostMenu()`) |
| `hq_popups_done( controller )` | Has Call of Duty HQ finished its start-up popups? |
| `forced_to_other_game()` | Is the game told to start in Multiplayer or Warzone? |
| `check_once()`, `check_again()` | Launches Black Ops 7 once, when all of the above allow it |
| `state.stop()` | Stops when the file is loaded again |

## Functions: `cursed_vanilla_plus_cod_hq_home_only_games_post.lua`

The home page of Call of Duty HQ (`CODHQHome`, `0x4ee904189cbd65f9`) can leave out FEATURED, LAST PLAYED and single games by itself. Four
menu fixes loader fixes give it the answers for that, so the page sets the selected tile and the controller's way through the tiles itself.
Offline test: `test_cod_hq_home_only_games.lua` (19 checks).

| Fix | Game function | Does |
|---|---|---|
| `hq home last played` | `CODHQ[0x465529480b70e020]` | `own_answer`: there is no last played game |
| `hq home featured` | `CODHQ[0xb8c14ceb029e2a6f]`, fills the list of games | Right after it: the width of FEATURED becomes 0 columns, so the page leaves it out. Not sooner: the list starts with another place then. With an empty list FEATURED stays |
| `hq home only black ops 7` | `CODHQ[0xb8c14ceb029e2a6f]` too | Every tile that is not Black Ops 7 (Warzone) gets a width of 0 columns: the page builds no tile for it. Without Black Ops 7 in the list all stay |
| `hq home games` | `MenuBuilder.BuildRegisteredType`, only for this page | Puts GAMES in the middle |

| Name | Does |
|---|---|
| `GAMES_TOP` | Setting: the top of the title GAMES on the 1080 high page |
| `ONLY_BLACK_OPS_7` | Setting: `false` brings the tile of Warzone back |
| `put_games_in_the_middle( page, log_line )` | Ties GAMES to the middle of the page, `GAMES_TOP` from the top. Logs which other parts are still there |

## Functions: `cursed_vanilla_plus_cod_hq_hide_store_and_battle_pass_post.lua`

Two menu fixes loader fixes with only `own_answer`: the game asks `MAINMENUTABS[0x5965b6f6318ecf9b]` (STORE) and `MAINMENUTABS[0x4277af4ed895e153]`
(BATTLE PASS) if they are hidden, for the tabs of Call of Duty HQ and for the list in its side panel. We say yes. The list is `HIDDEN`: take a line
out to bring one back. The Black Ops 7 menus ask other functions. Offline test: `test_cod_hq_hide_store_and_battle_pass.lua` (6 checks).

## Functions: `cursed_vanilla_plus_debug_options_page_post.lua`

One fix with only `change_answers`, on `OPTIONS[0xfec7d49c20195a9e]( player, page id )`, which gives a new table for a settings
page each time. For the page `OPTIONS.TabIds.DEBUG` we fill in the icon and the name of our own function for the rows. Kronos
wraps the function that asks for the rows, and puts itself back on top of any other wrapper, so we stay below it: it
adds its own rows to what our function gives. Offline test: `test_debug_options_page.lua` (23 checks).

| Name | Meaning |
|---|---|
| `PAGE_ICON`, `HIDE_DOUBLE_ROWS`, `ADD_CVP_UNLOCKS` | Settings |
| `for_each_row( list, use_row )` | Goes through the rows of all sections and groups |
| `row_name( row_id, player )` | The name on the screen, or nil when the game does not know it yet |
| `find_double_rows( sections, player )` | The rows whose name another row of the game's own page has too |
| `copy_without( list, unwanted_rows )` | A copy of the sections without those rows; the game's tables stay as they are |
| `rows_to_hide( sections, player, log_line )` | The double rows, or none after an error |
| `add_cvp_unlocks( our_copy, log_line )` | Step 1: puts our two switches at the end of the first group, the only one Kronos keeps, in the copy that `copy_without` made. Never copy that copy: the game stops with an error. The rows come from `lobby_cvp_options` |
| `with_cvp_category( groups )` | Step 2: new groups, with our rows under the heading `CVP_UNLOCKS_HEADING`, now with the switches under Show More, which Kronos drops; nil when our rows are not on the page |
| `window_fix.change_answers( ... )` | Puts step 2 in front of `UpdateOptions` of the window that draws the settings, after Kronos |
| `new_list_function( list_name, games_function, log_line )` | The function the page gets: the game's sections without the double rows and with our switches. After an error: the game's own |

## Functions: `cursed_vanilla_plus_menu_hide_parts_post.lua`

Hides six parts of the menus. The two in Call of Duty HQ (2026-12-27) are the season at the top left (`0xc8e0a77a33b16f2e` in `CODHQMenuTitle`, closed, since it has a timer)
and the arrow at the right edge of HOME (`0x9c3e3bdecc4d2acf`). The page switches the arrow on each time a game is selected, so it has `keep_field`; the controller never goes
to a hidden part, so right on the last game does nothing. Two more in every mode: the level widget in the top bar (type `0xddc1f7838e9f0e4e`) and the
mode box at the bottom right of the Black Ops 7 main menu (type `0x3a8b7ba4b90a9302`). Two only in Zombies: the XP tokens, a `field`
(`0x3f5ce2c88a2f6a6d`) of the PLAY tab (type `0x7b4082f076a1aac5`) and of the LOBBY tab of a match that is about to begin
(`0xfa33f32901703730` and `0xe068147fcd4509ae`). Multiplayer has that LOBBY tab too, so there `only_in_zombies` asks the game for the
mode. `hide_field( owner, part )` also takes the field off the tab: the tab plays animations on the parts it has.
The fourth is the challenges panel (`0xee20bb189595aaaf`) of that LOBBY tab. It has `close`, so it is also closed (`closeTree`): hidden only, it
would still listen to its buttons NEXT and ALL CHALLENGES.
Since 2026-12-21 also the XP tokens of the loading screen of a match (`LoadingParallax`, `0x1cd72da255210708`) and of the NAVIGATION page of the
pause menu's side panel (`GlobalPanelNavigation`, `0x9b5f10de5ca4516e`), both only in Zombies. That page measures the tokens again when a
setting changes (it would stop with an error without them), so it has `keep_field`: `keep_hidden( widget )` keeps the field and locks the
tokens hidden instead. One menu fixes loader fix per part,
on `MenuBuilder.BuildRegisteredType` with `only_for`. The first top bar can be built before the hook is ready, so
for 3 minutes after start the screen is also searched for these parts (every 100 ms for the first 10 seconds, then once a second), by their id and their
parent's id. The list is `HIDDEN_PARTS`. Offline test: `test_menu_hide_parts.lua` (33 checks). When a match loads, the menu code starts again and builds the loading screen before the hooks are back (2026-12-21: its tokens showed for 1-2 seconds), so this file asks the menu fixes loader to hook its fixes at once (`hook_now`).

| Function | Does |
|---|---|
| `call_method( object, name, ... )` | Calls a widget method if it has it, errors caught |
| `hide( widget )` | Hides a part: not visible, see-through, no mouse |
| `keep_hidden( widget )` | Replaces the part's own `SetVisible` and `SetAlpha` by ones that always hide it, and hides it again right after each `AnimateSequenceBinary` |
| `hide_field( owner, part )` | Hides the part in its owner, and makes the owner forget it (or, with `keep_field`, locks it hidden) |
| `fix.change_answers( answers, log_line )` | Hides the part the game just built |
| `to_hash( name )`, `id_of( widget )` | A name as the game's hash; a widget's id |
| `look_through_screen()`, `look_again()` | Searches the screen for parts built before the hook; again every 100 ms for 10 seconds, then every second, until all are found or 3 minutes passed. The log gives the time it took |
