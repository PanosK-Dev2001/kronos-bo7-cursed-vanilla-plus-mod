// Cursed Vanilla Plus: the map's own Wonder Weapon is in the Mystery Box from the start.
// Until a map's Wonder Weapon quest is done, the box gives only the general Wonder
// Weapons (the Ray Gun ...), not the map's own one.
//
// How (public copy of the game's scripts, magicbox.gsc):
//  - One switch decides it: level.var_20cf5eda0c956d52 (hashed name), set with
//    magicbox::function_2e49cd8681e36211( 1 or 0 ). While it is 1, the box takes
//    its Wonder Weapon from the general list and leaves the map's one out of the
//    spinning weapons.
//  - The box also has a limit per weapon: how many may exist at once,
//    level.var_8d848b3dc37f33a9[ item ].itemmax (hashed name). At the limit, the
//    box rolls again.
//
// Quests and other game scripts that use the switch or the limit (checked
// 2026-12-16, see the design of the OpenSpec change):
//  - The Wonder Weapon quests of Ashes of the Damned, Kowakujo, Totenreich, Paradox Junction, Astra Malorum and Rex Infernus
//    turn the switch on when the match starts and off when the quest is done.
//    Kowakujo and Ashes of the Damned then raise their weapon's limit by 4, Totenreich and Paradox Junction by 3.
//  - Directed mode turns it on; Totenreich survival and an Ashes of the Damned event turn it off.
//    In Directed mode the map's Wonder Weapon is then in the box too.
//
// Seen in a match (2026-12-16, Paradox Junction): the quest turns the switch on 1 s in; the
// Paradox Junction, Totenreich and Kowakujo Wonder Weapons have a limit of 1 before their quest,
// Astra Malorum's 2, Ashes of the Damned and Rex Infernus none: no limit blocks a map's own one. We turn
// the switch off with the game's own function whenever it is on, and leave the
// limits alone.
// The quests still run, still raise their limit, and still give their reward.
//
// Survival is the other way round (the user's decision, 2026-12-16): no quest runs
// there, so without the mod the switch stays off and the map's own Wonder Weapon can
// come out (the Totenreich lighthouse even adds it). There we turn the switch on and keep
// it on: the box gives the Ray Gun and the Ray Gun Mark II only.
// Except with Mister Peeks Mayhem on (the user's decision, 2026-12-16): there Survival
// is like the other modes, the map's own Wonder Weapon can come out. In Survival,
// Mayhem keeps the Survival gametype and only its rules change, so we ask
// cvp_mister_peeks_mayhem_enabled::is_on() every second (the rules may be read late).
//
// Paradox Junction (the user's decision, 2026-12-21): there the box copy also starts the
// weapon's upgrade. Without that it never starts: it waits for the flag
// mantis_ww_quest_completed, which only the map's Wonder Weapon quest sets. Other maps
// need nothing (checked 2026-12-21, see docs/NOTES.md).
// How (public copy of zm_quest.gsc and the Paradox quest scripts), in two stages:
//  1. A player holds sat_ww_mantis_zm: we set only that flag. Two rounds later the
//     upgrade's special zombies come. The Wonder Weapon quest itself goes on: the parts
//     can be found and the weapon can be built at the workbench, as in the game.
//  2. The third special zombie is dead (the workbench is charged) and nobody built the
//     weapon: now the workbench must upgrade, not build. Every quest step not done yet is
//     completed as "skipped" (zm_quest::function_e65609834444650c), the call the game's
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
#using scripts\mp\magicbox;
#using scripts\mp\zm\systems\zm_quest;
#using custom_scripts\cursed_vanilla_plus_debug_log_game;
#using custom_scripts\cursed_vanilla_plus_mister_peeks_mayhem_enabled;

#namespace cvp_mystery_box_wonder_weapons;

// Cursed only (the user's decision, 2026-12-16): the box gives the same weapons as in the
// standard mode. Cursed has its own box (magicbox_sat_zm_r_mod, named by the Cursed rules),
// whose weapon list is the standard one plus the Ballistic Knife (public game data). The box
// reads its weapon list from level.var_54989577c4e434aa (hashed name) at every spin; while
// the map loads, magicbox.gsc fills it from the box's own list, or else from the standard
// one: level.weaponmetadata[ "magicbox_settings" ].weaponitemspawnlist. We copy the
// standard one in. Checked: no quest needs the Ballistic Knife from the box; the game's
// scripts only change its damage (zombie_damage.gsc, a Kowakujo enemy).
// Called once by init() in the main file, in the Cursed modes only.
function use_standard_weapon_list()
{
    level.cvp_seconds_between_list_checks = 1;    // CONSTANT
    if ( !istrue( level.cvp_box_same_weapons_as_standard ) )
    {
        return;
    }
    level.cvp_box_weapon_list_checked = 0;    // 1 once the box's list was read (log once)
    level thread cvp_keep_standard_weapon_list();
}

// Every second, the whole match: the box fills its list late, while the map loads.
function private cvp_keep_standard_weapon_list()
{
    level endon( #"game_ended" );
    while ( true )
    {
        standard_list = undefined;
        if ( isdefined( level.weaponmetadata ) && isdefined( level.weaponmetadata[ "magicbox_settings" ] ) )
        {
            standard_list = level.weaponmetadata[ "magicbox_settings" ].weaponitemspawnlist;
        }
        if ( isdefined( standard_list ) && isdefined( level.var_54989577c4e434aa ) )
        {
            if ( !level.cvp_box_weapon_list_checked )
            {
                level.cvp_box_weapon_list_checked = 1;
                cvp_debug_log_game::add_line( "BOX weapon list the same as standard=" + ( level.var_54989577c4e434aa == standard_list ) );
            }
            if ( level.var_54989577c4e434aa != standard_list )
            {
                level.var_54989577c4e434aa = standard_list;
                cvp_debug_log_game::add_line( "BOX weapon list: the standard one now, no Ballistic Knife" );
            }
        }
        wait level.cvp_seconds_between_list_checks;
    }
}

// Called once by init() in the main file, in every Zombies mode (the user's decision).
function start()
{
    if ( !istrue( level.cvp_box_map_wonder_weapons ) )
    {
        return;
    }
    // CONSTANTS (set once here and never changed)
    level.cvp_seconds_between_box_checks = 1;
    level.cvp_survival_mode_marker = "survival";    // in the Survival gametypes: zm_rb_survival, zm_rb_r_mod_survival

    // 1 in Survival when the setting is on; the watch still lets Mister Peeks Mayhem through
    level.cvp_box_is_survival = 0;
    if ( istrue( level.cvp_box_survival_only_ray_guns ) && isstring( level.cvp_gametype ) && issubstr( level.cvp_gametype, level.cvp_survival_mode_marker ) )
    {
        level.cvp_box_is_survival = 1;
    }
    level.cvp_box_keep_map_weapon_out = undefined;    // 1 = keep the switch on, 0 = keep it off: set by the watch

    level.cvp_box_switch_seen = undefined;
    level.cvp_box_limits_seen = undefined;
    level.cvp_box_switch_turned_off = 0;    // how often we turned it off (log)
    level.cvp_box_switch_turned_on = 0;     // how often we turned it on, in Survival (log)
    level thread cvp_watch_the_box();

    // CONSTANTS for Paradox Junction (set once here and never changed)
    level.cvp_paradox_map = "zm_sat_mantis";    // Paradox Junction
    level.cvp_paradox_wonder_weapon = "sat_ww_mantis_zm";    // its Wonder Weapon, upgraded or not
    if ( istrue( level.cvp_box_weapon_starts_paradox_upgrade ) && level.mapname == level.cvp_paradox_map && level.cvp_gametype != level.cvp_mode_directed )
    {
        level thread cvp_watch_paradox_quest();
    }
}

// Every second, the whole match: turns the switch off when a map script turned it
// on (in Survival: on when it is off), and logs the switch and the limits when they change.
function private cvp_watch_the_box()
{
    level endon( #"game_ended" );
    cvp_debug_log_game::add_line( "BOX map=" + cvp_value_text( level.mapname ) + " survival=" + level.cvp_box_is_survival );
    while ( true )
    {
        switch_now = "not set";
        if ( isdefined( level.var_20cf5eda0c956d52 ) )
        {
            switch_now = "" + istrue( level.var_20cf5eda0c956d52 );
        }
        if ( !isdefined( level.cvp_box_switch_seen ) || level.cvp_box_switch_seen != switch_now )
        {
            level.cvp_box_switch_seen = switch_now;
            cvp_debug_log_game::add_line( "BOX map's Wonder Weapon hidden=" + switch_now );
        }
        keep_out = level.cvp_box_is_survival && !cvp_mister_peeks_mayhem_enabled::is_on();
        if ( !isdefined( level.cvp_box_keep_map_weapon_out ) || level.cvp_box_keep_map_weapon_out != keep_out )
        {
            level.cvp_box_keep_map_weapon_out = keep_out;
            cvp_debug_log_game::add_line( "BOX Ray Guns only=" + keep_out + " (survival=" + level.cvp_box_is_survival + ", Mister Peeks Mayhem=" + cvp_mister_peeks_mayhem_enabled::is_on() + ")" );
        }
        if ( level.cvp_box_keep_map_weapon_out )
        {
            if ( !istrue( level.var_20cf5eda0c956d52 ) )
            {
                level magicbox::function_2e49cd8681e36211( 1 );
                level.cvp_box_switch_turned_on++;
                level.cvp_box_switch_seen = "1";
                cvp_debug_log_game::add_line( "BOX Survival: map's Wonder Weapon kept out, Ray Guns only (time " + level.cvp_box_switch_turned_on + ")" );
            }
        }
        else if ( istrue( level.var_20cf5eda0c956d52 ) )
        {
            level magicbox::function_2e49cd8681e36211( 0 );
            level.cvp_box_switch_turned_off++;
            level.cvp_box_switch_seen = "0";
            cvp_debug_log_game::add_line( "BOX map's Wonder Weapon shown again (time " + level.cvp_box_switch_turned_off + ")" );
        }
        limits_now = cvp_limits_text();
        if ( !isdefined( level.cvp_box_limits_seen ) || level.cvp_box_limits_seen != limits_now )
        {
            level.cvp_box_limits_seen = limits_now;
            cvp_debug_log_game::add_line( "BOX limits " + limits_now );
        }
        wait level.cvp_seconds_between_box_checks;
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
        wait level.cvp_seconds_between_box_checks;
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
// level.var_ebfb26f91bd45893 (hashed name): the upgrade quest; .var_1e5d943acb8a2ef8: what
// its first step keeps.
function private cvp_paradox_charges()
{
    if ( !isdefined( level.var_ebfb26f91bd45893 ) || !isdefined( level.var_ebfb26f91bd45893.var_1e5d943acb8a2ef8 ) || !isdefined( level.var_ebfb26f91bd45893.var_1e5d943acb8a2ef8.crafting_table_charges ) )
    {
        return 0;
    }
    return level.var_ebfb26f91bd45893.var_1e5d943acb8a2ef8.crafting_table_charges;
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
        level.cvp_paradox_weapons_now = level.cvp_paradox_weapons_now + " " + cvp_value_text( weapon.basename );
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
// .var_1e5d983acb8a37c4 (hashed name): what the quest's build step keeps.
function private cvp_paradox_workbench()
{
    if ( !isdefined( level.mantis_ww_quest.var_1e5d983acb8a37c4 ) )
    {
        return undefined;
    }
    return level.mantis_ww_quest.var_1e5d983acb8a37c4.ww_crafting_table;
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
        + ", limits " + cvp_limits_text() );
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
        workbench.interaction zm_quest::function_9170db4686f796e2();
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
// .var_6afd41378ae2cf21 (hashed name): the parts shown on it.
function private cvp_remove_parts_on_workbench()
{
    if ( !isdefined( level.mantis_ww_quest.var_1e5d983acb8a37c4 ) || !isdefined( level.mantis_ww_quest.var_1e5d983acb8a37c4.var_6afd41378ae2cf21 ) )
    {
        return;
    }
    cvp_debug_log_game::add_line( "BOX Paradox Junction: parts cleared from the workbench=" + level.mantis_ww_quest.var_1e5d983acb8a37c4.var_6afd41378ae2cf21.size );
    foreach ( part in level.mantis_ww_quest.var_1e5d983acb8a37c4.var_6afd41378ae2cf21 )
    {
        if ( isdefined( part ) )
        {
            part freescriptable();
        }
    }
    level.mantis_ww_quest.var_1e5d983acb8a37c4.var_6afd41378ae2cf21 = [];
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
    zm_quest::function_e65609834444650c( step );    // complete it as skipped, as the game does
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

// The box's limits as text: "<weapon>=<in use>/<limit> ...". The names are hashed,
// so only the six maps' own Wonder Weapons get a name; the others are "other".
function private cvp_limits_text()
{
    if ( !isdefined( level.var_8d848b3dc37f33a9 ) || !isarray( level.var_8d848b3dc37f33a9 ) )
    {
        return "not set";
    }
    text = level.var_8d848b3dc37f33a9.size + ":";
    foreach ( item_entry, limit in level.var_8d848b3dc37f33a9 )
    {
        in_use = 0;
        if ( isdefined( limit.spawneditems ) && isarray( limit.spawneditems ) )
        {
            in_use = limit.spawneditems.size;
        }
        text = text + " " + cvp_weapon_label( item_entry ) + "=" + in_use + "/" + cvp_value_text( limit.itemmax );
    }
    return text;
}

// Each map's own Wonder Weapon. Its box entry is "zm_sat_item_weapon_ww_<map>": the
// compiler gives the same hashes the map scripts use (checked 2026-12-16).
function private cvp_weapon_label( item_entry )
{
    if ( item_entry === %"itemspawnentry:zm_sat_item_weapon_ww_hornet" )
    {
        return "hornet_ww";
    }
    if ( item_entry === %"itemspawnentry:zm_sat_item_weapon_ww_firefly" )
    {
        return "firefly_ww";
    }
    if ( item_entry === %"itemspawnentry:zm_sat_item_weapon_ww_mantis" )
    {
        return "mantis_ww";
    }
    if ( item_entry === %"itemspawnentry:zm_sat_item_weapon_ww_locust" )
    {
        return "locust_ww";
    }
    if ( item_entry === %"itemspawnentry:zm_sat_item_weapon_ww_scarab" )
    {
        return "scarab_ww";
    }
    if ( item_entry === %"itemspawnentry:zm_sat_item_weapon_ww_ruby" )
    {
        return "ruby_ww";
    }
    return "other";
}

// A value for the log: only text and numbers, never a hashed name.
function private cvp_value_text( value )
{
    if ( !isdefined( value ) )
    {
        return "-";
    }
    if ( isstring( value ) || isnumber( value ) )
    {
        return "" + value;
    }
    return "(set, not text)";
}
