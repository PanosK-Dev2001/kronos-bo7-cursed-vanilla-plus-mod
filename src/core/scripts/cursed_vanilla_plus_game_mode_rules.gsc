// Cursed Vanilla Plus: which match is this, and what does the mod do in it?
// The names of the game modes, the rules for which mode gets what, and the options of
// the lobby's CVP OPTIONS page, which some of those rules ask for.
// Only answers questions, as cvp_game_mode_rules::<function>(). Changes nothing in the game.

#using scripts\common\utility;
#using scripts\mp\common\utility\game_utility;

#namespace cvp_game_mode_rules;

// Called by init() in the main file, cursed_vanilla_plus.gsc, before anything asks.
function start()
{
    // CONSTANTS (GSC has no const keyword: these are set once here and never changed)
    // The game's own names of its modes, confirmed in-game.
    level.cvp_mode_cursed = "zm_rb_r_mod";
    level.cvp_mode_cursed_survival = "zm_rb_r_mod_survival";
    level.cvp_mode_mister_peeks_mayhem = "zm_rb_rh_mod";
    level.cvp_mode_standard = "zm_rb";    // this one and the next: only with an option of the CVP OPTIONS page
    level.cvp_mode_survival = "zm_rb_survival";
    level.cvp_mode_directed = "zm_guided";    // always the game's own HUD, whatever the options say
    level.cvp_mode_rogue_run = "zm_rb_echo";    // the HUD option counts here too, the armor option never
    level.cvp_mode_starting_room = "zm_rb_startroom";    // the HUD and Wunderfizz options count here, the armor and zombie drops options never
    level.cvp_zombies_mode_marker = "zm_";    // every Zombies gametype has it (zm_rb is the standard mode); Multiplayer ones do not

    level.cvp_gametype = game_utility::getgametype();
}

function is_zombies_mode()
{
    return isstring( level.cvp_gametype ) && issubstr( level.cvp_gametype, level.cvp_zombies_mode_marker );
}

function is_standard_or_survival()
{
    return level.cvp_gametype == level.cvp_mode_standard || level.cvp_gametype == level.cvp_mode_survival;
}

// The modes where the HUD option decides: standard, Survival, Rogue Run and Starting Room (the user, 2026-12-19 and 2026-12-20).
function hud_option_decides()
{
    return is_standard_or_survival()
        || level.cvp_gametype == level.cvp_mode_rogue_run
        || level.cvp_gametype == level.cvp_mode_starting_room;
}

// Always in the Cursed modes, in standard, Survival, Rogue Run and Starting Room with the HUD option, nowhere else.
function shows_our_hud()
{
    if ( is_cursed_mode() )
    {
        return 1;
    }
    return hud_option_decides() && option( "cvphud" ) == "1";
}

// Directed always, whatever the options say (the user, 2026-12-19); standard,
// Survival, Rogue Run and Starting Room with the HUD option off.
function shows_game_hud()
{
    if ( level.cvp_gametype == level.cvp_mode_directed )
    {
        return 1;
    }
    return hud_option_decides() && !shows_our_hud();
}

// Cursed always, standard and Starting Room (the user, 2026-12-26) with the option on. By name, not
// is_cursed_mode(): Cursed Survival and Mister Peeks Mayhem have Der Wunderfizz from the start and keep it (the user, 2026-12-21).
function wunderfizz_waits_for_our_round()
{
    if ( level.cvp_gametype == level.cvp_mode_cursed )
    {
        return 1;
    }
    return ( level.cvp_gametype == level.cvp_mode_standard || level.cvp_gametype == level.cvp_mode_starting_room ) && option( "cvpwunderfizz" ) == "1";
}

// No lethals, tacticals and scorestreaks from killed zombies: always in the Cursed modes, in standard and Survival
// with the option on. Never in Directed, Rogue Run and Starting Room: the shops of Rogue Run are off and no map has
// a workbench at spawn, so zombies are the way to get equipment there (the user, 2026-12-26 and 2026-12-27).
function zombies_drop_no_equipment()
{
    if ( is_cursed_mode() )
    {
        return 1;
    }
    return is_standard_or_survival() && option( "cvpdrops" ) == "1";
}

// The CVP Unlocks, switches in the debug options of the settings (the user, 2026-12-28). Unlike the options below
// they are on until the player turns them off. The menu keeps both in the same place.
function is_intel_unlocked()
{
    return option( "cvpintel" ) != "0";
}

// "Unlock Rogue Run Rewards": "0" is Off, "1" On, "2" Custom.
function are_rogue_run_rewards_unlocked()
{
    return option( "cvproguerun" ) != "0";
}

// One of the eight. place: 0 to 7, in the order of the switches under Show More in the menu. With Custom the menu
// keeps a list such as "1,0,1,1,0,1,1,1"; without a list all of them are on.
function is_rogue_run_reward_unlocked( place )
{
    if ( option( "cvproguerun" ) != "2" )
    {
        return are_rogue_run_rewards_unlocked();
    }
    switches = strtok( option( "cvproguemix" ), "," );
    return !isdefined( switches[ place ] ) || switches[ place ] != "0";
}

// An option of the lobby's CVP OPTIONS page: "1", "0", or "none" when it was never used.
// The menu keeps it as an entry "name=value" in the settings of Kronos's BO6 builds:
// cursed_vanilla_plus_lobby_cvp_options_post.lua.
function option( name )
{
    for ( index = 0; index < level.cvp_bo6_setting_count; index++ )
    {
        setting_name = index == 0 ? level.cvp_bo6_setting_name : level.cvp_bo6_setting_name + index;
        foreach ( entry in strtok( getdvar( setting_name, "" ), ";" ) )
        {
            parts = strtok( entry, "=" );
            if ( parts.size == 2 && parts[0] == name )
            {
                return parts[1];
            }
        }
    }
    return "none";
}

function is_cursed_mode()
{
    mode = level.cvp_gametype;
    return mode == level.cvp_mode_cursed
        || mode == level.cvp_mode_cursed_survival
        || mode == level.cvp_mode_mister_peeks_mayhem;
}

// True while a saved match is being loaded: players then get back what they had. The game
// says so only early in the match.
function is_loading_saved_round()
{
    return utility::issharedfuncdefined( #"zombie", #"is_loading_saved_round" ) && istrue( utility::callsharedfunc( #"zombie", #"is_loading_saved_round" ) );
}
