// Cursed Vanilla Plus: on Paradox Junction, its Wonder Weapon from the Mystery Box also
// starts the weapon's upgrade (the user's decision, 2026-12-21).
// Without that it never starts: it waits for the flag
// mantis_ww_quest_completed, which only the map's Wonder Weapon quest sets. Other maps
// need nothing (checked 2026-12-21, see docs/NOTES.md).
// How (public copy of zm_quest.gsc and the Paradox quest scripts), in two stages:
//  1. A player holds sat_ww_mantis_zm: we set only that flag. Two rounds later the
//     upgrade's special zombies come. The Wonder Weapon quest itself goes on: the parts
//     can be found and the weapon can be built at the workbench, as in the game.
//  2. The third special zombie is dead (the workbench is charged) and nobody built the
//     weapon: now the workbench must upgrade, not build. Every quest step not done yet is
//     completed as "skipped" (zm_quest::GAME_COMPLETE_STEP_AS_SKIPPED), the call the game's
//     save system uses when a match is resumed with the quest done. The steps' own ends
//     switch building off (which the upgrade's last step waits for) and raise the box's
//     limit for the weapon from 1 to 4. We then clear away parts left on the workbench.
//  - When a player builds the weapon first, the game finishes the quest itself and we stop.
//  - Four side Easter eggs (alchemy, scarf, mannequin, cooking) wait for the quest itself,
//    so they open when the weapon is built or at stage 2.
//  - Stage 2 only while a player holds the weapon: when no one does, the game puts a free
//    one at the workbench's respawn spot.
//  - Not in Directed: its guidance follows the quest's steps. Not in Survival either,
//    where the quest does not run (level.mantis_ww_quest is never made).
//
// Started by the main file, cursed_vanilla_plus.gsc.

#using scripts\common\utility;
#using scripts\mp\damage;
#using scripts\mp\zm\systems\zm_quest;
#using custom_scripts\cursed_vanilla_plus_debug_log_game;
#using custom_scripts\cursed_vanilla_plus_mystery_box_wonder_weapons;

#namespace cvp_paradox_junction_wonder_weapon_quest;

// Called once by init() in the main file, in every Zombies mode. Only with the map's own
// Wonder Weapon in the box: without it nobody can hold one before the quest.
function start()
{
    if ( !istrue( level.cvp_box_map_wonder_weapons ) )
    {
        return;
    }
    // CONSTANTS (set once here and never changed)
    level.cvp_seconds_between_paradox_checks = 1;
    level.cvp_paradox_map = "zm_sat_mantis";    // Paradox Junction
    level.cvp_paradox_wonder_weapon = "sat_ww_mantis_zm";    // its Wonder Weapon, upgraded or not
    if ( istrue( level.cvp_box_weapon_starts_paradox_upgrade ) && level.mapname == level.cvp_paradox_map && level.cvp_gametype != level.cvp_mode_directed )
    {
        level thread cvp_watch_paradox_quest();
    }
}

// Every second until the Paradox Junction Wonder Weapon quest is done, by the game or by
// us (the two stages at the top of this file). Every stage writes its log line before the
// next one runs, so the log shows where it stopped.
// level.mantis_ww_quest: the quest, made by the map's quest script (only when the match
// rules have Wonder Weapon quests); .started / .completed / .steps are zm_quest's fields.
function private cvp_watch_paradox_quest()
{
    level endon( #"game_ended" );
    // CONSTANTS
    level.cvp_paradox_charges_needed = 3;            // special zombies until the workbench can upgrade
    level.cvp_paradox_max_seconds_bench_in_use = 10;    // how long we wait for a player at the workbench
    level.cvp_seconds_until_paradox_check = 5;

    level.cvp_paradox_quest_handled = 0;    // 1 = nothing more to watch
    level.cvp_paradox_upgrade_started = 0;    // 1 = stage 1 is done
    level.cvp_paradox_seconds_bench_in_use = 0;
    level.cvp_paradox_quest_seen = "";      // the quest as last logged
    level.cvp_paradox_weapons_seen = "";    // the players' weapons as last logged
    level.cvp_paradox_weapon_held = 0;      // 1 = a player holds the Wonder Weapon
    cvp_debug_log_game::add_line( "BOX Paradox Junction: watch started" );
    while ( !level.cvp_paradox_quest_handled )
    {
        cvp_look_at_paradox_quest();
        cvp_look_at_players_weapons();
        cvp_do_next_paradox_stage();
        wait level.cvp_seconds_between_paradox_checks;
    }
}

// Logs the quest when it changed: is it there, started, done, and how far the upgrade is.
function private cvp_look_at_paradox_quest()
{
    quest_text = "not there";
    if ( isdefined( level.mantis_ww_quest ) )
    {
        quest_text = "started=" + istrue( level.mantis_ww_quest.started ) + " done=" + istrue( level.mantis_ww_quest.completed ) + " special zombies=" + cvp_paradox_charges()
            + " weapon built=" + cvp_flag_text( "ww_built" ) + " building off=" + cvp_flag_text( "mantis_ww_quest_crafting_table_build_disabled" );
    }
    if ( quest_text != level.cvp_paradox_quest_seen )
    {
        level.cvp_paradox_quest_seen = quest_text;
        cvp_debug_log_game::add_line( "BOX Paradox Junction: quest " + quest_text );
    }
}

// How many special zombies charged the workbench, 0 to 3 (a resumed match gets its number back).
// level.GAME_PARADOX_UPGRADE_QUEST: the upgrade quest; .GAME_PARADOX_UPGRADE_STEP: what
// its first step keeps.
function private cvp_paradox_charges()
{
    if ( !isdefined( level.GAME_PARADOX_UPGRADE_QUEST ) || !isdefined( level.GAME_PARADOX_UPGRADE_QUEST.GAME_PARADOX_UPGRADE_STEP ) || !isdefined( level.GAME_PARADOX_UPGRADE_QUEST.GAME_PARADOX_UPGRADE_STEP.crafting_table_charges ) )
    {
        return 0;
    }
    return level.GAME_PARADOX_UPGRADE_QUEST.GAME_PARADOX_UPGRADE_STEP.crafting_table_charges;
}

// Sets level.cvp_paradox_weapon_held, and logs the players' weapons when they changed.
function private cvp_look_at_players_weapons()
{
    level.cvp_paradox_weapon_held = 0;
    level.cvp_paradox_weapons_now = "players=" + level.players.size + ":";
    foreach ( player in level.players )
    {
        if ( isdefined( player ) )
        {
            player cvp_look_at_own_weapons();
        }
    }
    if ( level.cvp_paradox_weapon_held && level.cvp_paradox_weapons_now != level.cvp_paradox_weapons_seen )
    {
        level.cvp_paradox_weapons_seen = level.cvp_paradox_weapons_now;
        cvp_debug_log_game::add_line( "BOX Paradox Junction: Wonder Weapon held, " + level.cvp_paradox_weapons_now );
    }
}

// self = a player. The same check as the game's own upgrade quest (weapon.basename).
function private cvp_look_at_own_weapons()
{
    foreach ( weapon in self getweaponslistprimaries() )
    {
        level.cvp_paradox_weapons_now = level.cvp_paradox_weapons_now + " " + cvp_mystery_box_wonder_weapons::value_text( weapon.basename );
        if ( weapon.basename == level.cvp_paradox_wonder_weapon )
        {
            level.cvp_paradox_weapon_held = 1;
        }
    }
}

// Does stage 1 or stage 2 when its moment is there. Nothing more to do when a player built
// the weapon: the game finishes the quest itself then.
function private cvp_do_next_paradox_stage()
{
    if ( !isdefined( level.mantis_ww_quest ) || !istrue( level.mantis_ww_quest.started ) || !isdefined( level.mantis_ww_quest.steps ) )
    {
        return;
    }
    if ( istrue( level.mantis_ww_quest.completed ) )
    {
        level.cvp_paradox_quest_handled = 1;
        cvp_debug_log_game::add_line( "BOX Paradox Junction: Wonder Weapon quest done by the game itself" );
        return;
    }
    if ( !level.cvp_paradox_weapon_held )
    {
        return;
    }
    if ( !level.cvp_paradox_upgrade_started )
    {
        level.cvp_paradox_upgrade_started = 1;
        cvp_debug_log_game::add_line( "BOX Paradox Junction stage 1: a player holds the Wonder Weapon, the upgrade can start; the weapon can still be built" );
        utility::flag_set( "mantis_ww_quest_completed" );    // only the upgrade waits for this flag
        return;
    }
    if ( cvp_paradox_charges() < level.cvp_paradox_charges_needed || cvp_paradox_weapon_is_being_built() )
    {
        return;
    }
    level.cvp_paradox_quest_handled = 1;
    cvp_debug_log_game::add_line( "BOX Paradox Junction stage 2: the last special zombie is dead, the workbench upgrades from now on; steps=" + level.mantis_ww_quest.steps.size );
    level thread cvp_switch_workbench_to_upgrading();
}

// 1 while stage 2 must wait: the weapon is being built or lies ready on the workbench (the
// game then goes on by itself), or a player is using the workbench right now.
// "ww_building" / "ww_built": the game's flags; .interaction.in_use: a player is at it.
function private cvp_paradox_weapon_is_being_built()
{
    if ( cvp_flag_text( "ww_building" ) == "1" || cvp_flag_text( "ww_built" ) == "1" )
    {
        return 1;
    }
    workbench = cvp_paradox_workbench();
    if ( isdefined( workbench ) && isdefined( workbench.interaction ) && istrue( workbench.interaction.in_use ) && level.cvp_paradox_seconds_bench_in_use < level.cvp_paradox_max_seconds_bench_in_use )
    {
        level.cvp_paradox_seconds_bench_in_use++;
        return 1;
    }
    return 0;
}

// The workbench in the future Nuketown, the only one that builds, or undefined.
// .GAME_PARADOX_BUILD_STEP: what the quest's build step keeps.
function private cvp_paradox_workbench()
{
    if ( !isdefined( level.mantis_ww_quest.GAME_PARADOX_BUILD_STEP ) )
    {
        return undefined;
    }
    return level.mantis_ww_quest.GAME_PARADOX_BUILD_STEP.ww_crafting_table;
}

// Stage 2. Completes every step of the quest not done yet as skipped, as the game does,
// makes sure building is off, clears the workbench, then logs the result.
function private cvp_switch_workbench_to_upgrading()
{
    level endon( #"game_ended" );
    level.cvp_paradox_steps_done_before = 0;
    level.cvp_paradox_steps_skipped = 0;
    foreach ( step in level.mantis_ww_quest.steps )
    {
        cvp_skip_paradox_quest_step( step );
    }
    cvp_debug_log_game::add_line( "BOX Paradox Junction: steps done before=" + level.cvp_paradox_steps_done_before + ", completed now=" + level.cvp_paradox_steps_skipped );
    wait 1;
    cvp_switch_building_off_if_needed();
    cvp_close_paradox_workbench();
    wait 1;    // as when the game builds: the parts go when the lid is down
    cvp_remove_parts_on_workbench();
    wait level.cvp_seconds_until_paradox_check;
    cvp_debug_log_game::add_line( "BOX Paradox Junction " + level.cvp_seconds_until_paradox_check + " s later: quest done=" + istrue( level.mantis_ww_quest.completed )
        + ", quest flag=" + cvp_flag_text( "mantis_ww_quest_completed" )
        + ", building off=" + cvp_flag_text( "mantis_ww_quest_crafting_table_build_disabled" )
        + ", limits " + cvp_mystery_box_wonder_weapons::limits_text() );
}

// The game switches building off only when the build step had not begun. When every part
// was found already it had, so we do what the game's function_eb9c56bd0916eee1 does:
// take the "add parts / build" prompt away, stop the opening by melee, and set the flag
// the upgrade's last step waits for (that step then starts its own prompt and opening).
function private cvp_switch_building_off_if_needed()
{
    workbench = cvp_paradox_workbench();
    if ( cvp_flag_text( "mantis_ww_quest_crafting_table_build_disabled" ) == "1" || !isdefined( workbench ) )
    {
        return;
    }
    cvp_debug_log_game::add_line( "BOX Paradox Junction: all parts were found already, switching building off ourselves" );
    if ( isdefined( workbench.interaction ) )
    {
        workbench.interaction zm_quest::GAME_TAKE_PROMPT_AWAY();
    }
    workbench damage::monitordamageend();
    utility::flag_set( "mantis_ww_quest_crafting_table_build_disabled" );
}

// Closes the workbench when a player left it open to add parts. The game's own names.
function private cvp_close_paradox_workbench()
{
    workbench = cvp_paradox_workbench();
    if ( isdefined( workbench ) && workbench getscriptablepartstate( "base" ) == "opened" )
    {
        workbench setscriptablepartstate( "base", "close_slow" );
    }
}

// Takes away the parts that lie on the workbench, as the game does when it builds.
// .GAME_PARADOX_PARTS_ON_WORKBENCH: the parts shown on it.
function private cvp_remove_parts_on_workbench()
{
    if ( !isdefined( level.mantis_ww_quest.GAME_PARADOX_BUILD_STEP ) || !isdefined( level.mantis_ww_quest.GAME_PARADOX_BUILD_STEP.GAME_PARADOX_PARTS_ON_WORKBENCH ) )
    {
        return;
    }
    cvp_debug_log_game::add_line( "BOX Paradox Junction: parts cleared from the workbench=" + level.mantis_ww_quest.GAME_PARADOX_BUILD_STEP.GAME_PARADOX_PARTS_ON_WORKBENCH.size );
    foreach ( part in level.mantis_ww_quest.GAME_PARADOX_BUILD_STEP.GAME_PARADOX_PARTS_ON_WORKBENCH )
    {
        if ( isdefined( part ) )
        {
            part freescriptable();
        }
    }
    level.mantis_ww_quest.GAME_PARADOX_BUILD_STEP.GAME_PARADOX_PARTS_ON_WORKBENCH = [];
}

// One step: completed as skipped unless it is done already. The quest's own thread then
// runs the step's end ("cleanup") with skipped = 1 and goes on to the next step.
function private cvp_skip_paradox_quest_step( step )
{
    if ( istrue( step.completed ) )
    {
        level.cvp_paradox_steps_done_before++;
        return;
    }
    zm_quest::GAME_COMPLETE_STEP_AS_SKIPPED( step );    // complete it as skipped, as the game does
    level.cvp_paradox_steps_skipped++;
}

// A level flag for the log: "1", "0", or "-" when the map has no such flag.
function private cvp_flag_text( flag_name )
{
    if ( !utility::flag_exist( flag_name ) )
    {
        return "-";
    }
    return level utility::flag( flag_name ) ? "1" : "0";
}
