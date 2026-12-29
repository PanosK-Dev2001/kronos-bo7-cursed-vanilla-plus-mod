# The mod's files

One folder per feature. A folder holds everything of that feature. When it has both kinds of files:

- `scripts/`: the game scripts (`.gsc`), what happens in a match
- `ui/`: the Lua files (`_post.lua`), what the menus and the HUD draw

A feature with one kind has no such folders, until it needs them. Each folder has a README that explains its files and functions.

Two files lie outside the folders:

- `cursed_vanilla_plus.gsc`: the start of the mod. It decides what runs in this match, and
  changes nothing itself.
- `mod.json`: name, version and description for the Kronos launcher. The description has room for 599 characters.

## Folders

| Folder | What it does | What is in it |
|---|---|---|
| [`core/`](core/README.md) | What every feature needs. Changes nothing by itself | Settings, the rules for which mode gets what, the two debug logs, "is Mister Peeks Mayhem on?", the shared code of the menu fixes, the shared names of the game |
| [`armor/`](armor/README.md) | You start without a vest and buy level 1, 2 and 3 | No starting vest, the prices, the wallbuy with its title and chalk, the HUD plates; started by `armor_main` |
| [`starting_loadout/`](starting_loadout/README.md) | What you hold when a Cursed match begins | Your own pistol and melee; your lethal and tactical (Mister Peeks Mayhem); the Edit Loadout screen before the match |
| [`mystery_box/`](mystery_box/README.md) | What the Mystery Box can give | The map's Wonder Weapon from the start; the ultra guns, and their names on the screen |
| [`zombie_builds/`](zombie_builds/README.md) | Your saved builds count in more places | Weapons from the ground and knocked out of the Mystery Box; camos and reticles of BO6 weapons |
| [`smoke_grenade/`](smoke_grenade/README.md) | The Smoke Grenade in Zombies | Loot, workbench, loadout menu, medal |
| [`zombie_drops/`](zombie_drops/README.md) | What killed zombies leave on the ground | No lethals, tacticals and scorestreaks; half of them become salvage |
| [`loot_outlines/`](loot_outlines/README.md) | The outline of dropped items | Its rarity colour in Cursed Survival, Rogue Run and Starting Room too |
| [`gobblegums/`](gobblegums/README.md) | GobbleGum changes | Power-ups drop in front of you; the GobbleGum HUD |
| [`economy/`](economy/README.md) | What you earn and pay in the Cursed modes | Ammo crate prices; 150 Essence for a critical melee kill |
| [`machines/`](machines/README.md) | The machines on the map | Der Wunderfizz at round 25; the Pack-a-Punch bug fix (no second gun) |
| [`rogue_run/`](rogue_run/README.md) | Only the Rogue Run mode | All upgrades, no perk machines that sell, power on at Ashes of the Damned |
| [`hud/`](hud/README.md) | What you see during a match | Area name, ammo in the circle, self-revive icon, numeral boxes, score feed, Mission Tracker |
| [`menus/lobby/`](menus/lobby/README.md) | The Zombies lobbies | Button list, CVP OPTIONS, player card, challenges panel, map order |
| [`menus/weapons/`](menus/weapons/README.md) | Loadout and Gunsmith screens | BO7 and BO6 tabs, camo categories, tactical order |
| [`menus/operators/`](menus/operators/README.md) | The operator screen | Order, hidden operators, BO7 and BO6 tabs, backgrounds |
| [`menus/intel/`](menus/intel/README.md) | Zombies Intel | All open in the menus; none on the maps |
| [`menus/general/`](menus/general/README.md) | Menus of the whole game | Start in Black Ops 7, a tidy Call of Duty HQ (only GAMES, no STORE and BATTLE PASS), Debug Options page, hidden parts |
| `menus/images/` | Pictures | The BO7 and BO6 tab pictures |

## Names

You should know what a file does without opening it. After `cursed_vanilla_plus_` a name says:

1. **The thing, then what is special about it**, in a few words: `armor_no_starting_vest`, `ammo_crate_prices`,
   `rogue_run_all_upgrades`.
2. **In the words Zombies players use**: wallbuy (one word), chalk, spawn, pickup, Zombie Build.
3. **With a verb when it does something at a certain moment**: `armor_hide_hud_plates` (only without a vest),
   `rogue_run_disable_perk_machines` (when one switches itself on).
4. **Whose or which, when that is not clear**: `armor_players_vest_check`.

The namespace of a script is `cvp_` and the same name: `cvp_ammo_crate_prices::start()`.

## Names of the game (hashes)

The finished game knows its parts only by a hash, a fixed number made from their real name (`0x589367a5b3c4aa7f`). We give each one a label:

- **Used by one menu or HUD file:** at the top of that file, beside the code that needs it.
- **Used by two or more:** in `core/ui/shared_game_names.lua`, and the files write `GAME_NAMES.<label>`. That file is not installed: `build.ps1`
  writes the hash in the place of the label. So it does not matter in which order Kronos loads the files.
- **Used by a game script:** in `core/scripts/game_names.gsc`, also when only one script uses it, and the script writes the label:
  `level.GAME_BOX_WEAPON_LIST` for `level.var_54989577c4e434aa`. GSC can't keep such a name in a constant, so `build.ps1` writes it in the place of the label.
  Not installed either. The tools in `tools/` use the same two lists.

## How it gets into the game

Kronos reads flat folders: `scripts/`, `lua/` and `images/`. So `build.ps1` collects the files from
these folders into `build/cursed_vanilla_plus/`, and `deploy.ps1` builds and copies that into the game.
In the game, a file has no feature folder. That is why:

- Every file name exists only once and starts with `cursed_vanilla_plus`; Lua files end in `_post.lua`.
  The build stops with a message if one does not.
- `GAME_NAMES.<label>` (Lua) and `GAME_<label>` (scripts) become their hash (see above). The build stops for a label it does not know, and for a hash written out where it has a label.
- A script loads another one as `#using custom_scripts\<file name>;`, without its folder.
  Moving a file to another folder never breaks the mod.

## Adding something

1. Put it in the folder of its feature (`scripts/` or `ui/`, if it has them) and name it by the rules above. A new feature gets a folder of its own.
2. A new script: add its `#using` line and its `start()` call to `cursed_vanilla_plus.gsc`. A Lua file needs nothing, Kronos runs it by itself. Its parts, as far as it has them, in this order: settings, names of the game, timings, state, helpers, the numbered parts, start and undo. Look in `core/ui/shared_game_names.lua` (Lua) or `core/scripts/game_names.gsc` (scripts) first for the hashes it needs.
3. An on/off or match setting goes in `core/scripts/cursed_vanilla_plus_settings.gsc`, a setting for the look of a menu or the HUD at the top of its Lua file, a rule about modes in `core/scripts/cursed_vanilla_plus_game_mode_rules.gsc`.
4. Explain it in the folder's README, and add it to `docs/FEATURES.md`, `docs/DECISIONS.md` (which modes), `docs/TESTING.md`, `docs/DEVLOG.md` and, for players, the main `README.md`.
5. Run `check.ps1`: it compiles everything and runs the tests, without the game.
