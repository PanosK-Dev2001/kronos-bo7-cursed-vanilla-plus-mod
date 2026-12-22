// Cursed Vanilla Plus (up to v0.3: Cursed Starting Loadout)
// The start of the mod: decides what runs in this match. It changes nothing itself,
// every feature has a file of its own (src/README.md lists the folders).
//
// The rules for which mode gets what: cursed_vanilla_plus_modes.gsc.
// The settings:                       cursed_vanilla_plus_settings.gsc.
// Debug log: cod25/kronos/cursed_vanilla_plus/debug_<mode>.json, written
// by cursed_vanilla_plus_debug_log.gsc.
//
// Naming: everything this mod adds starts with cvp_ (Cursed Vanilla Plus)
// so it never clashes with the game or other mods. Names without cvp_ belong
// to the game or Kronos and are explained where used.

#using scripts\common\system;
// Our own files. Kronos names every mod script custom_scripts\<file>, whatever its folder in src.
#using custom_scripts\cursed_vanilla_plus_settings;
#using custom_scripts\cursed_vanilla_plus_modes;
#using custom_scripts\cursed_vanilla_plus_debug_log;
#using custom_scripts\cursed_vanilla_plus_hud;
#using custom_scripts\cursed_vanilla_plus_starting_weapons;
#using custom_scripts\cursed_vanilla_plus_armor;
#using custom_scripts\cursed_vanilla_plus_weapon_pickup_builds;
#using custom_scripts\cursed_vanilla_plus_bo6_build_reticles;
#using custom_scripts\cursed_vanilla_plus_box_wonder_weapons;
#using custom_scripts\cursed_vanilla_plus_ultra_box_weapons;
#using custom_scripts\cursed_vanilla_plus_power_up_gums;
#using custom_scripts\cursed_vanilla_plus_smoke_grenade;
#using custom_scripts\cursed_vanilla_plus_no_intel;
#using custom_scripts\cursed_vanilla_plus_wunderfizz_round;
#using custom_scripts\cursed_vanilla_plus_pack_a_punch_fix;
#using custom_scripts\cursed_vanilla_plus_ammo_prices;
#using custom_scripts\cursed_vanilla_plus_melee_essence;
#using custom_scripts\cursed_vanilla_plus_rogue_run_unlocks;
#using custom_scripts\cursed_vanilla_plus_rogue_run_no_shops;
#using custom_scripts\cursed_vanilla_plus_rogue_run_power;

#namespace cursed_vanilla_plus;

function private autoexec __init__system__()
{
    system::register( #"cursed_vanilla_plus", undefined, &init, undefined );
}

function init()
{
    cvp_settings::set_all();
    cvp_modes::start();
    cvp_hud::switch_everything_off();
    if ( !cvp_modes::is_zombies_mode() )
    {
        return;
    }
    cvp_debug_log::start_if_enabled();
    cvp_debug_log::add_line( "INIT mode=" + level.cvp_gametype );
    // What the player chose on the lobby's CVP OPTIONS page.
    cvp_debug_log::add_line( "CVP OPTIONS: armor=" + cvp_modes::option( "cvpnoarmor" ) + " hud=" + cvp_modes::option( "cvphud" ) + " wunderfizz=" + cvp_modes::option( "cvpwunderfizz" ) );

    cvp_start_in_every_zombies_mode();
    if ( level.cvp_gametype == level.cvp_mode_rogue_run )
    {
        cvp_start_in_rogue_run();
    }
    if ( cvp_modes::is_cursed_mode() )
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
    level.cvp_build_with_zombie_build_function = &cvp_starting_weapons::build_with_zombie_build;
    cvp_weapon_pickup_builds::start();
    // Your BO6 Zombie Builds keep their reticle (the user, 2026-12-18).
    cvp_bo6_build_reticles::start();
    // The map's own Wonder Weapon in the Mystery Box from the start (the user's decision, 2026-12-16).
    cvp_box_wonder_weapons::start();
    // An ultra rarity gun from BO6 in the Mystery Box, with Carry Forward on (the user,
    // 2026-12-21). It picks its modes itself.
    cvp_ultra_box_weapons::start();
    // GobbleGums that give a power-up drop it in front of you (the user's decision, 2026-12-17).
    cvp_power_up_gums::start();
    // The Smoke Grenade (the user's decision, 2026-12-20).
    cvp_smoke_grenade::start();
    // No Zombies Intel on the maps (the user, 2026-12-20).
    cvp_no_intel::start();
    // Der Wunderfizz at round 25 in Cursed, and in standard with its option (the user,
    // 2026-12-21). In every other mode it only writes the log.
    cvp_wunderfizz_round::start( cvp_modes::wunderfizz_waits_for_our_round() );
    // Tells the HUD files what to show.
    cvp_hud::start();
}

function private cvp_start_in_rogue_run()
{
    cvp_rogue_run_unlocks::start();     // every permanent upgrade (the user, 2026-12-19)
    cvp_rogue_run_no_shops::start();    // no perk machines to buy from (the user, 2026-12-20)
    cvp_rogue_run_power::start();       // the power on at the start on Ashes of the Damned (the user, 2026-12-20)
}

function private cvp_start_in_cursed_modes()
{
    cvp_starting_weapons::start();    // your own pistol and melee
    cvp_armor::start();               // no armor vest at the start
    cvp_ammo_prices::start();         // our own prices at the ammo crate
    cvp_pack_a_punch_fix::start();    // no second gun from the Pack-a-Punch machine
    cvp_melee_essence::start();       // 150 Essence for a critical melee kill
    cvp_box_wonder_weapons::use_standard_weapon_list();    // the box gives the same weapons as in the standard mode
}

// Standard and Survival start without a vest when the player turned the armor option on.
// With the option off, only a saved match whose player has no vest gets the armor part:
// the game's own wall has no price for level 1.
function private cvp_start_armor_in_standard_modes()
{
    if ( !cvp_modes::is_standard_or_survival() )
    {
        return;
    }
    if ( cvp_modes::option( "cvpnoarmor" ) == "1" )
    {
        cvp_armor::start();
        return;
    }
    cvp_armor::start_if_saved_without_vest();
}
