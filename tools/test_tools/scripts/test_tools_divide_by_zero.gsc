// Test Tools, switch level.tt_test_divide_by_zero: does a script stop when it divides by 0? Two minutes into
// round 1 we divide the way the Rex Infernus boss fight does. Writes divide_<mode>.json.
//
// Why: that boss has an attack that takes one vest level of armor, int( maxarmorhealth / platecarrierlevel )
// (public copy of the game's scripts). Without a vest both are 0. If the game stopped the script there,
// the fight would break.
//
// Each division runs in a thread of its own, so one that stops does not stop the other. A line "started"
// without a line "result" means the script was stopped. Result (2026-12-18): it is not, see docs/NOTES.md.

#using scripts\common\utility;

#namespace tt_divide_by_zero;

function start( mode )
{
    level.tt_seconds_until_division = 120;
    level thread tt_divide_twice( mode );
}

// The numbers live in level fields, so the compiler cannot work them out beforehand.
function private tt_divide_twice( mode )
{
    level endon( #"game_ended" );
    level utility::flag_wait( "begin_round_logic" );
    wait level.tt_seconds_until_division;
    level.tt_vest_level = 0;
    level.tt_no_points = 0;
    level.tt_some_points = 375;
    level.tt_divide_file = "divide_" + mode;
    level thread tt_divide_no_points();
    level thread tt_divide_some_points();
}

function private tt_divide_no_points()
{
    tt_write_division( "0 / 0", "started" );
    level.tt_result_no_points = int( level.tt_no_points / level.tt_vest_level );
    tt_write_division( "0 / 0", "result " + ( level.tt_result_no_points ?? "undefined" ) );
}

function private tt_divide_some_points()
{
    wait 1;
    tt_write_division( "375 / 0", "started" );
    level.tt_result_some_points = int( level.tt_some_points / level.tt_vest_level );
    tt_write_division( "375 / 0", "result " + ( level.tt_result_some_points ?? "undefined" ) );
}

// The name of the division is the key in the file, so "result" is written over "started".
function private tt_write_division( division, text )
{
    nengine_store_set( level.tt_log_store, division, text );
    nengine_store_save( level.tt_log_store, level.tt_divide_file );
}
