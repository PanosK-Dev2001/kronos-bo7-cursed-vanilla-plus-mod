// Cursed Vanilla Plus: Der Wunderfizz comes at round 25, as in BO6.
// Der Wunderfizz is the machine that sells every perk. In BO7 it comes at round 20, or
// as soon as the team has bought 3 perks plus one for each player. Here it comes at
// round 25, however many perks were bought (the user's decision, 2026-12-21).
//
// How (public copy of perk_machines.gsc): the place of the machine waits in a loop
// until the round is high enough, or until enough perks were bought. Only then come
// the sound, the effect and the machine. Both limits are in the rules of the mode, so
// we change those two numbers once, before the first round, and the game does the rest.
//
// Left alone on purpose:
//  - level.var_865fa84b8f7cc220 (hashed name), the game's "enough perks bought" mark. The boss
//    rush on Rex Infernus sets it itself to bring the machine at once.
//  - Modes where the machine does not wait: Survival, Cursed Survival, Mister Peeks Mayhem
//    and Directed have it from the start. In Survival it is the only perk machine.
//
// Cursed always, standard and Starting Room with the option of the CVP OPTIONS page: the rule
// wunderfizz_waits_for_our_round() in cursed_vanilla_plus_game_mode_rules.gsc.
//
// The log says in every Zombies mode which limits the match has, and in which round
// the machine came.
//
// Started by the main file, cursed_vanilla_plus.gsc.

#using scripts\common\utility;
#using custom_scripts\cursed_vanilla_plus_debug_log_game;

#namespace cvp_wunderfizz_spawn_round;

// Called once by init() in the main file, in every Zombies mode.
// use_our_round: 1 = Der Wunderfizz comes at our round, 0 = only write the log.
function start( use_our_round )
{
    // CONSTANTS (set once here and never changed)
    level.cvp_wunderfizz_perks_out_of_reach = 100;    // bought perks that would bring it early; the game adds one per player
    level.cvp_seconds_between_wunderfizz_checks = 1;  // for the log only

    if ( !isdefined( level.gametypebundle ) )
    {
        cvp_debug_log_game::add_line( "WUNDERFIZZ ERROR: the rules of the mode are not there yet, nothing changed" );
        return;
    }
    cvp_log_limits( "game's own" );
    if ( istrue( use_our_round ) && level.cvp_wunderfizz_round > 0 )
    {
        cvp_set_our_limits();
    }
    level thread cvp_log_when_it_comes();
}

// level.gametypebundle: the game's rules of this mode. Hashed names:
//   var_c0e626638c3cdd4c   the machine waits; without it, it is there from the start
//   var_7910192e66e7774c   the round it comes in (20)
//   var_d2a7b8fafa40d741   the perks to buy before it comes early, plus one per player (3).
//                          Never 0: the game then stops counting them for the saved match
function private cvp_set_our_limits()
{
    if ( !istrue( level.gametypebundle.var_c0e626638c3cdd4c ) )
    {
        cvp_debug_log_game::add_line( "WUNDERFIZZ does not wait in this mode, nothing changed" );
        return;
    }
    level.gametypebundle.var_7910192e66e7774c = level.cvp_wunderfizz_round;
    level.gametypebundle.var_d2a7b8fafa40d741 = level.cvp_wunderfizz_perks_out_of_reach;
    cvp_log_limits( "ours" );
}

// ---------------------------------------------------------------------
// For the log only
// ---------------------------------------------------------------------

function private cvp_log_limits( whose )
{
    cvp_debug_log_game::add_line( "WUNDERFIZZ limits, " + whose + ": waits=" + cvp_debug_log_game::to_text( level.gametypebundle.var_c0e626638c3cdd4c ) + " round=" + cvp_debug_log_game::to_text( level.gametypebundle.var_7910192e66e7774c ) + " perks=" + cvp_debug_log_game::to_text( level.gametypebundle.var_d2a7b8fafa40d741 ) );
}

// One line when the match has started, with the limits as they are then, and one
// for each Der Wunderfizz that comes (Rex Infernus has two).
function private cvp_log_when_it_comes()
{
    level endon( #"game_ended" );
    level utility::flag_wait( "StartGameTypeCallbackFinished" );    // the game's flag: the mode is set up, the machine starts to wait
    cvp_log_limits( "at the start of the match" );
    while ( true )
    {
        cvp_log_new_machines();
        wait level.cvp_seconds_between_wunderfizz_checks;
    }
}

// level.a_s_perk_machines: the game's list of perk machine spots. Der Wunderfizz's spot is
// in it from the start; the machine itself, mdl_perk_machine, is made when it comes.
function private cvp_log_new_machines()
{
    if ( !isdefined( level.a_s_perk_machines ) )
    {
        return;
    }
    foreach ( perk_machine_spot in level.a_s_perk_machines )
    {
        if ( !istrue( perk_machine_spot.is_wunderfizz ) || istrue( perk_machine_spot.cvp_logged_as_there ) )
        {
            continue;
        }
        if ( !isdefined( perk_machine_spot.mdl_perk_machine ) )
        {
            continue;
        }
        perk_machine_spot.cvp_logged_as_there = 1;
        cvp_debug_log_game::add_line( "WUNDERFIZZ is there: round=" + cvp_round_text() + " perks bought=" + cvp_debug_log_game::to_text( level.var_af8e5ce115d7696f ) + " game's mark for enough perks=" + cvp_debug_log_game::to_text( level.var_865fa84b8f7cc220 ) + " at " + cvp_debug_log_game::to_text( perk_machine_spot.origin ) );
    }
}

// level.var_6781718da4f78d1c (hashed name): the game's state of the rounds.
function private cvp_round_text()
{
    if ( !isdefined( level.var_6781718da4f78d1c ) )
    {
        return "undefined";
    }
    return cvp_debug_log_game::to_text( level.var_6781718da4f78d1c.roundnumber );
}
