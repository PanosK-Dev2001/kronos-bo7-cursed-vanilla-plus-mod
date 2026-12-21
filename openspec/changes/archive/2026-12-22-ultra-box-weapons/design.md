# Design

## Context

Read on 2026-12-21 in the public copies of the game's scripts and data (sources in `docs/NOTES.md`), Kronos's own scripts and its log files. Nothing here is tested in-game yet. "Seen" marks what a file on this PC proves.

**The BO6 guns need Carry Forward.** They are in one data file, `global_stream_cfwd_mp.ff`, which the Kronos client asks for at each match load. It also makes room for more weapons (1300 to 2000). A script mod starts too late for that and has no function for it. Seen: with Carry Forward off, `kronos\bo6pap\pap.json` lists 68 of 69 BO6 weapons as missing, although their box items are there.

**Kronos turns parties off with Carry Forward on**, so there is no co-op with these guns.

**The guns:**

| Map | Gun | Weapon | Box item (legendary) |
|---|---|---|---|
| Ashes of the Damned (`zm_sat_firefly`) | XM4 | `t10_ar_p01_coslo723_mp` | `zm_t10_item_weapon_ar_p01_coslo723_orange` |
| Astra Malorum (`zm_sat_ruby`) | Maelstrom | `t10_sh_p27_jhavana_mp` | `zm_t10_item_weapon_sh_p27_jhavana_orange` |
| Paradox Junction (`zm_sat_mantis`) | Krig C | `t10_ar_p05_fable_mp` | `zm_t10_item_weapon_ar_p05_fable_orange` |

The user swapped the last two on 2026-12-21 (first the Krig C was for Astra Malorum).

The names come from public codename lists: two agree on the XM4 and the Krig C, only one has the Maelstrom. The first test of each gun confirms its name on screen.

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
- Damage is multiplied by rarity (`zombie_damage.gsc`): 1, 1.5, 2, 3, 4 up to legendary, and 1 for rarity 5 in the public data, but 5 in the installed game (measured 2026-12-21). So a BO6 gun set to ultra does only about 1.2 times its legendary damage. That is why we add damage.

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

**Scripts that read or set a weapon's rarity** (all users of the game's get and set functions; none lowers it):

| Script | What it does | With our gun |
|---|---|---|
| Bear quest on Ashes of the Damned | Takes your guns and gives them back with their rarity | Keeps ultra |
| Boss fights of the three maps | Set a rarity only in their test loadouts | Nothing |
| Hidden Power (GobbleGum) and the drop that raises rarity | Only below legendary | Nothing |
| Arsenal | Treats legendary and ultra as the top | Nothing to buy |
| Relics, catch-up for players who join late | Only raise it | Nothing |
| Cursed (`zombie_mode_modifiers.gsc`) | Keeps the rarity when it drops or carousels guns, up to ultra | Keeps ultra |
| Paradox Junction Wonder Weapon | Sets only its own weapon to 6 | Nothing |

No script of the three maps asks for a weapon class; only the challenges (`zombie_challenges.gsc`) do, and there the guns count as they are. The boss fights of Ashes of the Damned and Paradox Junction hide the boxes.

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
- **The legendary item, then rarity 5.** The legendary item has the right name, icon and model. As soon as the gun lies in the box, we change the item's own notes about it (`item.var_6828becb300b1c44`): rarity 5 and no attachments. At the pickup the game copies these notes to the player, and back to the ground at a drop, so no later step is needed. This replaces the first idea, setting the rarity after the pickup (found while building, 2026-12-21).
- **No attachments:** the box puts the player's saved build (`weaponmetadata::function_c68204eff69ed046`) into the item. We put the plain gun back in the same moment as the rarity. The pickup also asks the shared function `favorite_builds`, which our own `cvp_weapon_pickup_builds` fills: the new script comes first there and leaves an ultra gun as it is. A gun knocked out of the box is a new legendary item with the map-only mark; it is made ultra at that pickup. Our reticle script, which swaps the starting BO6 gun of a resumed match, leaves ultra guns alone.
- **The announcement of an item (`item_spawn_begin`)** is where the look is decided. The game runs it just before it makes an item and reads it again after. For the box, and for a gun knocked out of it, we put the plain gun in, so neither the Zombie Build nor the legendary item's attachments show, and rarity 5 for the prompt.
- **A gun swapped for another one: we check that it lies on the ground.** In three tests (2026-12-21) the ultra gun was gone when another gun was taken. The cause is not known: the game takes the gun away, but its function that makes an item from a gun (`item_weapon::function_53da2af5697709f8`) gives nothing back, also when we call it with ultra. A missing ultra entry alone does not explain it: the lookup then falls back to the gun's own entry. So two frames after each swap, if the player has the gun no more and the game dropped nothing, we make the item from the legendary item entry (`common_item::function_61c2c0251e742ffd`), the call the box uses, and make it ultra as in the box. First with the options of a player's drop, then, if nothing comes, with the box's options at the player's feet. It is the gun as it was in the hands, so a Pack-a-Punched one keeps its camo, as the game does with other guns. Ammo, ammo mod and Pack-a-Punch level go along. Confirmed in-game with the options of a player's drop (2026-12-21, build 4).
- **Names: Commando, and Predator once Pack-a-Punched** (the user, 2026-12-21), only for the ultra gun; a normal XM4 stays XM4. The ultra Maelstrom is Unbalanced and Patch Pending, the ultra Krig C Galil's Wrath and Lamentation II (the user, the same day). The name is a screen matter: `cursed_vanilla_plus_ultra_gun_names_post.lua` puts it in the name beside the ammo (the text `0x2989878a1c3a5cd1` of the weapon corner, `ZMHUDLoadoutWidget`) and in the prompt of the gun. Our script tells it gun and names in the dvar `cvp_ultra_gun_names`, and in `cvp_ultra_gun_carried` the name of the ultra gun the player carries now (empty if none), checked ten times a second. Builds 3 and 4 followed another widget (`WeaponName`), which this corner does not have, so the name stayed XM4. One dvar for the whole match is enough: with Carry Forward on Kronos allows no co-op.
- **Not a separate weapon** (the user asked, 2026-12-21). A weapon is an asset in the game's files, and scripts and Lua can't add one; the public game scripts name no second XM4. The game tells weapon types apart by the internal name alone. So the Commando stays an XM4 with its own rarity, look, names and (later) damage. What stays shared: you can't hold an XM4 and the Commando at once. Taking one puts the other on the ground.
- **The prompt's colour** comes from the item entry for the gun and its rarity. No ultra entry exists, so the game took another one (orange or purple). The same Lua file gives it that entry with rarity 5 on it.
- **No roll while the player has the ultra gun, but with a normal XM4 there is one** (the user, 2026-12-21). The box refuses a gun type the player holds and rolls again. It skips that check when a script gave it an item list (`get_override_itemspawnlist`). So on a hit with a normal XM4 held, our answer is the box's own normal list; our gun is forced, so the list itself is not used.
- **The light of the box** follows `self.str_weapon_rarity`, which we set to `ultra_red`, the game's name for map-only guns. The outline of the gun itself belongs to the item.
- **Damage last, by measuring.** First log the damage of an existing ultra gun, of the legendary BO6 gun and of our ultra one. Then set one number per gun. The place for it is the game's list of guns with a damage function of their own, `level.var_f7d8c385fccc43b4[ gun name ]` (`zombie_damage.gsc`; the Ray Gun and the maps' Wonder Weapons are in it). It runs after the rarity, Pack-a-Punch and critical numbers, only for our gun's type, and gets the whole hit. We act on rarity 5 only, leave out hits with the gun itself and hits marked 65536, as the game does for rarity. A function that is already there for this gun is called first. Rejected: the optional multiplier `hash_d276db87d69299de`, which is asked for every gun and does not know how a hit was made. First number tested: 6, about 7.2 times a legendary XM4 and too strong. **Changed by the user (2026-12-22): about 2.5 times, our number 2 instead of 2.5, stronger than legendary but not better than the Wonder Weapon.** **The user's decision (2026-12-21): about 3 times the legendary gun, for all three guns**, because BO6 guns are on the weak side; for the XM4 that is 2.5. The legendary guns stay as they are.
- **Settings in `init()`:** `level.cvp_ultra_box_weapons` (1 = on) and the damage number per gun. The chances are constants of the new script. No CVP OPTIONS row.
- **Debug log lines:** gun loaded or not, each hit of our roll, the pickup with rarity before and after, and drops.

## Risks / Trade-offs

- [The gun can't be made ultra, or loses it when dropped, Pack-a-Punched or saved] → Task 2.3 tests this first. If it fails, stop and decide with the user: legendary with our damage, or the one BO6 gun with a real ultra item.
- [The outline of the gun in the box may stay legendary, since it belongs to the item, and the gun may show the attachments of the Zombie Build until it is taken] → Look at both in the first test, then decide with the user.
- [The Krig C and Maelstrom items name another gun's model] → Look at each on the ground in its test.
- [A player who holds the normal XM4 may never get the ultra one, because the box rolls again] → Was so; the user wants it to come and the XM4 to go on the ground. Solved with the box's list, see above.
- [Carry Forward crashed the game at the menu once (2026-12-11)] → Not ours, and it worked later. Test with Kronos's current version.
- [The installed game differs from the public copy] → Every step has a log line and is checked in-game before the next one.
- [No co-op] → Written in the README. The code still treats every player alike, in case Kronos allows parties later.
