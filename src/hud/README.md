# HUD

What you see during a match: the area name without the compass, the ammo in the weapon circle,
the self-revive icon, the numeral boxes, the score feed and the Mission Tracker setting.
The GobbleGum HUD is in `gobblegums/`, the names of the ultra guns in `mystery_box/`.

## Files

| File | Holds |
|---|---|
| `scripts/cursed_vanilla_plus_hud_switches.gsc` | Tells the HUD files what to show in this match, and brings the game's own score feed back where it belongs (namespace `cvp_hud_switches`) |
| `ui/cursed_vanilla_plus_ammo_in_weapon_circle_post.lua` | With the Aetherium theme, a gun's picture in the weapon corner's circle is hidden, the ammo count is centred there and the fire mode icons go under it; melee weapons keep their icon, except the Ballistic Knife |
| `ui/cursed_vanilla_plus_area_name_without_compass_post.lua` | Hides the compass, but keeps the name of the area |
| `ui/cursed_vanilla_plus_hud_changes_allowed_post.lua` | Tells the icon and area name parts if the HUD theme is Aetherium |
| `ui/cursed_vanilla_plus_mission_tracker_hide_when_off_post.lua` | With "Mission Tracker" Off, keeps the quest tracker and its splash hidden after the HUD intro, in every Zombies mode |
| `ui/cursed_vanilla_plus_score_feed_original_post.lua` | The game's own score feed in Directed, and in standard, Survival, Rogue Run and Starting Room with the HUD option off |
| `ui/cursed_vanilla_plus_self_revive_icon_on_portrait_post.lua` | Puts the self-revive icon on the character portrait |
| `ui/cursed_vanilla_plus_weapon_numeral_brightness_post.lua` | Makes the Roman numeral boxes I and II beside the ammo as bright as box III, in every Zombies mode |

## Functions: `cursed_vanilla_plus_hud_switches.gsc`

| Function | Does |
|---|---|
| `switch_everything_off()` | Called by `init()` in every match, Multiplayer too: all HUD dvars off, so none keeps the value of an earlier match |
| `start()` | Every Zombies mode: sets the dvars the Lua files read. `cvp_our_hud` by mode and HUD option, `cvp_game_hud` in Directed and where the option is off, and one for each HUD setting |
| `cvp_bring_back_game_score_feed()` | Where `cvp_game_mode_rules::shows_game_hud()` is true (Directed; standard, Survival, Rogue Run and Starting Room with the HUD option off): waits until Kronos has turned the text in the middle of the screen off, and turns it on again |

## Functions: `cursed_vanilla_plus_ammo_in_weapon_circle_post.lua`

With the Aetherium HUD theme, where our HUD shows (`allows_our_hud()`): the weapon corner (`ZMHUDLoadoutWidget`) shows the ammo count
in the circle instead of the gun's picture, the fire mode icons under the circle, and the ammo mod and Pack-a-Punch tier on its edge.
The scorestreak box (a widget of its own, `StreakList`) moves to the end of the circle's lightning, with every weapon. Melee weapons keep the game's look, except those in `MELEE_WITH_AMMO` (the Ballistic Knife). The
numbers are centred by their digit count (the game cannot measure text). The places, confirmed by the user, are
in `docs/NOTES.md`, "The ammo count in the weapon circle". Offline test: `test_ammo_in_weapon_circle.lua` (111 checks).
At a weapon switch the numbers disappear for `SECONDS_HIDDEN_AT_SWITCH` (0.5) and fade in again in their new place, so nobody sees them jump. When select fire changes akimbo guns to one gun or back, only for `SECONDS_HIDDEN_AT_SELECT_FIRE` (0.25). The ammo mod and the tier stay.
While the corner has the game's look, only the Pack-a-Punch tier moves, opposite the ammo mod icon (`PAP_TIER_MIDDLE_GAME_LOOK`), in every Zombies mode.
Log lines: `[cvp] ammo in circle: ...`.

| Function | Does |
|---|---|
| `log_line`, `to_hash`, `get_field`, `call_method`, `keep_all_results`, `player_number` | As in the self-revive icon file |
| `weapon_in_hands()` | The game name of the weapon in the player's hands |
| `keeps_its_icon( weapon_name )` | A melee weapon without ammo: keeps the game's look |
| `theme_allows()` | Is the Aetherium theme on (`CursedVanillaPlusHudChangesAllowed`)? |
| `digits_of( part )` | Digits of a shown number; 2 when the game gives no text |
| `hook_widget_builder()` | Wraps `MenuBuilder.BuildRegisteredType` to keep each weapon corner and scorestreak box |
| `show_pictures( entry, shown )` | Hides or shows both copies of the weapon picture |
| `place_ammo_panel( entry, left, top )` | Moves the ammo numbers, and puts the ammo mod and tier on the circle's edge |
| `place_scorestreak( entry, at_the_lightning )` | The scorestreak box to the lightning's end (`SCORESTREAK_MOVE`), or back |
| `ammo_place_in_circle( entry )` | Where the numbers go so their middle is the circle's |
| `follow_numbers( entry )`, `follow_number( entry, number, function_name )` | Our function around `setText` of the three ammo numbers, and around `SetVisible` of the left one: the game changes a number, then we centre at once |
| `most_left_digits( entry, digits, read )` | Akimbo: the most digits the left number of this weapon had, so the pair keeps its place while you fire. At most `MOST_DIGITS_COUNTED_IN_AKIMBO` (2) |
| `hide_when_akimbo_changed( entry )` | Select fire changed two guns to one or back: hides the numbers as at a weapon switch |
| `centre_numbers_now( entry )` | Moves the panel when the count of digits changed (10 to 9, a reload). Never hides anything |
| `stop_following_numbers( entry )` | Gives the numbers their own functions back |
| `ammo_counter( entry )` | The part that holds only the ammo numbers (`AmmoCounter`) |
| `is_weapon_switch( entry, weapon_name )` | Did another weapon come into the hands? Attachments don't count |
| `hide_ammo_for_a_moment( entry, seconds )` | Notes the numbers' own alpha, hides them and starts the count; a new switch starts it again |
| `count_down_hidden_ammo( entry )` | Every 100 ms: keeps them hidden, or lets them fade in when the time is over |
| `show_ammo_at_once( entry )` | The numbers back without a fade, when the game's look returns |
| `is_our_theme()` | Is the Aetherium theme on, whatever the match? |
| `place_tier_in_game_look( entry, opposite_the_ammo_mod )` | The tier opposite the ammo mod, or back where the game has it |
| `place_fire_mode( entry, under_the_circle )` | The fire mode icons under the circle, or back |
| `put_back( entry )`, `update( entry, weapon_name )` | The game's look back; or our look for the weapon in hands |
| `check_now()`, `follow_weapon_switches()`, `check_again()` | Checks at once on a weapon switch (subscribed to the weapon name), and every 100 ms |
| `state.stop()` | Undoes everything when the file is loaded again |

## Functions: `cursed_vanilla_plus_area_name_without_compass_post.lua`

Hides the compass at the top of the screen, except the name of the area. Runs
only while our script has set the dvar `cvp_show_only_area_name` to 1 (setting
`level.cvp_show_only_area_name`; shows where `allows_our_hud()` says yes). The name is a text inside
the compass, so the file hides everything around it, part by part, every 50 ms:
the game's animations can show a part again. It moves the name up, shows it for
5 seconds when you enter another area, then fades it out. The game fills in the
name and its color. Settings at the top of the file: `SECONDS_VISIBLE` (0 = always),
`DISTANCE_FROM_TOP`, `FADE_IN_MS`, `FADE_OUT_MS`.
The two pictures the HUD theme fills (purple lightning, for example) show and fade
with the name, smaller and behind it: `THEME_EFFECT_SIZE` (0 = none),
`THEME_EFFECT_BELOW_NAME`. When switched off, everything is put back the way the game had it. Log lines: `[cvp] area name: ...`, at most 60 per game start.

| Function | Does |
|---|---|
| `log_line`, `to_hash`, `get_field`, `call_method`, `keep_all_results` | As in the self-revive icon file |
| `measure( widget )`, `describe( rectangle )` | Where a widget is on the screen; the same as text for the log |
| `hook_widget_builder()` | Wraps `MenuBuilder.BuildRegisteredType` to catch the compass |
| `remember_compass( widget )` | Keeps a new compass |
| `read_switch()` | Reads the dvar our script sets, every second |
| `remember_alpha( hidden_parts, part )` | Notes how solid the game had a part before we hide it (the most solid value seen) |
| `hide_parts_except( widget, parts_to_keep, hidden_parts )` | Goes through everything directly inside the widget and makes it see-through, except the parts to keep |
| `put_back( compass )` | Gives the compass back to the game: alphas, places, and no fade of ours left |
| `new_item( title, widget, ... )`, `find_items( compass, heading )` | The things we move and show: the name and the theme pictures, with their boxes |
| `wanted_middle( item, rectangle )` | Where the middle of an item should be on the screen |
| `keep_in_place( item )` | Moves an item and corrects its place until it fits, then repeats it |
| `start_showing( compass )` | Starts the 5 seconds, then the fade. A newer name cancels the older wait |
| `start_showing_when_area_changes( compass )` | Compares the text with the area shown last |
| `update_item( compass, item )` | Places an item, and shows or hides it as the phase says (visible, fading, hidden) |
| `show_only_area_name( compass )` | Hides the rest of the compass and the heading, then all of the above |
| `update_compasses()` | Every 50 ms: the above for each compass on the screen; forgets closed ones |
| `state.stop()` | Takes our wrapper out again when the file is loaded a second time |

## Functions: `cursed_vanilla_plus_hud_changes_allowed_post.lua`

Our HUD changes show only in some matches and only with the Aetherium theme. This file checks both: the dvar
`cvp_our_hud`, which `init()` sets for the mode and the HUD option, and which theme is on. It
answers for the self-revive icon, the area name and the ammo in the weapon circle. They ask when the game
builds their widget and then five times a second, in `theme_allows_it()`. Without this file,
or when the theme can't be read, the HUD stays normal. Setting: `ONLY_WITH_AETHERIUM`.
Changing the theme during a match works both ways: leaving Aetherium, each part puts
back what it changed (`put_back`). Log lines: `[cvp] HUD theme: ...`.

| Function | Does |
|---|---|
| `get_field( object, name )` | Reads a field by its name's hash, or nil |
| `read_value( data_source )` | What one of the game's data sources holds for you |
| `read_loot_id()` | The number of the theme that is on (Aetherium: 123282), or nil |
| `is_match_with_our_hud()` | True when the dvar `cvp_our_hud` is 1. Logs a change |
| `hud_theme.is_our_theme()` | True with the Aetherium theme, whatever the match |
| `hud_theme.allows_our_hud()` | True when the three parts may change the HUD. Logs the theme when it changes |

## Functions: `cursed_vanilla_plus_mission_tracker_hide_when_off_post.lua`

With "Mission Tracker" Off, the HUD intro at the start of a Zombies match shows the quest tracker and its splash anyway, and
nothing hides them again (`docs/NOTES.md`, "The Mission Tracker setting"). This file keeps both see-through while the game's
"tracker allowed" value is false, in every Zombies mode except Directed, where the tracker always stays on (the user, 2026-12-21). Log lines: `[cvp] mission tracker: ...` (at most 40; lines written
before the log file is ready wait for it). Offline test: `test_mission_tracker_hide_when_off.lua` (23 checks).

| Function | Does |
|---|---|
| `hook_widget_builder()` | Wraps `MenuBuilder.BuildRegisteredType` and keeps the tracker (`0x5985ec6e703283a7`) and splash (`0x50d71334f6777714`) of each player; a newer HUD replaces the older ones |
| `is_directed()` | The game's own Directed check (condition `0x6522dee3cc14ee84`), else the game type `zm_guided`. True, false, or nil when it cannot tell |
| `tracker_allowed( player )` | The game's "tracker allowed": setting On, or Directed. True, false, or nil when it cannot be read |
| `follow_setting( tracker )` | In Directed, or when the mode cannot be told: leaves the widget to the game (and gives back an alpha we took). Otherwise, false: keeps the widget at alpha 0, remembering its own alpha. True: gives that alpha back. Nil: leaves it alone |
| `check_again()` | Every 100 ms: hooks the builder if not yet, runs `follow_setting()` for each widget, writes waiting log lines; stops when a newer copy of this file runs (`stop()` undoes the hook) |

## Functions: `cursed_vanilla_plus_score_feed_original_post.lua`

The game's own score feed in Directed, and in standard, Survival, Rogue Run and Starting Room with the HUD option off. Kronos replaces it in two halves
(`docs/NOTES.md`, "The score feed"). The script undoes the first (`cvp_bring_back_game_score_feed()`) and sets the
dvar `cvp_game_hud` to 1; this file switches off the second, the points beside the player card.
Log lines: `[cvp] score feed: ...`.

| Function | Does |
|---|---|
| `wants_game_feed()` | True when the dvar is 1 |
| `check()` | Calls `Disable()` of Kronos's `LumenCursedPointsP2` when it should be off, and switches it on again in a later match, only if we switched it off |
| `check_again()` | Runs `check()` four times a second; stops when a newer copy of this file runs |

## Functions: `cursed_vanilla_plus_self_revive_icon_on_portrait_post.lua`

Runs during the match, and only acts when our script has set the dvar
`cvp_self_revive_icon_on_portrait` to 1 (setting
`level.cvp_self_revive_icon_on_portrait`; shows where `allows_our_hud()` says yes). The game still
decides when the icon shows.

The card's scale is unknown and the game moves the icon back when its state
changes. So every 50 ms the file measures the cross and the portrait on the
screen, and corrects the icon's place until it fits.

| Function | Does |
|---|---|
| `log_line( message )` | Passes a line to the shared log, at most 20 per match |
| `to_hash`, `get_field`, `call_method`, `keep_all_results` | Helpers: read or call game things without ever throwing |
| `measure( widget )` | Where a widget really is on the screen, or nothing while it isn't |
| `is_same_rectangle`, `distance_between`, `describe` | Compare two such rectangles; write one in the log |
| `remember_card( card )`, `portrait_picture( portrait )` | Keeps the new player card, its cross and its portrait |
| `remember_teammate_card( card )`, `measure_teammate_cards()` | Log only: where the game puts the cross on a teammate's card |
| `hook_widget_builder()` | Wraps `MenuBuilder.BuildRegisteredType` to catch the cards |
| `read_switch()` | Reads the dvar |
| `put_icon( place )` | Moves and scales the icon, counted from the card's top left corner |
| `wanted_rectangle( portrait )` | The portrait's bottom right corner, with `CROSS_SIZE` and `CROSS_OVERHANG` |
| `remember_game_place()`, `put_back()` | Note the icon's own place and scale before we move it; give it back when switched off |
| `keep_cross_on_portrait()` | One check: put back, correct, or leave alone |
| `state.stop()` | Undoes the wrapper when the file is loaded again |

Look settings at the top of the file: `CROSS_SIZE` (part of the portrait's width)
and `CROSS_OVERHANG` (how much of the cross sticks out of the corner).

## Functions: `cursed_vanilla_plus_weapon_numeral_brightness_post.lua`

The Roman numeral boxes beside the ammo (I, II, and III with Mule Kick), in every Zombies mode, whatever the HUD option says, and with every HUD theme,
while our script has set the dvar `cvp_bright_weapon_slot_numerals` to 1 (setting `level.cvp_bright_weapon_slot_numerals`).
The game's widget `HudActiveWeapon` (`0x9caf71225181fa24`) draws each box as three parts: the box in the rarity colour
at 40 percent, the numeral, and a small piece in the full rarity colour on the box's left edge. The game shows box III's
piece (`0xcc78ab6175bb65bb`) but hides those of boxes I (`0x103cc972c3535ea9`) and II (`0x6e181d2f481b0b91`): each
follows a different setting. So box III looked brighter (found with the HUD numeral diagnostic, now `tools/ui_inspector`, 2026-12-17). We only make
the two pieces visible; the game still colours them and fades them with the selected box.

| Function | Does |
|---|---|
| `log_line`, `to_hash`, `get_field`, `call_method`, `keep_all_results` | The same helpers as in the GobbleGum HUD file (at most 100 lines) |
| `read_switch()` | true while the dvar is 1 |
| `describe( part )` | "shown 1.00", "hidden" or "-", for the log |
| `hook_widget_builder()` | Wraps `MenuBuilder.BuildRegisteredType` to catch `HudActiveWeapon` (at most 6 kept) |
| `brighten( entry )` | Every 100 ms: the piece of box I and of box II is visible exactly while its numeral (`0x2404156586a83911`, `0xf771aff3d07c0099`) is: no weapon in that slot, no piece. Logs when a piece shows or hides |
| `undo()` | Switched off (another mode, or the file loaded again): hides the pieces we showed |
| `state.stop()` | Undoes the wrapper and the pieces when the file is loaded again |
