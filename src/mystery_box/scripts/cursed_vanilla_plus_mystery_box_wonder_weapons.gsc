// Cursed Vanilla Plus: the map's own Wonder Weapon is in the Mystery Box from the start.
// Until a map's Wonder Weapon quest is done, the box gives only the general Wonder
// Weapons (the Ray Gun ...), not the map's own one.
//
// How (public copy of the game's scripts, magicbox.gsc):
//  - One switch decides it: level.GAME_BOX_HIDES_MAP_WONDER_WEAPON, set with
//    magicbox::GAME_HIDE_MAP_WONDER_WEAPON( 1 or 0 ). While it is 1, the box takes
//    its Wonder Weapon from the general list and leaves the map's one out of the
//    spinning weapons.
//  - The box also has a limit per weapon: how many may exist at once,
//    level.GAME_BOX_LIMITS[ item ].itemmax. At the limit, the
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
// On Paradox Junction a Wonder Weapon from the box also starts its upgrade:
// paradox_junction_wonder_weapon_quest.
// Started by the main file, cursed_vanilla_plus.gsc.

#using scripts\mp\magicbox;
#using custom_scripts\cursed_vanilla_plus_debug_log_game;
#using custom_scripts\cursed_vanilla_plus_mister_peeks_mayhem_enabled;

#namespace cvp_mystery_box_wonder_weapons;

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
}

// Every second, the whole match: turns the switch off when a map script turned it
// on (in Survival: on when it is off), and logs the switch and the limits when they change.
function private cvp_watch_the_box()
{
    level endon( #"game_ended" );
    cvp_debug_log_game::add_line( "BOX map=" + value_text( level.mapname ) + " survival=" + level.cvp_box_is_survival );
    while ( true )
    {
        switch_now = "not set";
        if ( isdefined( level.GAME_BOX_HIDES_MAP_WONDER_WEAPON ) )
        {
            switch_now = "" + istrue( level.GAME_BOX_HIDES_MAP_WONDER_WEAPON );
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
            if ( !istrue( level.GAME_BOX_HIDES_MAP_WONDER_WEAPON ) )
            {
                level magicbox::GAME_HIDE_MAP_WONDER_WEAPON( 1 );
                level.cvp_box_switch_turned_on++;
                level.cvp_box_switch_seen = "1";
                cvp_debug_log_game::add_line( "BOX Survival: map's Wonder Weapon kept out, Ray Guns only (time " + level.cvp_box_switch_turned_on + ")" );
            }
        }
        else if ( istrue( level.GAME_BOX_HIDES_MAP_WONDER_WEAPON ) )
        {
            level magicbox::GAME_HIDE_MAP_WONDER_WEAPON( 0 );
            level.cvp_box_switch_turned_off++;
            level.cvp_box_switch_seen = "0";
            cvp_debug_log_game::add_line( "BOX map's Wonder Weapon shown again (time " + level.cvp_box_switch_turned_off + ")" );
        }
        limits_now = limits_text();
        if ( !isdefined( level.cvp_box_limits_seen ) || level.cvp_box_limits_seen != limits_now )
        {
            level.cvp_box_limits_seen = limits_now;
            cvp_debug_log_game::add_line( "BOX limits " + limits_now );
        }
        wait level.cvp_seconds_between_box_checks;
    }
}

// The box's limits as text: "<weapon>=<in use>/<limit> ...". The names are hashed,
// so only the six maps' own Wonder Weapons get a name; the others are "other".
function limits_text()
{
    if ( !isdefined( level.GAME_BOX_LIMITS ) || !isarray( level.GAME_BOX_LIMITS ) )
    {
        return "not set";
    }
    text = level.GAME_BOX_LIMITS.size + ":";
    foreach ( item_entry, limit in level.GAME_BOX_LIMITS )
    {
        in_use = 0;
        if ( isdefined( limit.spawneditems ) && isarray( limit.spawneditems ) )
        {
            in_use = limit.spawneditems.size;
        }
        text = text + " " + cvp_weapon_label( item_entry ) + "=" + in_use + "/" + value_text( limit.itemmax );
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
function value_text( value )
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
