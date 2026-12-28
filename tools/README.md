# Tools

Small mods and scripts that help us build and test Cursed Vanilla Plus. Players don't need them, and nothing here is part of the mod.

## In use

| Folder | What it does | Install it with |
|---|---|---|
| `test_tools/` | Saves time in a test match: opens the whole map, gives Essence and salvage, makes the Mystery Box give a certain gun. And measures: damage, drops, odds | `.\deploy.ps1 -TestTools` |
| `ui_inspector/` | For HUD and menu work: logs which parts of the screen are where, and under which name. Changes nothing | `.\deploy.ps1 -UiInspector` |
| `reward_table_reader/` | For the rewards box at map selection: logs the game's rewards of each map, and every card you select. Changes nothing | `.\deploy.ps1 -RewardTable` |
| `console_icon/` | For this PC only: gives the "Console Output" window of Kronos its own icon. `install_console_icon.ps1` starts it at every login | see the top of its files |

After deploying, turn the tool on in the Kronos launcher. All work together with the mod.

### test_tools

**Switches:** `tt_set_switches()` in `test_tools/scripts/test_tools.gsc`, 1 = on. Then deploy again.
**Results:** `cod25\kronos\test_tools\<name>.json`. Each test has a script of its own, with an explanation at its top:

| Switch, `level.` | Does | Script, `test_tools_...` | Writes |
|---|---|---|---|
| `tt_test_wonder_weapons` | Every spin gives the map's own Wonder Weapon | `wonder_weapons` | |
| `tt_test_ultra_gun` | Every spin gives the map's ultra gun from Black Ops 6 | in the mod: the ultra gun script | |
| `tt_test_ultra_odds` | Counts how often 3000 rolls give that ultra gun | `count_box_rolls` | `odds_<map>` |
| `tt_test_ballistic_knife` | Counts the Ballistic Knives in 3000 rolls | `count_box_rolls` | `rolls_<mode>` |
| `tt_give_essence`, `tt_give_salvage` | A lot of both when round 1 starts | `essence_and_salvage` | |
| `tt_open_doors`, `tt_power_on`, `tt_open_pack_a_punch` | The map open a few seconds into round 1. **Turn the last one off to test a quest** | `open_map` | `open_map_<map>` |
| `tt_test_damage` | What every gun does to zombies, per hit and per second | `damage` | `damage_<map>` |
| `tt_test_drops` | Counts everything that lands on the ground, by what dropped it | `drops` | `drops_<mode>` |
| `tt_test_smoke_grenade` | Gives Smoke Grenades and writes what they do | `smoke_grenade` | `smoke_<mode>` |
| `tt_test_divide_by_zero` | What the game makes of a division by 0 | `divide_by_zero` | `divide_<mode>` |

### ui_inspector

**Settings:** at the top of `ui_inspector/lua/ui_inspector_post.lua`, with an explanation of each way to look.
**Results:** `cod25\poi_reg.log`, the lines that start with `[uii]`.

### reward_table_reader

**How:** open each Zombies mode and select its maps one by one. No match needed.
**Results:** `cod25\poi_reg.log`, the lines that start with `[rewards]`. What each line means stands at the top of its file.
The plan it belongs to: `openspec/changes/rewards-box-in-every-mode/`.

## Finished

Diagnostics that each answered one question. The feature is in the mod, and what they found is in `docs/NOTES.md`. Never turn the last two on together with the mod.

| Folder | The question | Now in the mod |
|---|---|---|
| `starting_loadout_diag/` | How does the game hand out the starting weapons, and where are the Zombie Builds? | `src/starting_loadout/` |
| `loadout_menu_diag/` | What locks the pistol and melee slots in the menu before a Cursed match? | `src/starting_loadout/ui/` |
| `armor_wallbuy_diag/` | Can you start without a vest and buy level 1 at the wall? | `src/armor/` |

## Rules for a tool

- **Readable, like the mod:** full words, no bare numbers, no hashes. Labels for names of the game come from the same two lists, see `src/README.md`, "Names of the game". `build.ps1 -Tools` fills them in.
- **Checked, like the mod:** `check.ps1` compiles the tools and looks for wrong names too.
- **Its own prefix** for everything it adds (`tt_` = test tools), so it never gets in the way of the mod.
- **A new test for `test_tools`:** a script of its own with a `start()`, a switch and a start line in `test_tools.gsc`, and a row in the table above.
