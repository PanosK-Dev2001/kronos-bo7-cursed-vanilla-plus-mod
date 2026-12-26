# Ammo mods and their augments

The 8 ammo mods of Black Ops 7 Zombies. How to read this file, and how sure each fact is: [README.md](README.md).

## How ammo mods work

- Every bullet has a chance to set the mod off. Special zombies have a lower chance. **Elite zombies need the augment Big Game**; every mod has it.
- After that comes a wait, one for you and one for all players together.
- One major and one minor augment, and a second minor with "Extra slot" (`zombie_augment_bonus_minor_unlock_<mod>`).
- **Other ways to set one off:** Elemental Pop, Pineapple Blast (equipment), Imperil Peach (a zombie that hits you), Arcane Fury (Mister Peeks field upgrade).
- **Shorter waits:** the minor "Haste" of most mods, and the GobbleGum Modified Chaos (1 s for all of them, 60 s long).
- In a script: `ammo_mod::has_ammo_mod( weapon )`; the waits go through the shared function `"zombie"` / `hash_67dba6baa6a33fb7`. Common code: `scripts/mp/ammomods/ammo_mod.gsc`.
- Kills by an ammo mod give 50 Essence in the Cursed modes, not 100 for a critical one (see "Kill Essence" in [NOTES.md](../NOTES.md)).

| Ammo mod | Name in the scripts | Damage | What it does | Chance: normal / special | Wait: you / everyone | Lasts |
|---|---|---|---|---|---|---|
| Brain Rot | `brainrot` | Toxic | The zombie fights for you | 25 / 15 % | 40 / 5 s | 15 s |
| Cryo Freeze | `cryofreeze` | Frost | Slowed, and takes more damage | 50 / 25 % | 1 / 1 s | 5 s |
| Dead Wire | `deadwire` | Electric | Stunned, with an electric field around it | 30 / 20 % | 30 / 15 s | 5 s |
| Fire Works | `fw_ammomod` | none | Fireworks shoot at the zombies around | 30 / 20 % | 35 / 5 s | |
| Light Mend | `lightray` | Light | Its health becomes a Healing Glyph that floats to hurt players | 25 / 15 % | 25 / 3 s | 30 s |
| Napalm Burst | `napalmburst` | Fire | Burns | 35 / 25 % | 15 / 10 s | 5 s |
| Shadow Rift | `shadowvortex` | Shadow | A black hole takes zombies away and drops them from the sky | 30 / 20 % | 30 / 3 s | |
| Shatter Blast | `shatterblast` | none | An explosion that breaks armor | 30 / 20 % | 25 / 3 s | |

The data also has a second set, "Frost Rounds", "Shock Rounds", "Photon Rounds"... with other numbers, for another mode. Don't mix them up.

## Brain Rot

| Augment | Kind | What it does | Name in the scripts |
|---|---|---|---|
| Big Game | major | Works on elite zombies, 15 % | `brainrot_big_game` |
| Caustic Fumes | major | The turned zombie poisons others within 150 units | `brainrot_irradiated` |
| Pheromone | major | It draws normal and special zombies within 256 units for 5 s | `brainrot_bloat` |
| Plague | major | It can turn other zombies too | `brainrot_plague` |
| Explosive | minor | It explodes at the end | `brainrot_explosive` |
| Extension | minor | 50 % longer | `brainrot_extension` |
| Haste | minor | 25 % shorter wait | `brainrot_haste` |
| Super Serum | minor | It does 50 % more damage | `brainrot_more_damage` |

A turned zombie is still alive: rounds, "kill all" steps and drops wait for it. The trial of the Bus relic counts only kills made by turned zombies.

## Cryo Freeze

| Augment | Kind | What it does | Name in the scripts |
|---|---|---|---|
| Big Game | major | Slows elite zombies, 25 % | `cryofreeze_big_game` |
| Cold Company | major | Sometimes (35 %) also hits zombies within 85 units | `cryofreeze_aoe_proc` |
| Frozen Stiff | major | Zombies stand still instead of being slow | `cryofreeze_full_frost` |
| Ice Cloud | major | A zombie killed while frozen can leave a slowing cloud for 5 s | `cryofreeze_ice_cloud` |
| Extension | minor | 50 % longer | `cryofreeze_extension` |
| Freezer Burn | minor | 10 % more damage to frozen zombies | `cryofreeze_damage_boost` |
| Liquid Nitrogen | minor | Goes off more often | `cryofreeze_focus` |
| Thermal Shock | minor | Damage when a zombie thaws | `cryofreeze_post_freeze_damage` |

## Dead Wire

| Augment | Kind | What it does | Name in the scripts |
|---|---|---|---|
| Ball Lightning | major | A ball that shocks zombies as it flies | `deadwire_ball_lightning` |
| Big Game | major | Stuns elite zombies, 30 % | `deadwire_big_game` |
| Chain Lightning | major | The stun jumps to zombies within 256 units | `deadwire_chain_lightning` |
| Lightning Strike | major | A bolt from the sky stuns normal and special zombies in a wide area for 2 s | `deadwire_lightning_strike` |
| Aftershock | minor | 20 % chance to pass the stun on | `deadwire_aftershock` |
| Extension | minor | 50 % longer | `deadwire_extension` |
| Haste | minor | 25 % shorter wait | `deadwire_haste` |
| High Voltage | minor | 10 % more damage | `deadwire_damage_boost` |

## Fire Works

| Augment | Kind | What it does | Name in the scripts |
|---|---|---|---|
| Big Game | major | Works on elite zombies (20 %), with a larger show | `fw_big_game` |
| Fire Wheel | major | Two spinning wheels that hurt zombies | `fw_fire_wheel` |
| Starburst | major | Explodes at once, flares fly out to all sides | `fw_farfalle` |
| Weeping Willow | major | The flares land and explode again and again for 10 s | `fw_weeping_willow` |
| Big Bang | minor | More damage to special and elite zombies | `fw_big_bang` |
| High Yield | minor | 35 % larger area | `fw_condensed_yield` |
| Short Fuse | minor | 25 % shorter wait | `fw_haste` |
| Starlight | minor | More flares | `fw_starlight` |

## Light Mend

| Augment | Kind | What it does | Name in the scripts |
|---|---|---|---|
| Antibiotic | major | The glyph hurts zombies that touch it, and lasts shorter for it | `lightray_antibiotic` |
| Big Game | major | Works on elite zombies (25 %), with 3 more glyphs | `lightray_big_game` |
| Booster Shot | major | The glyph can heal above full health, by 100 | `lightray_booster_shot` |
| Dual Action | major | After a glyph you heal 50 % faster for 15 s | `lightray_dual_action` |
| Express Remedy | minor | The glyph finds players from 50 % farther | `lightray_express_remedy` |
| Extra Strength | minor | 25 % more health | `lightray_extra_strength` |
| Longer Life | minor | 15 % longer | `lightray_longer_life` |
| Mitosis | minor | 50 % chance of one more glyph | `lightray_mitosis` |

Booster Shot is a way to be overhealed, which the trial of the Druid Stone relic asks for.

## Napalm Burst

| Augment | Kind | What it does | Name in the scripts |
|---|---|---|---|
| Big Game | major | Burns elite zombies, 25 % | `napalmburst_big_game` |
| Firebomb | major | A burning zombie explodes when it dies and lights others | `napalmburst_pyro` |
| Petroleum | major | Leaves a pool of fire for 5 s | `napalmburst_petrol` |
| Thermite | major | The fire does 50 % more damage | `napalmburst_damage_boost` |
| Backdraft | minor | Larger start area | `napalmburst_backdraft` |
| Contact Burn | minor | The first burn does more damage | `napalmburst_contact_burn` |
| Extension | minor | Burns twice as long | `napalmburst_extension` |
| Incendiary | minor | Each burn has a 25 % chance to jump to a zombie within 70 units | `napalmburst_incendiary` |

Wild Fire (field upgrade) has a Backdraft too: `wiley_fox_backdraft`. The two do different things.

## Shadow Rift

| Augment | Kind | What it does | Name in the scripts |
|---|---|---|---|
| Big Game | major | Works on elite zombies, 20 % | `shadowvortex_big_game` |
| Explosive Rain | major | The dropped zombies explode when they land | `shadowvortex_explosive_rain` |
| Gravity Well | major | Pulls zombies in for 3 s first, then takes them | `shadowvortex_blackhole` |
| Topple Danger | major | Takes one zombie, whose fall knocks normal ones down and stuns special ones | `shadowvortex_topple_danger` |
| Ammo Theorem | minor | Moves some stock ammo into the magazine | `shadowvortex_reload` |
| Haste | minor | Shorter wait | `shadowvortex_haste` |
| Supermassive | minor | Larger, and takes more zombies | `shadowvortex_supermassive` |
| Targeted | minor | They fall onto other zombies | `shadowvortex_targeted` |

## Shatter Blast

| Augment | Kind | What it does | Name in the scripts |
|---|---|---|---|
| Big Game | major | Works on elite zombies, 20 % | `shatterblast_big_game` |
| Blast Chain | major | 3 explosions, 1 s apart | `shatterblast_blast_chain` |
| Blast Repair | major | Breaking a zombie's armor repairs yours: 50 a piece, 250 at most | `shatterblast_blast_repair` |
| Blast Shield | major | Hitting 3 zombies or more halves the damage you take for 10 s | `shatterblast_blast_shield` |
| Blast Boost | minor | 15 % more damage | `shatterblast_blast_boost` |
| Blast Through | minor | The gun does 15 % more damage through armor | `shatterblast_blast_off` |
| Blast Wave | minor | Knocks normal zombies down | `shatterblast_blast_wave` |
| Blast Zone | minor | 25 % larger | `shatterblast_blast_zone` |

Blast Repair gives nothing without a vest, as at our start in Cursed: the game never goes above what your vest can hold (read in the scripts).
