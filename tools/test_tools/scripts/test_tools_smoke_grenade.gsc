// Test Tools, switch level.tt_test_smoke_grenade: is the Smoke Grenade in the game's Zombies equipment list,
// can you hold and throw it, do zombies lose you in the smoke, does its pickup work, and does its medal
// show? Writes smoke_<mode>.json.
//
// Proved 2026-12-20 in Cursed and standard: it loads and works, and zombies ignore you in the smoke. The
// game's data has it as "equip_smoke", weapon "sat_smoke_grenade_mp", tactical slot, radius 330, 13 s. There
// is a ready Zombies pickup too, "zm_sat_item_smoke" ("zm_t10_item_smoke" is the one of Black Ops 6: nothing drops).
//
// What happens, in order, after round 1 starts:
//   2 s   writes the list's entry for it, next to the Stun Grenade's to compare
//   4 s   gives every player two, as the workbench does. Empty for 5 s: two new ones
//   12 s  medal 1: "Popcorn", one that works, to see how a medal looks in this mode
//   18 s  medal 2: "Smoked Out" as the game has it. Nothing should show: the lists of standard
//         and Cursed mark only this one of the equipment medals "omitted"
//   24 s  medal 3: "Smoked Out" again, after copying what the game knows about Popcorn to it
//   30 s  drops the pickup in front of the first player
//
// It also writes a line:
//   - for every piece of equipment that lands on the ground: who dropped it and how, to tell a zombie's
//     drop from a player's
//   - each time something about a player changes: tactical and count, in the smoke or not
//     (self.smoke_end_time, set by the game's zm.gsc), ignored by zombies or not (self.ignoreme), kills
//     from the smoke (self.smoke_kills, the medal "Smoked Out" comes at 5), and enemies so close that
//     the game does not ignore you
// The log is saved after every line, so the last one shows where the game stopped if it crashes.

#using scripts\common\callbacks;
#using scripts\common\utility;
#using scripts\mp\equipment;
#using scripts\mp\loot\common_item;
#using scripts\mp\rank;
#using scripts\mp\zm\points;
#using custom_scripts\test_tools_log;

#namespace tt_smoke_grenade;

function start( mode )
{
    level.tt_smoke = "equip_smoke";            // the game's name for the Smoke Grenade
    level.tt_tactical_slot = "secondary";      // the game's name for the tactical slot
    level.tt_smoke_count = 2;
    level.tt_max_smoke_lines = 300;
    level.tt_milliseconds_until_refill = 5000;
    level.tt_seconds_between_player_checks = 0.1;
    level.tt_enemy_is_close = 60;              // units: the game ignores you in the smoke only without an enemy this near
    level.tt_pickup_distance = 100;            // units in front of the player
    level.tt_seconds_between_medals = 6;

    level.tt_smoke_lines = [];
    level.tt_smoke_file = "smoke_" + mode;
    level callback::add( #"item_spawn_begin", &tt_on_item_spawn );
    level thread tt_test_smoke( mode );
}

function private tt_test_smoke( mode )
{
    level endon( #"game_ended" );
    level utility::flag_wait( "begin_round_logic" );
    wait 2;    // these times: see the list at the top
    tt_smoke_line( "mode=" + mode + " map=" + level.mapname + " entries in the equipment list=" + level.equipment.table.size );
    tt_smoke_line( "Smoke Grenade: " + tt_equipment_entry( level.tt_smoke ) );
    tt_smoke_line( "Stun Grenade: " + tt_equipment_entry( "equip_concussion" ) );
    if ( !isdefined( level.equipment.table[ level.tt_smoke ] ) )
    {
        tt_smoke_line( "not in the list: nothing to give, test stops" );
        return;
    }
    wait 2;
    foreach ( player in level.players )
    {
        player thread tt_smoke_player();
    }
    wait 8;
    tt_test_smoke_medal();
    wait level.tt_seconds_between_medals;
    tt_drop_smoke_pickup( level.players[ 0 ] );
}

// The list's entry in words. objweapon is the weapon the game made from the name.
function private tt_equipment_entry( equipment_name )
{
    entry = level.equipment.table[ equipment_name ];
    if ( !isdefined( entry ) )
    {
        return "NOT in the list";
    }
    return "id=" + tt_log::to_text( entry.id ) + " slot=" + tt_log::to_text( entry.defaultslot ) + " weapon=" + tt_weapon_text( entry.objweapon ) + " radius=" + tt_log::to_text( entry.bundle.smokeradius ) + " seconds=" + tt_log::to_text( entry.bundle.smokeduration );
}

// ---------------------------------------------------------------------
// The player and their grenades
// ---------------------------------------------------------------------

// self = player. Gives the grenades, then follows this player to the end of the match.
function private tt_smoke_player()
{
    self endon( #"disconnect" );
    level endon( #"game_ended" );
    self tt_give_smoke();
    self.tt_last_state = "";
    empty_since = undefined;
    while ( true )
    {
        state = self tt_smoke_state();
        if ( state != self.tt_last_state )
        {
            self.tt_last_state = state;
            tt_smoke_line( self.name + ": " + state );
        }
        if ( !self tt_out_of_smoke_grenades() )
        {
            empty_since = undefined;
        }
        else if ( !isdefined( empty_since ) )
        {
            empty_since = gettime();
        }
        else if ( gettime() - empty_since > level.tt_milliseconds_until_refill )
        {
            empty_since = undefined;
            self tt_give_smoke();
        }
        wait level.tt_seconds_between_player_checks;
    }
}

// True with no tactical, or with Smoke Grenades used up. Another tactical stays.
function private tt_out_of_smoke_grenades()
{
    if ( !isalive( self ) )
    {
        return 0;
    }
    tactical = self equipment_mp::getcurrentequipment( level.tt_tactical_slot );
    if ( !isdefined( tactical ) )
    {
        return 1;
    }
    return tactical == level.tt_smoke && ( self equipment_mp::getequipmentslotammo( level.tt_tactical_slot ) ?? 0 ) == 0;
}

// self = player.
function private tt_give_smoke()
{
    tt_smoke_line( self.name + ": giving " + level.tt_smoke_count + ", had " + tt_log::to_text( self equipment_mp::getcurrentequipment( level.tt_tactical_slot ) ) );
    self equipment_mp::giveequipment( level.tt_smoke, level.tt_tactical_slot );
    self equipment_mp::setequipmentslotammo( level.tt_tactical_slot, level.tt_smoke_count );
    tt_smoke_line( self.name + ": given, most you can carry=" + tt_log::to_text( self equipment_mp::getequipmentmaxammo( level.tt_smoke ) ) );
}

// What we follow about a player, in one line.
function private tt_smoke_state()
{
    in_smoke = isdefined( self.smoke_end_time );
    enemies_close = 0;
    if ( in_smoke )
    {
        foreach ( ai in getaiarrayinradius( self.origin, level.tt_enemy_is_close ) )
        {
            if ( isdefined( ai.team ) && ai.team != self.team )
            {
                enemies_close++;
            }
        }
    }
    return "tactical=" + tt_log::to_text( self equipment_mp::getcurrentequipment( level.tt_tactical_slot ) ) + " count=" + tt_log::to_text( self equipment_mp::getequipmentslotammo( level.tt_tactical_slot ) ) + " in_smoke=" + in_smoke + " ignored=" + tt_log::to_text( self.ignoreme ) + " smoke_kills=" + tt_log::to_text( self.smoke_kills ) + " enemies_close=" + enemies_close;
}

// ---------------------------------------------------------------------
// On the ground
// ---------------------------------------------------------------------

function private tt_drop_smoke_pickup( player )
{
    if ( !isdefined( player ) )
    {
        return;
    }
    place = player.origin + anglestoforward( player.angles ) * level.tt_pickup_distance;
    tt_smoke_line( "dropping the pickup" );
    level.tt_smoke_pickup = common_item::GAME_DROP_ITEM( %"itemspawnentry:zm_sat_item_smoke", 1, common_item::items_initspawnoptions_spawnfromposition( place, player.angles ) );
    tt_smoke_line( "pickup dropped=" + isdefined( level.tt_smoke_pickup ) );
}

// Runs before an item lands on the ground. self = what dropped it. Only equipment is written.
function private tt_on_item_spawn( params )
{
    item = params.itembundle;
    if ( isxhashasset( item ) )
    {
        item = getscriptbundle( item );
    }
    if ( !isdefined( item ) || !isdefined( item.ref ) || !issubstr( "" + item.ref, "equip_" ) )
    {
        return;
    }
    options = params.spawnoptions;
    tt_smoke_line( "on the ground: " + item.ref + " count=" + tt_log::to_text( params.count ) + " self_is_player=" + isplayer( self ) + " from_entity=" + isdefined( options.spawningentity ) + " from_player=" + ( isdefined( options.spawningentity ) && isplayer( options.spawningentity ) ) + " by_workbench=" + tt_log::to_text( options.GAME_MADE_AT_WORKBENCH ) );
}

// ---------------------------------------------------------------------
// The medal "Smoked Out"
// ---------------------------------------------------------------------

// Shows three medals, one after the other (see the top).
function private tt_test_smoke_medal()
{
    tt_show_medal( "medal 1, Popcorn", #"medal_popcorn" );
    wait level.tt_seconds_between_medals;
    tt_show_medal( "medal 2, Smoked Out as it is", #"medal_smokedout" );
    wait level.tt_seconds_between_medals;
    tt_repair_smoke_medal();
    tt_show_medal( "medal 3, Smoked Out repaired", #"medal_smokedout" );
}

function private tt_show_medal( title, medal )
{
    tt_smoke_line( title + ": " + tt_medal_text( medal ) );
    foreach ( player in level.players )
    {
        player points::zm_do_score_event( medal );
    }
}

// What the game knows about a medal: one list on level per value.
function private tt_medal_text( medal )
{
    return "is_medal=" + tt_log::to_text( level.GAME_MEDALS[ medal ] ) + " show_text=" + tt_log::to_text( level.GAME_MEDAL_TEXT_SHOWN[ medal ] ) + " blocked=" + tt_log::to_text( level.GAME_MEDALS_LEFT_OUT[ medal ] ) + " points=" + tt_log::to_text( level.scoreinfo_value[ medal ] ) + " xp=" + tt_log::to_text( level.scoreinfo_xp[ medal ] ) + " group=" + isdefined( level.scoreinfo_group[ medal ] );
}

// Gives "Smoked Out" the same values as "Popcorn", with the game's own function.
function private tt_repair_smoke_medal()
{
    if ( isdefined( level.GAME_MEDALS_LEFT_OUT[ #"medal_smokedout" ] ) )
    {
        level.GAME_MEDALS_LEFT_OUT[ #"medal_smokedout" ] = undefined;
    }
    rank::registerscoreinfo( #"medal_smokedout", #"isaward", level.GAME_MEDALS[ #"medal_popcorn" ] ?? 1 );
    if ( isdefined( level.GAME_MEDAL_TEXT_SHOWN[ #"medal_popcorn" ] ) )
    {
        rank::registerscoreinfo( #"medal_smokedout", #"GAME_SHOW_MEDAL_TEXT", level.GAME_MEDAL_TEXT_SHOWN[ #"medal_popcorn" ] );
    }
    if ( isdefined( level.scoreinfo_value[ #"medal_popcorn" ] ) )
    {
        rank::registerscoreinfo( #"medal_smokedout", #"value", level.scoreinfo_value[ #"medal_popcorn" ] );
    }
    if ( isdefined( level.scoreinfo_xp[ #"medal_popcorn" ] ) )
    {
        rank::registerscoreinfo( #"medal_smokedout", #"xp", level.scoreinfo_xp[ #"medal_popcorn" ] );
    }
    if ( isdefined( level.scoreinfo_group[ #"medal_popcorn" ] ) )
    {
        rank::registerscoreinfo( #"medal_smokedout", #"group", level.scoreinfo_group[ #"medal_popcorn" ] );
    }
}

// ---------------------------------------------------------------------
// The log
// ---------------------------------------------------------------------

function private tt_weapon_text( weapon )
{
    if ( !isweapon( weapon ) )
    {
        return "none";
    }
    return weapon.basename;
}

// Adds a line and saves at once.
function private tt_smoke_line( text )
{
    line_number = level.tt_smoke_lines.size;
    if ( line_number >= level.tt_max_smoke_lines )
    {
        return;
    }
    level.tt_smoke_lines[ line_number ] = "t" + gettime() + " " + text;
    nengine_store_set( level.tt_log_store, "count", level.tt_smoke_lines.size );
    nengine_store_set( level.tt_log_store, tt_log::line_key( line_number ), level.tt_smoke_lines[ line_number ] );
    nengine_store_save( level.tt_log_store, level.tt_smoke_file );
}
