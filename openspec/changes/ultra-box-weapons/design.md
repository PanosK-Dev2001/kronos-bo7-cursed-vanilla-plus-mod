# Design

## Context

Read on 2026-12-21 in the public copies of the game's scripts and data (sources in `docs/NOTES.md`), Kronos's own scripts and its log files. Nothing here is tested in-game yet. "Seen" marks what a file on this PC proves.

**The BO6 guns need Carry Forward.** They are in one data file, `global_stream_cfwd_mp.ff`, which the Kronos client asks for at each match load. It also makes room for more weapons (1300 to 2000). A script mod starts too late for that and has no function for it. Seen: with Carry Forward off, `kronos\bo6pap\pap.json` lists 68 of 69 BO6 weapons as missing, although their box items are there.

**Kronos turns parties off with Carry Forward on**, so there is no co-op with these guns.

**The guns:**

| Map | Gun | Weapon | Box item (legendary) |
|---|---|---|---|
| Ashes of the Damned (`zm_sat_firefly`) | XM4 | `t10_ar_p01_coslo723_mp` | `zm_t10_item_weapon_ar_p01_coslo723_orange` |
| Astra Malorum (`zm_sat_ruby`) | Krig C | `t10_ar_p05_fable_mp` | `zm_t10_item_weapon_ar_p05_fable_orange` |
| Paradox Junction (`zm_sat_mantis`) | Maelstrom | `t10_sh_p27_jhavana_mp` | `zm_t10_item_weapon_sh_p27_jhavana_orange` |

The names come from public codename lists: two agree on the first two, only one has the Maelstrom. The first test of each gun confirms its name on screen.

**No ultra item exists for them.** BO6 guns have box items up to legendary (rarity 4). The one exception, `t10_ar_p49_fresno`, has an ultra item (rarity 5).

**How the box picks** (`magicbox.gsc`, `setup_magicbox_weapon_array`):

1. It asks a list of functions, `level.var_cb8cece2b97f9dc`, for another item list. The first answer wins. Wonderbar, Respin Cycle, a Kowakujo Easter egg and Kronos's BO6 box use it. `magicbox::function_1b154b89e87377fa( &function )` adds one at the end.
2. It rolls an item from a list.
3. A forced item replaces the roll. For map-only guns the field is `self.var_3c704de0975a27cf` on the box itself: an item name without `itemspawnentry:`. It also marks the result as a map-only gun (`var_c472ba9c1811f8cf`), as on the later maps.
4. When the player already holds the item, it rolls a normal one instead.

**The chance:** the standard BO7 table (`hash_69985570169b6638`) has none for map-only guns. Three other tables have 1, 1, 1, 2, 2, 2, 2, 3 percent for rounds up to 5, 10, 15, 20, 25, 30, 35 and above. We take them for the tables of the three later maps; that link is not proven.

**Rarity and damage:**

- `item_weapon::function_40e1cbd0e1f47d1a( weapon, rarity )` sets the rarity of a weapon the player holds and updates the HUD. The Arsenal uses it. 5 is the step above legendary there.
- `level.commonitem.var_685573a854ce8718[ weapon ].bundles[ blueprint ][ rarity ]` names the item for a gun and rarity. When a rarity has none, the game takes the lowest one: a dropped ultra gun could turn into a common one.
- `zm_save.gsc` saves and restores the rarity of each weapon.
- Damage is multiplied by rarity (`zombie_damage.gsc`): 1, 1.5, 2, 3, 4 up to legendary, but only 1 for rarity 5, unless the gun has its own value for it. So a BO6 gun set to ultra may do a quarter of its legendary damage. That is why we add damage.

### Quests, Easter eggs and GobbleGums that use the box (checked 2026-12-21)

| Script | What it does | With our gun |
|---|---|---|
| Wonderbar, Respin Cycle | Answer in step 1 | They come first: ours is added last |
| Box upgrade GobbleGum (`crate_power`) | Raises the Pack-a-Punch level at the pickup | Should work; test it once |
| Paradox Junction Wonder Weapon quest, Starting Room on Ashes, Directed | Turn the Wonder Weapon switch on or off | Another field, not touched |
| Paradox Junction time travel (`time_travel.gsc`) | Closes the box while travelling | We keep nothing on the box longer than one spin |
| Paradox Junction Survival | Has its own Wonder Weapon list | We never act in Survival |
| `script_7154d24cbd2b7058`, training course, `script_78437be2b91ee12c` | Force an item with `var_a28a6b70b096f4e5` | That field is read first, so they win |
| Saved matches (`zm_save.gsc`) | Save weapon, rarity and Pack-a-Punch level | Test: resume with the gun in hand |

Some box scripts have only hashed names, and the search did not cover quests that ask for a weapon class or a rarity. Task 1.1 finishes this list.

## Goals / Non-Goals

**Goals:**
- Use the box's own field for map-only guns, so spin, prompt, reroll and pickup stay the game's.
- Prove the riskiest part, the ultra rarity, with one gun before building the rest.
- One table with map, gun and item, so a gun can be swapped in one line.

**Non-Goals:**
- Loading BO6 data ourselves, or shipping any game file with the mod.
- Hiding BO6 guns from the weapon lists.
- A new pickup model, sound or camo for the guns.

## Decisions

- **Is the gun there?** At the start of the match, get the item and build its weapon, as Kronos's `zm_bo6_pap.gsc` does. When the weapon is "none", write a log line and stop. Rejected: reading Kronos's Carry Forward setting, since it says what was asked for, not what was loaded.
- **Our own roll in step 1.** Our function rolls against the chance for the round. On a hit it sets the box's map-only field to our item, returns nothing, and clears the field right after the spin's choice. Rejected: filling the game's map-only list (`level.var_85de712d04e11e60`), because it needs an item list with our gun and none exists.
- **The legendary item, then rarity 5.** The legendary item has the right name, icon and model. When the box reports the pickup (`magicbox_purchase`, with the map-only mark), we set the player's gun to rarity 5 with the game's own function.
- **Register the missing item name.** Put the legendary item's name in the gun's table for rarity 5, so a dropped gun finds a fitting item instead of the common one.
- **No attachments:** the box and the pickup both swap in the player's saved build (`weaponmetadata::function_c68204eff69ed046`). We build the plain gun and put it in place of the one with the build, for our gun only. Our own `cvp_weapon_pickup_builds` must leave an ultra gun of ours alone too. Where to do this best is found in task 2.2.
- **Damage last, by measuring.** First log the damage of an existing ultra gun, of the legendary BO6 gun and of our ultra one. Then set one number per gun. The place for it is the optional multiplier `hash_d276db87d69299de` of `zombie_damage`, if nothing else uses it; if something does, we wrap it and pass its number on.
- **Settings in `init()`:** `level.cvp_ultra_box_weapons` (1 = on) and the damage number per gun. The chances are constants of the new script. No CVP OPTIONS row.
- **Debug log lines:** gun loaded or not, each hit of our roll, the pickup with rarity before and after, and drops.

## Risks / Trade-offs

- [The gun can't be made ultra, or loses it when dropped, Pack-a-Punched or saved] → Task 2.3 tests this first. If it fails, stop and decide with the user: legendary with our damage, or the one BO6 gun with a real ultra item.
- [In the box the gun glows in the legendary colour, since the glow belongs to the item] → Accepted for the first test. Then look at the user's screenshots and decide whether it needs a fix.
- [The Krig C and Maelstrom items name another gun's model] → Look at each on the ground in its test.
- [A player who holds the normal XM4 may never get the ultra one, because the box rolls again] → Test it. If so, tell the user and decide.
- [Carry Forward crashed the game at the menu once (2026-12-11)] → Not ours, and it worked later. Test with Kronos's current version.
- [The installed game differs from the public copy] → Every step has a log line and is checked in-game before the next one.
- [No co-op] → Written in the README. The code still treats every player alike, in case Kronos allows parties later.
