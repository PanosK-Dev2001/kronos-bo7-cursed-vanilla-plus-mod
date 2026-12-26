# What touches what

**Start here before you change a game mechanic.** Find the thing you are about to change, and read who else uses it. Each name is explained in its own file:
[perks](PERKS.md), [ammo mods](AMMO_MODS.md), [field upgrades](FIELD_UPGRADES.md), [GobbleGums](GOBBLEGUMS.md), [relics](RELICS.md). "Ours" is what our own mod does there.

This list covers perks, augments, GobbleGums, relics and quests. Lines with **Quests** name the map; the steps are in [quests/](quests/README.md), one file per map. The quests come from guides and a first reading of the scripts, so still search the map scripts for the function you change, as `CLAUDE.md` says.
Left out: augments that only make their own ammo mod or field upgrade longer, larger, stronger or ready sooner. They stand in the tables of their file.

[Armor](#armor-vests-and-plates) · [Ammo](#ammo) · [Damage to zombies](#damage-to-zombies) · [Critical hits](#critical-hits) · [Melee](#melee) · [Explosions](#explosions) · [Ammo mods and elements](#ammo-mods-and-elements) ·
[Your health](#your-health-and-damage-to-you) · [Down and revive](#down-revive-and-self-revive) · [Losing perks](#losing-and-keeping-perks) · [Perk machines](#perk-machines-and-prices) · [Kills](#a-zombie-dies) · [Salvage](#salvage) ·
[Equipment](#lethals-and-tacticals) · [Scorestreaks](#scorestreaks) · [Essence](#essence-and-prices) · [Picking up](#picking-things-up) · [Power-ups](#power-ups) · [Mystery Box](#mystery-box) · [Guns](#guns-pack-a-punch-and-rarity) ·
[Field upgrades](#charging-the-field-upgrade) · [Rounds](#rounds-and-zombies-appearing) · [Moving](#moving) · [Reloading](#reloading-and-switching-guns) · [Stunned or lured](#zombies-stunned-slowed-or-lured) · [Elite zombies](#elite-zombies) · [Helpers](#friendly-helpers) · [Seeing things](#seeing-things) · [One place only](#places-that-hold-only-one-function)

## Armor, vests and plates

| What | Who |
|---|---|
| Gives or repairs armor | Armor Gettin', Shields Up, Reign Drops (Max Armor); Frenzied Guard with Phalanx, Rally, Repair Boost; Blast Repair (Shatter Blast) |
| Makes armor better | Durable Plates, Hardened Plates, Turtle Shell (Jugger-Nog); Dual Layer (Frenzied Guard); Plate Hunter (Mule Kick) |
| Looks at armor or a breaking plate | Iron Core, Reactive Armor (Jugger-Nog); Armor-matic (Vulture Aid) |
| Plates go in faster | Speed Cola |
| Takes armor away | Mannequin Turret (none but gold), trial of the Mangler Helmet |
| Gold armor for sale | From relic Tier I; Mannequin Turret |

**With no vest**, as at our start (vest level, armor and highest armor all 0):

- `armor::setarmorhealth` never goes above the vest's highest armor. So Frenzied Guard and Blast Repair give **nothing** until you have a vest (read in the scripts).
- **Iron Core** asks only whether armor is 0. So Jugger-Nog with Iron Core gives its 100 extra health at once while you have no vest (read in the scripts, not seen in-game).
- Armor points in the scripts: level 1 = 125, level 2 = 300, level 3 = 669.

**Quests:** Max Armor in most boss fights; the Skull mask of Rex Infernus repairs armor (nothing without a vest).

*Ours:* no vest at the start, level 1, 2, 3 at the wall, prices.

## Ammo

| What | Who |
|---|---|
| Fills or saves ammo | Phantom Reload, Prestidigitation (Speed Cola); Dead Again (Deadshot); Double Play (Double Tap); Mugging (Melee Macchiato); Ammo Theorem (Shadow Rift); Instant Reload (Aether Shroud); Frenzy Fire (Frenzied Guard); Stock Option, Free Fire, Cache Back |
| Carry more | Pack Mule (Mule Kick) |
| Ammo packs | Vulture Aid; Parting Gift (more for Wonder Weapons) |
| Price of ammo | V.I.B. Discount (Mister Peeks): half price, at the crate and at the wall |
| Less ammo | Dragon (no crates), Gramophone (2 bullets a shot), trials of Samantha's Drawing and Teddy Bear |

**Quests:** Max Ammo in most boss fights and in steps of Ashes of the Damned and Paradox Junction.

*Ours:* ammo crate prices.

## Damage to zombies

Almost all of it is worked out in `script_6ed201c5af7d130e`.

| What | Who |
|---|---|
| More damage from guns | Double Tap (most of its augments), Dead Point (Deadshot), Retaliation (Jugger-Nog), Inner Strength (Healing Aura) |
| More damage to armored zombies | Dead Break (Deadshot), Blast Through (Shatter Blast) |
| More damage to slowed or frozen ones | Cryo Freeze, Freezer Burn, Frostbite |
| Kills at once | Double Jeopardy, Death Stare, Flash Freeze, Insta-Kill |
| Less damage | Blood Vials trial (guns half) |
| Only one way counts (trials) | Dragon: explosives. Gong: electric. Rocket: what they are weak to. Gramophone: sniper rifles. Dancing Arnie: melee. Golden Spork: hip fire. Power Switch: traps. Film Reel: scorestreaks. Bus: turned zombies. Matryoshka Doll: while a field upgrade runs. Druid Stone: while you are overhealed. Agarthan Device: while you are indoors |

**Quests:** Paradox Junction counts only kills with the Blundergat for its tree, music box and cymbals. The boss rush of Rex Infernus turns down strong and ultra guns.

*Ours:* the ultra box guns do 2.5 times legendary damage.

## Critical hits

Deadshot (Dead Again, Dead First, Dead Head) · Critical Eye (Death Perception) · Carrion Luggage (Vulture Aid: salvage) · Double Standard (Double Tap: only shots that are **not** critical) · Music Box (nothing else hurts).
In Cursed a critical kill gives 100 Essence.

**Quests:** one helmet on Totenreich drops only from a critical kill.

*Ours:* 20 more Essence for a critical melee kill.

## Melee

| What | Who |
|---|---|
| Changes the melee attack | Melee Macchiato and all its augments; Widow's Bite (Widow's Wine); Fists of Frenzy (Frenzied Guard) |
| **Uses your own melee weapon** | Mocha Maul (Melee Macchiato), Void Sheath (Aether Shroud) |
| Essence for melee kills | Barista Brawl: 10 more |
| Starts from a melee hit on you | Widow's Wine, Retribution (Frenzied Guard), Imperil Peach (Elemental Pop) |
| Only melee hurts | Trial of Dancing Arnie |

**Quests:** needed on Ashes of the Damned (bear, T.E.D.D.'s head, cash register), Astra Malorum (clocks, one record), Paradox Junction (ball game), Totenreich (Richtofen's barrel), Kowakujo (World Seed, tree, Gacha machine, Takeo's fights), Rex Infernus (painting). The **Jotunn Star** of Totenreich takes the melee place.

*Ours:* your own melee weapon at the start, Essence for critical melee kills, the other gun after packing in Mister Peeks Mayhem. The bear quest of Ashes of the Damned doubles melee Essence.

## Explosions

PhD Flopper · Explosive Flourish · Shatter Blast · Fire Works · Explosive (Brain Rot) · Firebomb (Napalm Burst) · Explosive Rain (Shadow Rift) · Energy Mine · Retribution · Shockwave (Tesla Storm) · Pollination (Toxic Growth).
Explosions that hurt **you**: Summoning Key, trial of the Valkyrie Helmet, trial of Dragon Wings.

**Quests:** an explosive opens something on Astra Malorum (asteroid), Paradox Junction (wall), Kowakujo (statue) and Rex Infernus (wall).

## Ammo mods and elements

| What | Who |
|---|---|
| Sets off an ammo mod without the gun's own | Elemental Pop, Pineapple Blast, Imperil Peach; Arcane Fury (Mister Peeks) |
| Shorter waits | The Haste augments, Liquid Nitrogen, Short Fuse, Chill Berry, Refresh Mint; Modified Chaos |
| What a zombie is weak to | Rainbow Pop, Vulnera Bean, Refresh Mint (Elemental Pop); Death Stare (Death Perception); Elemental Exposure; trial of the Rocket |
| Turned zombies | Brain Rot, Turncoat, Cordyception (Toxic Growth); trial of the Bus |

**Quests:** Cryo Freeze on Astra Malorum; Brain Rot on Paradox Junction and Kowakujo; Dead Wire, Napalm Burst and Shadow Rift on Totenreich; Shatter Blast and Shadow Rift on Rex Infernus. They read the gun in your hand. [The list](quests/README.md#quests-need-a-perk-ammo-mod-or-field-upgrade)

## Your health and damage to you

| What | Who |
|---|---|
| Highest health | Jugger-Nog, Probiotic, Iron Core; trial of the Mangler Helmet (50 less) |
| **Above full health** | Cornucopia (Healing Aura), Booster Shot (Light Mend), Plant Food (Toxic Growth), Widow's Bite. The trial of the Druid Stone needs it |
| Healing | Quick Revive, Adrenaline Rush, Karmic Return; Vampiric Extraction; Mask of Benevolence; Light Mend; Healing Aura; Peek Health |
| Slower or no healing | Stuffed Elephant; trial of the Mannequin Turret |
| Less damage | Shake It Off, Turtle Shell, Sixth Sense, Hard Target, Protection, Blast Shield, Stone Cold Stronghold, Shields Up |
| More damage | Golden Spork (double) |
| Cannot die | Dying Wish |

**Quests:** ash on Kowakujo and radiation on Paradox Junction hurt you, and carrying a key on Ashes of the Damned stops healing.

## Down, revive and self-revive

Quick Revive and all its majors · Mask of Salvation (Wisp Tea) · Healing Aura, Necromancer, Persistence · Dark Pact (Dark Flare) · Aftertaste, Near Death Experience, Nowhere But There, Phoenix Up.
Self-revive kits: Emergency Medical Kit (crafting), Focusing Stone (none), Druid Stone (work at once).
Going down costs 5 % of your Essence in Cursed, and reviving gives 5 %.

**Quests:** in the boss fight of Rex Infernus your first death sends you to a cell. Fishing on Totenreich gives Self-Revives.

## Losing and keeping perks

| What | Who |
|---|---|
| Keeps perks after a revive | EMT, Equivalent Exchange (Quick Revive); Persistence (Healing Aura); Aftertaste, Near Death Experience, Phoenix Up |
| Loses perks | Civil Protector Head (one per 100 kills), Vril Sphere (4 at most), Dying Wish (uses up Quick Revive), trial of Spider Fang |

In a script: `zombie_perks::register_lost_perk_override( function )` adds to a list, so several can live side by side. Reason `last_stand_bgb` means "kept by a GobbleGum".

**Quests:** Richtofen's quest on Totenreich puts your perks away and brings them back.

## Perk machines and prices

2500 + 500 per perk owned · Kick Back (1000 less) · Spider Fang (never cheaper) · Dancing Arnie (random perk) · trial of the Vril Sphere (nothing for sale) · Soda Fountain (a second perk) ·
perks without a machine: Perkaholic, On The House, Reign Drops, Der Wunderfizz.

**Quests:** packed away in the boss fight of Paradox Junction, frozen by the blizzard on Totenreich. The Widow's Wine machine of Rex Infernus starts the dance off. Wisp Tea, Death Perception and PhD Flopper are needed on several maps.

*Ours:* Der Wunderfizz from round 25 however many perks were bought; no perk machines in Rogue Run.

## A zombie dies

Many things wait for the same callback, `on_ai_killed` or `on_zombie_ai_killed`. Ours ran before the game's own in our logs, so a script of ours must not take away what a later one needs.

- **Perks:** Quick Revive, Stamin-Up, Vulture Aid, Deadshot, Double Tap, Death Perception, Elemental Pop, Melee Macchiato, Wisp Tea, Widow's Wine
- **Ammo mods:** Brain Rot, Cryo Freeze, Dead Wire, Fire Works, Napalm Burst
- **Field upgrades:** Aether Shroud, Frenzied Guard, Frost Blast, Tesla Storm, Toxic Growth, Wild Fire
- **GobbleGums:** Holiday Cheer, Jacked Lanterns, Quacknarok (and Indiegestion, Newtonian Negation, Rainburps on the dead body)
- **Relics:** Lawyer's Pen, Summoning Key, Civil Protector Head

**Quests:** many steps feed on kills in one place or with one gun. Quest zombies often have `no_powerups`, and boss zombies their own loot.

*Ours:* kill Essence.

## Salvage

| What | Who |
|---|---|
| More salvage | Vulture Aid, Carrion Luggage (critical kills), Dead Drop (second roll of the loot list), three suppressors ("What zombies drop" in [NOTES.md](../NOTES.md), comes with the zombie drops rework) |
| Less salvage | Matryoshka Doll: every second pile disappears, wherever it came from |
| Salvage at the start | Relic Tier III: 500 |

**Quests:** zombies in the boss fights of Ashes of the Damned and Kowakujo use another loot list when you have less than 1000. Ice on Totenreich drops some. Kowakujo sells the mech (1750) and the Maneki-Neko for it.

*Ours:* the zombie drops rework (its own branch on 2026-12-26) turns half of the equipment into salvage. By the scripts the Matryoshka Doll halves that too, as it should.

## Lethals and tacticals

| What | Who |
|---|---|
| Zombies drop them | The normal loot lists; Dead Drop (second roll); **Picky Eater** (Vulture Aid), which drops what you carry with code of its own |
| Keeps or refills them | Free Throw (Mule Kick), REquipment |
| Carry or craft more | Fully Equipped, BOGO (Mule Kick) |
| Faster, or while running | Fast Pitcher (Speed Cola), Quarterback (Stamin-Up) |
| Extra effects | Pineapple Blast, Sticky Grenade, Hot Foot |
| Random each round | Power Switch |
| Needed for relic trials | Combat Axe, C4 and others (guides) |

**Quests:** steps on every map need one: Combat Axe, Molotov, Stun Grenade, Shock Charge, Psych Grenade, 10 Monkey Bombs... The workbench sells all of them. **[The list](quests/README.md#quests-need-equipment-the-list).** On Rex Infernus the grapple is a tactical.

*Ours:* own lethal and tactical at the start of Mister Peeks Mayhem, the Smoke Grenade everywhere, the zombie drops rework.

## Scorestreaks

Support Group (gives four, saves your own) · Rocket (removes scorestreak items) · trial of the Film Reel (only they kill) · trial of the Golden Spork (Mangler Cannon, guides) · T.E.D.D. tasks with Mangler Cannon or ARC-XD kills.

**Quests:** the ARC-XD, Glocke Drop and Wunderbarrage are quest items on Totenreich, the ARC-XD on Paradox Junction, the Combat Bow and the mech on Kowakujo.

*Ours:* the scorestreak box at the lightning, the zombie drops rework.

## Essence and prices

| What | Who |
|---|---|
| More Essence | Barista Brawl, Extra Serving, Extra Change, Vulture Aid; Gift Card (30,000), Tactical Diffusion (2000 for everyone), Profit Sharing, Who's Keeping Score?; relic Tier I (5000 at the start) |
| Less Essence | Going down (5 %), trial of the Focusing Stone (all), trial of the Teddy Bear (100 a shot) |
| Lower prices | Kick Back, V.I.B. Discount, Wall To Wall Clearance (10 Essence), Immolation Liquidation |
| Higher prices | Spider Fang |

`points::zm_modify_points` is where all of it passes. What the kills give: "Kill Essence" in [NOTES.md](../NOTES.md).

**Quests:** the bear of Ashes of the Damned doubles the Essence of melee kills. Prices of 500 on Kowakujo (kite, Gacha machine) and Rex Infernus (Twins), 6000 for the second gnome helmet on Totenreich.

*Ours:* ammo crate and armor prices, Essence for critical melee kills.

## Picking things up

Condor's Reach (Vulture Aid, only items on its list) · Fetcher (Wisp Tea) · Hidden Gems (outline) · Treasure Hunter (more items) · Temporal Gift (starts with the power-up you pick up).

**Quests:** you can't buy or pick up weapons while you carry a key on Ashes of the Damned or a flame on Rex Infernus.

*Ours:* guns from the ground get your Zombie Build.

## Power-ups

| What | Who |
|---|---|
| Starts or drops one | Kill Joy, Who's Keeping Score?, Cache Back, On The House, Power Keg, Immolation Liquidation, Reign Drops |
| More of them | Power Vacuum |
| Changes one | Temporal Gift (30 s longer), Tactical Diffusion (Nuke) |
| Fetches one | Fetcher (Wisp Tea), not the Nuke |
| None, or harmful | Dragon Wings and its trial; Samantha's Drawing trial (no Max Ammo) |
| **Needed** | Gong: only Full Power charges the field upgrade. Seed: the box opens only in a Fire Sale |

**Quests:** hidden ones to shoot on the maps; golf on Paradox Junction, Tyr's head and fishing on Totenreich. They come as forced drops, not from a zombie.

*Ours:* those six GobbleGums drop their power-up in front of you.

## Mystery Box

Crate Power (packed) · Wonderbar! (Wonder Weapon) · Respin Cycle (spins again) · Speedy Roulette (Speed Cola: faster) · Peeks' Favor (Mister Peeks) · Fire Sale · Seed (no box).

They hang themselves on with `magicbox::function_1b154b89e87377fa` (which weapon list), `magicbox::function_cdf03392d756db87` (which rarity) and `magicbox::register_upgrade_weapon` (packed).

**Quests:** Kowakujo's Coin Purse comes only from one box, never while Wonderbar! is active. Astra Malorum's Wonder Weapon quest does not count a copy from the box. Most maps raise the limit of their Wonder Weapon when its quest is done. Bosses hide the box on Ashes of the Damned and Paradox Junction.

*Ours:* the map's own Wonder Weapon, one ultra gun on each of the first three maps, the Smoke Grenade.

## Guns, Pack-a-Punch and rarity

| What | Who |
|---|---|
| Packs a gun without the machine | Fully Packed, Crate Power, Wall Power, Multi Pack (Mule Kick) |
| Changes rarity | Hidden Power; relic Tier II and III (starting weapons) |
| Takes or swaps guns | Samantha's Drawing (each round), trial of the Wrestling Belt, trial of the Seed, Film Reel (one packed gun) |
| Third gun | Mule Kick, Ol' Reliable |
| Guns on the wall | Wall To Wall Clearance, Wall Power, Wrestling Belt |
| Arsenal | Mangler Helmet (none) |

**Quests:** **take your guns and give them back:** bear (Ashes of the Damned), Richtofen (Totenreich), Gacha machine (Kowakujo), anvil (Rex Infernus, uses them up). **Need a packed gun:** Astra Malorum. **Count Pack-a-Punch buys:** corrupted guns of Rex Infernus.

*Ours:* own pistol at the start, Zombie Builds, ultra box guns, Pack-a-Punch fixes in Mister Peeks Mayhem. Test guns at both kinds of machine ([NOTES.md](../NOTES.md)).

## Charging the field upgrade

Supercharged (Speed Cola) · Fetid Upgr-Aid (Vulture Aid) · Recycle (Energy Mine) · Arsenal Accelerator, Power Keg, Reign Drops · Gong (only Full Power).

**Quests:** one record on Astra Malorum wants kills with it. Kowakujo's archery and Richtofen's quest swap it and put it back.

## Rounds and zombies appearing

| What | Who |
|---|---|
| Stops or holds a round | Time Out, Round Off, Zombie Sitter (Wisp Tea: keeps the last zombie), Idle Eyes; turned zombies stay alive |
| Shorter pause between rounds | Teddy Bear |
| Other zombies | Agarthan Device, Dragon Egg, Lawyer's Pen, trial of the Civil Protector Head (all sprint), Mister Peeks events (from Tier I) |
| Ends the match | Exit Strategy |
| Trials | Bring their own waves; on Kowakujo the assault rounds wait |

**Quests:** lockdowns and bosses pause the rounds with `zm_round_spawning::pause_round_spawning`, Kowakujo has **Assault Rounds** from round 10. Many steps wait a round or start at one: see each map.

## Moving

| What | Who |
|---|---|
| Faster | Stamin-Up, Dasher, Stalker, Footwork, Hot Foot; Ammo Surge (Speed Cola); Dead Heat (Deadshot); Stick 'n Move (Melee Macchiato); Swift Recovery (Quick Revive); Tribologist (PhD Flopper); Impulse (Aether Shroud); Overclocked (Tesla Storm); Heat Surge and Wild Fire itself |
| Shooting or throwing while running | Guns Up, Quarterback (Stamin-Up) |
| Falls and ground damage | Free Faller, Firewalker (Stamin-Up); Environmentalist (PhD Flopper) |
| Explosions from diving, falling, sliding, wall jumps, sprinting | Double Whammy, Dr Ram, Gravity MD, PhD Slider, EOD Technician, Stuntman (PhD Flopper) |
| Teleports the player | Anywhere But Here, Nowhere But There, Burst Dash; a Hellping Hound follows its player |

**Quests:** jumps against the clock on Astra Malorum, Totenreich and Kowakujo; the grapple on Rex Infernus.

## Reloading and switching guns

Speed Cola, Classic Formula, Quick Swap · Electric Cherry (Elemental Pop) and Explosive Flourish: a reload hurts zombies · trial of the Valkyrie Helmet: a reload hurts **you** · Double Dealer (Double Tap: counts the bullets of the magazine).

## Zombies stunned, slowed or lured

| What | Who |
|---|---|
| Stunned, frozen or knocked down | Dead Wire (Aftershock, Ball Lightning, Chain Lightning, Lightning Strike), Frozen Stiff, Topple Danger, Blast Wave; Reactive Armor; Tangled Web, Web Spinner (Widow's Wine); Ice Slick, Stoic Presence, Haywire, Backdraft (Wild Fire) |
| Slowed | Cryo Freeze, Ice Cloud, Deep Chill, Heavy Gloom, Urticant, Ankle Shredder |
| Lured | Pheromone (Brain Rot), Afterimage (Aether Shroud), Siren (Energy Mine), Dance Party, Social Butterfly (Mister Peeks), Mask of Distraction (Wisp Tea), Frenzied Guard |
| Don't see you | Aether Shroud, Group Shroud; Smell of Death (Vulture Aid); Idle Eyes |

**Quests:** two Stun Grenades wake Klaus on Ashes of the Damned; the clocks of Astra Malorum slow all zombies; the toy of Kowakujo hides you from them.

## Elite zombies

**Big Game** lets an ammo mod work on them, each mod has its own. Also: Apex Hunter (Mister Peeks), Big Bang (Fire Works), Dusk Flame (Dark Flare), Adrenaline Rush, Extra Serving, Treasure Hunter, Refresh Mint. Time Out leaves them alive.

**Quests:** O.S.C.A.R. must be alive on Astra Malorum; a Zursa, Oni, Abomination or Ravager carries a quest item on several maps.

## Friendly helpers

Wisps (Wisp Tea) · Hatchling (Widow's Wine) · Hellping Hound · Mister Peeks · turned zombies. A script that goes through "all zombies" can meet them.

**Quests:** Klaus (Ashes of the Damned), Bongo the Ravager (Astra Malorum).

## Seeing things

Death Perception, Further Insight, Hidden Gems, Bird's Eye View (minimap), Sixth Sense. *Ours:* HUD changes.

## Places that hold only one function

The game keeps one function in each of these. Writing ours there without calling the old one switches the other off: save the old one and call it.

| Place | Who is there |
|---|---|
| `level.powerup_timeout_override` | Temporal Gift |
| `level.var_c7164a558fe3d921` | Wonderbar! |
| `level.var_49f88fccd9b10cde` | Tactical Diffusion |
| `player.var_a48163c16d11e1b1` | Shields Up (half damage to armor) |
| Shared function `"zombie"` / `hash_67dba6baa6a33fb7` | Modified Chaos (waits of ammo mods) |
| Shared function `"zombie"` / `hash_f2c6034e2393f380` | The bear quest of Ashes of the Damned; our melee Essence |
| Shared function `"zombie"` / `hash_ec597a712c9bb135` (damage to players) | Takeo's quest on Kowakujo; the bosses of Totenreich and Rex Infernus |
| `level.var_597f31ee570896c0` | A zombie's loot falls |
