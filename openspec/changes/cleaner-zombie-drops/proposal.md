# Proposal

## Why

Killed zombies leave so many different things on the floor (salvage, armor plates, ammo, lethals, tacticals, scorestreaks) that it gets crowded and hard to read. The user wants zombies to drop only the basics, and equipment to come from the workbench and from the loot of the map (the user's decision, 2026-12-26).

## What Changes

- **Zombies drop no equipment:** normal, special and elite zombies no longer drop lethals, tacticals or scorestreaks. They keep dropping salvage, armor plates, ammo and the rare self-revive kit.
- **A little more salvage:** half of the drops we stop become a normal salvage pile (50), the other half disappear. So more zombies drop salvage, and a pile is worth the same as before.
- **The GobbleGum Dead Drop,** which makes zombies drop more salvage and equipment for 5 minutes, brings no equipment where the rework is on, but still more salvage, plates and ammo (the user, 2026-12-26).
- **Always** in Cursed, Cursed Survival and Mister Peeks Mayhem.
- **In standard and Survival** only with a new option on the CVP OPTIONS page, "Zombie drops - CVP rework in Standard". It is Off at first, and Off is the game's own rule.
- **Never** in Directed, which always plays as the game made it, and in Rogue Run and Starting Room, where zombies are the way to get equipment: the mod switches the shops of Rogue Run off, and no map has a workbench at spawn (the user, 2026-12-26 and 2026-12-27).
- **Der Wunderfizz in Starting Room:** the option "Wunderfizz - CVP rework in Standard" now counts there too, so with it On the machine comes at round 25 (the user, 2026-12-26). Until now Starting Room always kept the game's own rule.
- **Not changed:**
  - Vulture Aid: its ammo and Essence, and its augments. Picky Eater still drops the lethal or tactical you hold.
  - The suppressor: its extra chance of salvage (3 %) comes on top, as before.
  - Quest drops, among them Oscar's special Death Machine and the trinket of the Bongo side quest on Astra Malorum.
  - Zombies of boss fights and quests that have a drop list of their own, and the challenges that unlock a relic.
  - Crystals, pods, rewards, the Mystery Box, the workbench and power-ups.

## Capabilities

### New Capabilities
- `zombie-drops`: what killed zombies leave on the ground, in which modes, and which drops stay the game's own.

### Modified Capabilities
- `lobby-settings`: the CVP OPTIONS page gets a fourth option.
- `zombies-smoke-grenade`: zombies give the Smoke Grenade as random loot only where they still drop equipment.
- `wunderfizz-round`: the option also decides in Starting Room.

## Impact

- New folder `src/zombie_drops/` with one script and a README, started from `src/cursed_vanilla_plus.gsc`. Two settings in `cursed_vanilla_plus_settings.gsc`, one new rule in `cursed_vanilla_plus_game_mode_rules.gsc`, where the Wunderfizz rule also gets Starting Room.
- `src/smoke_grenade/scripts/cursed_vanilla_plus_smoke_grenade_drops.gsc`: leaves a stopped drop alone.
- `src/menus/lobby/cursed_vanilla_plus_lobby_cvp_options_post.lua`: one more line in `OPTION_ROWS`, and the description of the Wunderfizz option names Starting Room. The branch `feature/cvp-options-below-challenges` also works on the lobby, so it is merged first.
- `tools/test_tools`: a switch that counts the drops of a match by source.
- README, `docs/FEATURES.md`, `docs/NOTES.md`, `docs/DEVLOG.md`, `docs/TESTING.md`, `src/README.md` and the scope lines of `CLAUDE.md`.
