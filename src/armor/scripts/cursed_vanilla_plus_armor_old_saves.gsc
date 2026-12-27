// Cursed Vanilla Plus: a match that was saved without a vest stays playable with the
// armor option off (the user, 2026-12-19). The game has no price for level 1, so its own
// wall shows "0" and sells nothing. When we find a player without a vest, we start the
// armor part after all. Every other match keeps the game's own armor.
//
// Started by the main file, cursed_vanilla_plus.gsc, in standard and Survival matches
// with the option off.

#using scripts\common\callbacks;
#using scripts\common\utility;
#using custom_scripts\cursed_vanilla_plus_debug_log_game;
#using custom_scripts\cursed_vanilla_plus_game_mode_rules;
#using custom_scripts\cursed_vanilla_plus_armor_main;
#using custom_scripts\cursed_vanilla_plus_armor_players_vest_check;
#using custom_scripts\cursed_vanilla_plus_armor_wallbuys;

#namespace cvp_armor_old_saves;

// With the option off the game gives everybody level 1, so a player without a vest can
// only come from such a save. We look for that player, and don't ask the game whether it is
// loading a save: the first version did, and never started (2026-12-19, docs/NOTES.md).
function start()
{
    level.cvp_seconds_until_saved_armor_is_there = 3;    // the game gives the armor a few frames after the spawn
    level.cvp_seconds_to_look_for_missing_vests = 120;    // also players who load slowly
    level.cvp_walls_made_before_start = [];
    level callback::add( "on_variant_wallbuy_spawn", &cvp_note_wall );
    level thread cvp_watch_for_saved_player_without_vest();
}

// self = the new wall. Only written down: the armor part may need it later.
function private cvp_note_wall( params )
{
    if ( cvp_armor_wallbuys::is_armor_wall( self ) )
    {
        level.cvp_walls_made_before_start[ level.cvp_walls_made_before_start.size ] = self;
    }
}

function private cvp_watch_for_saved_player_without_vest()
{
    level endon( #"game_ended" );
    level utility::flag_wait( "begin_round_logic" );
    wait level.cvp_seconds_until_saved_armor_is_there;
    cvp_log_vests_of_players();
    level.cvp_seconds_looked_for_missing_vests = 0;
    while ( level.cvp_seconds_looked_for_missing_vests < level.cvp_seconds_to_look_for_missing_vests )
    {
        if ( cvp_armor_players_vest_check::is_anyone_without_vest() )
        {
            cvp_debug_log_game::add_line( "ARMOR the option is off, but this match was saved without a vest" );
            level.cvp_is_saved_match_rescue = 1;
            cvp_armor_main::start();
            cvp_remember_noted_walls();
            return;
        }
        level.cvp_seconds_looked_for_missing_vests++;
        wait 1;
    }
}

function private cvp_remember_noted_walls()
{
    foreach ( armor_wall in level.cvp_walls_made_before_start )
    {
        if ( isdefined( armor_wall ) )
        {
            cvp_armor_wallbuys::remember_wall( armor_wall, "noted at the start" );
        }
    }
}

function private cvp_log_vests_of_players()
{
    foreach ( player in level.players )
    {
        if ( isdefined( player ) )
        {
            cvp_debug_log_game::add_line( "ARMOR option off, vest of " + cvp_debug_log_game::to_text( player.name ) + ": level=" + cvp_debug_log_game::to_text( player.platecarrierlevel ) + " is text=" + isstring( player.platecarrierlevel ) + " loading a save=" + cvp_game_mode_rules::is_loading_saved_round() );
        }
    }
}
