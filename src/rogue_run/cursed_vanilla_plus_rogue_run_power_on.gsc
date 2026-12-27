// Cursed Vanilla Plus: Rogue Run on Ashes of the Damned starts with the power on.
// Ashes has a power quest: clear the infestation at a generator and flip its switch,
// at the lake cabin, the farm and Ashwood. Rogue Run leaves it in, though nothing can
// be bought with the power anyway (the user, 2026-12-20: it should simply be done).
//
// How (public copy of zm_sat_firefly_pap_quest.gsc and zm_quest.gsc):
//  - The power quest has three steps. The quest system can complete a step as
//    "skipped" (zm_quest::GAME_COMPLETE_STEP_AS_SKIPPED), and then runs the step's own end.
//  - The end of the step "clear the infestation", when skipped, switches all three
//    generators on at once and without waiting: the power flags power_on1, 2 and 3,
//    the lights of the areas and the generators' own look.
//  - The game does the same itself: once two generators are on, it completes the
//    rest of the power quest as skipped.
//  - The three power switches are not flipped by that, so we flip them ourselves
//    afterwards (cvp_flip_power_switches), the way the game's own flip ends.
//  - The perk machines of those areas then switch on, and the Rogue Run shops file
//    switches them off again. So this runs only after that file has started.
// Not touched: the Pack-a-Punch quest (a skipped power step does not move it on), the
// jump pads (Rogue Run keeps them off with a switch of its own), and the doors (Rogue
// Run opens them all on Ashes).
//
// Started by the main file, cursed_vanilla_plus.gsc.

#using scripts\common\utility;
#using scripts\mp\zm\systems\zm_quest;
#using custom_scripts\cursed_vanilla_plus_debug_log_game;

#namespace cvp_rogue_run_power_on;

// Called once by init() in the main file, only in Rogue Run.
function start()
{
    if ( !istrue( level.cvp_rogue_run_power_on_at_start ) || !istrue( level.cvp_rogue_run_no_perk_machines ) )
    {
        return;    // without the perk machine checks the power would open the perk machines
    }
    // CONSTANTS (set once here and never changed)
    level.cvp_ashes_map = "zm_sat_firefly";    // Ashes of the Damned
    level.cvp_max_seconds_waiting_for_power_quest = 60;
    level.cvp_seconds_until_power_check = 10;
    // How the game turns the handle of a power switch down
    level.cvp_power_handle_turn = ( 0, 0, -90 );
    level.cvp_power_handle_seconds = 0.35;

    if ( level.mapname != level.cvp_ashes_map )
    {
        return;
    }
    level thread cvp_turn_power_on();
}

// level.GAME_ASHES_POWER_QUEST: the Ashes power quest, made when the map's
// Pack-a-Punch script starts its quests. Its steps: clear_infestation_setup,
// clear_infestation, flip_power_switch.
function private cvp_turn_power_on()
{
    level endon( #"game_ended" );
    for ( second = 0; second < level.cvp_max_seconds_waiting_for_power_quest; second++ )
    {
        if ( istrue( level.cvp_rogue_run_perk_machine_checks_running ) && isdefined( level.GAME_ASHES_POWER_QUEST ) && isdefined( level.GAME_ASHES_POWER_QUEST.steps ) )
        {
            break;
        }
        wait 1;
    }
    if ( !isdefined( level.GAME_ASHES_POWER_QUEST ) || !isdefined( level.GAME_ASHES_POWER_QUEST.steps ) )
    {
        cvp_debug_log_game::add_line( "ROGUE RUN POWER quest not found, left as it is (perk checks running=" + istrue( level.cvp_rogue_run_perk_machine_checks_running ) + ")" );
        return;
    }
    if ( !istrue( level.cvp_rogue_run_perk_machine_checks_running ) )
    {
        cvp_debug_log_game::add_line( "ROGUE RUN POWER perk machine checks not running, power left off" );
        return;
    }

    steps_done_before = 0;
    steps_skipped = 0;
    foreach ( step in level.GAME_ASHES_POWER_QUEST.steps )
    {
        if ( istrue( step.completed ) )
        {
            steps_done_before++;
            continue;
        }
        zm_quest::GAME_COMPLETE_STEP_AS_SKIPPED( step );    // complete it as skipped, as the game does
        steps_skipped++;
    }
    cvp_debug_log_game::add_line( "ROGUE RUN POWER quest steps=" + level.GAME_ASHES_POWER_QUEST.steps.size + ", done before=" + steps_done_before + ", completed now=" + steps_skipped + "; " + cvp_power_text() );

    wait level.cvp_seconds_until_power_check;
    switches_flipped = cvp_flip_power_switches();
    cvp_debug_log_game::add_line( "ROGUE RUN POWER " + level.cvp_seconds_until_power_check + " s later: " + cvp_power_text() + ", switches flipped now=" + switches_flipped );
}

// A skipped quest switches the generators on, but leaves their power switches as they
// were: handle up and still usable (flipping one then does nothing more). The game's own
// flip (the private attempt_flip_power_switch) ends like this, so we do the same here:
//  - farm and Ashwood: the handle model turns down 90 degrees and its light comes on,
//    and the switch is made unusable;
//  - lake cabin: no handle, its electrical box part shows "on";
//  - every switch gets its entity flag "on", which makes the game's flip do nothing.
// Only for a generator that is on ("activated"). Returns how many switches it flipped.
// level.pap_quest.a_generators[ <area> ].power_switch_sbl: the switch, a scriptable.
function private cvp_flip_power_switches()
{
    if ( !isdefined( level.pap_quest ) || !isdefined( level.pap_quest.a_generators ) )
    {
        return 0;
    }
    switches_flipped = 0;
    foreach ( generator in level.pap_quest.a_generators )
    {
        power_switch = generator.power_switch_sbl;
        if ( !isdefined( power_switch ) || !generator utility::ent_flag( "activated" ) || power_switch utility::ent_flag( "on" ) )
        {
            continue;
        }
        if ( generator.loc_str == "lakefront" )
        {
            power_switch setscriptablepartstate( "electrical_box", "on" );
        }
        else
        {
            if ( isdefined( power_switch.handle_mdl ) )
            {
                power_switch.handle_mdl rotateto( power_switch.handle_mdl.angles + level.cvp_power_handle_turn, level.cvp_power_handle_seconds );
                power_switch.handle_mdl setscriptablepartstate( "fx", "on" );
                power_switch.handle_mdl setscriptablepartstate( "base", "hide" );
            }
            power_switch setscriptablepartstate( "usable", "unusable" );
        }
        power_switch utility::ent_flag_set( "on" );
        switches_flipped++;
    }
    return switches_flipped;
}

// For the log: the three area power flags, and how many generators are on.
// level.pap_quest.a_generators: the game's three generators; "activated" is set when one is on.
function private cvp_power_text()
{
    generators_on = 0;
    generators = 0;
    if ( isdefined( level.pap_quest ) && isdefined( level.pap_quest.a_generators ) )
    {
        foreach ( generator in level.pap_quest.a_generators )
        {
            generators++;
            if ( generator utility::ent_flag( "activated" ) )
            {
                generators_on++;
            }
        }
    }
    return "power_on1=" + cvp_flag_text( "power_on1" ) + " power_on2=" + cvp_flag_text( "power_on2" ) + " power_on3=" + cvp_flag_text( "power_on3" ) + ", generators on=" + generators_on + " of " + generators;
}

function private cvp_flag_text( flag_name )
{
    if ( !utility::flag_exist( flag_name ) )
    {
        return "none";
    }
    return level utility::flag( flag_name ) ? "1" : "0";
}
