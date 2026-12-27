// Test Tools: opens the map a few seconds into round 1, so a test does not start with playing it open.
// Three switches: level.tt_open_doors, level.tt_power_on and level.tt_open_pack_a_punch.
// Not in Rogue Run or Starting Room. Writes open_map_<map>.json: a STATE line after each step, and every door
// that is still closed.
//
// How (public copy of the game's scripts, 2026-12-25): the game has a developer function for this,
// zm_utility::open_sesame(). It turns the power on, opens the doors, gives money and sets the level flag
// "open_sesame". We do the same steps one by one, so that each has its own switch:
//
// 1. Doors: doorbuy::open_all_doorbuys(), as Rogue Run does on Ashes of the Damned. Costs nothing. A door
//    that Survival keeps shut (the edge of its area) stays shut.
//
// 2. Pack-a-Punch: the flag "open_sesame". The Pack-a-Punch quest of every map listens for it and then
//    completes its own steps as skipped. Totenreich only does so if its quest has already started
//    (4 s into round 1), so we wait for that on every map.
//    The flag does more than the machine: on Ashes of the Damned it also turns on the three generators and
//    the garage, on Astra Malorum it opens the portal to Mars. SO TURN IT OFF TO TEST A QUEST.
//
// 3. Power: the map's power switches, on Ashes of the Damned its power quest, and otherwise the flag
//    "power_on". Astra Malorum, Kowakujo and Rex Infernus turn the power on at the end of their
//    Pack-a-Punch quest, so there step 2 brings the power with it. Step 2 has to come first: on
//    Kowakujo the quest stops listening once the power is on.

#using scripts\common\utility;
#using scripts\mp\doorbuy;
#using scripts\mp\electric_power_switch;
#using scripts\mp\zm\systems\zm_quest;
#using custom_scripts\test_tools_log;

#namespace tt_open_map;

function start( mode )
{
    level.tt_mode_rogue_run = "zm_rb_echo";
    level.tt_mode_starting_room = "zm_rb_startroom";
    level.tt_seconds_for_doors_to_open = 2;      // some open after a short wait
    level.tt_seconds_for_quest_setup = 2;        // the quest's first step sets itself up
    level.tt_seconds_for_quest_start = 30;
    level.tt_seconds_for_quest_end = 60;
    level.tt_seconds_for_quest_power = 40;       // Rex Infernus lowers its forge first
    level.tt_seconds_for_power = 2;

    if ( mode == level.tt_mode_rogue_run || mode == level.tt_mode_starting_room )
    {
        return;
    }
    level.tt_map_lines = [];
    level thread tt_open_everything( mode );
}

function private tt_open_everything( mode )
{
    level endon( #"game_ended" );
    level utility::flag_wait( "begin_round_logic" );
    wait 1;
    tt_map_line( "mode=" + mode + " map=" + level.mapname + " switches: doors=" + level.tt_open_doors + " power=" + level.tt_power_on + " pack_a_punch=" + level.tt_open_pack_a_punch );
    tt_map_state( "before" );

    if ( level.tt_open_doors )
    {
        tt_open_the_doors();
        wait level.tt_seconds_for_doors_to_open;
        tt_map_state( "doors opened" );
    }
    quest_skipped = 0;
    if ( level.tt_open_pack_a_punch )
    {
        quest_skipped = tt_skip_pack_a_punch_quest();
        tt_map_state( "Pack-a-Punch done" );
    }
    if ( level.tt_power_on )
    {
        tt_turn_the_power_on( quest_skipped );
        wait level.tt_seconds_for_power;
        tt_map_state( "power done" );
    }
    tt_doors_still_closed();
    tt_map_line( "done" );
}

// ---------------------------------------------------------------------
// 1. Doors
// ---------------------------------------------------------------------

// open_all_doorbuys() lets power doors open without power, and then takes that away again. Ashes of
// the Damned always allows it, so we put the map's own value back.
function private tt_open_the_doors()
{
    if ( !isdefined( level.a_s_doorbuys ) )
    {
        tt_map_line( "no doors in this mode" );
        return;
    }
    value_of_the_map = level.GAME_POWER_DOORS_ARE_FREE;
    doorbuy::open_all_doorbuys();
    level.GAME_POWER_DOORS_ARE_FREE = value_of_the_map;
}

// door.interact: what you hold the button on. The game deletes it or marks it once bought.
function private tt_door_is_open( door )
{
    return !isdefined( door.interact ) || istrue( door.interact.b_doorbuy_opened );
}

// kept_shut=1: Survival closes this door on purpose, at the edge of its area.
function private tt_doors_still_closed()
{
    if ( !isdefined( level.a_s_doorbuys ) )
    {
        return;
    }
    foreach ( door in level.a_s_doorbuys )
    {
        if ( !tt_door_is_open( door ) )
        {
            tt_map_line( "STILL CLOSED " + tt_log::to_text( door.script_flag_set ) + " kept_shut=" + istrue( door.interact.GAME_DOOR_KEPT_SHUT ) + " kind=" + tt_log::to_text( door.script_noteworthy ) + " at " + door.origin );
        }
    }
}

// ---------------------------------------------------------------------
// 2. Pack-a-Punch
// ---------------------------------------------------------------------

// Returns 1 if the quest was skipped.
function private tt_skip_pack_a_punch_quest()
{
    quest = tt_pack_a_punch_quest();
    for ( second = 0; second < level.tt_seconds_for_quest_start && isdefined( quest ) && !istrue( quest.started ) && !istrue( quest.completed ); second++ )
    {
        wait 1;
    }
    if ( !isdefined( quest ) || ( !istrue( quest.started ) && !istrue( quest.completed ) ) )
    {
        tt_map_line( "no Pack-a-Punch quest here, left alone" );
        return 0;
    }
    if ( istrue( quest.completed ) )
    {
        tt_map_line( "Pack-a-Punch quest already done" );
        return 0;
    }
    wait level.tt_seconds_for_quest_setup;
    level utility::flag_set( "open_sesame" );
    for ( second = 0; second < level.tt_seconds_for_quest_end && !istrue( quest.completed ); second++ )
    {
        wait 1;
    }
    tt_map_line( "Pack-a-Punch quest skipped, completed=" + istrue( quest.completed ) + " after " + second + " s" );
    return 1;
}

// The map's Pack-a-Punch quest, or undefined.
function private tt_pack_a_punch_quest()
{
    if ( !isdefined( level.zm_quests ) )
    {
        return undefined;
    }
    switch ( level.mapname )
    {
        case "zm_sat_firefly":    // Ashes of the Damned
            return level.zm_quests[ #"firefly_pap_quest" ];
        case "zm_sat_ruby":       // Astra Malorum
            return level.zm_quests[ #"ruby_pap" ];
        case "zm_sat_mantis":     // Paradox Junction
            return level.zm_quests[ #"mantis_pap_quest" ];
        case "zm_sat_locust":     // Totenreich
            return level.zm_quests[ #"locust_quest_pap" ];
        case "zm_sat_hornet":     // Kowakujo
            return level.zm_quests[ #"hornet_pap_quest" ];
        case "zm_sat_scarab":     // Rex Infernus
            return level.zm_quests[ #"scarab_pap_quest" ];
    }
    return undefined;
}

// ---------------------------------------------------------------------
// 3. Power
// ---------------------------------------------------------------------

// quest_skipped: the Pack-a-Punch quest may still be turning the power on itself.
function private tt_turn_the_power_on( quest_skipped )
{
    for ( second = 0; second < level.tt_seconds_for_quest_power && quest_skipped && !utility::flag( "power_on" ); second++ )
    {
        wait 1;
    }
    // Ashes of the Damned has a power quest. Skipped, it turns on all three generators. The same as our
    // mod does in Rogue Run.
    if ( isdefined( level.GAME_ASHES_POWER_QUEST ) && isdefined( level.GAME_ASHES_POWER_QUEST.steps ) )
    {
        for ( second = 0; second < level.tt_seconds_for_quest_start && !istrue( level.GAME_ASHES_POWER_QUEST.started ); second++ )
        {
            wait 1;
        }
        foreach ( step in level.GAME_ASHES_POWER_QUEST.steps )
        {
            if ( !istrue( step.completed ) )
            {
                zm_quest::GAME_COMPLETE_STEP_AS_SKIPPED( step );
            }
        }
    }
    electric_power_switch::GAME_FLIP_POWER_SWITCHES( 1 );
    wait 1;
    if ( !utility::flag( "power_on" ) )
    {
        tt_map_line( "no switch turned the power on, setting the flag power_on" );
        level utility::flag_set( "power_on" );
        level thread doorbuy::GAME_TELL_POWER_DOORS( 1 );
    }
}

// ---------------------------------------------------------------------
// The log
// ---------------------------------------------------------------------

// One line: doors open of all, the power flags, the Pack-a-Punch quest and machines.
function private tt_map_state( title )
{
    doors = 0;
    doors_open = 0;
    if ( isdefined( level.a_s_doorbuys ) )
    {
        foreach ( door in level.a_s_doorbuys )
        {
            doors++;
            if ( tt_door_is_open( door ) )
            {
                doors_open++;
            }
        }
    }
    machines = 0;
    if ( isdefined( level.GAME_PAP_MACHINES ) )
    {
        machines = level.GAME_PAP_MACHINES.size;
    }
    quest_text = "none";
    quest = tt_pack_a_punch_quest();
    if ( isdefined( quest ) )
    {
        quest_text = "started=" + istrue( quest.started ) + " completed=" + istrue( quest.completed );
    }
    tt_map_line( "STATE " + title + ": doors open=" + doors_open + " of " + doors
        + "; power_on=" + utility::flag( "power_on" ) + " power_on1=" + utility::flag( "power_on1" ) + " power_on2=" + utility::flag( "power_on2" ) + " power_on3=" + utility::flag( "power_on3" )
        + "; Pack-a-Punch quest " + quest_text + ", machines=" + machines );
}

// Adds a line and saves at once, so the last line shows where it stopped.
function private tt_map_line( text )
{
    level.tt_map_lines[ level.tt_map_lines.size ] = "t" + gettime() + " " + text;
    tt_log::save_lines( level.tt_map_lines, "open_map_" + level.mapname );
}
