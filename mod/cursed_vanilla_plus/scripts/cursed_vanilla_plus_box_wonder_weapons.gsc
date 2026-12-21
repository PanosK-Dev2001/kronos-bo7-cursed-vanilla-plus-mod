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
//  - The Wonder Weapon quests of Firefly, Hornet, Locust, Mantis, Ruby and Scarab
//    turn the switch on when the match starts and off when the quest is done.
//    Hornet and Firefly then raise their weapon's limit by 4, Locust and Mantis by 3.
//  - Directed mode turns it on; Locust survival and a Firefly event turn it off.
//    In Directed mode the map's Wonder Weapon is then in the box too.
//
// Seen in a match (2026-12-16, Mantis): the quest turns the switch on 1 s in; the
// Mantis, Locust and Hornet Wonder Weapons have a limit of 1 before their quest,
// Ruby's 2, Firefly and Scarab none: no limit blocks a map's own one. We turn
// the switch off with the game's own function whenever it is on, and leave the
// limits alone.
// The quests still run, still raise their limit, and still give their reward.
//
// Survival is the other way round (the user's decision, 2026-12-16): no quest runs
// there, so without the mod the switch stays off and the map's own Wonder Weapon can
// come out (the Locust lighthouse even adds it). There we turn the switch on and keep
// it on: the box gives the Ray Gun and the Ray Gun Mark II only.
// Except with Mister Peeks Mayhem on (the user's decision, 2026-12-16): there Survival
// is like the other modes, the map's own Wonder Weapon can come out. In Survival,
// Mayhem keeps the Survival gametype and only its rules change, so we ask
// cvp_mister_peeks_mayhem::is_on() every second (the rules may be read late).
//
// Paradox Junction (the user's decision, 2026-12-21): there the box copy also finishes
// the map's Wonder Weapon quest. Without that, the weapon's upgrade quest never starts
// (it waits for the flag mantis_ww_quest_completed) and four side Easter eggs neither
// (alchemy, scarf, mannequin, cooking: they wait for the quest itself). Other maps need
// nothing (checked 2026-12-21, see docs/NOTES.md).
// How (public copy of zm_quest.gsc and the Paradox quest scripts):
//  - Once a player holds sat_ww_mantis_zm while the quest runs, every step not done yet
//    is completed as "skipped" (zm_quest::function_e65609834444650c), the call the
//    game's save system uses when a match is resumed with the quest done, and the one
//    Kowakujo's main quest uses to skip that map's Wonder Weapon quest.
//  - The steps' own ends then do the rest: the parts count as found, building at the
//    workbench is switched off (which the upgrade's last step waits for), the flag
//    mantis_ww_quest_completed is set and the box's limit for the weapon goes from 1 to 4.
//  - So the weapon can no longer be built in that match: the box copy is the quest weapon.
//  - Only while a player holds the weapon: when no one does, the game puts a free one at
//    the workbench's respawn spot.
//  - Not in Directed: its guidance follows the quest's steps. Not in Survival either,
//    where the quest does not run (level.mantis_ww_quest is never made).
//
// Started by the main file, cursed_vanilla_plus.gsc.

#using scripts\common\utility;
#using scripts\mp\magicbox;
#using scripts\mp\zm\systems\zm_quest;
#using custom_scripts\cursed_vanilla_plus_debug_log;
#using custom_scripts\cursed_vanilla_plus_mister_peeks_mayhem;

#namespace cvp_box_wonder_weapons;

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
                cvp_debug_log::add_line( "BOX weapon list the same as standard=" + ( level.var_54989577c4e434aa == standard_list ) );
            }
            if ( level.var_54989577c4e434aa != standard_list )
            {
                level.var_54989577c4e434aa = standard_list;
                cvp_debug_log::add_line( "BOX weapon list: the standard one now, no Ballistic Knife" );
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
    if ( istrue( level.cvp_box_weapon_finishes_paradox_quest ) && level.mapname == level.cvp_paradox_map && level.cvp_gametype != level.cvp_mode_directed )
    {
        level thread cvp_finish_paradox_quest_with_box_weapon();
    }
}

// Every second, the whole match: turns the switch off when a map script turned it
// on (in Survival: on when it is off), and logs the switch and the limits when they change.
function private cvp_watch_the_box()
{
    level endon( #"game_ended" );
    cvp_debug_log::add_line( "BOX map=" + cvp_value_text( level.mapname ) + " survival=" + level.cvp_box_is_survival );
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
            cvp_debug_log::add_line( "BOX map's Wonder Weapon hidden=" + switch_now );
        }
        keep_out = level.cvp_box_is_survival && !cvp_mister_peeks_mayhem::is_on();
        if ( !isdefined( level.cvp_box_keep_map_weapon_out ) || level.cvp_box_keep_map_weapon_out != keep_out )
        {
            level.cvp_box_keep_map_weapon_out = keep_out;
            cvp_debug_log::add_line( "BOX Ray Guns only=" + keep_out + " (survival=" + level.cvp_box_is_survival + ", Mister Peeks Mayhem=" + cvp_mister_peeks_mayhem::is_on() + ")" );
        }
        if ( level.cvp_box_keep_map_weapon_out )
        {
            if ( !istrue( level.var_20cf5eda0c956d52 ) )
            {
                level magicbox::function_2e49cd8681e36211( 1 );
                level.cvp_box_switch_turned_on++;
                level.cvp_box_switch_seen = "1";
                cvp_debug_log::add_line( "BOX Survival: map's Wonder Weapon kept out, Ray Guns only (time " + level.cvp_box_switch_turned_on + ")" );
            }
        }
        else if ( istrue( level.var_20cf5eda0c956d52 ) )
        {
            level magicbox::function_2e49cd8681e36211( 0 );
            level.cvp_box_switch_turned_off++;
            level.cvp_box_switch_seen = "0";
            cvp_debug_log::add_line( "BOX map's Wonder Weapon shown again (time " + level.cvp_box_switch_turned_off + ")" );
        }
        limits_now = cvp_limits_text();
        if ( !isdefined( level.cvp_box_limits_seen ) || level.cvp_box_limits_seen != limits_now )
        {
            level.cvp_box_limits_seen = limits_now;
            cvp_debug_log::add_line( "BOX limits " + limits_now );
        }
        wait level.cvp_seconds_between_box_checks;
    }
}

// Every second until the Paradox Junction Wonder Weapon quest is done, or until we
// finished it. Every stage writes its log line before the next one runs, so the log
// shows where it stopped (the first version, 2026-12-21, stopped without a line).
// level.mantis_ww_quest: the quest, made by the map's quest script (only when the match
// rules have Wonder Weapon quests); .started / .completed / .steps are zm_quest's fields.
function private cvp_finish_paradox_quest_with_box_weapon()
{
    level endon( #"game_ended" );
    level.cvp_paradox_quest_handled = 0;    // 1 = nothing more to watch
    level.cvp_paradox_quest_seen = "";      // the quest as last logged
    level.cvp_paradox_weapons_seen = "";    // the players' weapons as last logged
    level.cvp_paradox_weapon_held = 0;      // 1 = a player holds the Wonder Weapon
    cvp_debug_log::add_line( "BOX Paradox Junction: watch started" );
    while ( !level.cvp_paradox_quest_handled )
    {
        cvp_look_at_paradox_quest();
        cvp_look_at_players_weapons();
        cvp_finish_paradox_quest_if_ready();
        wait level.cvp_seconds_between_box_checks;
    }
}

// Logs the quest when it changed: is it there, started, done, and how many steps.
function private cvp_look_at_paradox_quest()
{
    quest_text = "not there";
    if ( isdefined( level.mantis_ww_quest ) )
    {
        quest_text = "started=" + istrue( level.mantis_ww_quest.started ) + " done=" + istrue( level.mantis_ww_quest.completed ) + " has steps=" + isdefined( level.mantis_ww_quest.steps );
    }
    if ( quest_text != level.cvp_paradox_quest_seen )
    {
        level.cvp_paradox_quest_seen = quest_text;
        cvp_debug_log::add_line( "BOX Paradox Junction: quest " + quest_text );
    }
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
    if ( level.cvp_paradox_weapons_now != level.cvp_paradox_weapons_seen )
    {
        level.cvp_paradox_weapons_seen = level.cvp_paradox_weapons_now;
        cvp_debug_log::add_line( "BOX Paradox Junction: " + level.cvp_paradox_weapons_now + " Wonder Weapon held=" + level.cvp_paradox_weapon_held );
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

// Finishes the quest when it runs and a player holds the weapon. Nothing to do when the
// player built the weapon: the quest is done then.
function private cvp_finish_paradox_quest_if_ready()
{
    if ( !isdefined( level.mantis_ww_quest ) || !istrue( level.mantis_ww_quest.started ) || !isdefined( level.mantis_ww_quest.steps ) )
    {
        return;
    }
    if ( istrue( level.mantis_ww_quest.completed ) )
    {
        level.cvp_paradox_quest_handled = 1;
        cvp_debug_log::add_line( "BOX Paradox Junction: Wonder Weapon quest done by the game itself" );
        return;
    }
    if ( !level.cvp_paradox_weapon_held )
    {
        return;
    }
    level.cvp_paradox_quest_handled = 1;
    cvp_debug_log::add_line( "BOX Paradox Junction: a player holds the Wonder Weapon, finishing the quest; steps=" + level.mantis_ww_quest.steps.size );
    level thread cvp_skip_paradox_quest_steps();
}

// Completes every step of the quest not done yet as skipped, as the game does, then logs
// what the steps' own ends did a few seconds later.
function private cvp_skip_paradox_quest_steps()
{
    level endon( #"game_ended" );
    level.cvp_seconds_until_paradox_check = 5;    // CONSTANT
    level.cvp_paradox_steps_done_before = 0;
    level.cvp_paradox_steps_skipped = 0;
    foreach ( step in level.mantis_ww_quest.steps )
    {
        cvp_skip_paradox_quest_step( step );
    }
    cvp_debug_log::add_line( "BOX Paradox Junction: steps done before=" + level.cvp_paradox_steps_done_before + ", completed now=" + level.cvp_paradox_steps_skipped );
    wait level.cvp_seconds_until_paradox_check;
    cvp_debug_log::add_line( "BOX Paradox Junction " + level.cvp_seconds_until_paradox_check + " s later: quest done=" + istrue( level.mantis_ww_quest.completed )
        + ", quest flag=" + cvp_flag_text( "mantis_ww_quest_completed" )
        + ", building off=" + cvp_flag_text( "mantis_ww_quest_crafting_table_build_disabled" )
        + ", limits " + cvp_limits_text() );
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
