# Field upgrades and their augments

The 10 field upgrades of Black Ops 7 Zombies. How to read this file, and how sure each fact is: [README.md](README.md).

## How field upgrades work

- One major and one minor augment, and a second minor with "Extra slot" (`zombie_augment_bonus_minor_unlock_<upgrade>`).
- **What charges them:** time and kills; the Full Power power-up; Supercharged (Speed Cola); Fetid Upgr-Aid (Vulture Aid); the GobbleGums Arsenal Accelerator and Power Keg; Recycle (Energy Mine).
- **Relics:** with the Gong it starts full, and only Full Power charges it. In the trial of the Matryoshka Doll zombies die only while a field upgrade runs.
- Kills by a field upgrade give 50 Essence in the Cursed modes.
- In a script the player's upgrade is a "super": `player supers_mp::getcurrentsuper()`. Names: `super_<name>`.

| Field upgrade | Name in the scripts | What it does | Script |
|---|---|---|---|
| Aether Shroud | `super_aether_shroud` | Zombies don't see you for a while | `script_65da5c4e10ce96dd` |
| Dark Flare | `super_dark_flare` | A beam of Shadow damage that goes through every zombie in its way | `script_16700203c75fe75f` |
| Energy Mine | `super_energy_mine` | A mine that goes off 3 times | `script_533b5daa4ff3e374` |
| Frenzied Guard | `super_frenzied_guard` | Repairs your armor and draws every zombie around; armor takes all damage, and kills repair it | `script_b13cf3f9cf14c51` |
| Frost Blast | `super_frost_blast` | A blizzard: strong Frost damage at first, then it slows who walks in | `script_4f810f8a8598fa95` |
| Healing Aura | `super_healing_aura` | Heals you and all other players fully, and revives them | `script_40c7ea3dcfa00144` |
| Mister Peeks | `super_mary_paris` | Calls Mister Peeks to fight and draw zombies | `script_2dbbe09cc1906d63` |
| Tesla Storm | `super_tesla_storm` | Electric fields around you and nearby players, stunning zombies | `script_2283f34bea43bc0b` |
| Toxic Growth | `super_toxic_growth` | A wall of thorns that slows and poisons | `script_2d723e2f5feb672b` |
| Wild Fire | `super_wiley_fox` | Pulses of fire around you, and you run faster | `script_58a7afb94c0d7832` |

The game's own short texts for Mister Peeks and Wild Fire were not found; those two lines come from their augments and scripts.

**Frenzied Guard without a vest**, as at our start in Cursed, gives no armor: the game never goes above what your vest can hold, and that is 0 (read in the scripts). It still draws the zombies.

## Aether Shroud

| Augment | Kind | What it does | Name in the scripts |
|---|---|---|---|
| Afterimage | major | A copy of you draws normal and special zombies for 8 s | `aether_shroud_afterimage` |
| Burst Dash | major | Jumps you forward and kills normal zombies on the way | `aether_shroud_aether_dash` |
| Group Shroud | major | Hides players within 512 units too | `aether_shroud_group_shroud` |
| Void Sheath | major | Puts your melee weapon in your hands, stronger; kills make the shroud last longer | `aether_shroud_shadow_blade` |
| Extension | minor | 50 % longer | `aether_shroud_extension` |
| Extra Charge | minor | One more charge | `aether_shroud_high_capacity` |
| Impulse | minor | Hurts zombies within 250 units at the start, and you run 10 % faster | `aether_shroud_taken` |
| Instant Reload | minor | Gives the gun you hold ammo and loads it | `aether_shroud_otherworldly_reload` |

Void Sheath uses **your own melee weapon** ("Dedicated Melee Weapon"), as Mocha Maul does: check both when the melee slot changes.

## Dark Flare

| Augment | Kind | What it does | Name in the scripts |
|---|---|---|---|
| Dark Pact | major | The beam heals and revives players | `dark_flare_dark_pact` |
| Extension | major | 60 % longer | `dark_flare_extension` |
| Muzzle Blast | major | Also hurts zombies in a cone in front of you | `dark_flare_phantasmal` |
| Supernova | major | A slow ball instead of the beam, which explodes at the end | `dark_flare_shadow_ball` |
| Broad Beam | minor | A beam twice as wide | `dark_flare_big_beam` |
| Dusk Flame | minor | Special and elite zombies keep taking damage for 5 s | `dark_flare_shadow_burn` |
| Extra Charge | minor | One more charge | `dark_flare_high_capacity` |
| Heavy Gloom | minor | The beam slows | `dark_flare_slowdown` |

Extension is a major here, a minor everywhere else.

## Energy Mine

| Augment | Kind | What it does | Name in the scripts |
|---|---|---|---|
| Carousel | major | 3 mines float around you and go off when a zombie comes near | `energy_mine_carousel` |
| Scatter | major | Splits into 3 after the first explosion | `energy_mine_scatter_mine` |
| Smart Mine | major | More explosions, and it waits for several zombies each time | `energy_mine_smart_mine` |
| Turret | major | Shoots one zombie at a time instead of exploding | `energy_mine_spire` |
| Extra Charge | minor | One more charge | `energy_mine_high_capacity` |
| Frequency Boost | minor | More explosions, or a longer life | `energy_mine_frequency_boost` |
| Recycle | minor | You can take the mine back for part of the charge | `energy_mine_recycle` |
| Siren | minor | Draws normal zombies for a short time | `energy_mine_siren` |

## Frenzied Guard

| Augment | Kind | What it does | Name in the scripts |
|---|---|---|---|
| Fists of Frenzy | major | You fight with your fists; kills make it last longer | `frenzied_guard_fists_of_frenzy` |
| Frenzy Fire | major | Shots come from your stock ammo, no reloads | `frenzied_guard_frenzy_fire` |
| Phalanx | major | Players within 500 units repair their armor with kills too | `frenzied_guard_phalanx` |
| Retribution | major | An explosion at the start; normal zombies that hit you are hurt and fall | `frenzied_guard_retribution` |
| Dual Layer | minor | 150 more armor while it runs | `frenzied_guard_high_defense` |
| Extension | minor | 50 % longer | `frenzied_guard_extension` |
| Rally | minor | Repairs the armor of players within 500 units at the start | `frenzied_guard_rally` |
| Repair Boost | minor | 50 % more repair per kill | `frenzied_guard_repair_boost` |

## Frost Blast

| Augment | Kind | What it does | Name in the scripts |
|---|---|---|---|
| Flash Freeze | major | Normal zombies inside freeze solid and die from any damage | `frost_blast_flash_freeze` |
| Frost Cast | major | The blizzard moves forward | `frost_blast_cast` |
| Ice Slick | major | Zombies inside can fall over, 50 % | `frost_blast_slick` |
| Stone Cold Stronghold | major | Half damage to you while you stand in it | `frost_blast_stone_cold_stronghold` |
| Deep Chill | minor | Zombies stay slow for 5 s after leaving | `frost_blast_slow_extend` |
| Extension | minor | 50 % longer | `frost_blast_extension` |
| Extra Charge | minor | One more charge | `frost_blast_high_capacity` |
| Frostbite | minor | 1.4 times the damage to frozen zombies | `frost_blast_frostbite` |

## Healing Aura

| Augment | Kind | What it does | Name in the scripts |
|---|---|---|---|
| Enduring Radiance | major | The beams stay 10 s, follow the players and keep healing | `healingaura_pillar_of_light` |
| Necromancer | major | Also brings back players who are dead | `healingaura_necromancer` |
| Persistence | major | Revived players keep the perks on their circle | `healingaura_keep_perks` |
| Resilience | major | Everyone heals sooner and faster for 30 s | `healingaura_resilience` |
| Cornucopia | minor | 50 health above full | `healingaura_bountiful_harvest` |
| Inner Strength | minor | 10 % more damage for 10 s | `healingaura_inner_strength` |
| Protection | minor | 25 % less damage for 5 s | `healingaura_protection` |
| Stoic Presence | minor | Special and elite zombies are stunned, normal ones fall | `healingaura_stoic_presence` |

Cornucopia is another way to be overhealed (Druid Stone trial).

## Mister Peeks

| Augment | Kind | What it does | Name in the scripts |
|---|---|---|---|
| Apex Hunter | major | He attacks the strongest zombie around, not bosses | `mary_paris_apex_hunter` |
| Arcane Fury | major | His hits set off ammo mods | `mary_paris_arcane_fury` |
| Dance Party | major | He dances, zombies come to him, and he hurts them | `mary_paris_dance_party` |
| Peek Health | major | You heal fast within 250 units of him | `mary_paris_peek_health` |
| Party Animal | minor | He dances 5 s longer | `mary_paris_party_animal` |
| Peeks' Favor | minor | Helps at the Mystery Box when he stands beside it | `mary_paris_paris_favor` |
| Social Butterfly | minor | Draws zombies from 50 % farther | `mary_paris_social_butterfly` |
| V.I.B. Discount | minor | Ammo at half price near him, at the crate **and** at the wall | `mary_paris_family_discount` |

- **V.I.B. Discount** comes on top of our ammo crate prices. The armor wall has no such code. Our notes call it "Family Discount", after its name in the scripts.
- **Peeks' Favor** touches the Mystery Box, as does our Wonder Weapon and ultra gun code. Its script also asks for the GobbleGum Wonderbar!.
- The upgrade is not the mode Mister Peeks Mayhem.

## Tesla Storm

| Augment | Kind | What it does | Name in the scripts |
|---|---|---|---|
| Haywire | major | Sends out shocks every 2 s that hurt and stun | `tesla_storm_sat_major` |
| Shockwave | major | An explosion at the start that stuns within 250 units for 5 s | `tesla_storm_shockwave` |
| Static Discharge | major | A deadly shock around you at the start | `tesla_storm_static_discharge` |
| Transformer | major | 50 % more damage per connected player | `tesla_storm_transformer` |
| Amped | minor | Reaches 50 units farther | `tesla_storm_sat_minor` |
| Lithium Charged | minor | Lasts longer (15 in the data) | `tesla_storm_lithium_charged` |
| Overclocked | minor | You run 1.3 times as fast | `tesla_storm_overclocked` |
| Power Grid | minor | Connects players from farther | `tesla_storm_power_grid` |

## Toxic Growth

| Augment | Kind | What it does | Name in the scripts |
|---|---|---|---|
| Cordyception | major | The first normal or special zombie inside is caught and fights for you | `toxic_growth_cordyception` |
| Pollination | major | Zombies it kills explode, poison and slow others | `toxic_growth_pollination` |
| Urticant | major | A wider wall; zombies stay slow for 3 s after it | `toxic_growth_crescent` |
| Zoochory | major | The thorns stick to normal and special zombies | `toxic_growth_zoochory` |
| Ankle Shredder | minor | Slows more | `toxic_growth_ankle_shredder` |
| Extra Charge | minor | One more charge | `toxic_growth_extra_charge` |
| Green Thumb | minor | The wall has twice the health | `toxic_growth_green_thumb` |
| Plant Food | minor | Its kills can drop fruit that heals above full health, by 50 | `toxic_growth_plant_food` |

Plant Food makes items of its own from a food list, and an Easter egg of Kowakujo reads the same list (`zm_sat_hornet_ee_roll.gsc`). Leave that list as it is.

## Wild Fire

| Augment | Kind | What it does | Name in the scripts |
|---|---|---|---|
| Fireball! | major | Shooting also throws fireballs | `wiley_fox_fireball` |
| Firestorm | major | A tornado of fire at the start that pulls zombies in | `wiley_fox_firestorm` |
| Flashover | major | Every third pulse is larger and much stronger | `wiley_fox_flashover` |
| Free Radical | major | Leaves pools of fire now and then | `wiley_fox_freeradical` |
| Backdraft | minor | Normal zombies fall at the start, special and elite ones are stunned | `wiley_fox_backdraft` |
| Heat Surge | minor | 25 % more speed | `wiley_fox_heatsurge` |
| Molten Core | minor | More damage to zombies close to you | `wiley_fox_moltencore` |
| Oxidizer | minor | 50 % longer | `wiley_fox_oxidizer` |

The boss fight of Kowakujo reads the Fireball! numbers itself (`zm_sat_hornet_boss_fight.gsc`): changing them would change that fight too.
