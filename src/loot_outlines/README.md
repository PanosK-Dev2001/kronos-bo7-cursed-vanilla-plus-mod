# Loot outlines

From a distance a dropped item has an outline in the colour of its rarity. In Cursed Survival, Rogue Run and Starting Room it was
white for every item, because Kronos starts these three modes itself and leaves one setting of the game off. We turn it on.
Every other mode already has it on, from the game's own playlists. How we found the setting: `docs/NOTES.md`, "White loot outlines".

## Files

| File | Holds |
|---|---|
| `cursed_vanilla_plus_loot_outline_rarity_colors_post.lua` | Everything. It runs in the lobby, in the half second between Kronos's settings and the start of the match |

## Functions: `cursed_vanilla_plus_loot_outline_rarity_colors_post.lua`

Offline test: `test_loot_outline_rarity_colors.lua`.

| Name | Does |
|---|---|
| `MODES_WITH_WHITE_OUTLINES` | The three modes, by Kronos's names for them |
| `RARITY_COLORS_SETTING` | The game's setting, only known as a hash |
| `log_line`, `get_function` | Helpers. `get_function` also finds a game function that is only there under its hash |
| `read_setting()` | The setting's value now, for the log |
| `turn_on_rarity_colors( request, mode_name )` | Turns it on and logs the value before and after |
| `check_match_start()` | Every 50 ms: is Kronos starting a match of the three modes, and has it written its settings? Once per match |
| `start_timer()`, `hook_menu_builder()` | Keep the check running when the menus are rebuilt after a match |
| `state.stop()` | Stops when the file is loaded again |

It never turns the setting off: Kronos sets it anew for every match it starts.
