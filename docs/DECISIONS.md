# Decisions: which mode gets what

What the user decided for each feature: the modes it works in, and what must stay as it is. **Ask the user before changing any of this.**
What each feature does for the player is in [FEATURES.md](FEATURES.md), how it works in the README of its folder in [`src/`](../src/README.md).

Dates are when it was decided. Files are named without `cursed_vanilla_plus_` and `_post`.

## The main rules

- **The Cursed modes** are Cursed, Cursed Survival and Mister Peeks Mayhem. The mod is made for them; other modes change only where this page says so.
- **Directed** is always as standard with all options Off, whatever the options say (2026-12-19).
- **Multiplayer matches** are never touched.
- **Menu and HUD fixes may work in every Zombies mode**, at the user's request. One file per fix, in `src/menus/`; the hooks they share are in `menu_fixes_loader`
  (see [`src/core/README.md`](../src/core/README.md)).
- **Nothing is written into the player's save** to make something look unlocked: Intel, Rogue Run upgrades and the rewards at map selection only show as done.
- Which mode is which is decided in one file: `src/core/scripts/cursed_vanilla_plus_game_mode_rules.gsc`.

## The four options of the CVP OPTIONS page

In the Zombies lobby, all Off at first (`lobby_cvp_options`). The Cursed modes always have these changes; an option adds other modes.

| Option | Cursed modes | The option adds | Never |
|---|---|---|---|
| **Armor** - CVP rework in Standard (2026-12-18): no vest at the start | all | standard, Survival | Directed, Rogue Run, Starting Room |
| **HUD** - CVP rework in Standard: area name without the compass, self-revive icon on the portrait, ammo in the weapon circle | all | standard, Survival, Rogue Run (2026-12-19), Starting Room (2026-12-20) | Directed |
| **Wunderfizz** - CVP rework in Standard (2026-12-21): Der Wunderfizz at round 25 as in BO6, however many perks were bought | Cursed | standard, Starting Room (2026-12-26) | Survival, Cursed Survival, Mister Peeks Mayhem, Directed: the machine stands there from the start |
| **Zombie drops** - CVP rework in Standard (2026-12-26): killed zombies drop no lethals, tacticals and scorestreaks, half of them become salvage | all | standard, Survival | Directed; Rogue Run and Starting Room (2026-12-27: no workbench at spawn, zombies are the way to equipment) |

- **HUD option Off:** the GobbleGum slots are the game's own too, and the game's own score feed is back, kills in the middle of the screen (`score_feed_original`).
  Three things stay: the START :: EQUIPPED frame fix, the bright numeral boxes, and the Pack-a-Punch tier opposite the ammo mod.
- **HUD option On:** Kronos's Cursed-style points stay.
- **Zombie drops:** Vulture Aid, Picky Eater, quest drops and relic challenges stay the game's own.
- **Files:** the armor option starts `src/armor/`, the Wunderfizz one `wunderfizz_spawn_round`, the zombie drops one `zombie_drops`, the HUD one the files of `src/hud/`.

## The CVP Unlocks

Two switches in a category of their own, CVP UNLOCKS, at the end of the settings' Debug Options (`debug_options_page`, saved by `lobby_cvp_options`), decided 2026-12-28. Rogue Run stands first. Both **On** at first.

| Switch | On | Off |
|---|---|---|
| **Intel** | All Intel open in the menus and shown as completed, none on the maps | Your own progress in the menus, and the Intel you have not found is on the maps again |
| **Rogue Run Rewards** | You own the eight permanent upgrades, and the rewards show as completed | No upgrades from us, and the rewards show as not completed. Kronos does not count them, so they can't be earned |

- **Rogue Run Rewards has a third choice, Custom** (the user, 2026-12-28, after the game's HUD Widget Visibility): Show More has a switch per permanent upgrade. Mix them and the choice goes to Custom by itself; all on or all off, and it is On or Off again.
  With Custom, the rewards that are no permanent upgrade (GobbleGums, on the other maps everything) still show as completed.
- **During a match** the Debug Options are open too. A match reads the switches once, at its start, so a change counts from the next match. Only the Intel menu follows at once.
- **The Intel switch is called "Unlock Zombies Intel"** (the user, 2026-12-28).

The rewards box at map selection (`map_rewards_box`, 2026-12-28):

- **Shown in Rogue Run,** where Kronos has none. **No box in Survival, Cursed Survival and Starting Room:** we have nothing to unlock there. Standard, Directed and Cursed as before.
- **No page CHALLENGES on Astra Malorum** (the user, 2026-12-29). It is the only map that has one, in Standard, Directed and Cursed. Its other rewards stay.
- **We don't track the Rogue Run rewards:** nothing counts them (tested: round 5 reached, the reward stayed empty), and we don't count them ourselves or hand them out. You choose what is unlocked.

## Only in the Cursed modes

| Feature | Decided | File |
|---|---|---|
| Your own pistol and melee, with their Zombie Builds, instead of the 1911 and knife | from the start | `starting_pistol_and_melee` |
| Your own lethal and tactical: only with Mister Peeks Mayhem, in Cursed and Cursed Survival. The other Cursed matches keep two Frags and locked cards | 2026-12-20 | `starting_lethal_and_tactical` |

## In every Zombies mode

### Matches

| Feature | Decided | File |
|---|---|---|
| Weapons picked up from the ground get the full Zombie Build | 2026-12-15 | `weapon_pickup_zombie_builds` |
| A weapon you knock out of the Mystery Box lies on the ground with your Zombie Build. Not ultra guns, and not builds with a charm of the Kowakujo Easter egg | 2026-12-29 | `mystery_box_drop_zombie_builds` |
| Camos and reticles of BO6 Zombie Builds: adds what Kronos leaves out of its own saved BO6 builds. The reticle also needs the script, since Kronos's match script reads no reticle: it is written into the builds, and the starting weapon is swapped some seconds into the match. **Do not rebuild it during loading or test-build every build:** that made matches drop, see [NOTES.md](NOTES.md) | 2026-12-18 | `bo6_zombie_build_camos_and_reticles`, `bo6_zombie_build_reticles` |
| The map's own Wonder Weapon in the Mystery Box before its quest. In Survival the box gives only the Ray Guns, except with Mister Peeks Mayhem | 2026-12-16 | `mystery_box_wonder_weapons` |
| Paradox Junction: holding its Wonder Weapon from the box starts its upgrade. A second one can still be built until the upgrade's third special zombie dies, then the workbench only upgrades. Not in Directed | 2026-12-21 | `paradox_junction_wonder_weapon_quest` |
| An ultra rarity BO6 gun in the box on the first three maps: Commando (XM4) on Ashes of the Damned, Unbalanced (Maelstrom) on Astra Malorum, Galil's Wrath (Krig C) on Paradox Junction. About 2.5 times legendary damage, and not better than the Wonder Weapon. Chance per spin 3% in rounds 1 to 15, 4% to 35, 5% from 36: a bit easier to get, but not easy (before 1, 2 and 3%). The user may change it again: `level.cvp_ultra_chance_...` in the settings. Only with Kronos's Carry Forward on. In standard, Directed, Cursed, Mister Peeks Mayhem and Starting Room; never in Survival or Cursed Survival | 2026-12-21, damage 2026-12-22, chances 2026-12-29 | `mystery_box_ultra_guns`, `ultra_gun_names` |
| Power-up GobbleGums drop in front of you | 2026-12-17 | `gobblegum_power_up_drops` |
| The Smoke Grenade: drops, workbench, loadout, medal | 2026-12-20 | `src/smoke_grenade/` |
| No intel lies on the maps, while the Intel switch is On | 2026-12-20, switch 2026-12-28 | `intel_remove_from_maps` |

### HUD

| Feature | Decided | File |
|---|---|---|
| GobbleGum HUD fixes, with every HUD theme | 2026-12-15 | `gobblegum_hud_fixes` |
| Equally bright Roman numeral boxes beside the ammo, with every HUD theme | 2026-12-17 | `weapon_numeral_brightness` |
| Places of the ammo count in the weapon circle, confirmed by the user: see [NOTES.md](NOTES.md). Aetherium theme only | 2026-12-18 | `ammo_in_weapon_circle` |
| The ammo count in the circle hides for a moment at a weapon switch, so its jump to the new place is not seen. The centring stays. Starts at 0.5 seconds; the user tunes it in the game (0.5 to 1) | 2026-12-28 | `ammo_in_weapon_circle` |
| While you fire (10 to 9) the ammo count is centred at once and never disappears | 2026-12-28 | `ammo_in_weapon_circle` |
| All akimbo weapons: changing between two guns and one (select fire) hides the ammo count like a weapon switch, but only for 0.25 seconds: it is still the same weapon. While firing, the pair keeps its place | 2026-12-28 | `ammo_in_weapon_circle` |
| With the Mission Tracker setting Off the quest tracker stays hidden, also after the match-start intro. Never in Directed, where it always stays on | 2026-12-21 | `mission_tracker_hide_when_off` |

### Menus

| Feature | Decided | File |
|---|---|---|
| Lobby menu, an experiment the user likes: no tabs at the top, but SELECT MATCH, WEAPONS, OPERATORS and CAREER in one list at the top left, the challenges panel below them, CVP OPTIONS alone at the bottom left (2026-12-26). The lobby of a match about to begin has WEAPONS (grey), OPERATORS and CAREER, and no challenges panel (hidden menu parts). No bumpers on any of these pages | 2026-12-20 | `lobby_button_list` |
| Your level card and calling card showcase in the player panel of the lobbies, instead of "*No details on this player" | 2026-12-20 | `lobby_player_card` |
| Challenges panel of the lobbies and the pause menu without the weekly page | 2026-12-20 | `lobby_challenges_panel` |
| BO7 and BO6 tabs on the weapon lists and the operator screen | 2026-12-17 | `weapon_tabs`, `operator_tabs` |
| The order of the operator screen is the user's own: keep it, see [OPERATOR_ORDER.md](OPERATOR_ORDER.md) | 2026-12-17 | `operator_order` |
| LT53 Kazimir last in the tactical list | 2026-12-20 | `tactical_order` |
| All Zombies Intel open, while the Intel switch is On. Menu only: never write it into the save | 2026-12-20, switch 2026-12-28 | `intel_unlocked_in_menus` |
| Hidden menu parts, such as the XP tokens | | `menu_hide_parts` |

## In Cursed Survival, Rogue Run and Starting Room

| Feature | Decided | File |
|---|---|---|
| Dropped items have an outline in their rarity colour, as in every other mode. No option: it is a fix | 2026-12-28 | `loot_outline_rarity_colors` |

## Only in Rogue Run

| Feature | Decided | File |
|---|---|---|
| Every player owns the eight permanent upgrades from the first match, while the Rogue Run switch is On. Nothing is saved | 2026-12-19, switch 2026-12-28 | `rogue_run_all_upgrades` |
| Nothing is for sale but the map's traps and the trash can: a perk machine that switches itself on again is switched off | 2026-12-20 | `rogue_run_disable_perk_machines` |
| Ashes of the Damned starts with the power on, its power quest done | 2026-12-20 | `rogue_run_power_on` |

## The whole game

| Feature | Decided | File |
|---|---|---|
| The game starts in the Black Ops 7 menu | | `boot_into_bo7` |
| Home page of Call of Duty HQ: only GAMES, in the middle. No FEATURED, no LAST PLAYED | 2026-12-26 | `cod_hq_home_only_games` |
| GAMES there has only Black Ops 7: opening Warzone crashes the Kronos client. ALL GAMES keeps Warzone, for the day it works offline | 2026-12-28 | `cod_hq_home_only_games` |
| No STORE and BATTLE PASS tabs there, no season text and no arrow to ALL GAMES (hidden menu parts): only the bumpers change the page | 2026-12-27 | `cod_hq_hide_store_and_battle_pass`, `menu_hide_parts` |
| Tidied Debug Options page of the settings: an icon, no double Combat Roll Camera | 2026-12-20 | `debug_options_page` |
