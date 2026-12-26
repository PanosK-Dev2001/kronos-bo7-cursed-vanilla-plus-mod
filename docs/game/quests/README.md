# Quests: what all maps share

One file per map: main quest, Pack-a-Punch, Wonder Weapon, boss, side quests, and what a change of ours could break there.

| Map | Main quest ends with | Wonder Weapon |
|---|---|---|
| [Ashes of the Damned](ASHES_OF_THE_DAMNED.md) | Veytharion | Necrofluid Gauntlet |
| [Astra Malorum](ASTRA_MALORUM.md) | Caltheris | LGM-1 |
| [Paradox Junction](PARADOX_JUNCTION.md) | The Dark Heart | Blundergat, then Sundergat |
| [Totenreich](TOTENREICH.md) | Dravakar | Jotunn Star (takes the melee place) |
| [Kowakujo](KOWAKUJO.md) | The Onryo, then Nyxara | Nekomancer |
| [Rex Infernus](REX_INFERNUS.md) | The Warden | Warden's Blight |

## How sure is it

- **The steps come from written guides** and were not played by us. Guides differ in small things, and the game gets changed.
- **(script)** = read in the game's scripts, version 2026-10-17. Believe this before a guide.
- "Not checked" = nobody looked yet. After a test, write the answer in with "seen in-game" and the date.

## Quests need equipment: the list

A change to lethals, tacticals or scorestreaks must leave a way to get these. The names in the second column are what the scripts compare, so a new weapon name in its place does not count.

| Needed | Checked name (script) | Where |
|---|---|---|
| Combat Axe | `sat_combataxe_zm`, or a name with `combataxe` | Ashes of the Damned: human foot; axe throwing game (gives you one). Paradox Junction: firewood |
| Molotov | `sat_molotov_zm`, or a name with `molotov` | Ashes of the Damned: burn the foot (one lies on the map for it). Paradox Junction: fireplace, steak (any fire). Astra Malorum: Nikolai. Totenreich: ice on the rope (some lie on the map) |
| Stun Grenade | `sat_concussion_grenade_zm` | Ashes of the Damned: wake Klaus, 2 hits within 2.5 s |
| Shock Charge | `sat_shock_stick_zm` | Ashes of the Damned: Klaus quest |
| Psych Grenade | `sat_gas_grenade_zm` | Kowakujo: Takeo. Paradox Junction: Piano Teacher (guide only) |
| Monkey Bomb | `sat_monkey_bomb_zm` | Ashes of the Damned: Chompy, 10 times |
| Any explosive | - | Astra Malorum: asteroid. Paradox Junction: wall for the Stock. Kowakujo: statue, Noble's window. Rex Infernus: wall in Dravakar's temple |
| ARC-XD | - | Totenreich: genetic lab (one lies on the map) |
| Combat Bow | `sat_ks_compound_mp` | Kowakujo: archery (the bow only), boss preparation |
| LT53 Kazimir | - | Astra Malorum: Super Easter Egg toy (guide only) |

**Where to get it, without zombies dropping it:**

- **The workbench sells all of it**, for salvage (read in the game's data): Stun Grenade 250, Combat Axe 200, Molotov 350, Shock Charge 350, Psych Grenade 800, Monkey Bomb 1000, LT53 Kazimir 1500, ARC-XD 1000, Combat Bow 1250, explosives 250 to 350. Kowakujo has a second, cheaper list, for a discount around its Assault Rounds.
- **It often lies on the map** near where it is needed: Molotovs on Totenreich, Stun Grenades in several places on Ashes of the Damned (the user, 2026-12-27). The scripts put Combat Axes and a Molotov on Ashes of the Damned, not only in Directed.
- **Paradox Junction:** its scripts put the Molotov and the Combat Axe there **in Directed only**. In the other modes use the workbench.

*Ours:* the zombie drops rework stops zombies from dropping these in Cursed, and in standard and Survival with its option. Quest items are not touched, so no quest gets stuck by it. Loot crystals still give lethals and tacticals (seen in-game, 2026-12-26). That this makes quests a little harder is the user's decision (2026-12-27).

## Quests need a perk, ammo mod or field upgrade

| Needed | Where |
|---|---|
| Wisp Tea (or its GobbleGum) | Ashes of the Damned: mirror (script). Paradox Junction: goggles outside the map |
| Death Perception | Ashes of the Damned: bear (script). Paradox Junction: headset. Kowakujo: creaking floor at the cat (script) |
| PhD Flopper | Kowakujo: cage. Rex Infernus: one way to break the wall. Its slide also saves you from hazards on Astra Malorum, Paradox Junction and Kowakujo (script) |
| Cryo Freeze | Astra Malorum: three crystals (script). The game drops the mod if no one has it, in Directed only |
| Brain Rot | Kowakujo: Pestle. Paradox Junction: Piano Teacher (script) |
| Dead Wire | Totenreich: lockpick; a Shock Charge or other electric damage does it too (script) |
| Napalm Burst | Totenreich: melts the ice, like a Molotov |
| Shadow Rift | Totenreich: gnomes (script). Rex Infernus: Ancient Scroll |
| Shatter Blast | Rex Infernus: Blacksmith's Hammer |
| Aether Shroud, or another field upgrade | Astra Malorum: one of the three records (script). Kowakujo: archery gives it to you for a while and puts yours back (script) |

## Things all maps have

- **Headphones** (`zm_ee_headphones.gsc`): three on each map, then the song plays. Astra Malorum's third is on Mars.
- **Hidden power-ups** (`zm_powerups_ee.gsc`): shoot each one and it drops at your feet. Random Perk and Fire Sale show up only when the others are done. They come as forced drops with the source name `hidden_ee`.
- **T.E.D.D. tasks**, Mister Peeks and relic trials: see [RELICS.md](../RELICS.md) for the trials.
- **Side quests can be switched off by the mode**: the match rule `sideContentEnabled` guards the headphones, the hidden power-ups and all side quests of Astra Malorum and Totenreich (script). The rules `papQuest` and `wwQuest` do the same for those two quests. Which mode has which: not checked.
- **Directed Mode** runs the same quests with guidance. `zm_quest::function_b0a5181ebe7bb905()` is true there only.
- **Saves:** quests store their steps, and put them back when a saved match goes on. A quest function runs then too, with `b_save_restored`.

## What bosses and lockdowns do to a match

- **No normal zombies** while they run: `zm_round_spawning::pause_round_spawning( 1, "<name>" )`. Each user has its own name, so the pauses add up. A script that waits for "the next round" can wait long.
- **Boss fights drop a Max Ammo and a Max Armor**, with source name `quest`, `boss` or `assault_round`, not as a zombie's drop. Not on Astra Malorum; on Totenreich a Max Ammo and random ones (script).
- **Quest zombies often drop no power-ups** (`no_powerups`) and give no Essence as usual. Don't count on `on_zombie_ai_killed` to mean a normal kill.
- **Boss zombies have their own loot lists**, on Ashes of the Damned and Kowakujo another one when you have less than 1000 salvage (script).
- **Mystery Box and perk machines** are packed away for the fight on Paradox Junction, the box also on Ashes of the Damned (script).
- **Boss rewards look at the round** (another list from round 100). In Cursed, Kowakujo and Rex Infernus look at the relic tier too (script).

## Super Easter Egg

Kronos turns on the switches for all six maps' toys when it starts Rex Infernus (its start file). If the toys can be found on the other five maps in Kronos: not checked.

Finish the main quest of all six maps (Directed counts), then find one toy per map and exfil with it. Put all six on the shelf in Her House on Rex Infernus and vote: the boss rush starts. It opens the Warden as an operator and **Mister Peeks Mayhem**. (Guides; the toys are in `zm_sat_<codename>_rh.gsc`, the boss rush in `zm_sat_scarab_br.gsc`.)

| Toy | Map | In short (guides) |
|---|---|---|
| Ol' Tessie | Ashes of the Damned | Find the ghost Twins, shoot the chest at the windmill with the Gauntlet, open it with Dark Flare, three purple crystals in the Monolith Forest, blue crystal from the meteor into the chest |
| Caltheris | Astra Malorum | Push the floating box with explosives, LT53 Kazimir under it; then DG-2 turret, clocks, lamp wisps and Mars |
| The Twins | Paradox Junction | Psych Grenade at the chalk mark for a key, collect the teddy bear, short collecting game |
| Guardian | Totenreich | Fishing Rod and Wild Fire on the iceberg, star quest for a crossbow, kill King Draugvald |
| Z-Rex | Kowakujo | Cherry trees in the right order, circle the boulder, origami swan into the chest |
| The Warden | Rex Infernus | Warden's Blight, red grapple, parkour, three horse toys (one asks for Frenzied Guard kills) |

**The boss rush** (script) turns the relics off, blocks Round Off, starts its own power-ups, and changes the damage of every weapon by its name, rarity and Pack-a-Punch level: see [Rex Infernus](REX_INFERNUS.md#boss-rush).
