# Perks and their augments

The 14 perks of Black Ops 7 Zombies. How to read this file, and how sure each fact is: [README.md](README.md).
To find everything that uses one thing (salvage, armor, melee...), see [WHAT_TOUCHES_WHAT.md](WHAT_TOUCHES_WHAT.md).

## How perks work

- **Price:** 2500 Essence, plus 500 for each perk you own at that moment. The same in standard, Cursed, Cursed Survival and Starting Room. Kick Back (Mule Kick) takes 1000 off,
  never below 1. With the Spider Fang relic the game counts every perk ever bought, so the price never goes down.
  (`function_77331fd62580dd0a` in `hashed/script/script_25a8fa2ac8997425.gsc`)
- **Augments:** one major and one minor per perk. The research "Extra slot" adds a second minor: `zombie_augment_bonus_minor_unlock_<perk>`, one for each perk below.
- **All augments off:** the Blood Vials relic. **All perks off:** the trial of Spider Fang. **Only 4 perks:** Vril Sphere.
- **In a script:**
  - Has the player a perk: `zombie_perks::has_zombie_perk( "specialty_..." )`
  - Has the player an augment: shared function `"zombie"` / `hash_3930894d8d2f0ee6`, with the perk and the augment
  - An augment's number: `level.zombie_augments[ #"<augment>" ].<field>`
  - Callbacks: `zm_perk_obtained`, `zm_perk_lost`, `zm_perk_purchased`

| Perk | Name in the scripts | What it does without augments |
|---|---|---|
| Speed Cola | `specialty_speedcola` | Faster reloads, faster armor plates |
| Jugger-Nog | `specialty_juggernog` | More health |
| Quick Revive | `specialty_quickrevive` | Health comes back sooner, faster revives |
| Stamin-Up | `specialty_staminup` | You move faster |
| Vulture Aid | `specialty_vulture_aid` | Zombies drop more kinds of loot: small ammo packs, Essence, salvage |
| Melee Macchiato | `specialty_m_mod` | A strong punch instead of hitting with the gun |
| Deadshot Daiquiri | `specialty_deadshot` | Steadier aim, more critical damage from bullets |
| PhD Flopper | `specialty_phd_flopper` | Diving makes an explosion; your own explosives don't hurt you |
| Double Tap | `specialty_d_mod` | Guns fire faster |
| Death Perception | `specialty_death_perception` | Enemies behind walls get an outline |
| Elemental Pop | `specialty_elemental_pop` | Attacks sometimes set off a random ammo mod |
| Mule Kick | `specialty_z_mod` | A third gun |
| Wisp Tea | `specialty_w_mod` | Kills call a wisp that fights with you |
| Widow's Wine | `specialty_y_mod` | When melee hits bring you low, a web explosion catches the zombies around you |

## Speed Cola

Scripts: `perk_speedcola` (`script_29e5adb6fbe9a514`), augments `script_72071ff04fb01b23`.

| Augment | Kind | What it does | Name in the scripts |
|---|---|---|---|
| Ammo Surge | major | Starting a reload makes you faster for 2 s: 7.5, 12.5 or 17.5 %, more with an emptier magazine | `speedcola_sprint_reload` |
| Classic Formula | major | Reloads are faster still | `speedcola_classic_formula` |
| Phantom Reload | major | Normal guns fill 25 % of their magazine by themselves every 5 s | `speedcola_phantom_reload` |
| Supercharged | major | The field upgrade charges 20 % faster | `speedcola_faster_field_upgrade` |
| Fast Pitcher | minor | You throw and place equipment faster | `speedcola_faster_equipment` |
| Prestidigitation | minor | 5 % chance that a reload costs no stock ammo | `speedcola_stock_reload` |
| Quick Swap | minor | Faster weapon switch | `speedcola_faster_switch` |
| Speedy Roulette | minor | The Mystery Box shows its weapon sooner | `speedcola_faster_magicbox` |

## Jugger-Nog

Scripts: `perk_juggernaut` (`script_30ff79340e09d7d0`), armor parts in `zm/systems/zm_armor.gsc`, damage taken in `zm/zm_player_damage.gsc`.

| Augment | Kind | What it does | Name in the scripts |
|---|---|---|---|
| Iron Core | major | 100 more health while all your plates are broken | `juggernog_iron_core` |
| Probiotic | major | 50 more health, always | `juggernog_juggernaut` |
| Reactive Armor | major | A breaking plate stuns normal zombies within 128 units for 2 s | `juggernog_reactive_armor` |
| Turtle Shell | major | Armor takes all damage from behind | `juggernog_turtle_shell` |
| Durable Plates | minor | Armor lasts 20 % longer | `juggernog_well_constructed` |
| Hardened Plates | minor | Plates stop 5 % more damage | `juggernog_thicker_plates` |
| Retaliation | minor | 25 % more damage for 3 s after you are hit | `juggernog_retaliation` |
| Shake It Off | minor | Now and then (15 %) a hit does much less | `juggernog_perfect_counter` |

**Iron Core without a vest**, as at our start in Cursed: the script asks only whether your armor is 0. So Jugger-Nog with Iron Core gives the 100 health at once, until you buy a vest (read in the scripts, not seen in-game).

## Quick Revive

Scripts: `perk_quick_revive` (`script_562e9c41427994f9`), last stand in `laststand.gsc` and `zm/systems/zm_laststand.gsc`, Dying Wish in `zombie_augments.gsc`.

| Augment | Kind | What it does | Name in the scripts |
|---|---|---|---|
| Adrenaline Rush | major | Killing a special or elite zombie starts healing at once | `quick_revive_adrenaline_rush` |
| Dying Wish | major | A deadly hit leaves you at 1 health and unhurtable for 2 s, then Quick Revive is gone. 3 times at most | `quick_revive_dying_wish` |
| EMT | major | Someone you revive keeps the perks still on their circle; you keep up to 5 when revived | `quick_revive_precision_surgery` |
| Equivalent Exchange | major | Enough damage while down gets you up with all perks. 3 times at most | `quick_revive_last_chance` |
| Emergency Medical Kit | minor | You can craft a self-revive kit up to 4 times | `quick_revive_emergency_medical_kit` |
| Karmic Return | minor | Reviving someone heals you fully | `quick_revive_payback` |
| Slow Death | minor | 20 s more in last stand | `quick_revive_die_hard` |
| Swift Recovery | minor | After a revive you both run 50 % faster for 3 s | `quick_revive_escape_plan` |

## Stamin-Up

Scripts: `perk_staminup` (`script_2d65125a9787d413`). The only perk with five majors.

| Augment | Kind | What it does | Name in the scripts |
|---|---|---|---|
| Dasher | major | Tactical Sprint, and a longer one | `staminup_endurance` |
| Firewalker | major | No damage from the ground (fire, acid...) while sprinting | `staminup_fire_walker` |
| Free Faller | major | No fall damage | `staminup_light_footed` |
| Guns Up | major | You can shoot while sprinting | `staminup_guns_up` |
| Stalker | major | You walk 30 % faster while aiming | `staminup_stalker` |
| Footwork | minor | 5 % faster sideways and backwards sprint | `staminup_footwork` |
| Hard Target | minor | Less damage from projectiles while sprinting | `staminup_slippery_target` |
| Hot Foot | minor | 35 % faster for 3 s after your equipment kills something | `staminup_speed_boost` |
| Quarterback | minor | Equipment works while sprinting | `staminup_multitask` |

## Vulture Aid

Scripts: `perk_vulture_aid` (`script_1ed5c8921b4c1572`), augments `scripts/mp/augments/vulture_aid_augments.gsc`. It drops its loot from its own code in `on_zombie_ai_killed`, **not** through the
zombie's own drop list. Seen in-game (2026-12-26): it left more items than all zombies together; see "What zombies drop" in [NOTES.md](../NOTES.md), which comes with the zombie drops rework.

| Augment | Kind | What it does | Name in the scripts |
|---|---|---|---|
| Armor-matic | major | Plates go into your vest by themselves | `vulture_aid_replate` |
| Fetid Upgr-Aid | major | 10 % of killed zombies leave a gas cloud (14 s) that charges your field upgrade. One per 20 s | `vulture_aid_fetidupgraid` |
| Parting Gift | major | Ammo packs give Wonder Weapons more, 8 % | `vulture_aid_parting_gift` |
| Smell of Death | major | 5 % leave a gas cloud (7 s) that hides you. One per 20 s | `vulture_aid_camouflage` |
| Carrion Luggage | minor | 5 % chance of salvage from a critical kill | `vulture_aid_carrion_luggage` |
| Condor's Reach | minor | Picks up loot from 150 units away | `vulture_aid_condors_reach` |
| Extra Serving | minor | 50 % chance of a large Essence vial from a special or elite zombie | `vulture_aid_extra_serving` |
| Picky Eater | minor | 3 % chance that a zombie drops the lethal or tactical you carry (one of the two is picked at random; 0.5 % for the strong ones). Dropped 4 Frags in our test match | `vulture_aid_picky_eater` |

Condor's Reach takes only items on its own list, `zm_sat_items_vulture_aid_valid_autopickups`: a new kind of drop is not picked up unless it is there.

## Melee Macchiato

Scripts: `perk_m_mod` (`script_3643f31d2cb3f26`), augments `scripts/mp/augments/m_mod_augments.gsc`.

| Augment | Kind | What it does | Name in the scripts |
|---|---|---|---|
| Expresso | major | Every melee attack is faster | `m_mod_faster_melee` |
| Mocha Maul | major | Your own melee weapon instead of the punch | `m_mod_panic_knife` |
| Triple Shot | major | The punch hits several zombies, 1.5 times as wide | `m_mod_overwhelming_force` |
| Vampiric Extraction | major | Each melee hit heals 25 | `m_mod_vampirism` |
| Barista Brawl | minor | 10 more Essence for a melee kill, on top of the 130 in Cursed. **Seen in-game** | `m_mod_closing_argument` |
| Mugging | minor | A melee kill loads 10 % into the gun you hold | `m_mod_hidden_impact` |
| Stick 'n Move | minor | 1.5 times as fast backwards for 2 s after a melee hit | `m_mod_backpedal` |
| Strength Training | minor | The punch kills normal zombies in one hit for 10 more rounds | `m_mod_pressure_points` |

## Deadshot Daiquiri

Scripts: `perk_deadshot` (`script_e971eee98c69fca`), augments `deadshot_augments.gsc`, damage in `script_6ed201c5af7d130e`.

| Augment | Kind | What it does | Name in the scripts |
|---|---|---|---|
| Dead Again | major | 25 % chance that a critical hit gives a bullet back | `deadshot_critical_efficiency` |
| Dead First | major | Twice the critical damage on a zombie with full health | `deadshot_first_strike` |
| Dead Head | major | 10 % more critical damage with guns | `deadshot_fmj` |
| Dead Point | major | 25 % more damage up close, within 112 units | `deadshot_dead_to_rights` |
| Dead Break | minor | 20 % more damage to armor pieces | `deadshot_piercing_rounds` |
| Dead Draw | minor | Tighter hip fire | `deadshot_gunslinger` |
| Dead Heat | minor | 15 % faster for 5 s after a kill up close | `deadshot_dead_heat` |
| Dead Set | minor | The gun sways less while sliding, diving and jumping | `deadshot_steady` |

## PhD Flopper

Scripts: `perk_phd_flopper` (`script_2167bb17f6da435d`), augments `phd_flopper_augments.gsc`.

| Augment | Kind | What it does | Name in the scripts |
|---|---|---|---|
| Double Whammy | major | A second explosion right after the first | `phdflopper_double_whammy` |
| Dr Ram | major | Sprinting into normal zombies hurts them and knocks them down | `phdflopper_shove` |
| Gravity MD | major | Falling from 120 units is enough for an explosion, no dive needed | `phdflopper_explosive_fall` |
| PhD Slider | major | Sliding into zombies makes explosions | `phdflopper_slider` |
| Environmentalist | minor | No damage from the ground while sliding | `phdflopper_safe_slide` |
| EOD Technician | minor | 15 % less height or slide needed for an explosion | `phdflopper_hair_trigger` |
| Stuntman | minor | A wall jump makes an explosion | `phdflopper_wall_flopper` |
| Tribologist | minor | Longer, faster slides (1.5 times) | `phdflopper_slide_boost` |

## Double Tap

Scripts: `perk_d_mod` (`script_928dc434ee086cd`), augments `d_mod_augments.gsc`, damage in `script_6ed201c5af7d130e`. Most of it works only with normal bullet guns.

| Augment | Kind | What it does | Name in the scripts |
|---|---|---|---|
| Double Dealer | major | Every 4th bullet of the magazine does double damage | `d_mod_double_dealer` |
| Double Impact | major | Every second hit in a row on the same zombie does more damage | `d_mod_double_impact` |
| Double Jeopardy | major | A shot can kill a normal zombie with little health at once | `d_mod_double_jeopardy` |
| Double Standard | major | Shots that are not critical do double damage | `d_mod_double_standard` |
| Double Caliber | minor | Bullets do more damage after going through a zombie | `d_mod_low_ammo` |
| Double or Nothing | minor | A chance (15) of double damage and a smaller one (5) of none | `d_mod_double_or_nothing` |
| Double Play | minor | Two quick kills can give 2 bullets back: 25 %, within 1.5 s | `d_mod_double_play` |
| Double Time | minor | Guns fire faster still | `d_mod_double_time` |

## Death Perception

Scripts: `perk_death_perception` (`script_5b2f43a9aeb5dc54`), augments `deathperception_augments.gsc`.

| Augment | Kind | What it does | Name in the scripts |
|---|---|---|---|
| Critical Eye | major | 10 % of body shots count as critical | `deathperception_critical_eye` |
| Death Stare | major | Damage of the kind a zombie is weak to can kill it when its health is low | `deathperception_death_stare` |
| Sixth Sense | major | Shows zombies close behind you, 10 % less damage from behind | `deathperception_sixth_sense` |
| Treasure Hunter | major | Extra items: from every loot container, and from half of the special and elite zombies you hurt | `deathperception_treasure_hunter` |
| Bird's Eye View | minor | The minimap scans more often | `deathperception_birds_eye_view` |
| Extra Change | minor | Extra Essence in more places on the map | `deathperception_extra_change` |
| Further Insight | minor | Outlines from 200 units farther | `deathperception_further_insight` |
| Hidden Gems | minor | Loot gets an outline too | `deathperception_hidden_gems` |

Treasure Hunter drops from its own list, `zm_t10_items_death_perception_treasure_hunter_drops`, in its own `on_ai_killed`: not part of the zombie's own loot.

## Elemental Pop

Scripts: `perk_elemental_pop` (`script_3340139e531ebcff`), augments `elemental_pop_augments.gsc`. What the ammo mods do: [AMMO_MODS.md](AMMO_MODS.md).

| Augment | Kind | What it does | Name in the scripts |
|---|---|---|---|
| Citrus Focus | major | With an ammo mod on the gun, only that one is set off | `elemental_pop_tuned_frequency` |
| Electric Cherry | major | A reload makes an electric shock that stuns normal zombies, stronger with an emptier magazine. One per 3 s | `elemental_pop_electric_cherry` |
| Imperil Peach | major | A zombie that hits you can set off a random ammo mod on itself | `elemental_pop_elemental_protection` |
| Rainbow Pop | major | A gun with an ammo mod can do the damage the zombie is weak to | `elemental_pop_rainbow_pop` |
| Chill Berry | minor | 20 % shorter waits | `elemental_pop_more_pop` |
| Pineapple Blast | minor | Equipment can set off a random ammo mod too, 10 % | `elemental_pop_elemental_equipment` |
| Refresh Mint | minor | Killing a special or elite zombie with what it is weak to ends the wait | `elemental_pop_refresh_mint` |
| Vulnera Bean | minor | More damage of the kind a zombie is weak to (1.6 in the data) | `elemental_pop_advantage` |

## Mule Kick

Scripts: `perk_z_mod` (`script_709ef09d540bd437`), augments `z_mod_augments.gsc`.

| Augment | Kind | What it does | Name in the scripts |
|---|---|---|---|
| Free Throw | major | 25 % chance to keep a used lethal or tactical. Not the Combat Axe | `z_mod_free_throw` |
| Multi Pack | major | Packing one gun has a 25 % chance to bring another gun to the same level | `z_mod_multi_pack` |
| Ol' Reliable | major | Buying Mule Kick again gives your third gun back. Not guns that exist only once | `z_mod_ol_reliable` |
| Pack Mule | major | More stock ammo | `z_mod_pack_mule` |
| BOGO | minor | Crafting equipment gives one more | `z_mod_buy_one_get_one` |
| Fully Equipped | minor | You carry one more lethal and tactical | `z_mod_fully_equipped` |
| Kick Back | minor | Perks cost 1000 less | `z_mod_kick_back` |
| Plate Hunter | minor | You carry one more plate | `z_mod_plate_hunter` |

- **Multi Pack** listens to the callback `zm_packed_weapon_non_augment`, and is off with the Film Reel relic. Think of it with every Pack-a-Punch change: a second gun changes at the same time.
- **Third gun:** Mule Kick counts in the numeral boxes and in everything that goes through your gun list.

## Wisp Tea

Scripts: `perk_w_mod` (`script_3345b9458f7958dc`), augments `w_mod_augments.gsc`.

| Augment | Kind | What it does | Name in the scripts |
|---|---|---|---|
| Mask of Benevolence | major | The wisp (Maiden) doesn't fight, but heals you by 150 every 15 s when you are below half health | `w_mod_pretty_mask` |
| Mask of Distraction | major | The wisp (Monkey) draws zombies and hurts those around it | `w_mod_will_o_wisp` |
| Mask of Salvation | major | The wisp (Fox) can revive you. 3 times at most | `w_mod_savior` |
| Mask of Wrath | major | The wisp (Demon) does more damage | `w_mod_demon_mask` |
| Extension | minor | The wisp stays 30 s longer | `w_mod_extension` |
| Fetcher | minor | The wisp brings you items and power-ups, except the Nuke | `w_mod_fetcher` |
| Haste | minor | 30 s less until the next wisp | `w_mod_haste` |
| Zombie Sitter | minor | The wisp keeps the last zombie of the round busy and doesn't hurt it, until the round runs out of time | `w_mod_lure` |

A wisp is needed in the Spider Fang trial on Astra Malorum (guide only, see [RELICS.md](RELICS.md)).

## Widow's Wine

Scripts: `perk_y_mod` (`script_3229728ce5c15282`), augments `y_mod_augments.gsc`.

| Augment | Kind | What it does | Name in the scripts |
|---|---|---|---|
| Hatchling | major | A web explosion calls a friendly Deathspinner for 15 s | `y_mod_hatchling` |
| Tangled Web | major | Normal and special zombies are wrapped and stand still, elite ones are slowed | `y_mod_tangled_web` |
| Web Spinner | major | A web explosion leaves a slowing field around you for 6.5 s | `y_mod_web_spinner` |
| Widow's Bite | major | Melee hits can set off a free web explosion (5 %); melee kills on wrapped zombies give health | `y_mod_widows_bite` |
| Golden Orb Silk | minor | Webs last 50 % longer | `y_mod_extension` |
| Haste | minor | 5 s shorter wait | `y_mod_haste` |
| Sticky Grenade | minor | Explosive lethals you throw also web the zombies that live | `y_mod_lethal_equipment` |
| The Wide Web | minor | A larger web explosion | `y_mod_wide_web` |

Widow's Wine asks for Free Throw (Mule Kick) in its own script, so the two work together.
