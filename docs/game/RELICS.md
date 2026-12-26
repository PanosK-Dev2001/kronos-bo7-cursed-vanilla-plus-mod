# Cursed relics and their trials

The 30 relics of the Cursed modes: what each does while you carry it, the trial that unlocks it, and which script does it.
How to read this file, and how sure each fact is: [README.md](README.md). Rex Infernus has no relics.

**Where the facts come from.** Effects, trials, tiers and scripts: the game's data and scripts. The names and the column "How to reach the trial": two written guides (see [README.md](README.md), "Sources").
Where those two disagree we say so. **None of the ways to reach a trial has been tried by us.**

## Tiers

Each relic gives points: Grim 1, Sinister 2, Wicked 3. The host's relics count, or the save's. Together they give the match its tier (`zm_relics`, `script_657e27b4628aaf50`):

| Tier | Points | What you get |
|---|---|---|
| I | 3 | 5000 Essence at the start; gold armor for sale at the wall (45,000) |
| II | 6 | Ultra rarity at the Arsenal; starting weapons at least rarity 2; 0.5 % for a gold Aether tool |
| III | 9 | Pack-a-Punch level IV; starting weapons at least rarity 3; 500 salvage at the start |

Prices from the guides only: Ultra 17,500 salvage, Pack-a-Punch IV 100,000 Essence.

**To check with our mod:** tiers II and III raise the rarity of the starting weapons about 1 s after you spawn. We swap the starting pistol and melee weapon at about the same time. Whether ours get the higher rarity is not tested.

## Trials

- Grim trials work from Tier 0, Sinister ones need Tier I, Wicked ones Tier II. Most also ask for round 20, 40 or 60.
- **While a trial runs, relic effects are off** (the game's own text). `level.active_relic_challenge` exists only then: ask it before you change zombies, drops, prices or weapons.
- Trials on Kowakujo hold back the assault rounds.
- No trials in Cursed Survival on Ashes of the Damned, Astra Malorum and Paradox Junction: their scripts stop for `zm_rb_r_mod_survival`.
- Common script: `script_31e159e3b40e909e`. Mister Peeks events between rounds, from Tier I on: `script_45e1c753917c8703`.

| Map | Script of its relic quests |
|---|---|
| Ashes of the Damned | `script_602ca7e7da67fb8d` |
| Astra Malorum | `script_2647a0ca0d08b252` |
| Paradox Junction | `script_359e7c9d91207445` |
| Totenreich | `script_7d3723f560c99fb1` |
| Kowakujo | `script_556cff3c98539353` |

## Ashes of the Damned

| Relic | Tier | Effect | Trial | How to reach the trial (guides only) |
|---|---|---|---|---|
| Dragon Wings | Grim | No normal power-ups | Power-ups hurt you | Round 20: Vandorn Farm jump pad, shoot 3 targets in flight |
| Lawyer's Pen | Grim | Shock Mimics hide as items; a kill can leave one (10 %, 5 at most) | Every zombie is a Shock Mimic | Round 20: light 3 red candles with fire |
| Teddy Bear | Grim | The pause before a round is 75 % shorter | Each shot costs 100 Essence | Round 20: find 10 Mister Peeks bears in Aether Shroud |
| Focusing Stone | Sinister | No self-revive kits | You lose all Essence | Round 40: wine bottle from a Zursa, T.E.D.D. task, shoot bottles in order |
| Samantha's Drawing | Sinister | Your guns change every round; Pack-a-Punch, rarity and ammo mod stay | No ammo crate and no Max Ammo | Round 40: feed Chompy a gun of each rarity (the other guide: also a Ray Gun) |
| Vril Sphere | Sinister | 4 perks at most, the oldest goes | Nothing can be bought | Round 40: kill a Doppelghast on a jump pad |
| Blood Vials | Wicked | All augments are off | Guns do half damage | Answer the red phones; they ring in rounds 20, 30, 40, 50 and 60 (script) |
| Bus | Wicked | Zombies heal | Zombies die only by turned zombies | Round 60: a whole round with only trap kills |
| Dragon | Wicked | No ammo crates | Only explosives hurt | Round 60 or later: finish the main quest |

## Astra Malorum

| Relic | Tier | Effect | Trial | How to reach the trial (guides only) |
|---|---|---|---|---|
| Gong | Grim | The field upgrade starts full, and only Full Power charges it | Only electric damage hurts | Round 20: Tesla Storm and Dead Wire at 3 light bulbs |
| Seed | Grim | No Mystery Box, except in a Fire Sale | You have only a packed pistol | Round 20: grey pistol, kill exactly as many zombies as the round number |
| Matryoshka Doll | Sinister | Half as much salvage | Zombies die only while a field upgrade runs | Round 40: C4 kills on the Mars circle |
| Spider Fang | Sinister | Perk prices never go down | No perks | Round 40: hit O.S.C.A.R. while a wisp aims at him |
| Civil Protector Head | Wicked | You lose a perk every 100 kills | Every zombie sprints | Round 60: candle puzzle with PhD Flopper |
| Golden Spork | Wicked | Zombies do double damage | Only hip fire hurts | Round 60: 10 kills or more with the Mangler Cannon through the Mars portal |

## Paradox Junction

| Relic | Tier | Effect | Trial | How to reach the trial (guides only) |
|---|---|---|---|---|
| Rocket | Grim | No scorestreaks | Zombies are hurt only by what they are weak to | Round 20: pet a dog turned by Brain Rot, and a D.A.W.G. |
| Summoning Key | Sinister | Zombies explode when they die | Kill everything before the time is up | Round 40: dog collar and tennis ball at the grave |
| Mangler Helmet | Wicked | No Arsenal | No plates, 50 less health | Round 60: the Mister Peeks field upgrade at the Mystery Box, then the mailboxes |

## Totenreich

| Relic | Tier | Effect | Trial | How to reach the trial (guides only) |
|---|---|---|---|---|
| Power Switch | Grim | Your lethal and tactical change every round, the number stays | Only traps kill | Combat Axes at 4 marked places, from fewest marks to most (script: 1 to 4 deer skulls) |
| Wrestling Belt | Grim | The guns on the walls change every round | Your guns are taken after every wave | One guide: not solved. The other: 50 kills with each of the 17 wall guns, and the Star |
| Dancing Arnie | Sinister | Perk machines give a random perk | Only melee hurts | Chili, and 75 souls with the Jotunn Star |
| Stuffed Elephant | Sinister | You start healing later | Find the hidden eggs of Mister Peeks and beat each HVT (4) | No perks for 40 rounds |
| Agarthan Device | Wicked | Another type of zombie each round | Zombies are hurt only while you are indoors | 3 Mister Peeks parts in the Richtofen side quest |
| Music Box | Wicked | Only critical damage hurts. Traps, some weapons and bosses are excepted | Find each holdout zone and survive | Round 60: 5 sniper headshots from Tyr's Head |

## Kowakujo

| Relic | Tier | Effect | Trial | How to reach the trial (guides only) |
|---|---|---|---|---|
| Druid Stone | Grim | No bleed-out time; a self-revive works at once | Zombies are hurt only while you are overhealed | Reach round 20 without taking damage |
| Gramophone | Grim | Bullets do 25 % more, but each shot costs 2 | Only sniper rifles hurt | Repeat the drum song |
| Film Reel | Sinister | Only one packed gun | Only scorestreaks kill | Pack 10 different guns |
| Valkyrie Helmet | Sinister | Electric fields appear where you stay | Reloading makes you explode | 4 shards, the cat cafe, 50 souls |
| Dragon Egg | Wicked | Special and elite zombies of normal rounds are random | Survive Mister Peeks' 6 tiers of insanity | Solve the murder at the first try, Path of Sorrows, symbols |
| Mannequin Turret | Wicked | No armor at the start; the only armor is gold, from the wall | You don't heal; full health after each wave | Fail no assault wave until round 60 |

## Scripts, for a change that could touch a relic

Each relic has one small script that calls `zm_relics::register_relic_functions` and mostly sets a switch in `level.zm_mode_modifiers`. The work is done where that switch is read, a lot of it in `scripts/mp/zm/systems/zombie_mode_modifiers.gsc`.

| Relic | Name of the effect | Script | Where the switch is read, and the fine print |
|---|---|---|---|
| Teddy Bear | `hash_d8b0d1a0c6dd54d6` | `script_7b0873e51b7a8bca` | `var_12d1573e5e613c31`: round start, `script_54d715ffd004a854` |
| Dragon Wings | `disable_powerups` | `script_391811678753df48` | `var_a56fc07f056a7549`: `zm_powerups`, and the black room of Rex Infernus |
| Lawyer's Pen | `mimics_infiltrate` | `script_4e8c875b9590c75d` | `var_17778bfafdc97691`. The mimics have their own drop list, `zm_sat_items_relic_mimic_drops` |
| Focusing Stone | `no_self_revives` | `script_5f1512526321b2d5` | |
| Vril Sphere | `hash_c0b55876ba2d886f` | `script_535f9bfccadcae` | `var_89fa68db4cdb1044`: perks. The data calls this relic `wardens_key` |
| Samantha's Drawing | `weapon_change_carousel` | `script_499832b1626f7e28` | Quest weapons and Wonder Weapons stay; 5 % chance to get a Wonder Weapon |
| Bus | `enemy_health_regen` | `script_41d331d4baf152b5` | |
| Dragon | `no_ammo_cache` | `script_2ee644e31411546d` | |
| Blood Vials | `no_augments` | `script_2d6b9d936dc083fe` | `var_883a0291ac45b227` |
| Gong | `hash_f3e8a30323baa1f4` | `script_73f809f0cb6991a5` | |
| Seed | `no_mystery_box` | `script_59692ee3110197a7` | `var_7d3d84e96a1a43b5`: Fire Sale, Peeks' Favor, the box (`script_1fd3c1c0eb847e19`) |
| Matryoshka Doll | `hash_6358f8a3135ad6e6` | `script_1f76cef8733c7a3f` | Removes every second `salvage` item after it lies on the ground, wherever it came from |
| Spider Fang | `hash_36bc7ab5ef9c8d9f` | `script_748ef65dd8da00b6` | `var_3bacdb0dd3796c03`: perk price |
| Civil Protector Head | `hash_3385fa4802fa103e` | `script_4dca6e98baa4f997` | Quick Revive in first place is spared while you have others |
| Golden Spork | `hash_811ac96901a51875` | `script_419666d0bbaf62a4` | |
| Rocket | `hash_4f7c03ce0b91409f` | `script_5a1d92ee75c17fbb` | Removes `killstreak` items, except quest items and those a player drops |
| Summoning Key | `zombies_explode_on_death` | `script_5187c1aae546e962` | 80 damage and 10 % of armor, within 100 units |
| Mangler Helmet | `no_arsenal` | `script_3e835179db798192` | `var_e07d21157dd37afb`: `arsenal.gsc` |
| Power Switch | `hash_6338753196da732b` | `script_797f7c5b423dd83b` | Quest items stay |
| Wrestling Belt | `randomize_wallbuys` | `script_1da6a642c738a895` | |
| Stuffed Elephant | `delay_health_regen` | `script_642f917e6ea7a13` | |
| Dancing Arnie | `perk_machines_give_random_perks` | `script_684c24a110f8c6a5` | |
| Agarthan Device | `elemental_base_zombies` | `script_5beb99aceeba884b` | |
| Music Box | `only_critical_damage` | `script_370fca7b82b9afde` | |
| Gramophone | `extra_bullet_cost` | `script_2d10569578747f4c` | |
| Druid Stone | `hash_a0057b82df40c0ad` | `script_4cb9e2d1627cbe74` | `var_43c8defc5fca8698`: `laststand` |
| Film Reel | `hash_45b90ec96daab099` | `script_76a8553564402be8` | `var_63da2ef147f344a4`: Pack-a-Punch, and Multi Pack (Mule Kick) |
| Valkyrie Helmet | `electric_fields` | `script_677fc71a876b979b` | |
| Dragon Egg | `hash_5bb600c492d2656e` | `script_14bca0c2d3c4ea67` | |
| Mannequin Turret | `no_armor` | `script_4a80395729c41274` | `var_2dc492758425fa76`: armor wall (`script_2bebb4f5a2ed42a0`), `armor.gsc`, `zm_armor`, `zm_save`, Shields Up, Armor Gettin', Rogue Run |

Two more switches of the same kind that are not relics: `var_a551bdc7e905a4fd`, the forced 1911 and knife of Cursed, and `var_7f34cf570cef6d7f`, the classic points.
