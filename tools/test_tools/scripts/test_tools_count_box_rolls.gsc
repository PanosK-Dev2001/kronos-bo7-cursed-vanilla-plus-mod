// Test Tools: how often does the Mystery Box give something? Counts thousands of rolls without spinning
// the box: a roll only picks from a list, it makes no gun and counts for no limit.
//
// Switch level.tt_test_ballistic_knife: how many Ballistic Knives are in 3000 rolls of each weapon list?
// Writes rolls_<mode>.json. Forcing the knife would prove nothing, because a forced item skips the list.
// The three lists:
//   - the one the box uses now: level.GAME_BOX_WEAPON_LIST
//   - the box's own one (Cursed: the standard one plus the knife; standard mode: none, it uses the next)
//   - the standard one
// The knife is about 1 roll in 100 in the Cursed list, so about 30 in 3000.
//
// Switch level.tt_test_ultra_odds: how often does our mod's roll give its ultra gun? Uses the mod's own
// roll function, so it counts what the box really gets. Writes odds_<map>.json. Needs Carry Forward on, and
// a map with such a gun: Ashes of the Damned, Astra Malorum or Paradox Junction.

#using scripts\mp\loot\common_item;
#using scripts\mp\magicbox;
#using custom_scripts\test_tools_log;

#namespace tt_count_box_rolls;

function start( mode )
{
    level.tt_rolls_per_list = 3000;
    level.tt_rolls_between_waits = 100;    // a short wait now and then, so the game does not stall
    level.tt_seconds_per_short_wait = 0.05;
    level.tt_seconds_after_box_is_set = 5;    // our mod puts the standard list in within 1 s
    level.tt_odds_rounds = [ 1, 10, 15, 16, 20, 35, 36, 40 ];    // around the rounds where our chance changes
    level.tt_odds_wait_for_roll = 60;    // seconds: our mod sets its roll once the gun is loaded

    if ( level.tt_test_ballistic_knife )
    {
        level.tt_knife_lines = [];
        level thread tt_count_knives( mode );
    }
    if ( level.tt_test_ultra_odds )
    {
        level thread tt_count_ultra_odds();
    }
}

// ---------------------------------------------------------------------
// Ballistic Knife
// ---------------------------------------------------------------------

function private tt_count_knives( mode )
{
    level endon( #"game_ended" );
    while ( !isdefined( level.GAME_BOX_WEAPON_LIST ) )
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

    tt_add_knife_line( mode, "mode=" + mode + " map=" + level.mapname + " rolls per list=" + level.tt_rolls_per_list );
    tt_add_knife_line( mode, "the box's own list: " + tt_is_list_set( own_list ) + ", the same as standard=" + tt_is_same_list( own_list, standard_list ) );
    tt_add_knife_line( mode, "the list the box uses now, the same as standard=" + tt_is_same_list( level.GAME_BOX_WEAPON_LIST, standard_list ) );
    tt_add_knife_line( mode, "knives from the list the box uses now: " + tt_count_in_rolls( level.GAME_BOX_WEAPON_LIST ) );
    if ( isdefined( own_list ) )
    {
        tt_add_knife_line( mode, "knives from the box's own list: " + tt_count_in_rolls( own_list ) );
    }
    if ( isdefined( standard_list ) )
    {
        tt_add_knife_line( mode, "knives from the standard list: " + tt_count_in_rolls( standard_list ) );
    }
    tt_add_knife_line( mode, "done" );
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
            wait level.tt_seconds_per_short_wait;
        }
    }
    return knives + " (rolls with no item: " + empty_rolls + ")";
}

function private tt_is_list_set( list )
{
    if ( isdefined( list ) )
    {
        return "set";
    }
    return "none (the box uses the standard one)";
}

// Are both the same list? "-" when one of them is missing.
function private tt_is_same_list( list, standard_list )
{
    if ( !isdefined( list ) || !isdefined( standard_list ) )
    {
        return "-";
    }
    return "" + ( list == standard_list );
}

// Adds a line and saves at once.
function private tt_add_knife_line( mode, text )
{
    level.tt_knife_lines[ level.tt_knife_lines.size ] = "t" + gettime() + " " + text;
    tt_log::save_lines( level.tt_knife_lines, "rolls_" + mode );
}

// ---------------------------------------------------------------------
// Ultra gun
// ---------------------------------------------------------------------

function private tt_count_ultra_odds()
{
    level endon( #"game_ended" );
    lines = [];
    waited = 0;
    while ( !isfunction( level.cvp_ultra_roll_function ) && waited < level.tt_odds_wait_for_roll )
    {
        wait 1;
        waited++;
    }
    if ( !isfunction( level.cvp_ultra_roll_function ) )
    {
        lines[ 0 ] = "ODDS no roll: no ultra gun on this map, Carry Forward off, or Cursed Vanilla Plus off";
        tt_log::save_lines( lines, "odds_" + level.mapname );
        return;
    }
    foreach ( round in level.tt_odds_rounds )
    {
        hits = 0;
        for ( roll = 1; roll <= level.tt_rolls_per_list; roll++ )
        {
            if ( [[ level.cvp_ultra_roll_function ]]( round ) )
            {
                hits++;
            }
            if ( roll % level.tt_rolls_between_waits == 0 )
            {
                waitframe();
            }
        }
        lines[ lines.size ] = "ODDS round " + round + ": " + hits + " hits in " + level.tt_rolls_per_list + " rolls";
        tt_log::save_lines( lines, "odds_" + level.mapname );
    }
    // The chances are in percent, in cursed_vanilla_plus_settings.gsc.
    expected_early = level.tt_rolls_per_list * level.cvp_ultra_chance_early_rounds / 100;
    expected_middle = level.tt_rolls_per_list * level.cvp_ultra_chance_middle_rounds / 100;
    expected_later = level.tt_rolls_per_list * level.cvp_ultra_chance_later_rounds / 100;
    lines[ lines.size ] = "ODDS expected: about " + expected_early + " up to round " + level.cvp_ultra_early_rounds_end + ", " + expected_middle + " up to round " + level.cvp_ultra_middle_rounds_end + ", " + expected_later + " after that";
    tt_log::save_lines( lines, "odds_" + level.mapname );
}
