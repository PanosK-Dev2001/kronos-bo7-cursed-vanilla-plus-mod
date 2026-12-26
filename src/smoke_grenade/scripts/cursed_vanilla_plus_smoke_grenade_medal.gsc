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
    level.cvp_max_frames_waiting_for_medals = 600;    // CONSTANT
    level thread cvp_bring_back_smoked_out_medal();
}

// Gives the game the missing entry of the medal, the same as the one of the "Popcorn" medal
// with the picture and text of "Smoked Out". Hashed names:
//   level.var_c03337b0d81a9e27    the medals this mode leaves out
//   level.var_bbf4f9dff7b0244e    the medals this mode has
//   function_592cb76dd6724256     reads one entry of the game's medal list
//   entry.var_bda491f912fe911a    show it on the screen
function private cvp_bring_back_smoked_out_medal()
{
    frames_waited = 0;
    while ( !istrue( level.var_bbf4f9dff7b0244e[ #"medal_popcorn" ] ) )
    {
        if ( frames_waited >= level.cvp_max_frames_waiting_for_medals )
        {
            cvp_debug_log_game::add_line( "SMOKE medal: this mode has no equipment medals" );
            return;
        }
        frames_waited++;
        waitframe();
    }
    if ( istrue( level.var_bbf4f9dff7b0244e[ #"medal_smokedout" ] ) )
    {
        cvp_debug_log_game::add_line( "SMOKE medal: the game has it" );
        return;
    }
    if ( isdefined( level.var_c03337b0d81a9e27 ) )
    {
        level.var_c03337b0d81a9e27[ #"medal_smokedout" ] = undefined;
    }
    entry = spawnstruct();
    entry.ref = #"medal_smokedout";
    entry.xp = 25;
    entry.isaward = 1;
    entry.forceinit = 1;
    entry.group = #"medal";
    entry.splashbundle = %"splash:scoreevent_splash_zm_smoke_smokedout";
    entry.var_bda491f912fe911a = 1;
    events::function_592cb76dd6724256( entry );
    cvp_debug_log_game::add_line( "SMOKE medal: added, is a medal now=" + istrue( level.var_bbf4f9dff7b0244e[ #"medal_smokedout" ] ) );
}
