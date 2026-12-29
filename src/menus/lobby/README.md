# Lobby menus

The Zombies lobbies: the list of buttons, the CVP OPTIONS page, your player card, the challenges
panel, the order of the maps and the rewards box beside them.

## Files

| File | Holds |
|---|---|
| `cursed_vanilla_plus_lobby_challenges_panel_post.lua` | Challenges panel of the Zombies lobby and the pause menu: no weekly page, the daily box as high as its rows |
| `cursed_vanilla_plus_lobby_cvp_options_post.lua` | The CVP OPTIONS page, and what its button in the lobby menu does. Also saves the CVP Unlocks of the Debug Options page |
| `cursed_vanilla_plus_lobby_button_list_post.lua` | The Zombies lobby menu: one list of buttons at the top left instead of the tabs, the challenges panel below it, CVP OPTIONS at the bottom left |
| `cursed_vanilla_plus_map_selection_order_post.lua` | The order of the maps on the Map Selection screen, in every Zombies mode |
| `cursed_vanilla_plus_map_rewards_box_post.lua` | The rewards box of a map at map selection: also in Rogue Run, hidden in Survival, and without the page CHALLENGES on Astra Malorum |
| `cursed_vanilla_plus_lobby_player_card_post.lua` | The player panel of the Zombies lobbies: your level card and calling card showcase instead of "*No details on this player", with your emblem, calling card and online lines |

## Functions: `cursed_vanilla_plus_lobby_challenges_panel_post.lua`

Two changes to the challenges panel (`ChallengePlaylistContainer`, `0xee20bb189595aaaf`), only when the PLAY tab of the
Zombies lobby (`ZMPlayMenu`, `0x7b4082f076a1aac5`) builds it, or anything else while the chosen mode is a Zombies one (the lobby of a match that is about to begin, the pause menu).
Offline test: `test_lobby_challenges_panel.lua` (29 checks).

| Function | Does |
|---|---|
| `without_weekly_page( add_pages, log_line )` | Wraps the function that puts the pages in the panel: while it runs, the game's condition "weekly challenges are on" (`CONDITIONS`, `0xf6b62727dc4f49ec`) says no; then the game's own is back, also after an error |
| `pages_fix.change_inputs( inputs, log_line )` | On "run later" (`WEAPON`, `0xe63f17cb67ff4bed`: widget, function, ms): starts `watch_box` and swaps that function, only for our panels. Before the pages go in, because once the weapon data is loaded the game seems to run the function at once, during the build |
| `height_for_rows( panel, page )` | Measures the box and the rows on the screen: the height that leaves the same space under the last row as above the first |
| `fit_box( panel, log_line )`, called once per panel by `watch_box` | Wraps the panel's own `UpdateContainerHeight`, which the game calls with the new page at every change of page. Daily page: sets the height found last at once (`FIRST_HEIGHT`, 358, the first time), then measures every 100 ms (after 3 s every second) and gives the game's function a stand-in page with our height whenever the box, standing still, really has another one. Never higher than the game has it, at most 20 changes. Other pages: the game's height |
| `tab_fix` | Notes that the PLAY tab is being built (for `pages_fix`), then calls `watch_box` in case the pages did not |
| `panel_fix` | The same for the panel itself, wherever it is built while `is_zombies()` says yes: the match lobby and the side menu behind the pause menu |

## Functions: `cursed_vanilla_plus_lobby_cvp_options_post.lua`

Test build of the OpenSpec change `start-without-armor-switch`: the armor option works, the HUD option does nothing yet.
The page is the game's own settings screen. It asks the `OPTIONS` module for its pages and for the data of each row;
while our page is open we answer with ours. A new option is one line in `OPTION_ROWS`.
The CVP Unlocks are in `UNLOCK_ROWS`: the same kind of row, on until turned off (`on_at_first`). They stand on the Debug Options page, not on ours.
"Unlock Rogue Run Rewards" is a choice of Off, On and Custom. Its switches under Show More are `REWARD_ROWS`: they have no entry of their own, the mix is saved as one, `cvproguemix` ("1,0,1,...").
The order of `REWARD_ROWS` is also that of the list in `cursed_vanilla_plus_rogue_run_all_upgrades.gsc`: change both together.

| Function | Does |
|---|---|
| `find_entry( entry )`, `is_on( option )` | Looks an option up in Kronos's BO6 build settings (`kronos_bo6_zmb`..`39`); `is_on` takes a change that still waits first |
| `are_settings_loaded()` | True once Kronos has filled its settings, or after 5 seconds in the lobby without any |
| `shared.is_on( entry )`, `shared.is_reward_unlocked( reward )`, `shared.unlock_rows()`, `shared.unlock_rows_with_show_more()`, `shared.new_group( heading, rows )` | For our other files, in the global table `CursedVanillaPlusOptions`: is this switch or this reward on (kept for half a second), the rows of the CVP Unlocks without and with Show More, and a group with a heading |
| `remember( option, value )` | Changes only our own entry there, and tells Kronos to read its settings again |
| `remember_wanted()` | Writes the changes in `shared.wanted` once the settings are loaded; tries again when the game refuses |
| `log_loaded_options()` | Log, once: what the options were |
| `game_table( fields )` | Turns our fields into a table the settings screen can read |
| `new_page()`, `page_groups()`, `row_data( option )` | The page, its one group of rows, and one row with its name, description, and how to read and change it |
| `open_page( player )` | Keeps what the settings screen remembers, then opens it at our page |
| `check_page()` | Timer: notices that the page was closed, and calls `put_back_memory` |

Its button is the entry `"cvp options"` in the global table `CursedVanillaPlusLobbyButtons`; the next file builds and places it.

## Functions: `cursed_vanilla_plus_lobby_button_list_post.lua`

Two lobbies with the same code: the Zombies lobby (`LOBBY`) and the lobby where a match is about to begin (`MATCH_LOBBY`). Each
has a table with its page, buttons and tabs, and two hooks: on its page (`ZMPlayMenu`, `LobbyPlayTab`), to build the list, and on the whole screen
(`ZMMainMenu`, `ZMPublicLobby`), to move the tabs away before they are drawn. The orders are the settings `MENU_ORDER` and `MATCH_LOBBY_ORDER`.
Multiplayer uses `LobbyPlayTab` too, so there we ask the game for the mode. Offline test: `test_lobby_button_list.lua` (58 checks).

| Function | Does |
|---|---|
| `find_tab_part( lobby )` | The part of the screen that has the tabs, searched upwards from the lobby's page |
| `hide_tabs( lobby, tab_part )` | Moves the row of tabs above the screen and switches the bumpers off, with the game's own switch on that row |
| `show_tabs( lobby )` | Both back, when our buttons can't be built |
| `select_career_row_later( lobby, tab_part, player )` | CAREER selects nothing when it opens: after its animation, its row gets the focus (PROGRESSION) |
| `open_page( lobby, page_button, player )` | Tells the game's own tabs to go to a page, as a click on the tab did |
| `select_first( lobby, page, button )`, `select_now( ... )` | The button the page selects when it opens or gets the focus back, instead of SELECT MATCH; `select_now` also selects it at once |
| `come_back_to( lobby, button, lobby_button, player )` | A button that opens a screen of its own (`screen` in `CursedVanillaPlusLobbyButtons`, CVP OPTIONS): back from it, that button is selected |
| `build_button( lobby, name, player )` | One button of the list: the game's own button of LOADOUT and AUGMENTS, with the text and press of `CursedVanillaPlusLobbyButtons` |
| `build_menu( lobby, page, player )` | Builds all buttons first, then places them, and SELECT MATCH if it is in the list. A button in the setting `OWN_TOP` (CVP OPTIONS) gets that place, the others stand below each other |
| `move_challenges( page )` | The challenges panel between CAREER and CVP OPTIONS, only in the Zombies lobby |
| `grey_out_buttons( lobby, tab_part )` | A button whose tab the game has switched off is grey and does nothing. Only WEAPONS in the match lobby, as far as we know |
| `select_button_of_last_page( lobby, player )` | Back from another page: selects the button of that page. The tabs remember it in `previousTabIndex` |
| `link_player_list( lobby, player_list )` | Match lobby: left from the players goes to our first button when the game has nothing there |
| `link_buttons( lobby )` | Controller: up and down through the list, past grey buttons. Up from the top button and down from the bottom one stay on it. The challenges are skipped: the game never selects anything in them. Again whenever the game writes its routes anew |
| `check_button_screen( lobby )` | Timer: notices that a button's own screen opened and closed; on the same page it selects that button |
| `check_lobby( lobby )` | Timer: the routes, the bumpers, and the tabs of a lobby that was built before our hook |

Rule to keep: **never hide the tabs without our buttons**, or WEAPONS, OPERATORS and CAREER can't be reached with a mouse.

## Functions: `cursed_vanilla_plus_map_rewards_box_post.lua`

The game looks rewards up by a card's playlist number, and Kronos's own cards have numbers the table does not know. The box asks functions of
`PlaylistUtils` for its values. While one of them runs, the game's list of cards holds a stand-in: for Kronos's Rogue Run cards one with the official number, for Astra Malorum one with a number that is in no table.
The table and the numbers: `docs/NOTES.md`, "The rewards box at map selection". Offline test: `test_map_rewards_box.lua` (23 checks).

| Name | Does |
|---|---|
| `ROGUE_RUN_PLAYLISTS` | Name of Kronos's card, and one official playlist of the same map and mode |
| `with_official_playlist( card, playlist )` | The stand-in: the same card with the official number, and "I am a Survival card", because the game looks in this table only for those |
| `with_no_playlist( card )` | The stand-in for Astra Malorum in Standard, Directed and Cursed: a number that is in no table, so the box finds no CHALLENGES. Intel goes by the card's name and stays |
| `stand_in_card( card )` | Which stand-in a card gets, or nil |
| `ask_with_stand_in_cards( games_function, player, ... )` | Runs a function of the game while the stand-ins are there. Outside of it everybody sees Kronos's cards |
| `add_box_value( value_name, function_hash, change_value )` | One value of the box: asked with the stand-ins, then changed by `change_value` if there is one |
| `add_completed_value( ... )` | The lock, the bar and the count: completed when `is_reward_unlocked( card, page )` says so. `UPGRADES_IN_BOX`: which page shows which permanent upgrade |
| `count_fix.change_answers( ... )` | How many rewards: 0 in Survival; for every card with a stand-in the game counts again |

## Functions: `cursed_vanilla_plus_map_selection_order_post.lua`

The game function `Lobby[0x0abec982187838da]` builds the rows of the Map Selection screen for
the mode you picked. We wrap it and change the order of the rows it returns. The order lists at
the top (`MAP_NAME_ORDER`, `SURVIVAL_CARD_ORDER`, `ROGUE_RUN_CARD_ORDER`) are the only thing to
edit for another order. Log lines: `[cvp] map order: ...`, with the game's list and ours.

| Function | Does |
|---|---|
| `read_row_detail( row, detail_name, controller )` | A row's `mapName` or `playMenuRef` (its card) |
| `place_in_order( order, wanted_name )` | Place of a name in an order list, or nil. Accepts text and hashes |
| `put_in_order( rows, order, detail_name, controller )` | The rows we know swap places among themselves, the others stay. Nil when fewer than two are known, or when two rows are the same |
| `describe_rows( rows, controller )` | The list as text, for the log |
| `fix.change_answers( answers, log_line, controller )` | Tries the card orders, then the map names |

Rule to keep: **only change the order of the rows, never the playlist data under them.** Kronos
looks maps up there by position; moving them could start the wrong map. A row carries its own playlist.

## Functions: `cursed_vanilla_plus_lobby_player_card_post.lua`

The player panel at the right of the Zombies lobbies (`SocialPlayerInfos`, `0xcb92e10599bc6354`; also the restricted one,
`0x48c0012e4265afd3`, without the new places): your level card and calling card showcase instead of "*No details on this player".
Hooks `MenuBuilder.BuildRegisteredType` for the two panel types, only while the chosen mode is a Zombies one.
Since 2026-12-21 the emblem, calling card and online lines stay on too, so the main lobby looks like the lobby of a match about to begin.
Offline test: `test_lobby_player_card.lua` (29 checks).

| Function | Does |
|---|---|
| `fix_panel( panel, player, log_line )` | On each new panel: `lock_part` on every part of `LOCKED_PARTS`, logs the parts and how many showcase pages there are, then `put_right_after_animations` and `keep_checking` |
| `lock_part( widget, part, counts, log_line )` | Replaces the part's own `SetVisible`: whatever it is told, the game gets `part.shown`. For a `solid` part the same with `SetAlpha`: always 1. Logs a few "was told" lines |
| `put_parts_right( panel, counts, log_line, cause )` | `move_parts`, then every locked part that is on or off the wrong way is put right, with its cause in the log |
| `move_parts( panel )` | The places of `PLACES` (box, level card, showcase), only in the player panel |
| `put_right_after_animations( panel, counts, log_line )` | Wraps `AnimateSequenceBinary` (animations from a file) of the panel, the showcase and the level card: right after each, `put_parts_right`. This is what ended the flicker: those animations switched the parts off without `SetVisible` |
| `keep_checking( panel, counts, log_line )` | Every 250 ms while the panel is on the screen: `put_parts_right`. Stops once the panel, after being placed, has no parent any more |
| `find_locked_part( panel, part )` | The widget of a locked part; nil for an `only_player_panel` part in the restricted panel |
| `find_part( panel, path )` | The widget at a path of fields from the panel, or nil |
| `log_a_few( counts, key, log_line, text )` | At most 3 log lines per part and kind |
| `page_count( player )` | How many showcase pages the game has for the player; for the log |
