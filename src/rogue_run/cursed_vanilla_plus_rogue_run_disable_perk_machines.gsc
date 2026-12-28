// Cursed Vanilla Plus: Rogue Run without perk machines you can buy from.
// In Rogue Run everything comes from the rewards: no wallbuys, no armor walls, no
// ammo crate, no Mystery Box, no Arsenal and no perk machines. The game turns these
// off itself (public copy of zm_rb_echo.gsc and of its settings bundle), but the perk
// machines only once, at the start:
//  - Each perk machine has its own power loop (perk_machines.gsc). It switches the
//    machine on when the map's power flag is set ("power_on", or "power_on1", "2", "3"
//    for a machine of one area of the map) and never asks whether Rogue Run turned
//    it off. So a machine whose power comes on later in the match can be bought again:
//    seen on Ashes of the Damned, Juggernog open and Deadshot closed (the user, 2026-12-20).
//  - Paradox Junction has a fix of its own for machines made later; the other maps have none.
// What we do, only in Rogue Run: some seconds after the game's own step, every normal
// perk machine that is on is closed again with the game's own function, and its power
// loop is stopped so it stays off. Then we keep looking, twice a second.
// That function also makes the machine unusable, so it shows no box with a price. Until
// 2026-12-28 we only took the power away: those machines showed "needs power", the
// others nothing (found by the user).
// Der Wunderfizz and the perk choice machines are left alone for now: the game does
// not count them as perk machines here. The log tells us if Rogue Run has any.
// Rewards are not touched: a perk from a reward is given straight to the player.
//
// The log also lists, once, the state of every kind of shop, to compare with the game.
//
// Started by the main file, cursed_vanilla_plus.gsc.

#using scripts\common\utility;
#using scripts\mp\perk_machines;
#using custom_scripts\cursed_vanilla_plus_debug_log_game;

#namespace cvp_rogue_run_disable_perk_machines;

// Called once by init() in the main file, only in Rogue Run.
function start()
{
    if ( !istrue( level.cvp_rogue_run_no_perk_machines ) )
    {
        return;
    }
    // CONSTANTS (set once here and never changed)
    level.cvp_seconds_after_game_turns_shops_off = 5;    // the game's own step runs when the Arsenal is ready
    level.cvp_seconds_between_perk_machine_checks = 0.5;

    level thread cvp_keep_perk_machines_off();
}

function private cvp_keep_perk_machines_off()
{
    level endon( #"game_ended" );
    // "arsenal_ready": the game's flag; Rogue Run turns the shops off right after it.
    level utility::flag_wait( "arsenal_ready" );
    wait level.cvp_seconds_after_game_turns_shops_off;
    cvp_log_shops();

    level.cvp_perk_machines_switched_off_again = 0;
    level.cvp_rogue_run_perk_machine_checks_running = 1;    // the Rogue Run power file waits for this
    while ( true )
    {
        cvp_switch_off_perk_machines_that_are_on();
        wait level.cvp_seconds_between_perk_machine_checks;
    }
}

// level.a_s_perk_machines: the game's list of perk machine spots. Each spot holds the
// machine itself in mdl_perk_machine, made when the spot is loaded (on some maps later).
function private cvp_switch_off_perk_machines_that_are_on()
{
    if ( !isdefined( level.a_s_perk_machines ) )
    {
        return;
    }
    foreach ( perk_machine_spot in level.a_s_perk_machines )
    {
        if ( cvp_perk_machine_kind( perk_machine_spot ) != "normal" )
        {
            continue;
        }
        if ( !cvp_is_perk_machine_on( perk_machine_spot ) )
        {
            continue;
        }
        machine_state_before = cvp_part_state( perk_machine_spot.mdl_perk_machine, "base" );
        cvp_switch_off_perk_machine( perk_machine_spot );
        level.cvp_perk_machines_switched_off_again++;
        cvp_debug_log_game::add_line( "ROGUE RUN PERK MACHINE " + cvp_perk_name( perk_machine_spot ) + " was on (base part " + machine_state_before + "; power_on1=" + cvp_flag_text( "power_on1" ) + " power_on2=" + cvp_flag_text( "power_on2" ) + " power_on3=" + cvp_flag_text( "power_on3" ) + "), switched off again; now " + cvp_part_state( perk_machine_spot.mdl_perk_machine, "base" ) + ", times so far=" + level.cvp_perk_machines_switched_off_again );
    }
}

// "normal", "Der Wunderfizz" or "choice". The game's own Paradox Junction fix skips the last two
// the same way (is_wunderfizz, and the content key of a perk choice machine).
function private cvp_perk_machine_kind( perk_machine_spot )
{
    if ( istrue( perk_machine_spot.is_wunderfizz ) )
    {
        return "Der Wunderfizz";
    }
    if ( perk_machine_spot.content_key === "perk_machine_choice_spawn" )
    {
        return "choice";
    }
    return "normal";
}

// A machine is off when its "base" part is "power_off": that is all the game checks
// before it sells a perk. Only machines that are scriptables can be read this way.
function private cvp_is_perk_machine_on( perk_machine_spot )
{
    machine = perk_machine_spot.mdl_perk_machine;
    if ( !isdefined( machine ) || !machine isscriptableinstance() )
    {
        return false;
    }
    return machine getscriptablepartstate( "base" ) != "power_off";
}

// The game's own way, as Rogue Run does it at the start:
//  - "<perk>_power_thread_end" stops the machine's power loop (its endon), so a power
//    flag set later can no longer switch it on. script_notify: the perk the loop runs for.
//  - GAME_CLOSE_PERK_MACHINE: marks it as turned off on purpose, takes its power away, greys its
//    icon, stops its jingle, and makes it unusable. It is given the spot, not the machine.
//  - "icon" "idle": the map icon, as Rogue Run leaves it.
function private cvp_switch_off_perk_machine( perk_machine_spot )
{
    machine = perk_machine_spot.mdl_perk_machine;
    if ( isdefined( machine.script_notify ) )
    {
        machine notify( machine.script_notify + "_power_thread_end" );
    }
    perk_machines::GAME_CLOSE_PERK_MACHINE( perk_machine_spot );
    if ( machine getscriptablehaspart( "icon" ) )
    {
        machine setscriptablepartstate( "icon", "idle" );
    }
}

function private cvp_part_state( machine, part )
{
    if ( !isdefined( machine ) || !machine isscriptableinstance() || !machine getscriptablehaspart( part ) )
    {
        return "-";
    }
    state = machine getscriptablepartstate( part );
    if ( !isdefined( state ) )
    {
        return "none";    // seen while a machine was switching on (first test, 2026-12-20)
    }
    return cvp_debug_log_game::to_text( state );
}

// The perk a machine sells. script_notify: set on the machine by the game's power loop;
// the spot's own script_noteworthy was empty on Ashes (first test, 2026-12-20).
function private cvp_perk_name( perk_machine_spot )
{
    machine = perk_machine_spot.mdl_perk_machine;
    if ( isdefined( machine ) && isdefined( machine.script_notify ) )
    {
        return cvp_debug_log_game::to_text( machine.script_notify );
    }
    return cvp_debug_log_game::to_text( perk_machine_spot.script_noteworthy );
}

// ---------------------------------------------------------------------
// For the log only: what is open when the game has done its own step.
// ---------------------------------------------------------------------

function private cvp_log_shops()
{
    cvp_debug_log_game::add_line( "ROGUE RUN SHOPS power at start=" + cvp_debug_log_game::to_text( level.vending_machines_powered_on_at_start ) + " flags: power_on=" + cvp_flag_text( "power_on" ) + " power_on1=" + cvp_flag_text( "power_on1" ) + " power_on2=" + cvp_flag_text( "power_on2" ) + " power_on3=" + cvp_flag_text( "power_on3" ) );

    // level.zm_mode_modifiers: the game's mode switches.
    if ( isdefined( level.zm_mode_modifiers ) )
    {
        cvp_debug_log_game::add_line( "ROGUE RUN SHOPS game's switches: no box=" + cvp_debug_log_game::to_text( level.zm_mode_modifiers.GAME_MODE_NO_BOX ) + " no ammo crate=" + cvp_debug_log_game::to_text( level.zm_mode_modifiers.GAME_MODE_NO_AMMO_CRATE ) + " no Arsenal=" + cvp_debug_log_game::to_text( level.zm_mode_modifiers.GAME_MODE_NO_ARSENAL ) );
    }

    // level.GAME_WALLBUY_SPOTS: every wallbuy spot of the map, weapons and
    // armor. A spot holds wallbuy_scriptable only when a wall was really put there.
    wall_spots = 0;
    walls = 0;
    if ( isdefined( level.GAME_WALLBUY_SPOTS ) )
    {
        foreach ( wall_spot in level.GAME_WALLBUY_SPOTS )
        {
            wall_spots++;
            if ( isdefined( wall_spot.wallbuy_scriptable ) )
            {
                walls++;
            }
        }
    }
    cvp_debug_log_game::add_line( "ROGUE RUN SHOPS wallbuy spots=" + wall_spots + ", with a wall to buy from=" + walls );

    if ( !isdefined( level.a_s_perk_machines ) )
    {
        cvp_debug_log_game::add_line( "ROGUE RUN SHOPS no perk machine list" );
        return;
    }
    cvp_debug_log_game::add_line( "ROGUE RUN SHOPS perk machines=" + level.a_s_perk_machines.size );
    foreach ( perk_machine_spot in level.a_s_perk_machines )
    {
        machine = perk_machine_spot.mdl_perk_machine;
        machine_is_scriptable = 0;
        if ( isdefined( machine ) )
        {
            // Two ifs, not "a && b": the first test build logged 0 here for scriptable machines
            if ( machine isscriptableinstance() )
            {
                machine_is_scriptable = 1;
            }
        }
        cvp_debug_log_game::add_line( "ROGUE RUN SHOPS perk machine " + cvp_perk_name( perk_machine_spot ) + " kind=" + cvp_perk_machine_kind( perk_machine_spot ) + " made=" + isdefined( machine ) + " scriptable=" + machine_is_scriptable + " base=" + cvp_part_state( machine, "base" ) + " icon=" + cvp_part_state( machine, "icon" ) + " area power=" + cvp_debug_log_game::to_text( perk_machine_spot.script_int ) );
    }
}

function private cvp_flag_text( flag_name )
{
    if ( !utility::flag_exist( flag_name ) )
    {
        return "none";
    }
    return level utility::flag( flag_name ) ? "1" : "0";
}
