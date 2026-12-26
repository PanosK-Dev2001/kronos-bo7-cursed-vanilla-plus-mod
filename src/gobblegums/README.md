# GobbleGums

Power-up GobbleGums drop their power-up in front of you, and the fixes of the GobbleGum HUD.

## Files

| File | Holds |
|---|---|
| `scripts/cursed_vanilla_plus_gobblegum_power_up_drops.gsc` | Six GobbleGums drop their power-up in front of you (namespace `cvp_gobblegum_power_up_drops`), started by `init()` |
| `ui/cursed_vanilla_plus_gobblegum_hud_fixes_post.lua` | Hides empty GobbleGum slots on the match HUD and centres the START :: EQUIPPED frame and its text, in every Zombies mode |

## Functions: `cursed_vanilla_plus_gobblegum_power_up_drops.gsc`

Six GobbleGums start a power-up at once in Black Ops 7. Each GobbleGum is an entry `level.bgb[ "<name>" ]`
whose field `var_eeaed1eb223197cd` is the function the game runs on the player when it is used. We put our
own function there; it calls the game's Black Ops 6 drop (the shared function `"bgb"` / `hash_6a2d092be9b7041e`),
which puts the power-up on a safe spot in front of the player, or starts it at once if there is none.
Not every entry exists when the match starts (Who's Keeping Score and Power Keg come about 1 s later), so we
look every second for the whole match.

| Function | Line | Does |
|---|---|---|
| `start()` | 31 | Called once by `init()` in every Zombies mode; acts if `level.cvp_power_up_gums_drop_in_front` is 1. Constants, starts `cvp_keep_power_up_gums_changed()`, registers `on_gobblegum_activated` for the log |
| `cvp_keep_power_up_gums_changed()` | 49 | Logs which of the six exist at the start. Then every second: reads the drop function (into a level field) and calls `cvp_change_gum_if_there()` for each of the six |
| `cvp_gum_exists( gum_name )` | 81 | The entry is there and holds a function |
| `cvp_change_gum_if_there( gum_name, our_use )` | 91 | Saves the game's function and puts ours in, if the entry is there and still holds the game's own function. If something else changed it after us (the Z-Tron arcade game), leaves it alone and logs it once |
| `cvp_use_kill_joy()` ... `cvp_use_immolation_liquidation()` | 116 to 141 | One per GobbleGum, because the game calls them without a name: `cvp_drop_power_up( <GobbleGum>, <power-up> )` |
| `cvp_drop_power_up( gum_name, power_up )` | 146 | Calls the drop (no place, "safe" on) and logs it. Without the drop: the game's own function, so a GobbleGum is never lost |
| `cvp_on_gum_used( params )` | 163 | Log only: every GobbleGum the game starts, by name |

## Functions: `cursed_vanilla_plus_gobblegum_hud_fixes_post.lua`

Three GobbleGum fixes, in every Zombies mode and with every HUD theme; in standard, Survival, Rogue Run and Starting Room with the HUD option off
(dvar `cvp_game_hud` = 1, `wants_game_hud()`) only the frame and the pack, and `show_all_again()` gives hidden slots back. The file catches two widgets when the
game builds them (`MenuBuilder.BuildRegisteredType`): the slot list on the match HUD (`ZMGobbleGumModalList`)
and the START :: EQUIPPED frame (`GobbleGumStartEquipped`). Every 100 ms it hides empty slots and centres
each frame on the first three GobbleGums of its row, and its START :: EQUIPPED text (`0x00c5df7b7eff8b6a`, a sibling of the frame) above them.
A third fix, also with the option off: while you leave a match it keeps the pack around the frame below "Saving..." (2026-12-20).

| Function | Does |
|---|---|
| `log_line( message )` | Passes a line to the shared log, at most 200 per match. Lines from before the log file is loaded wait for it |
| `to_hash`, `get_field`, `call_method`, `keep_all_results` | Helpers: read or call game things without ever throwing |
| `measure( widget )`, `describe( rectangle )` | Where a widget really is on the screen; write it in the log |
| `move_on_screen( widget, rectangle, distance, distance_down )` | Moves a widget by screen pixels: scales the distance to its own units first (the screen may scale it). False when it has no usable place |
| `place_label( entry, parent, first_three, frame_rectangle )` | Centres the START :: EQUIPPED text on the first three GobbleGums (so above the second) with its bottom `LABEL_GAP_ABOVE_FRAME` above the frame. The game centres it on the frame's first place, so it stayed behind and the tail of the Q reached inside the frame. Gives up after 20 moves in a row |
| `children_of( widget )`, `keep( list, entry )` | A widget's children in order; keep at most 6 caught widgets of a kind |
| `hook_widget_builder()` | Wraps `MenuBuilder.BuildRegisteredType` to catch the slot list (with its player) and the frames |
| `keep_pack_below_saving( entry, pack )` | Called by `centre_frame` with the frame's parent. Only on a scoreboard screen with the "Saving..." text (`0x76a642e0e2bbc8f5`, in it `0xbe5026b5336c8ae0`): moves the pack down until it is `GAP_BELOW_SAVING` below that text. Never up. Gives up after 20 moves in a row |
| `slot_has_gobblegum( slot, player )` | true / false / nil (can't tell). Asks the game's own check (`GOBBLEGUM`, `0xc1dbbf2e5176f527`), else compares the slot's GobbleGum with the game's "no GobbleGum" value |
| `hide( widget )`, `show( widget )` | Make a slot or prompt see-through (its own alpha kept first, also 0, set again every check); give that alpha back |
| `hide_empty_slots()` | Every check: hides each empty slot and shows a slot that has a GobbleGum again; slots are never moved. When every slot is empty, also hides the "Open" prompt (`0x5f77d88236631736`). The D-pad up / down hint beside the slots (`0xbd508949ec3104f9`) is never touched: the game shows it only while the menu is open |
| `centre_frame( entry )` | Measures the frame and the first three GobbleGums (sorted from left to right). Calls `place_label` first. More than 1.5 off: moves the frame by the difference, side to side and up and down, with `move_on_screen`. Gives up after 20 moves in a row |
| `all_slots_empty( player )` | The player's newest slot list has slots, and every one is empty |
| `is_open_press_to_block( layer, event )` | A D-pad left press, the GobbleGum menu closed, every slot empty: logs it and says skip the menu |
| `hook_open_button()` | Wraps `LUI.GobbleGumLayer.TrapsInput`, where the game opens the menu on D-pad left without asking whether you have a GobbleGum (its keyboard key does ask). That one press skips the game's function and gets `false` (not the HUD's), so it reaches the weapon: select fire, a double tap inspects. `true` would take it from the weapon too (2026-12-16). Everything else, the release too, goes to the game |
| `state.stop()` | Undoes both wrappers and shows hidden slots again when the file is loaded again |

Settings at the top of the file: `HIDE_EMPTY_SLOTS`, `HIDE_OPEN_PROMPT_WHEN_ALL_EMPTY` (needs the first), `BLOCK_OPEN_WHEN_ALL_EMPTY`, `CENTRE_FRAME_ON_FIRST_THREE`, `CENTRE_LABEL_ON_FIRST_THREE` and `LABEL_GAP_ABOVE_FRAME`.
