// Cursed Vanilla Plus: our own prices at the ammo crate.
// Ammo costs more the higher the weapon's Pack-a-Punch level is, and Mister
// Peeks Mayhem is cheaper than the other Cursed modes. The game works the same
// way, with other numbers. We only replace those numbers: the crate still picks
// the right one and does the selling.
//
// Only the ammo crate. Ammo bought from a weapon on the wall has prices of its
// own, which stay as the game has them.
//
// Started by the main file, cursed_vanilla_plus.gsc.

#using custom_scripts\cursed_vanilla_plus_debug_log_game;
#using custom_scripts\cursed_vanilla_plus_mister_peeks_mayhem_enabled;

#namespace cvp_ammo_crate_prices;

// Called once by init() in the main file, in the Cursed modes only.
function start()
{
    // CONSTANTS (set once here and never changed)
    level.cvp_max_seconds_waiting_for_ammo_prices = 60;

    level thread cvp_set_ammo_prices();
}

function private cvp_choose_ammo_prices()
{
    // SETTINGS (Essence)
    if ( cvp_mister_peeks_mayhem_enabled::is_on() )
    {
        level.cvp_ammo_price_not_upgraded = 500;
        level.cvp_ammo_price_pap_1 = 1000;
        level.cvp_ammo_price_pap_2 = 2500;
        level.cvp_ammo_price_pap_3 = 5000;
        level.cvp_ammo_price_pap_4 = 10000;
        level.cvp_ammo_price_wonder_weapon = 10000;    // at every Pack-a-Punch level
    }
    else
    {
        level.cvp_ammo_price_not_upgraded = 1000;
        level.cvp_ammo_price_pap_1 = 2500;
        level.cvp_ammo_price_pap_2 = 5000;
        level.cvp_ammo_price_pap_3 = 7500;
        level.cvp_ammo_price_pap_4 = 10000;
        level.cvp_ammo_price_wonder_weapon = 10000;    // at every Pack-a-Punch level, the same as in the game
    }
}

// level._ammo_cache_info: the game's settings of the ammo crates, made when the
// match loads. The price fields:
//   a normal weapon   .cost, then GAME_AMMO_PRICE_PAP_1 to _PAP_4
//   a Wonder Weapon   GAME_AMMO_PRICE_WONDER_WEAPON, then GAME_AMMO_PRICE_WONDER_WEAPON_PAP_1 to _PAP_4
function private cvp_set_ammo_prices()
{
    level endon( #"game_ended" );
    for ( second = 0; second < level.cvp_max_seconds_waiting_for_ammo_prices && !isdefined( level._ammo_cache_info ); second++ )
    {
        wait 1;
    }
    if ( !isdefined( level._ammo_cache_info ) )
    {
        cvp_debug_log_game::add_line( "AMMO crate prices never appeared, our prices are not set" );
        return;
    }
    cvp_choose_ammo_prices();
    cvp_debug_log_game::add_line( "AMMO Mister Peeks Mayhem on=" + cvp_mister_peeks_mayhem_enabled::is_on() + ", mode=" + level.cvp_gametype );
    cvp_log_ammo_prices( "the game's" );

    level._ammo_cache_info.cost = level.cvp_ammo_price_not_upgraded;
    level._ammo_cache_info.GAME_AMMO_PRICE_PAP_1 = level.cvp_ammo_price_pap_1;
    level._ammo_cache_info.GAME_AMMO_PRICE_PAP_2 = level.cvp_ammo_price_pap_2;
    level._ammo_cache_info.GAME_AMMO_PRICE_PAP_3 = level.cvp_ammo_price_pap_3;
    level._ammo_cache_info.GAME_AMMO_PRICE_PAP_4 = level.cvp_ammo_price_pap_4;

    level._ammo_cache_info.GAME_AMMO_PRICE_WONDER_WEAPON = level.cvp_ammo_price_wonder_weapon;
    level._ammo_cache_info.GAME_AMMO_PRICE_WONDER_WEAPON_PAP_1 = level.cvp_ammo_price_wonder_weapon;
    level._ammo_cache_info.GAME_AMMO_PRICE_WONDER_WEAPON_PAP_2 = level.cvp_ammo_price_wonder_weapon;
    level._ammo_cache_info.GAME_AMMO_PRICE_WONDER_WEAPON_PAP_3 = level.cvp_ammo_price_wonder_weapon;
    level._ammo_cache_info.GAME_AMMO_PRICE_WONDER_WEAPON_PAP_4 = level.cvp_ammo_price_wonder_weapon;

    cvp_log_ammo_prices( "now" );
}

// One line per weapon kind: the prices from "not upgraded" to Pack-a-Punch 4.
function private cvp_log_ammo_prices( whose )
{
    cvp_debug_log_game::add_line( "AMMO crate prices, " + whose + ": "
        + cvp_debug_log_game::to_text( level._ammo_cache_info.cost ) + ", "
        + cvp_debug_log_game::to_text( level._ammo_cache_info.GAME_AMMO_PRICE_PAP_1 ) + ", "
        + cvp_debug_log_game::to_text( level._ammo_cache_info.GAME_AMMO_PRICE_PAP_2 ) + ", "
        + cvp_debug_log_game::to_text( level._ammo_cache_info.GAME_AMMO_PRICE_PAP_3 ) + ", "
        + cvp_debug_log_game::to_text( level._ammo_cache_info.GAME_AMMO_PRICE_PAP_4 ) );
    cvp_debug_log_game::add_line( "AMMO crate prices of Wonder Weapons, " + whose + ": "
        + cvp_debug_log_game::to_text( level._ammo_cache_info.GAME_AMMO_PRICE_WONDER_WEAPON ) + ", "
        + cvp_debug_log_game::to_text( level._ammo_cache_info.GAME_AMMO_PRICE_WONDER_WEAPON_PAP_1 ) + ", "
        + cvp_debug_log_game::to_text( level._ammo_cache_info.GAME_AMMO_PRICE_WONDER_WEAPON_PAP_2 ) + ", "
        + cvp_debug_log_game::to_text( level._ammo_cache_info.GAME_AMMO_PRICE_WONDER_WEAPON_PAP_3 ) + ", "
        + cvp_debug_log_game::to_text( level._ammo_cache_info.GAME_AMMO_PRICE_WONDER_WEAPON_PAP_4 ) );
}
