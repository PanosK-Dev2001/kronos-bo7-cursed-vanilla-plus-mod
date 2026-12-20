// Test Tools: test tools, not part of Cursed Vanilla Plus. Every Zombies mode.
// Deploy with: .\deploy.ps1 -TestTools
// (Before 2026-12-17 two tools: test_box and test_essence.)
//
// Six tests, each with its switch below (1 = on, 0 = off). They don't get in each
// other's way, but turn on only what you are testing:
// - Wonder Weapons: every spin of the Mystery Box asks for the map's own Wonder
//   Weapon, so a test does not wait for luck.
// - Ballistic Knife: counts the Ballistic Knives in 3000 rolls of each box weapon
//   list, without spinning the box. Writes kronos/test_tools/rolls_<mode>.json.
// - Essence: every player gets a lot of Essence once, when round 1 starts, to
//   check prices without playing for it.
// - Salvage: the same for salvage (the game's currency #"salvage"), to craft
//   without playing for it.
// - Dividing by 0: two minutes after round 1 starts, divides by 0 the way the Scarab
//   boss fight does for a player without a vest, and writes what came out.
//   Writes kronos/test_tools/divide_<mode>.json.
// - Smoke Grenade: is it in the game's Zombies equipment list, can it be held and
//   thrown, do zombies lose you in the smoke, and does its pickup work.
//   Writes kronos/test_tools/smoke_<mode>.json. Not together with the Ballistic Knife
//   test: both write the same keys (l000, l001, ...).
// Everything this tool adds starts with tt_.
//
// WONDER WEAPONS. How (public copy of the game's scripts, magicbox.gsc): after the
// roll, the box takes a forced item when level.var_a28a6b70b096f4e5 (hashed name)
// holds an item name, and adds "itemspawnentry:" in front. The game's training
// course uses the same field. The forced item still goes through the box's own
// checks: when that Wonder Weapon is at its limit, or the player already holds it,
// the box rolls again from the normal weapons. So this shows whether the limit lets
// the map's own Wonder Weapon out. Each map's entry is "zm_sat_item_weapon_ww_<map>":
// the compiler gives the same hashes the map scripts use.
// In Survival (a gametype with "survival" in its name) our mod keeps the map's own
// Wonder Weapon out, and forcing it would go past that. So there every spin takes
// the Wonder Weapon roll instead: the box's chance table
// (level.s_magicbox_scaling.var_e706c54ff9d8cadc, hashed name) gets support 0,
// equipment 0 and Wonder Weapons 100. Then only Ray Guns should come out. Survival
// with Mister Peeks Mayhem is like the other modes for our mod, so there it forces
// the map's own one too. Mayhem in Survival is a rule:
// level.gametypebundle.var_2a42ba6a1a4e260d (hashed name), read every second.
//
// BALLISTIC KNIFE. Forcing the knife would prove nothing: the forced item above is
// built from its name after the roll, so it skips the weapon list. Instead: each
// spin the box rolls one item with common_item::items_selectfromlist( list, 1 ),
// which only picks from the list: it spawns nothing and counts nothing. This makes
// the same roll 3000 times for three lists and counts the knives:
// - the list the box uses now: level.var_54989577c4e434aa (hashed name)
// - the box's own list: magicbox::get_magicbox_bundle().weaponitemspawnlist
//   (Cursed: the standard one plus the knife; standard mode: none, it uses the next)
// - the standard list: level.weaponmetadata[ "magicbox_settings" ].weaponitemspawnlist
// The knife is about 1 roll in 100 in the Cursed list, so about 30 in 3000.
//
// ESSENCE. Given 1 s after the game's flag "begin_round_logic" (round 1 has
// started): earlier, the game could still set the starting Essence over ours.

// DIVIDING BY 0. The Scarab boss has an attack that takes one vest level of armor:
// int( maxarmorhealth / platecarrierlevel ) (public copy of the game's scripts). Without a
// vest both are 0. If the game stops a script there, the fight would break. Each
// division runs in a thread of its own, so one that stops does not stop the other:
// a line "started" without a line "result" means the script was stopped.

// SMOKE GRENADE. The public copy of the game's data says the Zombies equipment list has
// it: name "equip_smoke", weapon "sat_smoke_grenade_mp", tactical slot, radius 330, 13 s.
// Proved 2026-12-20 in Cursed and standard: it loads and works, and zombies ignore you in it.
// There is a ready Zombies pickup too, "zm_sat_item_smoke" ("zm_t10_item_smoke" is the one of
// Black Ops 6: no entry, so nothing drops). In order, after round 1 starts:
//   2 s   writes the list's entry for it, next to the Stun Grenade's to compare
//   4 s   gives every player two, as the crafting table does. Empty for 5 s: two new ones
//   12 s  medal 1: "Popcorn", one that works, to see how a medal looks in this mode
//   18 s  medal 2: "Smoked Out" as the game has it. Nothing should show: the score event
//         lists of standard and Cursed mark only this one of the equipment medals "omitted"
//   24 s  medal 3: "Smoked Out" again, after copying what the game knows about Popcorn to it
//   30 s  drops the pickup in front of the first player
// It also writes every equipment item that lands on the ground (the game's callback
// "item_spawn_begin"): who dropped it and how, to tell a zombie's drop from a player's.
// The log is saved after every line, so the last line shows where the game stopped if it
// crashes. After that it writes a line each time something about a player changes:
// tactical and count, in the smoke or not (self.smoke_end_time, set by the game's zm.gsc),
// ignored by zombies or not (self.ignoreme), kills from the smoke (self.smoke_kills, the
// game's "Smoked Out" medal comes at 5), enemies within 60 units (the game ignores you
// only when there are none).

#using scripts\common\callbacks;
#using scripts\common\system;
#using scripts\common\utility;
#using scripts\mp\common\utility\game_utility;
#using scripts\mp\currency;
#using scripts\mp\equipment;
#using scripts\mp\loot\common_item;
#using scripts\mp\magicbox;
#using scripts\mp\rank;
#using scripts\mp\zm\points;

#namespace test_tools;

function private autoexec __init__system__()
{
    system::register( #"test_tools", undefined, &init, undefined );
}

function init()
{
    // SWITCHES: 1 = on, 0 = off
    level.tt_test_wonder_weapons = 0;     // every box spin asks for the map's own Wonder Weapon
    level.tt_test_ballistic_knife = 0;    // count Ballistic Knives in 3000 rolls of each box list
    level.tt_give_essence = 1;            // every player gets level.tt_essence when round 1 starts
    level.tt_give_salvage = 1;            // every player gets level.tt_salvage then

    level.tt_test_divide_by_zero = 0;     // divide by 0 once, and write what came out
    level.tt_test_smoke_grenade = 0;      // give Smoke Grenades, and write what the game does with them

    // SETTINGS
    level.tt_essence = 900000;    // the game's own maximum is 999999
    level.tt_salvage = 50000;

    // CONSTANTS
    level.tt_rolls_per_list = 3000;
    level.tt_rolls_between_waits = 100;    // a short wait now and then, so the game does not stall
    level.tt_seconds_after_box_is_set = 5;    // our mod puts the standard list in within 1 s
    level.tt_log_store = "test_tools";    // kronos/test_tools/
    level.tt_smoke = "equip_smoke";       // the game's name for the Smoke Grenade
    level.tt_smoke_count = 2;
    level.tt_max_smoke_lines = 300;

    mode = game_utility::getgametype();
    if ( !isstring( mode ) || !issubstr( mode, "zm_" ) )
    {
        return;
    }
    if ( level.tt_test_wonder_weapons )
    {
        level thread tt_set_the_box( mode );
    }
    if ( level.tt_test_ballistic_knife )
    {
        level.tt_lines = [];
        level thread tt_count_knives( mode );
    }
    if ( level.tt_test_divide_by_zero )
    {
        level thread tt_divide_by_zero( mode );
    }
    if ( level.tt_test_smoke_grenade )
    {
        level.tt_smoke_lines = [];
        level.tt_smoke_file = "smoke_" + mode;
        level callback::add( #"item_spawn_begin", &tt_on_item_spawn );
        level thread tt_test_smoke( mode );
    }
    if ( level.tt_give_essence || level.tt_give_salvage )
    {
        level callback::add( #"player_spawned", &tt_on_player_spawned );
    }
}

// ---------------------------------------------------------------------
// Wonder Weapons
// ---------------------------------------------------------------------

// The box's entry for this map's own Wonder Weapon, or undefined.
function private tt_map_wonder_weapon_entry()
{
    switch ( level.mapname )
    {
        case "zm_sat_firefly":
            return "zm_sat_item_weapon_ww_firefly";
        case "zm_sat_hornet":
            return "zm_sat_item_weapon_ww_hornet";
        case "zm_sat_locust":
            return "zm_sat_item_weapon_ww_locust";
        case "zm_sat_mantis":
            return "zm_sat_item_weapon_ww_mantis";
        case "zm_sat_ruby":
            return "zm_sat_item_weapon_ww_ruby";
        case "zm_sat_scarab":
            return "zm_sat_item_weapon_ww_scarab";
    }
    return undefined;
}

// Every second, the whole match: the box's rules may be read late.
function private tt_set_the_box( mode )
{
    level endon( #"game_ended" );
    while ( true )
    {
        is_mayhem = isdefined( level.gametypebundle ) && istrue( level.gametypebundle.var_2a42ba6a1a4e260d );
        if ( issubstr( mode, "survival" ) && !is_mayhem )
        {
            tt_every_spin_a_wonder_weapon_roll();
        }
        else
        {
            entry = tt_map_wonder_weapon_entry();
            if ( isdefined( entry ) )
            {
                level.var_a28a6b70b096f4e5 = entry;
            }
        }
        wait 1;
    }
}

// Survival: every spin takes the Wonder Weapon roll.
function private tt_every_spin_a_wonder_weapon_roll()
{
    if ( isdefined( level.s_magicbox_scaling ) && isarray( level.s_magicbox_scaling.var_e706c54ff9d8cadc ) )
    {
        foreach ( chances in level.s_magicbox_scaling.var_e706c54ff9d8cadc )
        {
            chances.supportchance = 0;
            chances.equipmentchance = 0;
            chances.ultrachance = 100;
        }
    }
}

// ---------------------------------------------------------------------
// Ballistic Knife
// ---------------------------------------------------------------------

function private tt_count_knives( mode )
{
    level endon( #"game_ended" );
    while ( !isdefined( level.var_54989577c4e434aa ) )
    {
        wait 1;
    }
    wait level.tt_seconds_after_box_is_set;

    standard_list = undefined;
    if ( isdefined( level.weaponmetadata ) && isdefined( level.weaponmetadata[ "magicbox_settings" ] ) )
    {
        standard_list = level.weaponmetadata[ "magicbox_settings" ].weaponitemspawnlist;
    }
    box_bundle = magicbox::get_magicbox_bundle();
    own_list = undefined;
    if ( isdefined( box_bundle ) )
    {
        own_list = box_bundle.weaponitemspawnlist;
    }

    tt_add_line( "mode=" + mode + " map=" + level.mapname + " rolls per list=" + level.tt_rolls_per_list );
    tt_add_line( "the box's own list: " + tt_list_state( own_list ) + ", the same as standard=" + tt_same( own_list, standard_list ) );
    tt_add_line( "the list the box uses now, the same as standard=" + tt_same( level.var_54989577c4e434aa, standard_list ) );
    tt_save( mode );
    tt_add_line( "knives from the list the box uses now: " + tt_count_in_rolls( level.var_54989577c4e434aa ) );
    tt_save( mode );
    if ( isdefined( own_list ) )
    {
        tt_add_line( "knives from the box's own list: " + tt_count_in_rolls( own_list ) );
        tt_save( mode );
    }
    if ( isdefined( standard_list ) )
    {
        tt_add_line( "knives from the standard list: " + tt_count_in_rolls( standard_list ) );
    }
    tt_add_line( "done" );
    tt_save( mode );
}

// "<knives> (rolls with no item: <n>)"
function private tt_count_in_rolls( list )
{
    if ( !isdefined( list ) )
    {
        return "no list";
    }
    knife_entry = %"itemspawnentry:zm_sat_item_weapon_me_ballisticknife";
    knives = 0;
    empty_rolls = 0;
    for ( roll = 1; roll <= level.tt_rolls_per_list; roll++ )
    {
        rolled = common_item::items_selectfromlist( list, 1 );
        if ( !isarray( rolled ) || rolled.size == 0 || !isdefined( rolled[ 0 ] ) )
        {
            empty_rolls++;
        }
        else if ( rolled[ 0 ] == knife_entry )
        {
            knives++;
        }
        if ( roll % level.tt_rolls_between_waits == 0 )
        {
            wait 0.05;
        }
    }
    return knives + " (rolls with no item: " + empty_rolls + ")";
}

function private tt_list_state( list )
{
    if ( isdefined( list ) )
    {
        return "set";
    }
    return "none (the box uses the standard one)";
}

function private tt_same( list, standard_list )
{
    if ( !isdefined( list ) || !isdefined( standard_list ) )
    {
        return "-";
    }
    return "" + ( list == standard_list );
}

function private tt_add_line( text )
{
    level.tt_lines[ level.tt_lines.size ] = "t" + gettime() + " " + text;
}

// nengine_store_set / nengine_store_save: Kronos's storage functions; they write
// cod25/kronos/<store>/<file>.json (keys l000, l001, ...).
function private tt_save( mode )
{
    nengine_store_set( level.tt_log_store, "count", level.tt_lines.size );
    for ( line_number = 0; line_number < level.tt_lines.size; line_number++ )
    {
        key = "l00" + line_number;
        if ( line_number >= 10 )
        {
            key = "l0" + line_number;
        }
        nengine_store_set( level.tt_log_store, key, level.tt_lines[ line_number ] );
    }
    nengine_store_save( level.tt_log_store, "rolls_" + mode );
}

// ---------------------------------------------------------------------
// Dividing by 0
// ---------------------------------------------------------------------

// The numbers live in level fields, so the compiler cannot work them out beforehand.
function private tt_divide_by_zero( mode )
{
    level endon( #"game_ended" );
    level utility::flag_wait( "begin_round_logic" );
    wait 120;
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

function private tt_write_division( division, text )
{
    nengine_store_set( level.tt_log_store, division, text );
    nengine_store_save( level.tt_log_store, level.tt_divide_file );
}

// ---------------------------------------------------------------------
// Smoke Grenade
// ---------------------------------------------------------------------

function private tt_test_smoke( mode )
{
    level endon( #"game_ended" );
    level utility::flag_wait( "begin_round_logic" );
    wait 2;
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
    wait 6;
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
    return "id=" + tt_text( entry.id ) + " slot=" + tt_text( entry.defaultslot ) + " weapon=" + tt_weapon_text( entry.objweapon ) + " radius=" + tt_text( entry.bundle.smokeradius ) + " seconds=" + tt_text( entry.bundle.smokeduration );
}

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
        else if ( gettime() - empty_since > 5000 )
        {
            empty_since = undefined;
            self tt_give_smoke();
        }
        wait 0.1;
    }
}

// True with no tactical, or with Smoke Grenades used up. Another tactical stays.
function private tt_out_of_smoke_grenades()
{
    if ( !isalive( self ) )
    {
        return 0;
    }
    tactical = self equipment_mp::getcurrentequipment( "secondary" );
    if ( !isdefined( tactical ) )
    {
        return 1;
    }
    return tactical == level.tt_smoke && ( self equipment_mp::getequipmentslotammo( "secondary" ) ?? 0 ) == 0;
}

// "secondary" is the game's name for the tactical slot.
function private tt_give_smoke()
{
    tt_smoke_line( self.name + ": giving " + level.tt_smoke_count + ", had " + tt_text( self equipment_mp::getcurrentequipment( "secondary" ) ) );
    self equipment_mp::giveequipment( level.tt_smoke, "secondary" );
    self equipment_mp::setequipmentslotammo( "secondary", level.tt_smoke_count );
    tt_smoke_line( self.name + ": given, most you can carry=" + tt_text( self equipment_mp::getequipmentmaxammo( level.tt_smoke ) ) );
}

function private tt_smoke_state()
{
    in_smoke = isdefined( self.smoke_end_time );
    enemies_close = 0;
    if ( in_smoke )
    {
        foreach ( ai in getaiarrayinradius( self.origin, 60 ) )
        {
            if ( isdefined( ai.team ) && ai.team != self.team )
            {
                enemies_close++;
            }
        }
    }
    return "tactical=" + tt_text( self equipment_mp::getcurrentequipment( "secondary" ) ) + " count=" + tt_text( self equipment_mp::getequipmentslotammo( "secondary" ) ) + " in_smoke=" + in_smoke + " ignored=" + tt_text( self.ignoreme ) + " smoke_kills=" + tt_text( self.smoke_kills ) + " enemies_close=" + enemies_close;
}

// 100 units in front of the player. function_57b88e025e5fb03e (hashed name) is the game's
// "drop this item": item, how many, where.
function private tt_drop_smoke_pickup( player )
{
    if ( !isdefined( player ) )
    {
        return;
    }
    place = player.origin + anglestoforward( player.angles ) * 100;
    tt_smoke_line( "dropping the pickup" );
    level.tt_smoke_pickup = common_item::function_57b88e025e5fb03e( %"itemspawnentry:zm_sat_item_smoke", 1, common_item::items_initspawnoptions_spawnfromposition( place, player.angles ) );
    tt_smoke_line( "pickup dropped=" + isdefined( level.tt_smoke_pickup ) );
}

// Shows three medals, 6 s apart (see SMOKE GRENADE at the top).
function private tt_test_smoke_medal()
{
    tt_show_medal( "medal 1, Popcorn", #"medal_popcorn" );
    wait 6;
    tt_show_medal( "medal 2, Smoked Out as it is", #"medal_smokedout" );
    wait 6;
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

// What the game knows about a medal. Hashed level lists, one value per score event:
// var_bbf4f9dff7b0244e = is a medal ("isaward"), var_34bd1761d511a113 = show its text,
// var_c03337b0d81a9e27 = blocked.
function private tt_medal_text( medal )
{
    return "is_medal=" + tt_text( level.var_bbf4f9dff7b0244e[ medal ] ) + " show_text=" + tt_text( level.var_34bd1761d511a113[ medal ] ) + " blocked=" + tt_text( level.var_c03337b0d81a9e27[ medal ] ) + " points=" + tt_text( level.scoreinfo_value[ medal ] ) + " xp=" + tt_text( level.scoreinfo_xp[ medal ] ) + " group=" + isdefined( level.scoreinfo_group[ medal ] );
}

// Gives "Smoked Out" the same values as "Popcorn", with the game's own function.
// #"hash_582866801a05178b" is its name for "show its text".
function private tt_repair_smoke_medal()
{
    if ( isdefined( level.var_c03337b0d81a9e27[ #"medal_smokedout" ] ) )
    {
        level.var_c03337b0d81a9e27[ #"medal_smokedout" ] = undefined;
    }
    rank::registerscoreinfo( #"medal_smokedout", #"isaward", level.var_bbf4f9dff7b0244e[ #"medal_popcorn" ] ?? 1 );
    if ( isdefined( level.var_34bd1761d511a113[ #"medal_popcorn" ] ) )
    {
        rank::registerscoreinfo( #"medal_smokedout", #"hash_582866801a05178b", level.var_34bd1761d511a113[ #"medal_popcorn" ] );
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

// Runs before an item lands on the ground. self = what dropped it. Only equipment is written.
// by_table: the mark the crafting table puts on the item it makes you drop
// (var_90cdc5dbcd319e5d, hashed name).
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
    tt_smoke_line( "on the ground: " + item.ref + " count=" + tt_text( params.count ) + " self_is_player=" + isplayer( self ) + " from_entity=" + isdefined( options.spawningentity ) + " from_player=" + ( isdefined( options.spawningentity ) && isplayer( options.spawningentity ) ) + " by_table=" + tt_text( options.var_90cdc5dbcd319e5d ) );
}

function private tt_weapon_text( weapon )
{
    if ( !isweapon( weapon ) )
    {
        return "none";
    }
    return weapon.basename;
}

function private tt_text( value )
{
    if ( !isdefined( value ) )
    {
        return "undefined";
    }
    return "" + value;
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
    key = "l" + line_number;
    if ( line_number < 10 )
    {
        key = "l00" + line_number;
    }
    else if ( line_number < 100 )
    {
        key = "l0" + line_number;
    }
    nengine_store_set( level.tt_log_store, "count", level.tt_smoke_lines.size );
    nengine_store_set( level.tt_log_store, key, level.tt_smoke_lines[ line_number ] );
    nengine_store_save( level.tt_log_store, level.tt_smoke_file );
}

// ---------------------------------------------------------------------
// Essence and salvage
// ---------------------------------------------------------------------

// self = player. Runs at every spawn; gives once per player.
function private tt_on_player_spawned( params )
{
    if ( !isplayer( self ) || istrue( self.tt_got_essence ) )
    {
        return;
    }
    self.tt_got_essence = 1;
    self thread tt_give_essence();
}

function private tt_give_essence()
{
    self endon( #"disconnect" );
    level endon( #"game_ended" );
    level utility::flag_wait( "begin_round_logic" );
    wait 1;
    if ( level.tt_give_essence )
    {
        self currency::add_currency_amount( #"essence", level.tt_essence, #"test_tools" );
    }
    if ( level.tt_give_salvage )
    {
        self currency::add_currency_amount( #"salvage", level.tt_salvage, #"test_tools" );
    }
}
