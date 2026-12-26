# The mod's files

One folder per feature. A folder holds everything of that feature: the scripts (`.gsc`, what
happens in a match) and the Lua files (`_post.lua`, what you see in the menus and on the HUD).
Each folder has a README that explains its files and functions.

Two files lie outside the folders:

- `cursed_vanilla_plus.gsc`: the start of the mod. It decides what runs in this match, and
  changes nothing itself.
- `mod.json`: name, version and description for the Kronos launcher.

## Folders

| Folder | What it does | What is in it |
|---|---|---|
| [`core/`](core/README.md) | What every feature needs. Changes nothing by itself | Settings, the rules for which mode gets what, the two debug logs, "is Mister Peeks Mayhem on?", the shared code of the menu fixes |
| [`armor/`](armor/README.md) | You start without a vest and buy level 1, 2 and 3 | The armor start, wall and prices; the title "Level I Armor Vest" |
| [`starting_loadout/`](starting_loadout/README.md) | What you hold when a Cursed match begins | Your own pistol and melee; your lethal and tactical (Mister Peeks Mayhem); the Edit Loadout screen before the match |
| [`mystery_box/`](mystery_box/README.md) | What the Mystery Box can give | The map's Wonder Weapon from the start; the ultra guns, and their names on the screen |
| [`zombie_builds/`](zombie_builds/README.md) | Your saved builds count in more places | Weapons from the ground; camos and reticles of BO6 weapons |
| [`smoke_grenade/`](smoke_grenade/README.md) | The Smoke Grenade in Zombies | Loot, workbench, loadout menu, medal |
| [`gobblegums/`](gobblegums/README.md) | GobbleGum changes | Power-ups drop in front of you; the GobbleGum HUD |
| [`economy/`](economy/README.md) | What you earn and pay in the Cursed modes | Ammo crate prices; 150 Essence for a critical melee kill |
| [`machines/`](machines/README.md) | The machines on the map | Der Wunderfizz at round 25; the Pack-a-Punch bug fix (no second gun) |
| [`rogue_run/`](rogue_run/README.md) | Only the Rogue Run mode | All upgrades, no perk machines that sell, power on at Ashes of the Damned |
| [`hud/`](hud/README.md) | What you see during a match | Area name, ammo in the circle, self-revive icon, numeral boxes, score feed, Mission Tracker |
| [`menus/lobby/`](menus/lobby/README.md) | The Zombies lobbies | Button list, CVP OPTIONS, player card, challenges panel, map order |
| [`menus/weapons/`](menus/weapons/README.md) | Loadout and Gunsmith screens | BO7 and BO6 tabs, camo categories, tactical order |
| [`menus/operators/`](menus/operators/README.md) | The operator screen | Order, hidden operators, BO7 and BO6 tabs, backgrounds |
| [`menus/intel/`](menus/intel/README.md) | Zombies Intel | All open in the menus; none on the maps |
| [`menus/general/`](menus/general/README.md) | Menus of the whole game | Start in Black Ops 7, Debug Options page, hidden parts |
| `menus/images/` | Pictures | The BO7 and BO6 tab pictures |

## How it gets into the game

Kronos reads flat folders: `scripts/`, `lua/` and `images/`. So `build.ps1` collects the files from
these folders into `build/cursed_vanilla_plus/`, and `deploy.ps1` builds and copies that into the game.
In the game, a file has no feature folder. That is why:

- Every file name exists only once and starts with `cursed_vanilla_plus`; Lua files end in `_post.lua`.
  The build stops with a message if one does not.
- A script loads another one as `#using custom_scripts\<file name>;`, without its folder.
  Moving a file to another folder never breaks the mod.

## Adding something

1. Put it in the folder of its feature. A new feature gets a folder of its own.
2. A new script: add its `#using` line and its `start()` call to `cursed_vanilla_plus.gsc`. A Lua file needs nothing, Kronos runs it by itself.
3. A setting goes in `core/cursed_vanilla_plus_settings.gsc`, a rule about modes in `core/cursed_vanilla_plus_game_mode_rules.gsc`.
4. Explain it in the folder's README, and add it to `docs/FEATURES.md` and `docs/TESTING.md`.
