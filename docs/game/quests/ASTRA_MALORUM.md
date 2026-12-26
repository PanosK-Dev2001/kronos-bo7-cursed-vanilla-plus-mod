# Astra Malorum: quests

Scripts: `scripts/mp/zm/maps/zm_sat_ruby/`, all names start with `zm_sat_ruby_`. How sure each thing is: [README](README.md).

**O.S.C.A.R.** (`galileo`) walks the map. He gets angry from round 51, and his patrol changes at round 10 (script). Most quests need him alive.

## Pack-a-Punch

`quest_pap`: repair the Harmonic Oculus, the telescope in the Observatory Dome, turn the power on with it, hold out in the fight that follows. The fight's zombies always have the strength of round 8 (script).

## Wonder Weapon: LGM-1

`quest_wwq`. Kill O.S.C.A.R. at three traps. He drops a Shiny Trinket each time, and the LGM-1 at the third.

| Trap | Prepare it |
|---|---|
| Electro-Volt Projector, The Luminarium | Damaged Drone (one of his projectiles), Aberrant Wiring (blinking lamp post), Car Battery (Tessie's bonnet), all shot with a **Pack-a-Punched** gun |
| Telescope, Observatory Dome | Shoot the smoking valves, aim at the Sun |
| Rocket, Museum Infinitum | Three Absolute Zero Fragments: break purple crystals with a gun that has **Cryo Freeze** (script) |

If he survives, try the trap again next round.

- **The quest ends when you pick up an LGM-1 that is not from the Mystery Box** (`loot_source`, script). A copy from the box does not end it, and **the main quest needs steps of this quest**: O.S.C.A.R. gives his code only after them. *Ours:* left as in the game, the user's decision (2026-12-21).

## Main quest

`quest_mq`

1. Take the bonesaw in Museum Infinitum.
2. Sneak after O.S.C.A.R. until he speaks with Thurston. The planets he names are the code for the terminal in the dome.
3. A platform brings the Cryo Key. Open the cryo pod in Machina Astralis, take the brain.
4. Swap the brain in The Luminarium, hold out, bring the canister to the Perfusion Machine.
5. Archive of Orbis: count four books, turn the three busts as many times (Vesta, Diana, Ceres). The planet goes onto the empty rod.
6. Turn three planets by shooting them until they match the three papers. Sniper rifles, both Ray Guns and explosive bullets turn them twice as far (script).
7. Defend the canister, and shoot down the projectiles that fly at the portal.
8. Mars: canister to the machine, four poles in order, the eye into the ancient structure, then the pillars. Their tops need the **LGM-1** (script), a copy from the box will do.
9. Start the fight at the canister.

**Boss: Caltheris** (`boss_fight`, `uranus`, `neptune`). Four phases: two lasers charged with kills, a stone body with an energy field, a smaller platform, then his weak spots. Those who finished Ashes of the Damned get help there: a power-up of the map's own (`ruby_boss`, script).

**Reward:** not in the guides we read.

## Side quests

All of them need the rule `sideContentEnabled` (script).

| Name | How | Reward | Script |
|---|---|---|---|
| **Skulls** | With a **Pack-a-Punched** gun (script) shoot five skulls, put them on the drawer in Machina Astralis, shoot them in the order shown. Once per match | Random Perk power-up for all | `ee_simon` |
| **Clocks** | **Melee** all five grandfather clocks, each within 60 s of the others (script). Every round again | Zombies slowed for 60 s, not on Mars (script) | `ee_clocks` |
| **Bongo** | Feed the green-eyed Ravager behind a barricade three Shiny Trinkets, one per round | A friendly Ravager | `ee_bongo` |
| **Lamp wisps** | Stare at the glowing lamp, carry the wisp to the other eight with melee | Up to three wisps to throw | `ee_lights` |
| **DG-2 Turret** | Explosive at the asteroid near Wisp Tea, wall-jump, grab the turret, mount it on Tessie. Your GobbleGums are off for the jump (script) | Turret on Ol' Tessie | `ee_turret` |
| **Records** | Find three records and play them. Kill nearby with **melee**, with **equipment**, with a **field upgrade** (script) | Loot by souls; fewer pieces in later rounds (script) | `ee_phonos` |
| **Rocket** | From round 15 a rocket is in the sky: shoot it (script) | Ray Gun (script) | `ee_rocket` |
| **Hide and seek with the Twins** | Starts at an exhibit in Museum Infinitum (script) | Loot (script) | `sq_twins` |
| **Nikolai** | As **Nikolai**: three Molotovs in Abyssal Rim show footprints (script), goat, cave, survive | Legendary weapon, Essence, plates, equipment | `sq_echoes` |
| **Jump scare** | Look at the organ skull through the telescope (script) | A fright | `ee_jumpscare` |
| **Song** | Headphones: Machina Astralis, The Luminarium, Mars | "Magic" | shared |

Special rounds bring a meteor shower (`meteor_shower`, script).

## Take care when you change...

- **Pack-a-Punch levels:** many steps ask "is this gun packed?" (`get_pap_level`), not which gun. *Ours:* the ultra gun from the box counts only by its level.
- **Ammo mods:** Cryo Freeze is read from the gun in the hand.
- **Melee:** the clocks and one record take only melee damage. A gun that kills in the name of melee, or the other way round, changes them.
- **Speed of zombies:** the clocks write into the zombies' animation speed. So would any slow or fast zombies of ours.
- **Mystery Box:** keep `loot_source` as it is, else the Wonder Weapon quest ends early or never.
- **Weapon names:** `sat_ww_ruby_zm` and the Ray Guns are compared by name.
