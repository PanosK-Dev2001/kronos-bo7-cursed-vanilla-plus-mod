# Cursed Vanilla Plus: project guide

Black Ops 7 Zombies mod (GSC, plus Lua for the menus) for the Kronos offline client. It improves
the normal Cursed modes: the pistol and melee from the player's normal Zombies
loadout instead of the forced 1911 + knife, a start without an armor vest, and
HUD improvements. Everything goes into this one mod, and only the Cursed modes change.
With the option "Armor - CVP rework in Standard" (the CVP OPTIONS page in the Zombies lobby, Off at first, `src/menus/lobby/cursed_vanilla_plus_lobby_cvp_options_post.lua`,
2026-12-18) standard and Survival matches start without a vest too; never Directed, Rogue Run or Starting Room.
Its second option, "HUD - CVP rework in Standard", does the same for our HUD (area name without the compass, self-revive icon
on the portrait, ammo in the weapon circle): always in the Cursed modes, in standard, Survival, Rogue Run (2026-12-19) and Starting Room (2026-12-20) only with the option, nowhere
else. With it Off the GobbleGum slots below are the game's own too (only the START :: EQUIPPED frame fix, the bright numeral boxes and the Pack-a-Punch tier opposite the ammo mod stay), and they get the game's own score feed back, kills in the middle of the screen
(`src/hud/ui/cursed_vanilla_plus_score_feed_original_post.lua`); with it On Kronos's Cursed-style points stay.
Its third option, "Wunderfizz - CVP rework in Standard" (2026-12-21), brings Der Wunderfizz at round 25 in standard and Starting Room (2026-12-26), as in BO6, however many perks were bought
(`src/machines/cursed_vanilla_plus_wunderfizz_spawn_round.gsc`). Cursed always does this. Never Survival, Cursed Survival, Mister Peeks Mayhem or Directed: the machine stands there from the start.
Its fourth option, "Zombie drops - CVP rework in Standard" (2026-12-26): killed zombies drop no lethals, tacticals and scorestreaks, half of them become salvage (`src/zombie_drops/cursed_vanilla_plus_zombie_drops.gsc`).
Always in the Cursed modes, with the option in standard and Survival; never in Directed, Rogue Run and Starting Room (2026-12-27: no workbench at spawn, zombies are the way to equipment). Vulture Aid, Picky Eater, quest drops and relic challenges stay the game's own.
Directed is always as standard with all options Off, whatever the options say (the user's decision, 2026-12-19).
The exception, at the user's request: menu fixes (in the folders of `src/menus/`,
one file per fix) may apply to every Zombies mode. They share their hook code:
`src/core/ui/cursed_vanilla_plus_menu_fixes_loader_post.lua`, see "menu_fixes_loader" in `src/core/README.md`.
The GobbleGum HUD fixes (`src/gobblegums/ui/cursed_vanilla_plus_gobblegum_hud_fixes_post.lua`) also work in every
Zombies mode and with every HUD theme (the user's decision, 2026-12-15).
So do the power-up GobbleGums that drop in front of you (the user's decision, 2026-12-17).
So do the equally bright Roman numeral boxes beside the ammo
(`src/hud/ui/cursed_vanilla_plus_weapon_numeral_brightness_post.lua`, with every HUD theme, 2026-12-17).
So do the BO7 and BO6 tabs on the weapon lists and the operator screen (`src/menus/weapons/cursed_vanilla_plus_weapon_tabs_post.lua`,
`src/menus/operators/cursed_vanilla_plus_operator_tabs_post.lua`, 2026-12-17) and the hidden menu parts (`src/menus/general/cursed_vanilla_plus_menu_hide_parts_post.lua`),
and the challenges panel of the Zombies lobbies and pause menu without the weekly page (`src/menus/lobby/cursed_vanilla_plus_lobby_challenges_panel_post.lua`, 2026-12-20).
So does the Zombies lobby menu (`src/menus/lobby/cursed_vanilla_plus_lobby_button_list_post.lua`, 2026-12-20, an experiment; the user likes it): no tabs at the top, but SELECT MATCH, WEAPONS,
OPERATORS and CAREER in one list at the top left, the challenges panel below them, CVP OPTIONS alone at the bottom left (2026-12-26). The lobby of a match about to begin has WEAPONS (grey), OPERATORS and CAREER there, and no challenges panel (hidden menu parts). No bumpers on any of these pages.
So does your level card and calling card showcase in the player panel of the Zombies lobbies, instead of "*No details on this player" (`src/menus/lobby/cursed_vanilla_plus_lobby_player_card_post.lua`, 2026-12-20).
So does the LT53 Kazimir last in the tactical list (`src/menus/weapons/cursed_vanilla_plus_tactical_order_post.lua`, 2026-12-20).
So does the tidied Debug Options page of the settings (`src/menus/general/cursed_vanilla_plus_debug_options_page_post.lua`, 2026-12-20): icon, no double Combat Roll Camera. It works for the whole game.
The places of the ammo count in the weapon circle (`src/hud/ui/cursed_vanilla_plus_ammo_in_weapon_circle_post.lua`, Aetherium theme only,
2026-12-18), confirmed by the user, are in `docs/NOTES.md`. The start in the Black Ops 7 menu (`src/menus/general/cursed_vanilla_plus_boot_into_bo7_post.lua`)
works for the whole game.
So does the home page of Call of Duty HQ with only GAMES, in the middle: no FEATURED, no LAST PLAYED (`src/menus/general/cursed_vanilla_plus_cod_hq_home_only_games_post.lua`, the user's request, 2026-12-26).
There are no STORE and BATTLE PASS tabs there either (`src/menus/general/cursed_vanilla_plus_cod_hq_hide_store_and_battle_pass_post.lua`), no season text and no arrow to ALL GAMES (hidden menu parts, 2026-12-27): only the bumpers change the page.
So does the Mission Tracker setting of the HUD settings: with it Off the quest tracker stays hidden, also after the match-start intro; never in Directed, where it always stays on (the user, 2026-12-21) (`src/hud/ui/cursed_vanilla_plus_mission_tracker_hide_when_off_post.lua`, 2026-12-21).
The Smoke Grenade works in every Zombies mode too (the user's decision, 2026-12-20): the scripts in `src/smoke_grenade/scripts/` (drops, workbench, medal),
`src/smoke_grenade/ui/cursed_vanilla_plus_smoke_grenade_workbench_tile_post.lua`, `src/smoke_grenade/ui/cursed_vanilla_plus_smoke_grenade_loadout_post.lua`, `src/smoke_grenade/ui/cursed_vanilla_plus_smoke_grenade_medal_tile_post.lua`.
So does all Zombies Intel open in the menus (`src/menus/intel/ui/cursed_vanilla_plus_intel_unlocked_in_menus_post.lua`, 2026-12-20): menu only, never write it into the save.
In matches no intel lies on the maps, in every Zombies mode (`src/menus/intel/scripts/cursed_vanilla_plus_intel_remove_from_maps.gsc`, the user's decision, 2026-12-20).
The start with your own lethal and tactical is only for Mister Peeks Mayhem, in Cursed and Cursed Survival
(`src/starting_loadout/scripts/cursed_vanilla_plus_starting_lethal_and_tactical.gsc`, the user's decision, 2026-12-20); the other Cursed matches keep two Frags and locked cards.
Weapons picked up from the ground get the player's full Zombie Build in every Zombies mode too
(`src/zombie_builds/scripts/cursed_vanilla_plus_weapon_pickup_zombie_builds.gsc`, the user's decision, 2026-12-15); Multiplayer is untouched.
So do the camos and reticles of BO6 Zombie Builds (`src/zombie_builds/ui/cursed_vanilla_plus_bo6_zombie_build_camos_and_reticles_post.lua`, 2026-12-18): it adds what Kronos leaves out of its own
saved BO6 builds. The reticle also needs `src/zombie_builds/scripts/cursed_vanilla_plus_bo6_zombie_build_reticles.gsc`, since Kronos's match script reads no reticle (written into the builds; the starting weapon is swapped some seconds into the match. A version that rebuilt it during loading and test-built every build made matches drop, see `docs/NOTES.md`).
So does an ultra rarity BO6 gun in the Mystery Box on the first three maps (`src/mystery_box/scripts/cursed_vanilla_plus_mystery_box_ultra_guns.gsc`, `src/mystery_box/ui/cursed_vanilla_plus_ultra_gun_names_post.lua`,
the user's decision, 2026-12-21): Commando (XM4) on Ashes of the Damned, Unbalanced (Maelstrom) on Astra Malorum, Galil's Wrath (Krig C) on Paradox Junction,
about 2.5 times legendary damage; only with Kronos's Carry Forward on; standard, Directed, Cursed, Mister Peeks Mayhem and Starting Room, never Survival or Cursed Survival.
Rogue Run: every player owns its eight permanent upgrades from the first match (`src/rogue_run/cursed_vanilla_plus_rogue_run_all_upgrades.gsc`, the user's decision, 2026-12-19); nothing is saved.
Rogue Run sells nothing but the trash can: a perk machine that switches itself on again is switched off (`src/rogue_run/cursed_vanilla_plus_rogue_run_disable_perk_machines.gsc`, the user's request, 2026-12-20). Only the map's traps and the trash can may be bought from.
Rogue Run on Ashes of the Damned starts with the power on, its power quest done (`src/rogue_run/cursed_vanilla_plus_rogue_run_power_on.gsc`, the user's request, 2026-12-20).
So does the map's own Wonder Weapon in the Mystery Box before its quest
(`src/mystery_box/scripts/cursed_vanilla_plus_mystery_box_wonder_weapons.gsc`, the user's decision, 2026-12-16); in Survival the box gives only the Ray Guns, except with Mister Peeks Mayhem.
On Paradox Junction, holding its Wonder Weapon from the box starts its upgrade; a second one can still be built until the upgrade's third special zombie dies, then the workbench only upgrades (`src/mystery_box/scripts/cursed_vanilla_plus_paradox_junction_wonder_weapon_quest.gsc`, the user's decision, 2026-12-21; not in Directed).

## Read first

| Doc | Read it for |
|---|---|
| `src/README.md` | The folders of the mod, one per feature, and where something new goes. Each folder's README explains its files and functions: update it with the code |
| `docs/CODE_GUIDE.md` | What all files share: naming, the timeline of a match, the variables, the rules the code must keep |
| `docs/NOTES.md` | Engine facts: hooks, loadout fields, Zombie Builds, weapon names, test results |
| `docs/DEVLOG.md` | How we got here, and every pitfall we hit |
| `docs/FEATURES.md` | Every change in one line, by mode. Add a line for each new feature |
| `docs/OPERATOR_ORDER.md` | The user's own order of the operator select screen (2026-12-17): keep it |
| `docs/TESTING.md` | What is tested and what still needs a test in the game, one section per feature. Add a section for each new feature or fix, and write in every result |
| `tests/README.md` | The checks that run without the game, and how a test is built |
| `docs/game/` | What the game itself does: perks and augments, ammo mods, field upgrades, GobbleGums, Cursed relics and trials, and the main quest and side quests of each map (`quests/`). Start with `WHAT_TOUCHES_WHAT.md` before you change a game mechanic |

## How we work

- **Start every iteration's message with a short high-level overview** (the user
  asked for this, 2026-12-14): what we changed and how we are going about it.
  Name the real thing we use or look at, and what we want to learn from it.
  Not only the goal, not a code walkthrough, a few sentences at most.
  - Too vague: "I'm trying to get level 1 armor working."
  - Right: "The wall seems to pick its colour from the vest number the game
    sends to the HUD. I changed that number to 2 after you buy level 1, to see
    if the wall turns purple."
- **After every change or fix, explain it** (the user asked for this, 2026-12-15): a high-level
  technical explanation of what was wrong, why, and how the change solves it. Plain words, real names.
- **Investigate first, build in small steps.** The stock game scripts are not
  on disk, so nothing about the engine is assumed: prove it in-game first
  (diagnostic tool or debug log), then build on it.
- **The user tests in-game; Claude reads the logs.** Give clean numbered test
  steps: which mods are on in the launcher, which loadout, which mode, what to
  look for. One mode per test, so per-mode logs don't overwrite each other.
- **Check the quests and Easter eggs a game mechanic change could touch** (the user asked
  for this, 2026-12-15). Before changing a mechanic (points, Essence, power-ups, GobbleGums,
  weapons, perks...), search the public game scripts (see `docs/NOTES.md`) for every map
  script, quest and Easter egg that uses the same function, callback, slot or field, and keep
  their rewards working. Name what you checked in the change's design and test steps, and
  test one such case in-game. Why: our melee Essence change first wrote over the Ashes of
  the Damned bear quest reward (double melee Essence) without anyone noticing until a test.
- **Look the mechanic up in `docs/game/WHAT_TOUCHES_WHAT.md` first** (the user asked for this, 2026-12-26): it names the perks, augments,
  GobbleGums, relics and quests that use the same thing. Say in the design which of them you checked. When a test or a script shows something new about
  the game, write it into `docs/game/`. The quest files come from guides and a first reading of the scripts, so the search above is still needed.
- **Use the real map names, never the codenames** (the user asked for this, 2026-12-21), in every message, test
  step, spec and doc. A codename may only stand in the name of a file, script or field, with the real name beside it.

  | Codename (`zm_sat_...`) | Map |
  |---|---|
  | `firefly` | Ashes of the Damned |
  | `ruby` | Astra Malorum |
  | `mantis` | Paradox Junction |
  | `locust` | Totenreich |
  | `hornet` | Kowakujo |
  | `scarab` | Rex Infernus |
- **Ask before** changing behaviour or settings, and before every push
  (the repo is public).

## Workflow

1. Edit in this repo (`src/<feature>/`; with both kinds of files: `scripts/` and `ui/`). Name files by the rules in `src/README.md`, "Names" (the user, 2026-12-26): clear without opening the file, a few words, the players' own words. A hash that two or more Lua files use goes in `src/core/ui/shared_game_names.lua` and is written `GAME_NAMES.<label>`; `build.ps1` fills it in. Settings: `src/core/scripts/cursed_vanilla_plus_settings.gsc`; which mode gets what: `src/core/scripts/cursed_vanilla_plus_game_mode_rules.gsc`.
2. Check it without the game: `powershell -ExecutionPolicy Bypass -File .\check.ps1` (about 20 seconds; the last line must be `ALL CHECKS PASSED`).
   It builds the mod, compiles every script, checks that every function of ours a script calls exists, and runs the Lua tests (`tests/README.md`). A changed Lua file gets
   its test changed or added in the same commit.
3. Deploy to the game: `powershell -ExecutionPolicy Bypass -File .\deploy.ps1`
   (`-Diag` also deploys `tools/starting_loadout_diag`, `-MenuDiag` `tools/loadout_menu_diag`, `-ArmorDiag` `tools/armor_wallbuy_diag`, `-TestTools` `tools/test_tools` (box Wonder Weapons, Ballistic Knife counts, Essence, salvage, division by 0, the map's ultra gun from every spin, odds of its roll, damage per gun, a count of all drops, open map: doors, power, Pack-a-Punch), `-UiInspector` `tools/ui_inspector` (logs HUD and menu parts)). It runs `build.ps1` first, which
   collects `src/` into the flat folders Kronos reads (`build/`, never edit there), and clears the compiled
   cache so Kronos recompiles.
   The game keeps Lua files loaded: it must be closed completely and started again.
4. User plays a Cursed match (launcher: this mod on, others as the test says).
5. Read `D:\Games\Kronos BO7\cod25\kronos\cursed_vanilla_plus\debug_<mode>.json`.
   A match resumed from a save has its own file, `debug_<mode>_resumed.json`.
   Only keys `l000` .. `l<count-1>` belong to the last run; older keys can linger.
   Menu part: lines with `[cvp]` in `cod25\poi_reg.log` (rewritten at every game start).
6. Commit; push only when the user says so.

## Paths

- Game: `D:\Games\Kronos BO7\cod25\kronos\` (mods in `mods\`, enabled state in `mods.json`).
- Installed mod id (folder name): `cursed_vanilla_plus` (before
  2026-12-14 `cursed_starting_loadout`, before 2026-12-10 `cursed_start_loadout`). Kronos keys the enabled state on it, so
  a rename means re-enabling the mod in the launcher. Avoid renaming once
  other people have it installed.
- Reference mods (read-only, learning only, no license): `mods\cursed_reimagined\`,
  `mods\vega_menu\`, Kronos's own `custom_scripts\`.

## GSC rules learned the hard way

- No dynamic field access (`self.( name )` is not GSC): write each field out.
- Avoid `struct` as an identifier.
- Wrap callbacks and hooks, never replace them: save the previous function,
  call it, and keep passing through when not acting.
- Only use builtins already seen compiling in Cursed Reimagined, Vega or
  Kronos's scripts; when unsure, grep those first.
- Weapon names compare as strings: `weapon.basename == "sat_pi_alcor_mp"`.
- Never start a name with `function_` or `var_`: the compiler takes it for a hashed name
  (a local `function_in_slot` compiled without a name). Check with `acts.exe gscd -a`.
- A function read with `utility::getsharedfunc` goes into a `level.` field, not a local
  variable: in a waiting loop the local read as "not a function".
- Zombie Build lookups need the `_mp` suffix.

## Tooling notes (this PC)

- `check.ps1` uses Kronos's compiler (`<cod25>\kronos\tools\acts.exe gscc`) and the Lua 5.1 of OBS Studio. There is no Python or Node on this PC; Perl works.
- Files are CRLF in the working copy: scripted edits must handle both line endings.
- PowerShell 5.1: no `&&`; `robocopy` exit code 1 means success. A commit message
  with quotes gets split into paths: write it to a file and use `git commit -F`.
- `git` / `gh` live in `C:\Program Files\Git\cmd` and `C:\Program Files\GitHub CLI`
  (sessions started before install may not have them on PATH).
- Commit identity is set per repo (GitHub noreply address). SSH key has no
  passphrase; pushing works non-interactively.
