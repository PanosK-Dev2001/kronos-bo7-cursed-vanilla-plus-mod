// Cursed Vanilla Plus: every setting of the game scripts, in one place.
// Change a number here, deploy, and start a new match. Most settings are 1 (on) or
// 0 (as Black Ops 7 has it). The prices of the armor and the ammo crate stand in their
// own files: cursed_vanilla_plus_armor_prices.gsc and cursed_vanilla_plus_ammo_crate_prices.gsc.

#namespace cvp_settings;

// Called first by init() in the main file, cursed_vanilla_plus.gsc.
function set_all()
{
    level.cvp_debug = 1;    // 1 = write cod25/kronos/cursed_vanilla_plus/debug_<mode>.json
    level.cvp_self_revive_icon_on_portrait = 1;    // 1 = the self-revive icon sits on the character portrait, 0 = next to the armor plates
    level.cvp_show_only_area_name = 1;    // 1 = hide the compass and show the name of an area when you enter it, 0 = the normal compass
    level.cvp_bright_weapon_slot_numerals = 1;    // 1 = the Roman numeral boxes I and II beside the ammo get the bright colour piece box III has, 0 = as the game draws them
    level.cvp_critical_melee_kill_essence = 150;    // Essence for a critical melee kill (before Double Points); Cursed gives 130 like any melee kill
    level.cvp_power_up_gums_drop_in_front = 1;    // 1 = GobbleGums like Kill Joy drop their power-up in front of you (as in BO6), 0 = it starts at once
    level.cvp_picked_up_weapons_use_zombie_build = 1;    // 1 = a weapon you pick up from the ground comes with your Zombie Build
    level.cvp_box_drops_use_zombie_build = 1;    // 1 = a weapon you knock out of the Mystery Box lies on the ground with your Zombie Build, 0 = with attachments of the game
    level.cvp_bo6_build_reticles = 1;    // 1 = BO6 weapons from the box, walls and ground get the reticle of your Zombie Build, 0 = the optic's normal one
    level.cvp_bo6_starting_weapon_reticle = 1;    // 1 = also the BO6 weapon you start with, some seconds into the match (needs the line above), 0 = only after you drop it and pick it up
    level.cvp_box_map_wonder_weapons = 1;    // 1 = the Mystery Box can give the map's own Wonder Weapon before its quest is done
    level.cvp_box_weapon_starts_paradox_upgrade = 1;    // 1 = on Paradox Junction, holding its Wonder Weapon from the box starts its upgrade; you can build a second one until the upgrade needs the workbench (needs the line above)
    level.cvp_box_survival_only_ray_guns = 1;    // 1 = in Survival the box keeps the map's own Wonder Weapon out: Ray Gun and Ray Gun Mark II only (not with Mister Peeks Mayhem)
    level.cvp_box_same_weapons_as_standard = 1;    // 1 = in Cursed the box gives the same weapons as in the standard mode (Cursed adds the Ballistic Knife)
    level.cvp_rogue_run_all_upgrades = 1;    // 1 = in Rogue Run you own all eight permanent upgrades from the first match
    level.cvp_rogue_run_no_perk_machines = 1;    // 1 = in Rogue Run a perk machine that switches itself on again is switched off: perks come from the rewards only
    level.cvp_rogue_run_power_on_at_start = 1;    // 1 = Rogue Run on Ashes of the Damned starts with all three generators on (needs the line above)
    level.cvp_smoke_grenade = 1;    // 1 = the Smoke Grenade drops from zombies and is sold at the workbench
    level.cvp_mayhem_starting_equipment = 1;    // 1 = with Mister Peeks Mayhem you start with your loadout's lethal and tactical, 0 = two Frags as in Cursed
    level.cvp_no_intel_on_maps = 1;    // 1 = no audio logs, documents and artifacts on the maps, 0 = the ones you have not found
    level.cvp_wunderfizz_round = 25;    // Der Wunderfizz comes at this round, however many perks you buy, in Cursed (standard and Starting Room: only with the option), 0 = as the game has it: round 20 or enough bought perks
    level.cvp_zombie_drops_no_equipment = 1;    // 1 = killed zombies drop no lethals, tacticals and scorestreaks in the Cursed modes (standard and Survival: only with the option), 0 = the game's own drops in every mode
    level.cvp_stopped_drops_to_salvage_percent = 50;    // this many in 100 of the drops stopped that way become a salvage pile, the others leave nothing
    level.cvp_ultra_box_weapons = 1;    // 1 = with Carry Forward on, the Mystery Box can give an ultra rarity BO6 gun on Ashes of the Damned, Astra Malorum and Paradox Junction
    // How often a spin of the Mystery Box gives that gun, in percent (the user's decision, 2026-12-29:
    // a bit easier to get, but not easy)
    level.cvp_ultra_chance_early_rounds = 3;    // rounds 1 to 15
    level.cvp_ultra_chance_middle_rounds = 4;    // rounds 16 to 35
    level.cvp_ultra_chance_later_rounds = 5;    // from round 36
    // Damage of these guns, times what the game gives them by itself: 2 is about 2.5 times the
    // legendary version (the user's decision, 2026-12-22: stronger than legendary, not better than
    // the Wonder Weapon), 2.5 about 3 times, 1 about 1.2 times.
    level.cvp_ultra_damage_commando = 2;    // XM4 on Ashes of the Damned: Commando, Pack-a-Punched Predator
    level.cvp_ultra_damage_unbalanced = 2;    // Maelstrom on Astra Malorum: Unbalanced, Pack-a-Punched Patch Pending
    level.cvp_ultra_damage_galils_wrath = 2;    // Krig C on Paradox Junction: Galil's Wrath, Pack-a-Punched Lamentation II

    // Timings that several files use (set once here and never changed).
    level.cvp_swap_window_seconds = 5;                       // only the first 1911 / knife within 5 s of spawning is swapped
    level.cvp_max_frames_waiting_for_game_hook = 600;        // how long to wait for a function or value of the game to exist
    level.cvp_seconds_per_script_frame = 0.05;               // the shortest wait of a game script

    // Rarities of a weapon, the game's own numbers (6 is a Wonder Weapon).
    level.cvp_rarity_legendary = 4;
    level.cvp_rarity_ultra = 5;

    // Kronos keeps its BO6 Zombie Builds in settings (dvars) called kronos_bo6_zmb, kronos_bo6_zmb1, up to 39.
    // Our lobby options stand there too.
    level.cvp_bo6_setting_name = "kronos_bo6_zmb";
    level.cvp_bo6_setting_count = 40;
}
