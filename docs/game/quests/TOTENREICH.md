# Totenreich: quests

Scripts: `scripts/mp/zm/maps/zm_sat_locust/`, names start with `zm_sat_locust_`; the main quest is mostly in unnamed scripts in `hashed/script/`. How sure each thing is: [README](README.md).

**Special here:** Tyr, the giant robot, throws you out after about a minute. A **blizzard** freezes parts of the map: machines, boxes and salvage can be under ice (script). Floating rocks destroy what stands on them when they go: mini turret, ARC-XD, Molotov fire, Toxic Growth, Energy Mine (script).

## Pack-a-Punch

`quest_pap`: repair the two power lines, activate Tyr from inside his head, land at the marked place for the keycard, open the admin room in the War Factory, take the Glocke Drop controller, start the sync on Fishery Island and hold out for a minute. Keep the free Glocke Drop for the uranium.

## Wonder Weapon: Jotunn Star

`quest_ww`, `dm`, `script_cb42c5f594fc5e1`, `script_4ecd97e5462490d4`

1. Chain from the ship in the Dry Dock (lower the crane plate, wall-jump). It opens the crypt at the Burial Grounds.
2. Chili chunks from the Storm Bridge onto the table in Skallen Market. They are bait: the Zursa comes from about round 10 and drops the lantern.
3. Lantern on the altar, touch the constellations in order: left, right, back, front.
4. Follow Astrid to the lighthouse, kill the purple-eyed zombies at each stop.
5. Jump up the platforms. **Anywhere But Here and Nowhere But There are allowed for there** (script).

- **It is a melee weapon and takes the melee place.** *Ours:* our starting melee weapon sits there too.
- Finishing raises its limit in the Mystery Box by 3 (script).

## Main quest

`script_2809cf61dad1d9aa`, `script_6d876fa941c49c7`, `script_b08cfd938b4688f`, `quest_mq`

1. **Flak gun:** crowbar in the lighthouse. The cargo manifest in the admin room names the right crate; the other three hurt. Load the round and hit the gun with the **Jotunn Star**.
2. **Transmitter** from the robot head at the start, into Tyr's head. Count the blinks: two codes.
3. **Radio tower** in Core Foundry: melt the ice (Molotov, Napalm Burst or the Star), enter both codes. You get the **Wunderbarrage** controller; a new one can be built with salvage.
4. **Three uranium pieces:**
   - Fishing: the glowing fish, then kill the irradiated Ravager.
   - Genetic lab: open the vent, drive the **ARC-XD** in. The lockpick needs electricity: a gun with **Dead Wire**, a Shock Charge or other electric damage (script).
   - Glocke Drop: fill it with kills.
5. **Claw machine** in the Dry Dock, behind rubble that the Wunderbarrage clears: the Atomkraft Core.
6. **Charge the core** at the generator near Quick Revive, carry it over the bridge (no ziplines), a big monster comes.
7. **Dravakar Shard:** its meat onto the fire in the church, feed it during the lockdown.
8. **Sunstone** on the altar, light the fires under the runes in order.
9. Enter the robot, everyone must be ready.

**Boss: Dravakar** (`boss_fight`). Red weak spots, a skull, a freeze that you thaw at fire traps, a last stand with dodging. Max Ammo at the middle trap and random power-ups (script). Cursed has its own loot list for what drops there (script). A **blessing** can lie there as a power-up of its own (`caltheris_blessing`, script).

**Reward:** calling card and the last scene (guides).

## Side quests

All of them need the rule `sideContentEnabled` (script), except fishing.

| Name | How | Reward | Script |
|---|---|---|---|
| **Echoes of the Damned** | As **Richtofen**, from **round 15**, hit the barrel in Core Foundry with **melee** (script). The other operators can't | Dark Ops card, an artifact, loot | `ee_richtofen` |
| **Gnomes** | Hit four gnomes with a bullet from a gun with **Shadow Rift** (script). One is in Building 02, behind the Wunderbarrage rubble | Kneehigh Helm: crouch to become a gnome that shoots by itself. Again for 6000 Essence | `ee_gnomes` |
| **Helmets** | Four helmets with powers. One comes from a **critical kill** of a zombie that wears it; one freezes zombies like Frost Blast (script). One gives better luck at fishing (script) | The helmets | `ee_viking_helmets` |
| **Fishing** | Rod from Fishery Island, a fishing place, react to the bite. Sometimes a zombie bites (script) | Power-ups, scorestreaks, up to three Self-Revives; with the right helmet once a Ray Gun (script). Random Perk is rare | `fergus` |
| **Tyr's head** | Kills in each area light the tubes, then look into the head (script) | Usually Full Power, Bonus Points or Max Armor; sometimes Double Points or Max Ammo; rarely Fire Sale or Random Perk (script) | `ee_robot_head_powerups` |
| **Fishy Fish Bot** | Take the singing fish along, use it in a T.E.D.D. task (script). Steps: not checked | It goes on; five notes with numbers belong to it | `ee_big_mouth` |
| **Dempsey, Nikolai** | Each has a side quest here with a calling card (one guide only) | Calling cards | Not found by name |
| **Song** | Three headphones | "No One There" | shared |

Molotovs, an ARC-XD, a Disciple Injection and a table of equipment lie on the map from the start (script).

## Take care when you change...

- **The melee place and melee weapons:** the Star, Richtofen's barrel, and our own starting weapon all meet here. The Star must still replace what is there.
- **Weapons and perks as a whole:** Richtofen's quest puts away your loadout, perks and field upgrade, and brings them back (script). Don't give weapons or perks during it.
- **Critical kills:** one helmet drops only from one. *Ours:* the Essence for critical melee kills only pays, it does not change the hit.
- **Salvage:** ice blocks drop salvage when you thaw them (`blizzard`, script).
- **Scorestreaks:** ARC-XD, Glocke Drop and Wunderbarrage are quest items here. Limits or prices on scorestreaks touch the main quest.
- **Loot thrown near the gnomes:** one step remembers the last weapon you could drop (`lastdroppableweaponobj`, see NOTES).
