// Cursed Vanilla Plus (up to v0.3: Cursed Starting Loadout)
// The start of the mod: decides what runs in this match. It changes nothing itself,
// every feature has a file of its own (src/README.md lists the folders).
//
// The rules for which mode gets what: cursed_vanilla_plus_game_mode_rules.gsc.
// The settings:                       cursed_vanilla_plus_settings.gsc.
// Debug log: cod25/kronos/cursed_vanilla_plus/debug_<mode>.json, written
// by cursed_vanilla_plus_debug_log_game.gsc.
//
// Naming: everything this mod adds starts with cvp_ (Cursed Vanilla Plus)
// so it never clashes with the game or other mods. Names without cvp_ belong
// to the game or Kronos and are explained where used.

#using scripts\common\system;
// Our own files. Kronos names every mod script custom_scripts\<file>, whatever its folder in src.
#using custom_scripts\cursed_vanilla_plus_settings;
#using custom_scripts\cursed_vanilla_plus_game_mode_rules;
#using custom_scripts\cursed_vanilla_plus_debug_log_game;
#using custom_scripts\cursed_vanilla_plus_hud_switches;
#using custom_scripts\cursed_vanilla_plus_starting_pistol_and_melee;
#using custom_scripts\cursed_vanilla_plus_armor_main;
#using custom_scripts\cursed_vanilla_plus_armor_old_saves;
#using custom_scripts\cursed_vanilla_plus_weapon_pickup_zombie_builds;
#using custom_scripts\cursed_vanilla_plus_mystery_box_drop_zombie_builds;
#using custom_scripts\cursed_vanilla_plus_bo6_zombie_build_reticles;
#using custom_scripts\cursed_vanilla_plus_mystery_box_wonder_weapons;
#using custom_scripts\cursed_vanilla_plus_mystery_box_standard_weapons;
#using custom_scripts\cursed_vanilla_plus_paradox_junction_wonder_weapon_quest;
#using custom_scripts\cursed_vanilla_plus_mystery_box_ultra_guns;
#using custom_scripts\cursed_vanilla_plus_gobblegum_power_up_drops;
#using custom_scripts\cursed_vanilla_plus_zombie_drops;
#using custom_scripts\cursed_vanilla_plus_smoke_grenade_drops;
#using custom_scripts\cursed_vanilla_plus_smoke_grenade_workbench;
#using custom_scripts\cursed_vanilla_plus_smoke_grenade_medal;
#using custom_scripts\cursed_vanilla_plus_intel_remove_from_maps;
#using custom_scripts\cursed_vanilla_plus_wunderfizz_spawn_round;
#using custom_scripts\cursed_vanilla_plus_pack_a_punch_mayhem_fixes;
#using custom_scripts\cursed_vanilla_plus_ammo_crate_prices;
#using custom_scripts\cursed_vanilla_plus_melee_critical_kill_essence;
#using custom_scripts\cursed_vanilla_plus_rogue_run_all_upgrades;
#using custom_scripts\cursed_vanilla_plus_rogue_run_disable_perk_machines;
#using custom_scripts\cursed_vanilla_plus_rogue_run_power_on;

#namespace cursed_vanilla_plus;

function private autoexec __init__system__()
{
    system::register( #"cursed_vanilla_plus", undefined, &init, undefined );
}

function init()
{
    cvp_settings::set_all();
    cvp_game_mode_rules::start();
    cvp_hud_switches::switch_everything_off();
    if ( !cvp_game_mode_rules::is_zombies_mode() )
    {
        return;
    }
    cvp_debug_log_game::start_if_enabled();
    cvp_debug_log_game::add_line( "INIT mode=" + level.cvp_gametype );
    // What the player chose on the lobby's CVP OPTIONS page.
    cvp_debug_log_game::add_line( "CVP OPTIONS: armor=" + cvp_game_mode_rules::option( "cvpnoarmor" ) + " hud=" + cvp_game_mode_rules::option( "cvphud" ) + " wunderfizz=" + cvp_game_mode_rules::option( "cvpwunderfizz" ) + " drops=" + cvp_game_mode_rules::option( "cvpdrops" ) );

    cvp_debug_log_game::add_line( "CVP UNLOCKS: intel=" + cvp_game_mode_rules::option( "cvpintel" ) + " rogue_run=" + cvp_game_mode_rules::option( "cvproguerun" ) + " rogue_run_mix=" + cvp_game_mode_rules::option( "cvproguemix" ) );

    cvp_start_in_every_zombies_mode();
    if ( level.cvp_gametype == level.cvp_mode_rogue_run )
    {
        cvp_start_in_rogue_run();
    }
    if ( cvp_game_mode_rules::is_cursed_mode() )
    {
        cvp_start_in_cursed_modes();
    }
    else
    {
        cvp_start_armor_in_standard_modes();
    }
}

function private cvp_start_in_every_zombies_mode()
{
    // Weapons from the ground use your full Zombie Build (the user's decision, 2026-12-15).
    // They are built the same way as the starting weapons.
    level.cvp_build_with_zombie_build_function = &cvp_starting_pistol_and_melee::build_with_zombie_build;
    cvp_weapon_pickup_zombie_builds::start();
    // A weapon you knock out of the Mystery Box lies there with your build too (the user, 2026-12-29).
    cvp_mystery_box_drop_zombie_builds::start();
    // Your BO6 Zombie Builds keep their reticle (the user, 2026-12-18).
    cvp_bo6_zombie_build_reticles::start();
    // The map's own Wonder Weapon in the Mystery Box from the start (the user's decision, 2026-12-16).
    cvp_mystery_box_wonder_weapons::start();
    // On Paradox Junction, holding it starts its upgrade (the user, 2026-12-21).
    cvp_paradox_junction_wonder_weapon_quest::start();
    // An ultra rarity gun from BO6 in the Mystery Box, with Carry Forward on (the user,
    // 2026-12-21). It picks its modes itself.
    cvp_mystery_box_ultra_guns::start();
    // GobbleGums that give a power-up drop it in front of you (the user's decision, 2026-12-17).
    cvp_gobblegum_power_up_drops::start();
    // No equipment from killed zombies in the Cursed modes, elsewhere with the option (the user,
    // 2026-12-26). In every other mode it only writes the log. Before the Smoke Grenade part.
    cvp_zombie_drops::start( cvp_game_mode_rules::zombies_drop_no_equipment() );
    // The Smoke Grenade (the user's decision, 2026-12-20).
    cvp_smoke_grenade_drops::start();
    cvp_smoke_grenade_workbench::start();
    cvp_smoke_grenade_medal::start();
    // No Zombies Intel on the maps (the user, 2026-12-20), unless the player turned its unlock off (the user, 2026-12-28).
    if ( cvp_game_mode_rules::is_intel_unlocked() )
    {
        cvp_intel_remove_from_maps::start();
    }
    // Der Wunderfizz at round 25 in Cursed, and in standard and Starting Room with its option
    // (the user, 2026-12-21 and 2026-12-26). In every other mode it only writes the log.
    cvp_wunderfizz_spawn_round::start( cvp_game_mode_rules::wunderfizz_waits_for_our_round() );
    // Tells the HUD files what to show.
    cvp_hud_switches::start();
}

function private cvp_start_in_rogue_run()
{
    // Every permanent upgrade (the user, 2026-12-19), unless the player turned that unlock off (the user, 2026-12-28).
    if ( cvp_game_mode_rules::are_rogue_run_rewards_unlocked() )
    {
        cvp_rogue_run_all_upgrades::start();
    }
    cvp_rogue_run_disable_perk_machines::start();    // no perk machines to buy from (the user, 2026-12-20)
    cvp_rogue_run_power_on::start();       // the power on at the start on Ashes of the Damned (the user, 2026-12-20)
}

function private cvp_start_in_cursed_modes()
{
    cvp_starting_pistol_and_melee::start();    // your own pistol and melee
    cvp_armor_main::start();               // no armor vest at the start
    cvp_ammo_crate_prices::start();         // our own prices at the ammo crate
    cvp_pack_a_punch_mayhem_fixes::start();    // no second gun from the Pack-a-Punch machine
    cvp_melee_critical_kill_essence::start();       // 150 Essence for a critical melee kill
    cvp_mystery_box_standard_weapons::start();    // the box gives the same weapons as in the standard mode
}

// Standard and Survival start without a vest when the player turned the armor option on.
// With the option off, only a saved match whose player has no vest gets the armor part:
// the game's own wall has no price for level 1.
function private cvp_start_armor_in_standard_modes()
{
    if ( !cvp_game_mode_rules::is_standard_or_survival() )
    {
        return;
    }
    if ( cvp_game_mode_rules::option( "cvpnoarmor" ) == "1" )
    {
        cvp_armor_main::start();
        return;
    }
    cvp_armor_old_saves::start();
}
