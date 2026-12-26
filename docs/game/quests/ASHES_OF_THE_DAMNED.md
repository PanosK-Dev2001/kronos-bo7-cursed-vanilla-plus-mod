# Ashes of the Damned: quests

Scripts: `scripts/mp/zm/maps/zm_sat_firefly/`, all names start with `zm_sat_firefly_`. How sure each thing is: [README](README.md).

## Pack-a-Punch and Ol' Tessie

`pap_quest`, `script_pluto_upgrade`, `script_garage`

1. Free T.E.D.D.'s head and put it on Ol' Tessie, the truck. The head is freed with melee hits (script).
2. Turn on the power at the power switches. *Ours:* in Rogue Run all of it is on at the start.
3. Bring Tessie into the garage in Ashwood and mount the Pack-a-Punch on it.
4. Later upgrades in the same garage: **Abomination Carcass** (Freezer Key from a zombie at Reba's Diner, then the freezer) and the **DG-2 Turret** (main quest).

## Klaus

`europa_unlock_quest`

1. From round 8 an Uber Klaus breaks out near Janus Towers Plaza. He drops the Stabilizer Chip.
2. Put the chip into the panel at Klaus's cell in Ashwood.
3. Hit Klaus with **two Stun Grenades within 2.5 seconds** (script).

## Wonder Weapon: Necrofluid Gauntlet

`ww_quest`

1. Ping the broken panel in Zarya Cosmodrome for Klaus, stay in the scan circle for 1 minute (60 s, script), take the Aether Barrel.
2. Fill it at the power pumps, one after another. It empties while you carry it.
3. Offer it in the cellar of Vandorn Farm, set the three symbols seen from the jump pads, survive the lockdown.

- Until the quest is done, the script keeps this weapon out of the Mystery Box, then raises its limit by 4 (script). *Ours:* the box gives it from the start.
- **Anywhere But Here** has its own rule in the fight (script).
- The reward can't be picked up by a player who already holds a Gauntlet, and the quest waits for the pickup. So with one from the box, drop it first.

## Main quest

`script_mq`, 13,000 lines

| Step | What you do | Needs |
|---|---|---|
| 1. Seven ingredients | Foot in the Vandorn farmhouse, then burn it | Combat Axe, Molotov |
| | Jar of Spores into the dead horse, wait two rounds | Rounds |
| | Eyes of a Ravager killed by the Saw Trap | Trap kill |
| | Shell from the plants on the roads | Tessie |
| | Tentacle of a Zursa, from round 15 | Killed by Tessie's beam |
| | Blood | Not checked |
| | Powder: a wisp wakes the mirror in the Tailor Shop, shoot it | Wisp Tea or its GobbleGum, Gauntlet |
| 2. Yuri's lab | Read the cipher, touch three things in order, survive with little health | - |
| 3. Three keys | Nightbird, Bruin, Terrapin. Each one hinders the carrier. Bring them to the prism in Ashwood | Gauntlet |
| 4. DG-2 Turret | The prize of the prism, goes on Tessie | - |
| 5. Clock tower | Shoot it with the turret, then take its time with the Gauntlet: one purple shot | Turret, Gauntlet |
| 6. Four trials with that shot | Vandorn Farm: four objects and a lockdown | - |
| | Zarya Cosmodrome: a word as numbers, six monitors | - |
| | Exit 115, on lightning rounds: three special zombies to their roofs, 60 s | Melee hit on the cash register (script), Tessie, Klaus |
| | Blackwater Lake, last: film reels in order, then Klaus | Wisp, Klaus |
| 7. Boss | Speak to Klaus at the dock | - |

While you carry the first or second key you can't use the Mystery Box (script). A quest step drops a Max Ammo (script).

**Boss: Veytharion** (`boss_fight`). Drive Tessie through the energy and into him, then shoot the weak spot. Max Ammo and Max Armor in the arena, sometimes again for 45 s (script). More elites come with him from rounds 50, 100 and 115 (script).

**Reward:** operator skin for Dempsey, calling card, 10,000 XP (guides).

## Side quests

| Name | How | Reward | Script |
|---|---|---|---|
| **Bear** | With **Death Perception** follow five footprints in Orda Graveyard, kill the bear with melee only | Chest: purple weapon or better, equipment. **Double Essence for melee kills** for the rest of the match (script) | `bear_attack_quest` |
| **Soda machine** | Three ingredients, mix them in Reba's Diner. Wrong mix: damage | One free perk of Jugger-Nog, Quick Revive, Speed Cola or Stamin-Up, once per match | `slorpy_quest` |
| **Dancing Twins** | Use the TV upstairs in the farmhouse, then follow the ghosts | Free Wisp Tea | `script_two_sister_ee_cs` and unnamed |
| **Plants** | Spray one with a brown can, guard it. Every round again. Toxic Growth makes it faster and better | Two random things; with Toxic Growth also tools, crystals or a perk | `script_plant_growing_ee_cs` and unnamed |
| **Jump pads** | Use all pads for a full loop, survive about four rounds, read the blinking code at Janus, fly it | By round: from about 18 a Ray Gun Mark II. Three Bonus Points (script; a Nuke in one other mode) | `script_jumppad_ee` |
| **Axe throwing** | Throw at the targets. The game gives you a Combat Axe and gives your lethal back (script) | Two reward tiers, silver and gold trophy (script). Can be played again some rounds later | `script_bullseye_ee` |
| **Chompy's monkeys** | Feed the bin 10 Monkey Bombs in all (script) | Ray Gun and more (script) | `loot_devouring_ee` |
| **Lucidity** | As **Dempsey**: dog tag in the hidden passage at the Crashed Rocket, survive. One try per match | Legendary rifle, calling card | `script_dmps_ee` |
| **ARC-XD race** | Remote next to the briefcase in the lost cabins, everyone votes | Loot by place, one of your own favourite weapons among it (script), calling card | `arcxd_racing_quest` |
| **Song** | Headphones: Janus server room, Ashwood upper floor, truck at Exit 115 | "Turn to Ashes" | shared |

## Take care when you change...

- **Melee or Essence:** the bear puts its function into the one shared place for "change the points" (`"zombie"` / `hash_f2c6034e2393f380`). *Ours:* the Essence for melee kills calls it too. Keep it so.
- **Taking or giving weapons:** the bear quest notes all your guns with ammo, Pack-a-Punch level and ammo mod, takes them, and gives them back. The melee place is noted apart. Swapping weapons during the fight would mix this up.
- **Lethals and tacticals:** Combat Axe, Molotov, Stun Grenade and Monkey Bomb are all needed here. See the list in the [README](README.md).
- **Traps:** a Saw Trap kill gives the eyes, so traps must keep their own kill.
- **Rounds:** the spores, Klaus (8), the Zursa (15) and the lightning (every second round) all count rounds.
- **Perks:** Wisp Tea and Death Perception must stay for sale.
