# Paradox Junction: quests

Scripts: `scripts/mp/zm/maps/zm_sat_mantis/`, names start with `zm_sat_mantis_`; much more sits in unnamed scripts in `hashed/script/`. How sure each thing is: [README](README.md).

**The map has two times:** the past (Nuketown as it was) and the present (destroyed, "future" in the scripts). Many steps put something in the past and collect it in the present. You are first sent to the past after the first dog round, about round 6 or 7.

## Pack-a-Punch

`script_341a012b76248cee` (steps): take the truck keys from the body in the east, start the oil truck in the past, shoot the four nodes of the Temporal Storm. The machine stands on Trinity Avenue.

## Wonder Weapon: Blundergat, then Sundergat

`script_7fbbbca181a9e900` (steps of the Blundergat), `script_6f175ab567ad9495` and `script_1eeb27472f818925` (upgrade)

| Part | How |
|---|---|
| Barrel | Feed the yellow cysts with kills near them (present) |
| Sealant | Bookshelf upstairs in the yellow house (past) |
| Hammer | Fill the flask in the sink of the green house (present), melt the heads of the mannequins (past), look where they stood (present) |
| Stock | Black spot on a wall that makes a sound (present): blow it up in the past, take it in the present |

Build it at the workbench in the truck. **Sundergat:** three times lure the floating zombie of the fire tornado to the workbench and kill it there with the Blundergat; the third is a Mimic. Then put the gun in the workbench in the past and take it in the present.

*Ours:* the box gives the Blundergat from the start, and holding it starts the upgrade. How and why: `docs/NOTES.md`, "The Paradox Junction upgrade in two stages". Not in Directed.

## Main quest

`quest_mq`

1. **ARC-XD:** find the remote (one of three places), drive over the ramps into the garage, blow it up. Inside: a head and the chalk.
2. **Swing:** shoot down the seat in the past, mount it in the present, give the Twins their chalk.
3. **Fireplace:** seeds from the red tool box, plant them in the past, feed the tree with **Blundergat** kills, throw a **Combat Axe** at the grown tree three times (present), light the wood with a **Molotov** (past).
4. **Hopscotch and music box:** hop the ten squares, then move the box with **Sundergat** kills. A Max Ammo comes with it.
5. **Piano:** the Piano Teacher behind the green house: hit it with a gun that has **Brain Rot** (script); a guide uses a Psych Grenade. Then the notes. The melody is the same in every match.
6. **Goggles and headset:** shoot the speaker near the Pack-a-Punch; **Wisp Tea** brings the goggles, **Death Perception** shows the headset. Both into the toy box.
7. **Ball game with the Twins:** roll the red ball to the X, pass it with **melee**. Then cymbals (or music sheet), moved with Sundergat kills.
8. **Doomsday clock:** shoot the hands to zero in the present, then in the past. The orb starts the fight.

The scripts know the gun by `sat_ww_mantis_zm`, and some steps ask for the Sundergat itself (script). A copy from the box counts for the first kind.

**Boss: The Dark Heart** (`boss_fight`, `boss_fight_twins`). Three phases, each time defend the toy box, fireplace and piano, then shoot the weak points. Max Ammo and Max Armor for 60 s (script). Mystery Box and perk machines are packed away during the fight and come back (script). *Ours:* a Wunderfizz that has not come yet is skipped there, see NOTES.

**Reward:** not in the guides we read.

## Side quests

| Name | How | Reward | Script |
|---|---|---|---|
| **Alchemy** | Seven materials lie on the map; put 3, 4 or all 7 of them in the bowl by formula, feed the cyst, kill what comes: an armored zombie, an elite, a Mimic or a Ravager HVT, or all of them (script) | Loot by formula | `script_169bdade354e8571` |
| **Hungry mannequin** | Visit it downstairs in the green house, kill three zombies at the pan, cook the steak with any **fire**, bring it to the bunker (script) | Bonus Points, loot, a favourite weapon (script) | `script_6a5d140c45dd59e1` |
| **Moving mannequin** | It moves when nobody looks. Stare at it to start (script) | Loot (script) | `script_470fade07a532cfa` |
| **Scarf** | Follow the scarf through three mannequins, kills feed it (script) | Loot (script) | `quest_ee_scarf` |
| **Lost keys** | Five keys in hanging flower pots. A pot without a key starts it over. Then open the crate (script) | Loot, a favourite weapon (script) | `script_61e380f80c344d1` |
| **Minigolf** | Shoot the ball into the hole with the flag, in the yard of the yellow house (past). Again in later rounds (script) | Bonus Points; with **one hit** also Insta-Kill and Max Armor (script) | `ee_golf_powerup` |
| **Jump scare** | Turn the antenna, watch the TV (script) | A fright | `ee_jumpscare` |
| **Song** | Headphones: behind the blue house and upstairs in the yellow house (past), truck on Trinity Avenue (present) | "Come Back Down" | shared |

**Alchemy, both mannequins and the scarf wait until the Blundergat quest is done** (its `.completed`, script). *Ours:* a gun from the box does not set that by itself; see NOTES.

Radiation clouds (`radiation_cloud`) hurt in the present; sliding with PhD Flopper protects in the fight (script).

## Take care when you change...

- **Wonder Weapon in the box:** two flags drive the upgrade, `mantis_ww_quest_completed` and `mantis_ww_quest_crafting_table_build_disabled`. Never set the second too early: a second gun can't be built then.
- **Kills with one certain gun:** tree, music box, cymbals and tortured zombies count only Blundergat or Sundergat kills. Another source of damage (a stronger ammo mod, a trap, a helper) steals them.
- **Rounds and zombies:** the tornado zombie comes once per round, in the present only, and swallows zombies near it.
- **Relics:** the script waits up to 15 s for the relic level, and puts two objects of its own on the map only below tier 2 (script; probably the two Mystery Boxes, not checked).
- **Lethals:** Combat Axe, Molotov, an explosive, ARC-XD.
