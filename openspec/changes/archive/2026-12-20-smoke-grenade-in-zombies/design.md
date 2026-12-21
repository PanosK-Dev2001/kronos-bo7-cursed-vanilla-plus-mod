# Design

Every Zombies mode: Cursed, standard, Survival, Directed and Rogue Run (the user's decision, 2026-12-20).

## Context

Read in the public copy of the game's scripts and data (the newer one, 2026-10-17, read on 2026-12-20); not yet seen in a match.

**What is there**
- `smoke_grenade.gsc` is a common script, not a multiplayer one. It makes the smoke, and tells each player inside about it.
- `zm.gsc` listens to that (`smokeGrenade_playerGiveBlindeye`) and has the Zombies rules. While the smoke lasts, the player is ignored (`ignoreme`) if no enemy is within 60 units, about 1.5 metres.
- `points.gsc` counts kills from inside the smoke and gives the medal at five (`medal_smokedout`). The medal's picture is there too.
- The Zombies statistics script already looks for `equip_smoke`.
- Giving a tactical is one call, `equipment_mp::giveequipment( ref, "secondary" )`. Picked-up items and the workbench both use it.
- The equipment list of Zombies (33 of its 46 entries are `_zm` weapons) **has `equip_smoke`**: a tactical, weapon `sat_smoke_grenade_mp`, radius 330, 13 seconds, icon `sat_ui_icon_tactical_grenade_smoke`. It is the only grenade there without a `_zm` weapon of its own, except for launcher ones.
- The Zombies data has a ready pickup for it, `itemspawnentry:zm_sat_item_smoke` (model `zmloot_sat_offhand_smoke`, carry 2, only for Zombies). The Zombies drop list `zm_sat_items_equipment` names it, but without a weight, so it never drops. (The Decoy has 100, the Stun Grenade 200.)
- The score event lists of standard and Cursed mark the "Smoked Out" medal as `omitted`, the only one of the equipment medals.
- `zm_loot_buddy_chompy.gsc` names `smoke_grenade_mp` among the grenades that Chompy knows, next to the `_zm` ones.

**What may be missing**
- The workbench takes its items from a list in the game data (`purchasemenu`), used by both the script and the menu. Every item there has an entry of its own with price, name and icon, and there is none for smoke. The script reads that entry again at each purchase.
- The data has only one equipment list with Zombies weapons, so every Zombies mode should have the same `equip_smoke`. The test checks it per mode.
- In the Cursed modes the tactical card of the loadout is locked, and our mod keeps it locked on purpose.

## Goals / Non-Goals

**Goals:** use the game's own grenade, smoke, icon and Zombies rules.

**Non-Goals:** upgrades for the grenade, and balance changes of our own.

## Decisions

- **Result of the first test (2026-12-20, Cursed and standard): way 1.** The grenade is in the list, loads and works, and zombies ignore the player in it. Only the medal and a way to get the grenade are missing.
- **Prove it first with a test tool**, like the ones in `tools/`. It logs whether `equip_smoke` is in the equipment table, gives the player two and drops the pickup once. Since the data has it in the table, the first result is the expected one. Everything later depends on the result:
  1. It is there and works: go on as planned.
  2. It is not in the table, but the weapon loads: add an entry of our own to the table, built like the game builds its own.
  3. The weapon does not load in Zombies: stop and decide together. An option is to let another grenade make the smoke, but then model and icon would not be right.
- **Do not write our own "zombies ignore you" code.** The game's rules run as soon as the smoke reports a player.
- **Three ways to get it** (the user's decision, 2026-12-20): zombies drop it as often as the Stun Grenade, the workbench sells it at the Stun Grenade's price, and it is in the loadout menu wherever the mode lets you pick a tactical.
- **Drops: turn one common tactical in four into smoke.** A script cannot change the chances of the drop list, but it can change the item before it lands (`item_spawn_begin`). The Stun Grenade is 200 of the 600 of the five common tacticals; with one in four changed, both are one in four. Only tacticals change, so the number of drops and every lethal stay the same.
- **Workbench: a tile of ours, sold by the game's own function.** The menu's list is extended in Lua, after the game has numbered its items. Our tile sends a number the game does not know. Our script then calls the game's Stun Grenade purchase with `equip_smoke` as the item. So the price, the limit, the drop of the old tactical and Buy One Get One are the game's.
- **Loadout menu: add the entry the game leaves out.** The Zombies data of the grenade misses the "show in the menu" mark. The Cursed modes keep their locked card.
- **Medal: give the game the whole entry.** Our first repair filled only some of its tables. Now the game's own function reads an entry like the one of "Popcorn".

- **All random loot, not only zombies** (the user, 2026-12-20). Everything goes through the same step of the game. Our first rule left out two groups by mistake: loot given by name (dig piles and motes on Rex Infernus, barnacles, geodes, Easter egg rewards) and loot a player causes (Vulture Aid). The rule is now one thing: random loot comes without a count, everything a quest or a player puts down has one.
- **A description of its own.** The game's text is about Multiplayer. The loadout's details panel reads the text from the item's data, and other screens ask for it again, instead of using the list. So we answer in all three places, only for the Zombies Smoke Grenade.
- **No medals with the HUD option on** (the user, 2026-12-20). Kronos's switch for the kill text also stops medals. A change that brought them back worked, but "Smoked Out" also showed with medals turned off in the game's settings, so the user had it taken out.
- **Medal Collection: one more entry.** The screen walks through the mode's medal list, and the game left this medal out of it. We add it when the game is done. The count is the game's own.

## Quests checked (public scripts, 2026-12-20)

- Kowakujo, Murder Holes: the trap gives Decoys with a count. Left alone, as every drop with a count. Tested in standard (2026-12-20): the first upgrade gave Decoys, and the log has no line for them.
- Ashes of the Damned, Europa unlock: quest Stun Grenades are placed with a count. Left alone.
- Chompy's shop gives the bought item without a count, but sells only crystals, tools and perks.
- T.E.D.D. tasks and the relic challenge with only explosive kills hand out lethals. Lethals never change.
- Picky Eater and everything a player drops: left alone, so nobody gets smoke for a tactical they dropped.

## Risks / Trade-offs

- [Weapon, model or smoke effect is not loaded in Zombies] → First task. No other work before its answer.
- [Adding a new weapon during a match can fail or crash the game] → Test only with the test tool at first, never in the mod that players install.
- [The workbench menu may not show an item that is not in its data] → Its own step, with the drop as the fallback.
- [The other tacticals drop less often: each keeps three quarters of its chance] → The total number of drops stays the same.
- [Smoke is too strong at high rounds] → Start with the game's numbers and decide after playing.

## Open Questions

None. (Loadout menu: yes. Price: the Stun Grenade's. Both decided by the user, 2026-12-20.)
