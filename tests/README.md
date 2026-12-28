# Tests

These tests run our menu and HUD files (Lua) without the game. `check.ps1` in the main folder runs them all, together with the
checks of the game scripts:

```powershell
powershell -ExecutionPolicy Bypass -File .\check.ps1
```

It takes about 20 seconds. The last line must be `ALL CHECKS PASSED`. For one file while you work on it: `.\check.ps1 -Only weapon_tabs`.

It needs Kronos (for its script compiler) and OBS Studio (for its Lua 5.1). Installed somewhere else? See the top of `check.ps1`.

## Where a test is

The folders are those of `src/`, without the `ui/` folder inside some of them. So the test of
`src/menus/lobby/cursed_vanilla_plus_lobby_button_list_post.lua` is `tests/menus/lobby/test_lobby_button_list.lua`.
`check.ps1` says so when a test is in the wrong folder.

| Folder | Tests of |
|---|---|
| `armor/` | The title of the level 1 vest at the armor wall |
| `gobblegums/` | The GobbleGum slots on the HUD |
| `hud/` | The other HUD parts: ammo circle, area name, Mission Tracker, score feed, self-revive icon, slot numeral, and which modes get them |
| `loot_outlines/` | The rarity colour of dropped items' outlines |
| `menus/general/` | Call of Duty HQ, the start in Black Ops 7, the debug options page, hidden menu parts |
| `menus/intel/` | Intel shown as found, and its reward boxes |
| `menus/lobby/` | The Zombies lobby: buttons, challenges panel, CVP OPTIONS, player card, order of the maps, rewards box |
| `menus/operators/` | Operator tabs, order and backgrounds |
| `menus/weapons/` | Weapon tabs, camos, order of the tacticals |
| `mystery_box/` | Names of the ultra guns |
| `smoke_grenade/` | The Smoke Grenade in the loadout, the workbench and the medals |
| `starting_loadout/` | The unlocked loadout slots |
| `zombie_builds/` | Camos and reticles of BO6 Zombie Builds |
| `test_data/` | No tests: example files that tests read |

## How a test works

- `test_<name>.lua` tests `cursed_vanilla_plus_<name>_post.lua`. Rename or move both together: a test without its file fails.
- A test builds a small stand-in for the game: a few widgets, a clock, the settings it needs. Then it loads our file and looks at what
  our file did to them.
- `check.ps1` gives it `MOD_FILE` (our built file) and `OUT_FILE` (where the results go). Every check writes a line with `PASS` or `FAIL`.
- Example files for tests are in `test_data/`; `check.ps1` puts a copy of each beside `OUT_FILE`. `bo6_zombie_builds_example.json` holds BO6 Zombie Builds as Kronos saves them, for the two tests that read them (`menus/lobby/`, `zombie_builds/`).

## What they cannot tell

The stand-in does only what we know about the game. So a passed test means "our file does what we meant", not "the game accepts it".
The game scripts (GSC) have no such tests: `check.ps1` compiles them and checks that every function of ours they call exists. How it plays is
tested in a match: `docs/TESTING.md`.
