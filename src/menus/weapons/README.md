# Weapon menus

The loadout and Gunsmith screens: the BO7 and BO6 tabs, the camo categories and the order of the
tactical list. Which slots a Cursed match lets you change is in `starting_loadout/`.

## Files

| File | Holds |
|---|---|
| `cursed_vanilla_plus_menu_camo_categories_post.lua` | The BO6 tile on the Camos screen says BO6, without the BlackCell look |
| `cursed_vanilla_plus_menu_camo_order_post.lua` | The camo categories in the user's order, and Kronos's BO7 Cut Content split into BO7 Cut and BO7 PAP; on a BO6 weapon BO7 Cut is called BO7, and the tiles have their own order without Unlocked |
| `cursed_vanilla_plus_menu_tactical_order_post.lua` | The LT53 Kazimir last in the tactical list of the Zombies loadout |
| `cursed_vanilla_plus_menu_weapon_tabs_post.lua` | BO7 and BO6 tabs on each weapon class list of the Zombies loadout, when Kronos's Carry Forward adds BO6 weapons |

## Functions: `cursed_vanilla_plus_menu_camo_categories_post.lua`

The Camos screen uses its tile widgets again while you scroll. The BlackCell look hides the name,
paints it yellow, shows the logo and changes the frame, and the game never undoes that when the
widget gets a normal tile. BO6 was the one that got the old BlackCell widget. We add a watcher to
every camo tile the game builds (`MenuBuilder.BuildRegisteredType`, only for that widget).

| Function | Does |
|---|---|
| `key( hash )` | The game's hash of a function or field name |
| `undo_premium_look( tile, controller )` | Name visible and in its normal colour, logo hidden, frame normal |
| `tile_name( tile, controller )` | The name the tile shows, for the log |
| `on_new_tile( is_premium )` | The watcher. Undoes the look when a normal tile follows a premium one (or the first time, when we can't know) |

Rule to keep: **don't hook the function that builds the list of tiles**
(`WEAPON_CAMO_CATEGORY[0x5edef36c87c43df4]`). Kronos wraps it to add its own tiles, and does it again
when it finds another wrapper on top: its tiles could then be there twice.

## Functions: `cursed_vanilla_plus_menu_camo_order_post.lua`

When the Camos tab opens, the game fills the tile list `WEAPON_CAMO_CATEGORY[0x2931b7f8ff93f2af]` (Unlocked,
then its categories), Kronos adds MWII, MWIII, BO6 and BO7 Cut Content at the end, and the tab is shown. We
change that list in place just before the tab shows: two runner fixes call the same step, `camo order` before the tab
`0x362dd8d6deed5589` is built, and `camo order (open tab)` before `TAB[0xe48c3b2eb6514028]`, which keeps the open tab
when you come back from a category (the game fills the list again then). Then four game functions that turn a
tile's number into its category answer from our note, while the screen shows our list or an opened category of it
(the game empties the list then, and looks the category up again after every camo you equip). Kronos wraps the
tile-number function too, so each time the tab shows we put ours back on top if needed (`keep_on_top`), outside
the runner.

| Name | Meaning |
|---|---|
| `TILE_ORDER` | Setting. The categories after Unlocked in reading order: the game's by their `ref` (`event`, `special`...), Kronos's and ours by their tile name |
| `READ_ACROSS_ROWS`, `ROWS` | Setting. The screen fills its 2 rows column by column; `true` places the tiles so `TILE_ORDER` reads across the rows |
| `PAP_CAMO_NAMES`, `LAST_PAP_CAMO_NAMES` | Setting. Lua patterns on the camo's name in the game files: to BO7 PAP, and last in it |
| `LOG_CAMO_TILES` | Setting. `true` logs the split and the finished list |
| `PAP_CATEGORY` | BO7 PAP's category: a table of our own (global, so a reloaded file keeps the same one) |
| `screen` | What the screen shows now: our list, the tiles before category number 1, number -> category, the reading order, positions, Kronos's BO7 Cut Content category |
| `shows_our_list()` | True while the game's tile list is the one we put in order, or is empty: a category of ours is open |
| `split_camos( camos, get_camo )` | Kronos's camos as BO7 Cut and BO7 PAP, the last ones moved to the end |
| `count_text( kronos_text, owned, total )` | Kronos's coloured "44/44" with our numbers |
| `make_tile( kronos_tile, name, category, camos, controller )` | A tile like Kronos's: preview of 5, counts, its command |
| `put_tiles_in_order( controller, log_line )` | Splits the tile, orders the list, writes it back into the game's table, fills `screen` |
| `category_at( previous )` | Our `WEAPON_CAMO_CATEGORY[0x9a9d38f26b83d305]`: tile number -> its category |
| `neighbour_category( previous, step )` | Our arrows (`0xe3f525aa32807849` back, `0x3b7ace65b86ba5d5` on): through every category in reading order, round at the ends |
| `show_category_camos( previous, log_line )` | Our `WEAPON_CAMO[0xcc8ead9ead6e2a32]`: BO7 Cut and BO7 PAP get Kronos's camos, then `keep_camos_of` keeps the right ones and sets the grid's count |
| `keep_on_top( module_name, function_hash, make_ours, log_line )` | Puts our function on top unless it is already |
| `before_the_tab_shows( log_line, controller )` | The step both fixes run |

## Functions: `cursed_vanilla_plus_menu_tactical_order_post.lua`

One fix with only `change_answers`, on `EQUIPMENT[0xaa07c09d38fa4e9e]( controller )`: the game builds the tactical or lethal list
there and sorts it by order number. We move `equip_blackhole_bomb` (the LT53 Kazimir) to the end of the finished list. The
Smoke Grenade is added in the same function's answer; the order of the two fixes makes no difference. Offline test:
`test_tactical_order.lua` (7 checks).

## Functions: `cursed_vanilla_plus_menu_weapon_tabs_post.lua`

Splits each weapon class list (PISTOLS, SHOTGUNS...) of the Zombies loadout in two tabs, BO7 (`sat_` weapons) and
BO6 (`t10_`), when Kronos's Carry Forward adds BO6 weapons. The game fills the list with
`WEAPON[0x651a6c4adce94d00]( picker, controller )`, which hands it to `LOADOUT[0x2a4a8b69a4073ac3]( controller,
list, blueprints )` to show it. Just before that, we cut the list in place to the open tab's weapons and drop
headings with nothing under them; on the BO6 tab all weapons stand under the list's first heading (SEASONAL, or
PROGRESSION in a class without it). A tab switch asks the game to fill the list again. Opens on the tab of the equipped weapon, or on the tab you left when you come back from the Gunsmith (see `opening_tab`); the
open tab stays while switching classes with the bumpers; a class without BO6 weapons has no tabs. In the builds
view (a weapon's builds open) the tabs take no stick and no clicks. While the tabs are shown, the right stick no
longer switches the STATS / MASTERY panel (the picker's gamepad button handler is wrapped); the panel switches by
itself every `SWITCH_PANEL_EVERY_MS` (10 s) instead, as the stick would. Settings as in the operator tabs,
plus `NAME_STARTS`, `LOG_WEAPON_LIST` and `SWITCH_PANEL_EVERY_MS`. The RS prompt beside STATS / MASTERY is hidden then: every part of the picker with that prompt's text (our header left out), on every check, since hiding the named part once was not enough. Offline test: `test_weapon_tabs.lua` (39 checks). Log lines:
`[cvp] weapon tabs: ...`.

| Function | Does |
|---|---|
| `key( hash )`, `game_function( module, hash )` | As in the operator tabs |
| `is_heading( row )`, `weapon_name( row )`, `tab_of( row )` | A heading row (SEASONAL...); a row's weapon name; its tab from the name |
| `has_bo6( list )`, `bo6_rows( list )`, `rows_of_tab( list, tab )` | Whether a list has BO6 weapons; the BO6 rows under one heading; the rows of a tab |
| `text_of( value )`, `log_list( list, log_line )` | Writes a list to the log, weapon by weapon (`LOG_WEAPON_LIST`) |
| `new_text(...)`, `tab_left`, `draw_tab_text`, `build_tab`, `build_header`, `show_chosen_tab`, `show_stick_icon` | The header, as in the operator tabs |
| `game_tabs_on( picker )` | Is the game's own tab row on? Then we stand aside |
| `fill_fix.before_call`, `fill_fix.change_answers` | Around the game's fill: keeps the picker, builds the header, starts the state of a new picker |
| `show_fix.before_call( log_line, controller, list )` | The first time with tabs it asks `opening_tab`. Cuts the list to the open tab just before the game shows it |
| `equipped_tab( picker, controller )` | The tab and name of the equipped weapon: the picker's `_equippedWeapon`, else the loadout |
| `opening_tab( picker, state, scoped )` | The tab a new picker opens on, and why (for the log): the remembered tab (`cvp_open_tab` in the screen's scoped data), the tab you left when the builds are open, the equipped weapon's tab, BO7 |
| `show_tab( picker, state, tab )` | Opens a tab and remembers it: the game fills the list again. On an error the tabs go and the whole list comes back |
| `in_builds_view( picker )`, `can_switch( picker )` | No switching while a weapon's builds are open: the game's own value of the open view (`OPEN_VIEW`), or the focus on the builds list |
| `value_at( path )`, `stick_switches_panel( picker, event )` | A game value by its path; would the game switch STATS / MASTERY on this event? |
| `panel.take_over_stick( picker, state )` | Wraps the picker's gamepad button handler once: a right stick push left or right stops there while the tabs are shown |
| `switch_panel( state )`, `on_screen( picker )`, `panel.count( picker, state )` | Every 10 s, on the weapon list with tabs (not the builds view): STATS / MASTERY to the other side, as the stick would |
| `find_prompts( picker, state )`, `hide_prompt( prompt, hide )`, `panel.show_prompt( picker, state )` | Finds every RS prompt in the picker (again every second) and, while the tabs take the stick, hides it and empties its text, so the game has nothing to fade in. Gives the text back in the builds view and without tabs |
| `on_click( picker, tab )`, `on_stick( picker, event )` | A click or a right stick push switches tabs |
| `check_again()` | Every 150 ms: stick back in the middle, stick icon shown or hidden |
