# Design

## Context

Read on 2026-12-26 in the public copies of the game scripts and data (sources in `docs/NOTES.md`). The mark, the item types and the chances of normal zombies were confirmed in a match the same day (`docs/NOTES.md`, "What zombies drop").

**How a zombie's loot falls** (`loot_drops::on_ai_killed`, and `zm_item_ammo::spawn_chance_ammo` for the ammo):

1. The game picks a drop list by the kind of zombie and the round.
2. It prepares the place and the players who see the item (`spawnoptions`) and calls `level.var_597f31ee570896c0` ( spawnoptions, players, origin ), self = the zombie. Only these two scripts call it.
3. It rolls the list and makes the item with `common_item::function_61c2c0251e742ffd`. That runs the callback `#"item_spawn_begin"`, which may change the item, then asks `#"item_spawn_allowed"`, where the answer 0 stops it.

**The chances** (calculated from the lists' weights; an entry without a weight counts as 0):

| Killed | Nothing | Plate | Salvage | Lethal / tactical | Scorestreak | Ammo |
|---|---|---|---|---|---|---|
| Normal, rounds 1 to 30 | 85 % | 3 % | 9 % | 3 % | - | - |
| Normal, from round 41 | 91 % | 3 % | 3 % | 3 % | - | - |
| Special, round list 1 | - | 15 % | 45 % | 20 % | 20 % | one large pack besides |
| Elite, round list 1 | - | 15 % | 45 % | 30 % | 10 % | one large pack besides |

In rounds 31 to 40 normal zombies drop salvage with 6 %. Armored zombies have lists of their own, with more plates. With half of the stopped drops as salvage, its chance becomes 10.5 %, 4.5 %, 65 % and 65 %.

The equipment list (`zm_sat_items_equipment`) also holds the self-revive kit, 6 of about 2170. Every lethal and tactical in it is sold at the workbench.

### Quests and scripts that make zombies drop things (checked 2026-12-26)

| Script | What it does | With the rework |
|---|---|---|
| Astra Malorum, Oscar (`zm_sat_ruby_galileo`) | Drops `mega_death_machine_gun`, an item of its own that we found in no random list, with a call of his own | No mark from step 2, so untouched. Only his random elite loot is filtered |
| Astra Malorum, Bongo side quest (`zm_sat_ruby_ee_bongo`) | Oscar drops the trinket, a tactical, with a call of its own | Untouched, the same way |
| Relic challenge "only explosive kills" | Each kill drops equipment with 25 %, with a call of its own | Untouched; besides, we stand aside during relic challenges |
| Boss fights, quest waves, Mister Peeks Mayhem's Mimic event | Give their zombies a function for a drop list of their own (`self.var_50c96a5c56dab386`) | We stand aside for these zombies. The lists read so far hold only ammo and plates |
| T.E.D.D.'s explosives task (`tedd_tasks`) | Puts lethals down itself | Not a zombie's loot |
| Picky Eater (`vulture_aid_augments`) | A roll of its own, self = the player, drops the item you hold | No mark, untouched |
| Vulture Aid and its other augments | Rolls of their own, self = the player | No mark, untouched |
| Suppressor on the weapon (`loot_drops`) | After the zombie's loot, a roll of its own: 3 % for one more green salvage pile, for any silenced weapon and every kind of zombie | Made with fresh `spawnoptions`, so no mark: still 3 points on top of the new chances |
| The GobbleGum Dead Drop (`zm_bgb_dead_drop`) | For 5 minutes each kill of its player rolls the zombie's list a second time, without the call of step 2 | Stopped there too: it brings more salvage, plates and ammo, no equipment (the user, 2026-12-26) |
| Kowakujo's Wonder Weapon (`weap_hornetww`) | Listens to `item_spawn_begin` too, for its own weapon only | No clash |
| Soldiers | Drop their weapon with another call, then roll a list like zombies | The weapon stays; equipment from the list is stopped |

## Goals / Non-Goals

**Goals:**
- Recognize a zombie's random loot by where it comes from, not by guessing from the item.
- Let the game roll, place and show everything; we only change or stop the result.

**Non-Goals:**
- The chances of plates, ammo and power-ups.
- Clutter from Vulture Aid. Task 1 counts it; changing it would be another change.
- Workbench prices.

## Decisions

- **Mark the drop in step 2.** We save the function in `level.var_597f31ee570896c0`, put ours in its place, and ours calls the saved one, then writes `cvp_zombie_loot` into `spawnoptions`. The callback in step 3 gets the same `spawnoptions`. Rejected: "self is a zombie", because the relic challenge and quest drops also run on the zombie. Rejected: "comes without a count", as the Smoke Grenade part does, because crystals and rewards have none either.
- **Our function gives no mark** when the zombie has a drop list of its own, or while `level.active_relic_challenge` exists. The game sets that at the start of a relic challenge and removes it at the end.
- **Look at the zombie when it dies, not at the mark.** The game waits for its turn between the two, and by then the game has cleared everything scripts wrote on the zombie: `aicategory`, and also a note of our own (two matches of 2026-12-26). So a callback on `#"on_ai_killed"` writes where the zombie died, its kind and whether it has a drop list of its own into a list of ours, and our function finds the note by `spawnoptions.baseorigin`, the same place, which the game stores before the wait. Without a note the drop counts as normal loot, and the log says "not noted".
- **The second roll of Dead Drop** follows right after the game has asked the functions in `level.var_a3ae2cc77a6db23`, with no wait between. Ours goes first in that list, says no, and notes the time. A drop in that same moment, without a count, at the place of a dead zombie, is such a second roll. Rejected: a mark, because the game makes the `spawnoptions` of that roll itself and shows them to nobody before the item. Also rejected: with Picky Eater, let Dead Drop give more of the held equipment (the user, 2026-12-26: keep it as it is). Picky Eater keeps its own usual chance during Dead Drop.
- **Decide by item type, not by a list of names.** The item's data says `lethal`, `tactical` or `killstreak` (`common_item::function_16e8c106491eeaca`). New or renamed equipment is covered, and the self-revive kit has the type `revive`, so it stays. The callback may get only the item's name, so it reads the data first, as the Smoke Grenade part does.
- **Swap for salvage in `item_spawn_begin`:** `params.itembundle` becomes `itemspawnentry:zm_t10_item_salvage_green`, the pile zombies already drop. The Smoke Grenade part changes drops the same way and is confirmed in-game. Rejected: more salvage per pile (the user, 2026-12-26: more zombies should drop it, not more per pile); a roll of our own per kill, because it would add piles instead of replacing them.
- **Stop in `item_spawn_allowed`:** it gets the item but not `spawnoptions`. So `item_spawn_begin` writes 1 or 0 into `level.cvp_stop_this_drop` for every item, and the answer is read right after it, with no wait between. Writing it for every item means a value can never be left over. Our answer is 1 (allowed) in every other case. Rejected: making the item undefined, because the game goes on using it.
- **Start before the Smoke Grenade part**, so a drop that became salvage is no tactical any more. That part also leaves an item alone while `level.cvp_stop_this_drop` is 1, so the log has no smoke that never fell.
- **Wait for the game's function.** `loot_drops::init_loot_drops()` sets it and may run after our `init()`. We wait as in other parts (`level.cvp_max_frames_waiting_for_game_hook`), and write an error line if it never comes. Then nothing is changed.
- **Settings:** `level.cvp_zombie_drops_no_equipment` (1; 0 = the game's own drops everywhere) and `level.cvp_stopped_drops_to_salvage_percent` (50).
- **Which mode:** a new rule `zombies_drop_no_equipment()` in the mode rules: `is_cursed_mode()`, or `is_standard_or_survival()` with the option `cvpdrops`, the same shape as the armor option. Directed always plays as with all options Off (the user, 2026-12-19), and in Rogue Run nothing but the traps and the trash can may be bought from, so zombies stay a source of equipment (the user, 2026-12-26). Starting Room was in at first and left out again on 2026-12-27: no map has a workbench at spawn (the user), and on Totenreich the game even takes the salvage out.
- **Der Wunderfizz in Starting Room, in this change:** `wunderfizz_waits_for_our_round()` also says yes for `zm_rb_startroom` with the option `cvpwunderfizz`. The script itself needs nothing: Starting Room has the waiting rule with the same limits as standard (log, 2026-12-21: `waits=1 round=20 perks=3`), and its own script keeps Der Wunderfizz when it removes the machines out of reach (`zm_rb_startroom_sat`). Rejected: a pull request of its own, because it is one line in the same rules file and a text on the same option page.
- **The option** is one more line in `OPTION_ROWS`: id `0x6376700000000004`, entry `cvpdrops`, name "Zombie drops - CVP rework in Standard".
- **Debug log:** one line at the start (on or off, and why), and each stopped drop with the kind of zombie and what became of it, up to a maximum number of lines. The totals are written now and then.
- **Counting first:** a switch in `tools/test_tools` counts every item by type and by source: zombie, player (Vulture Aid), with a count (Picky Eater, quests), other. It uses the same mark, so the same match also proves step 2.

## Risks / Trade-offs

- [The installed game may differ from the public copy] → Task group 1 proves the mark and the types before anything is changed.
- [The mark may not reach the callback] → The game's own Kowakujo script writes into `params.spawnoptions` in the same callback, so it is shared, not copied. Task 1.2 checks it.
- [Another script answers `item_spawn_allowed` too: Astra Malorum has a list of forbidden items] → The first 0 stops the item, and ours is 1 otherwise. Both work side by side.
- [Fewer items for players who live from drops: equipment now costs salvage] → Half of the drops become salvage. The percentage is one setting.
- [Salvage also pays for weapon rarity, so upgrades come a little sooner] → Accepted; the user wants a little more salvage.
- [Special and elite zombies still leave two items, ammo and often salvage] → Wanted. Salvage is picked up by walking over it.
- [A match started before the option was changed and resumed later] → The option counts as it is when the match loads. Accepted.
- [Co-op] → The scripts run at the host, whose option counts, as with the other options.
