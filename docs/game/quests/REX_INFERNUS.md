# Rex Infernus: quests

Scripts: `scripts/mp/zm/maps/zm_sat_scarab/`, all names start with `zm_sat_scarab_`. How sure each thing is: [README](README.md).

**Special here:** you begin in **Her House**, a closed start area. The way out is the phone, from **round 3** (script). The **Void Claw** (green grapple) is a tactical from the pedestals around the Nexus Forge, for a limited time. Exfil rounds are 11, 16, 21 and so on.

**The grapple and the flames sit in equipment places.** While you carry a flame you can't buy at the wall or the box, and loot is blocked (script).

## Pack-a-Punch ("Sacred Punch")

`pap_quest`, `phone`, `usurped_power`

1. Answer the phone, take the portal to the Nexus Forge.
2. Place the World Seed. Two Dread Skulls fly off: kill each, take its Usurped Flame.
3. Light both braziers, turn both cranks.

**Purple flame** ("Astral Flame"), needed again and again: pull a floating purple orb into the machine's rings with the Void Claw, turn the crank, take the flame from the brazier.

## Wonder Weapon: Warden's Blight

`ww_quest`

1. Fracture of Nyxara behind a wall in Dravakar's temple (explosive or PhD Flopper), into the wall of Nyxara's temple.
2. Purple flame at the eye, lead the beam over the crystals with the grapple.
3. Defend the vine; it drinks your health. From round 8 its fruit takes **one** player to the Hidden Forest: three parts, three minutes.
4. Read the text in Dravakar's temple, turn the pillars with the levers. [Game8](https://game8.co/games/Call-of-Duty-Black-Ops-7/archives/616418) has the four answers.
5. Grapple up to the anvil and build it.

## Main quest

`mq`

1. **Back to Her House:** shoot the ball out of the wall, remember four symbols over four rounds, shoot them in order in an **exfil round**, then vote for the exfil. The match goes on.
2. A charged shot of the **Pack-a-Punched Warden's Blight** (script) upstairs gives the **Eye of the Forge**. It turns the Void Claw into the red **Void Talon** (`equip_grappling_hook_upgraded`).
3. **Rebuild the Nexus** with the Talon and its generators.
4. **Cleanse four temples.** For each: a corrupted item, a zombie sent through the fire to its titan, a plate with a riddle, a charged shot at the reflector, ghosts, then a flame at the statue in the rain.

| Temple | Item | Riddle on its tile |
|---|---|---|
| Dravakar | Blacksmith's Hammer: kills at the shields with **Shatter Blast** | A Frag kills a zombie there |
| Caltheris | Thread in one of the floating orbs | Stand on it for 15-20 s; decoys or **Aether Shroud** help |
| Nyxara | Ancient Scroll: **Shadow Rift** kills in the Hidden Forest | Lie on it from one round into the next |
| Veytharion | Woven Sash, at the rock behind the map | Jump 30 times |

5. Go down to the Warden.

**Boss: The Warden** (`boss_fight`, `boss_fight_oubliette`). Kill the Dread Skulls, shoot the stinger; he gets up a second time. **Your first death sends you to a cell**: win there for a good effect, lose for a bad one. Max Ammo and Max Armor (script). The loot depends on Directed, the relic tier and round 100 (script).

**Reward:** a skin for the Wonder Weapon, calling card, 10,000 XP (guides).

## The four masks

`ee_masks`. One at a time, each has a pedestal to change it.

| Mask | How | What it does |
|---|---|---|
| **Skull** (goat) | **Melee** the painting in Her House, late. The script counts from round 3, one step for every two rounds, and gives the mask at step 4: so **round 11**, if you stay until then. Below round 5 nothing (script, `hose_ee`) | Stand still: a ring that hurts zombies. It also repairs armor (script) |
| **Twins** | Music box in the Hidden Forest, next round the toy box: collecting, hide and seek, jump rope. Then all three harder (script `script_328fdabe75ddb9bb`). 500 Essence each, 1000 for the harder ones (script) | Lightning on groups of zombies, like Dead Wire |
| **Astronaut** | Pull the parts of Mister Peeks with the Void Claw, then his grapple race in under 60 s, twice (`ee_grp_challenge`) | Void Claw twice as long, no fall damage |
| **Warden's Hat** | Ride a Web Mother with the grapple for more than 75 kills, then feed her to the Pack-a-Punch | No slowing by webs |

*Ours:* the ring adds armor up to the vest's highest. With no vest that is nothing, as with Frenzied Guard.

The masks, the corrupted guns, the dance off and the Gauntlet of the anvil all hang on one switch of the game, `enable_scarab_sq` (`hash_1339f37dad46cdfd` in the scripts). Kronos turns it on for this map in standard and Cursed (read in its start file `zm_local_start_post.lua`).

## Other side quests

| Name | How | Reward | Script |
|---|---|---|---|
| **Weapons from beyond** | After 3 Pack-a-Punch buys (4 or 5 in co-op), while it **rains**, throw a **purple flame** at one of two wall weapons, beat the HVT in 90 s (script) | A corrupted gun, two kinds: `sat_sh_terrier_mp` and `sat_dm_tasman_mp`. Pack-a-Punch steadies it. One at a time (script) | `quest_fork_ee` |
| **Dravakar's Anvil** | After the Wonder Weapon quest: offer a gun of all eight classes, one per round (script). No Wonder Weapons, melee weapons, scorestreaks or the two corrupted guns | Tools and crystals by the gun; at the end the **Necrofluid Gauntlet** (script) | `ee_anvil` |
| **Dance off** | Dig up the golden cassette, put it into the Widow's Wine machine, vote, press the buttons | Perks, tools, loot | `script_quest_ee_dance_off` |
| **Black room** | A portal shows up before a special round. Only the eight story operators, once per player (script) | Loot by round, up to 10, 20, 30 and later (script) | `black_room` |
| **Digging mounds and cocoons** | Dig, burn or pull them open. Usually loot, sometimes zombies or a fright (script) | Loot, a document | `ee_jumpscare` |
| **Piano** | In Her House: A-F-G-E-F-E-C-E-D | 300 Essence, a document | `script_6eb51ae8a6600d71` |
| **Song** | Headphones (places: not checked) | A song | `ee_song`, shared |

## Boss rush

`br`, part of the [Super Easter Egg](README.md). **It turns down strong weapons** (script, one function per boss, the numbers are the ones of the function we read):

- Damage is changed by gun: by name, less for ultra rarity (0.8) and for the highest Pack-a-Punch level (0.6), and by headshot and weak spot.
- One hit does at most 6000, or 7500 on a weak spot. Snipers and Wonder Weapons are free of the first limit.
- *Ours:* the ultra guns from the box do about 2.5 times legendary damage. Here these limits hold them down (read only; those guns are not in the box on this map).

## Take care when you change...

- **The start:** nothing may assume that the whole map or a Pack-a-Punch can be reached before round 3. *Ours:* the Wunderfizz and the box start behind that door too.
- **Tactical place:** Void Claw, Void Talon and the flames go through the equipment functions. Taking, giving or refilling tacticals can break a step.
- **Weapon classes by name:** the anvil finds the class in the weapon's name (`_ar_`, `_sm_`, `_la_`...). BO6 guns carry the same parts. A weapon without one gives no progress.
- **Taking weapons away:** the anvil notes your gun with ammo, rarity, Pack-a-Punch level and ammo mod. You can take it back; once the anvil has used it up, it is gone, and the next one comes after the round (script).
- **Rain and rounds:** symbols, rain, tile riddles and the exfil all count rounds.
- **Exfil:** a vote here can be part of the quest.
