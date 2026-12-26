# Kowakujo: quests

Scripts: `scripts/mp/zm/maps/zm_sat_hornet/`, all names start with `zm_sat_hornet_`. How sure each thing is: [README](README.md).

**Special here:** wards that zombies can take back, **Assault Rounds**, lava that flows and cools, ash and cherry blossom weather (`weather_ash`, `weather_sakura`), a kite (500 Essence).

## Pack-a-Punch

`pap_quest`

1. Recapture the wards of the Kitchens and the Training Area: stand at the banner.
2. Remove both glyphs at the Central Courtyard.
3. Kill the Oni in the War Room, he drops the **Shogun's Hanko**. Use it at the gold crest.
4. Kill zombies near the World Seed in the Shogun's Sanctum.

## Wonder Weapon: Nekomancer

`ww_quest`

1. Three parts: bell (Staging Area, Stables or Training Area), cat statue (Kitchens), doll (Workshop or Storage Rooms). Build the **Maneki-Neko**, a tactical. More of them cost salvage (script).
2. Break the cage loose at the Tenshu Entrance with **PhD Flopper**, throw it into lava.
3. Kill zombies in the doorways to show paw prints, follow them, throw the Maneki-Neko at the end, kill the Abomination.
4. Sneak to the sleeping cat, crouching. **Death Perception** shows the creaking boards (script). Failed: next round.
5. Cat onto the World Seed, hit the seed with **melee** between its waves, take the weapon.

The map raises its limit in the Mystery Box by 4 (script).

## Main quest

`mq_quest`, 20,000 lines: find out who killed the Shogun. Five sets of evidence go onto the shelves of the Meditation Room.

| Part | What you do | Needs |
|---|---|---|
| Lanterns | Shoot 11 lanterns quickly; a ghost appears in the War Room | **Nekomancer**, a copy from the box will do |
| Fox Mask | Grab it while gliding with the kite, then kill the masked zombies in order, three times | 500 Essence |
| 1 Suspect | Follow the mask: pipe, case, comb | - |
| 2 Accomplice | **Coin Purse from the Mystery Box** with the wooden tag, with a Maneki-Neko beside it. Then one of three side stories: merchant, gardener or noble | See below |
| 3 Poison | Monkshood Flower (ash, then a cherry blossom storm), Plum Pit, Pufferfish (Pestle, kills at the bowl) | **Brain Rot**; melee at the tree |
| 4 Place | Repair the Sake Cup, wait a round, defend it in three rooms. In the Tea Garden a Hellhound steals it | Rounds |
| 5 Motive | The Hanko, the statue in the Stables (explosive), the Crest Medallion: numbers from the clock, four banners | An Assault Round |
| Witness | Switch on a ghost rifleman trap, get 10-20 kills, ask him | Trap |
| Solve it | Set suspect, accomplice, poison, place, motive and hour. Wrong: an elite, and wait a round | - |
| Prepare | Three things for the shield that a thrown Maneki-Neko makes: gunpowder, flint, tinder (`ee_nya`, script) | - |

**The Coin Purse** (script): only from the marked box, only with a Maneki-Neko next to it, and **not while Wonderbar! is active**. The game puts it into that box's own "next result" (`var_1d277c93fff5ec4d`). *Ours:* the ultra guns look at that field and leave such a spin alone.

**Bosses:** first the **Onryo** in the Central Courtyard (shoot his masks), then **Nyxara** at the volcano (`boss_fight`): three phases, stand in charged talisman zones (`talisman`), carry banners. Max Ammo and Max Armor between phases (script).

- Who finished the main quest of Ashes of the Damned, Astra Malorum or Totenreich gets a **blessing** here, a power-up on a pedestal. The one of Astra Malorum fills all ammo and gives the fireballs of Fireball! for 45 s. The loot of the one of Ashes of the Damned is another one at relic tier II and III (script).
- Zombies drop another loot list when you have less than 1000 salvage (script).

**Reward:** operator skin for Takeo, calling card, 10,000 XP; another card for finishing before Directed Mode opens (guides).

## Assault Rounds

`assault_rounds`. The first comes at **round 10 or later** (script). Normal zombies pause, Max Ammo and Max Armor at the end. **Round Off and Time Out don't work then** (script). Other quests wait while one runs.

## Side quests

| Name | How | Reward | Script |
|---|---|---|---|
| **Takeo: The Reunion** | As **Takeo**, after the Pack-a-Punch: throw a **Psych Grenade** in the War Room (script), take the katana from the shadow. Then only melee until Takeshi is beaten. Your Hellping Hound is taken away (script) | Loot, Dark Ops card | `sq_quest` |
| **Mech (Rhino)** | Two arms and two legs from the rocks in the lava, build it near Wisp Tea, win its fight. One player | Buy the mech again and again for **1750 salvage** (script) | `ee_bat` |
| **Free Ray Gun** | A rock to ride comes from round 9, every third round (script). Four parts of jumping against the clock | Ray Gun | `ee_jump` |
| **Gacha machine** | Clean the ash away with **melee**. Then 500 Essence a try, not with a melee or Wonder Weapon in your hand (script) | One of four charms on your gun, which is built anew. Only the last one works: more salvage, food from kills like Toxic Growth's, a bonus in Assault Rounds, or the kite charm (what it does: not checked) | `ee_roll` |
| **Horse race** | Find the origami horse, everyone votes, run the course (script) | Trophy with loot by place, a favourite weapon among it (script) | `ee_neigh` |
| **Cat café** | Find the toys, bring the cats (script). It reacts to the Nekomancer in your hands | A perk or other loot, for each player (script) | `ee_cafe` |
| **Archery** | Hidden target in the rifleman trap, only the **Combat Bow** counts, four levels, three rounds apart (script) | The four traps get better (script) | `ee_pew` |
| **Quiet place** | Crouch or lie at the toy in the Central Courtyard for **15 seconds**, not in an Assault Round (script). A tribute to Tom Kane, by a guide's list | Zombies ignore you there until you shoot or leave (script) | `ee_kodomo` |
| **Rocks in the lava** | Shoot them as they float by (script) | Loot from the geode (script) | `ee_rocker` |
| **Song** | Headphones: Kitchens, Stables, Onsen Baths | "Evencry" | shared |

## Take care when you change...

- **Mystery Box:** the Coin Purse needs one certain box and one certain result. Forcing another result there blocks the main quest.
- **Wonderbar! or anything like it that stays on:** no Coin Purse.
- **Ash damage:** the ash hurts you every now and then for 2, from round 30 for 3 (script), and does so without a vest too.
- **The gun in the hand:** the Gacha machine builds it anew with ammo, Pack-a-Punch, ammo mod and rarity. *Ours:* Zombie Builds on pickup leave it alone.
- **"Who can't be hurt or seen":** the Takeo quest puts its function into a shared place about damage to players (`"zombie"` / `hash_ec597a712c9bb135`). The bosses of Totenreich and Rex Infernus use the same one.
- **Dogs:** Hellhounds die at the cat café, except the one of the main quest (script).
