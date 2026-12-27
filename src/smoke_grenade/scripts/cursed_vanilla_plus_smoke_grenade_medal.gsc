// Cursed Vanilla Plus: the "Smoked Out" medal, for 5 kills in one smoke.
// The game counts the kills, but leaves this one medal out in standard and Cursed.
// (Cursed shows no medals at all.) Its place on the Medal Collection screen:
// cursed_vanilla_plus_smoke_grenade_medal_tile_post.lua.
//
// Started by the main file, cursed_vanilla_plus.gsc.

#using scripts\mp\events;
#using custom_scripts\cursed_vanilla_plus_debug_log_game;

#namespace cvp_smoke_grenade_medal;

// Called once by init() in the main file, in every Zombies mode.
function start()
{
    if ( !istrue( level.cvp_smoke_grenade ) )
    {
        return;
    }
    // CONSTANTS (set once here and never changed)
    level.cvp_max_frames_waiting_for_medals = 600;
    level.cvp_smoke_medal_xp = 25;
    level thread cvp_bring_back_smoked_out_medal();
}

// Gives the game the missing entry of the medal, the same as the one of the "Popcorn" medal
// with the picture and text of "Smoked Out".
//   level.GAME_MEDALS_LEFT_OUT   the medals this mode leaves out
//   level.GAME_MEDALS            the medals this mode has
//   GAME_READ_MEDAL_ENTRY        reads one entry of the game's medal list
//   entry.GAME_SHOW_MEDAL        show it on the screen
function private cvp_bring_back_smoked_out_medal()
{
    frames_waited = 0;
    while ( !istrue( level.GAME_MEDALS[ #"medal_popcorn" ] ) )
    {
        if ( frames_waited >= level.cvp_max_frames_waiting_for_medals )
        {
            cvp_debug_log_game::add_line( "SMOKE medal: this mode has no equipment medals" );
            return;
        }
        frames_waited++;
        waitframe();
    }
    if ( istrue( level.GAME_MEDALS[ #"medal_smokedout" ] ) )
    {
        cvp_debug_log_game::add_line( "SMOKE medal: the game has it" );
        return;
    }
    if ( isdefined( level.GAME_MEDALS_LEFT_OUT ) )
    {
        level.GAME_MEDALS_LEFT_OUT[ #"medal_smokedout" ] = undefined;
    }
    entry = spawnstruct();
    entry.ref = #"medal_smokedout";
    entry.xp = level.cvp_smoke_medal_xp;
    entry.isaward = 1;
    entry.forceinit = 1;
    entry.group = #"medal";
    entry.splashbundle = %"splash:scoreevent_splash_zm_smoke_smokedout";
    entry.GAME_SHOW_MEDAL = 1;
    events::GAME_READ_MEDAL_ENTRY( entry );
    cvp_debug_log_game::add_line( "SMOKE medal: added, is a medal now=" + istrue( level.GAME_MEDALS[ #"medal_smokedout" ] ) );
}
