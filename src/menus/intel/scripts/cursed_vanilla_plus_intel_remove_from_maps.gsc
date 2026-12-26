// Cursed Vanilla Plus: no Zombies Intel lying on the maps (audio logs, documents,
// artifacts), in every Zombies mode (the user, 2026-12-20). The menu shows all of it as
// found: cursed_vanilla_plus_intel_unlocked_in_menus_post.lua.
//
// How (public copy of the game's scripts, zombie_intel.gsc and intel.gsc):
//  - Before the game puts a piece on the map, shows its button or hands one out, it asks
//    for each player: do you have this piece already? All of that goes through one shared
//    function, which reads the player's save. Ours says yes, for every piece.
//  - The game also has a list of the places for intel. Pieces that are built into a map
//    are shown without that question, so we empty the list before the first round.
//
// For the match you are a player who found everything, which the game knows how to handle.
// Quests give intel as an extra and never wait for it, so they work as always; only
// their audio log is not handed out. Nothing is written to the save: without this file
// the pieces you have not found are back.
//
// Started by the main file, cursed_vanilla_plus.gsc.

#using scripts\common\utility;
#using custom_scripts\cursed_vanilla_plus_debug_log_game;

#namespace cvp_intel_remove_from_maps;

// Called once by init() in the main file, in every Zombies mode.
function start()
{
    if ( !istrue( level.cvp_no_intel_on_maps ) )
    {
        return;
    }
    level thread cvp_take_over_question();
}

// The game registers its function in a later step of the match load than our start(), and
// puts the intel on the map after that, when the first round begins or a player spawns.
function private cvp_take_over_question()
{
    level.cvp_frames_waited_for_intel = 0;
    while ( !utility::issharedfuncdefined( #"intel", #"get_intel_collected" ) )
    {
        if ( level.cvp_frames_waited_for_intel >= level.cvp_max_frames_waiting_for_game_hook )
        {
            cvp_debug_log_game::add_line( "INTEL question not found: this mode has no intel" );
            return;
        }
        level.cvp_frames_waited_for_intel++;
        waitframe();
    }
    utility::registersharedfunc( #"intel", #"get_intel_collected", &cvp_has_intel );

    // level.var_d269a296de42db6b (hashed name): the game's list of places for intel.
    places = isdefined( level.var_d269a296de42db6b ) ? level.var_d269a296de42db6b.size : 0;
    level.var_d269a296de42db6b = [];
    cvp_debug_log_game::add_line( "INTEL off, places emptied=" + places + ", frames waited=" + level.cvp_frames_waited_for_intel );
}

// self = the player, intel_name = the piece. Replaces the game's look in the save.
function private cvp_has_intel( intel_name )
{
    return 1;
}
