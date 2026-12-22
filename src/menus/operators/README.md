# Operator menu

The operator screen: which operators show and in which order, the BO7 and BO6 tabs, and the
crew backgrounds. The order itself: `docs/OPERATOR_ORDER.md`.

## Files

| File | Holds |
|---|---|
| `cursed_vanilla_plus_menu_operator_backgrounds_post.lua` | Gives chosen operators the crew's purple background on the operator select screen |
| `cursed_vanilla_plus_menu_operator_tabs_post.lua` | BO7 and BO6 tabs on the operator select screen, when Kronos adds BO6 operators, in every Zombies mode |
| `cursed_vanilla_plus_menu_operators_post.lua` | Hides and sorts operators on the operator select screen, in the user's order (`docs/OPERATOR_ORDER.md`) |

## Functions: `cursed_vanilla_plus_menu_operator_backgrounds_post.lua`

Every operator tile (widget `0x830b559187400e41`) has a crew image (part `0x3281713f79b37c0c`) behind the
operator's picture. The game shows it only for operators made for this game, the Zombies crew: the tile
function `0x5bd0e218f082370c` decides, each time the tile gets an operator. That image is the purple
background and an animated effect in one. `crew` shows that image (the user's choice); `plain` puts a colour of our own
under the picture instead, for the background without the effect. We wrap that tile function on every tile the game builds
(`MenuBuilder.BuildRegisteredType`, only for that widget); the screen reuses its tiles while you scroll,
so it runs again for every operator a tile gets.

| Name | Meaning |
|---|---|
| `BACKGROUND_OPERATORS` | Setting. `[loot id] = "plain"` (only our colour) or `"crew"` (the game's crew image, with its effect) |
| `PLAIN_BACKGROUND_COLOR` | Setting. `{ r, g, b }` from 0 to 1. The screen shows it about 1.5 times as bright |
| `plain_background_of( tile )` | Our background, made once per tile, under the picture (`addElementBefore`) |
| `give_background( tile, log_line )` | After the game's choice: the look for the operator the tile shows now (`tile._operatorLootID`); hides ours again for any other |

## Functions: `cursed_vanilla_plus_menu_operator_tabs_post.lua`

Splits the operator grid in two tabs, BO7 and BO6, when Kronos's BO6 Operators setting adds BO6 operators.
A BO7 operator has the field `lootIndex`, a BO6 one has none. The screen (SoloOperatorSelect
`0x6f5877a0229c03a2`) keeps its list in `_operators`; we keep the whole list and give the screen only the open
tab's part, then redraw its grid (`SetNumRows`, `SetNumChildren`, `RefreshContent`). The order stays the one of
`cursed_vanilla_plus_menu_operators_post.lua`. Opens on the tab of the equipped operator; no BO6 operator, no tabs. Where the game's own
tab row is on (Multiplayer, Warzone), it stands aside. Hooks through the fix runner: the screen's build, and the
skin screen's (ItemDetails), so backing out of a BO6 operator's skins comes back to the BO6 tab and that operator.
Settings at the top: the header's place and size, the tab pictures, colours, and how far the right stick must go.
Offline test: `test_operator_tabs.lua` (53 checks). Log lines: `[cvp] operator tabs: ...`.

| Function | Does |
|---|---|
| `key( hash )`, `game_function( module, hash )` | A game name as the game's tables use it; a game function by module and hash |
| `is_bo6( operator )`, `has_bo6( operators )`, `operators_of_tab( operators, tab )` | Which game an operator is from; whether a list has BO6 ones; the part of the list for a tab |
| `shuffle_tiles( screen )` | How many tiles the grid has before the first operator (the shuffle tile) |
| `new_text(...)`, `tab_left( tab )`, `draw_tab_text( button, tab )` | The tab's look without its picture: "BO" in white and the number in its colour |
| `build_tab(...)`, `build_header( screen, log_line )` | The header: the stick icon, two clickable tabs and the line under the open one |
| `show_chosen_tab( header, tab )`, `show_stick_icon( screen, state )` | Highlights the open tab; shows the stick icon only while a gamepad is in use |
| `redraw_grid( screen, state, operators, first_time )`, `place_of( wanted )` | Gives the grid the open tab's operators and redraws it; finds an operator's tile |
| `show_tab( screen, state, tab, first_time )` | Opens a tab |
| `check_screen()` | Every 150 ms: a new list from the game is kept and cut again |
| `can_switch( screen )`, `on_click( screen, tab )`, `on_stick( screen, event )` | A click on a tab, or a right stick push left or right, switches tabs (once per push) |
| `fix.change_answers`, `details_fix.change_answers` | The two fix runner hooks: the operator screen and its skin screen |

## Functions: `cursed_vanilla_plus_menu_operators_post.lua`

The game function `OPERATOR[0xf984b15da88608ac]` returns the operators of the operator select
screen and how many are unlocked. We leave the hidden ones out, lower that count, and put
the rest in our own order. With a hidden operator equipped, the game should put the focus on the
first tile (read in the code, not tried).

| Name | Meaning |
|---|---|
| `HIDDEN_OPERATORS` | Setting. The loot ids to hide; not places, those change when operators are added |
| `OPERATOR_ORDER` | Setting. The order of the screen, by loot id: the user's own choice, also in `docs/OPERATOR_ORDER.md`. Keep the two the same |
| `SORT_OTHER_OPERATORS` | Setting. For operators not in `OPERATOR_ORDER`: `true` sorts them by name, BlackCell last; `false` keeps the game's order |
| `LOG_OPERATOR_LIST` | Setting. `true` logs every operator as the screen shows it: place (shuffle tile = 1), name, loot id and number of skins, to find a loot id |
| `skin_count( operator, controller )` | How many skins an operator has, as the game counts them on the tile |
| `log_operators( operators, log_line, controller )` | Writes our finished list, once |
| `leave_out_hidden( operators )` | The list without the hidden ones, and how many of those were unlocked |
| `readable_name( operator )` | The name in the player's language, in capitals; empty if the game has none |
| `is_blackcell( operator )` | Asks the game's own check, the one that also colours the tile |
| `sort_by_name( operators, log_line )` | The others by name, BlackCell last. Same name: the game's order. Writes the names to the log |
| `put_in_our_order( operators, log_line )` | `OPERATOR_ORDER` first, then the others. One of the list that is not there is skipped |
