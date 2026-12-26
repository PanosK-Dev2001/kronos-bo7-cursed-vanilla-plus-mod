// Cursed Vanilla Plus: the title of the armor wallbuy while you own no vest.
//
// The game has the titles "Level II Armor Vest" and "Level III Armor Vest", but
// no "Level I": a player without a vest would read "Level II". So every armor
// wall gets our text function, which asks the game's and changes the title to the text
// of the level 1 vest pickup. The UI file armor_level_1_title turns that into
// "Level I Armor Vest" on the screen.
//
// Started by armor_main.

#using scripts\common\utility;
#using custom_scripts\cursed_vanilla_plus_debug_log_game;
#using custom_scripts\cursed_vanilla_plus_armor_players_vest_check;
#using custom_scripts\cursed_vanilla_plus_armor_wallbuys;

#namespace cvp_armor_wallbuy_title;

// Called once by armor_main, right after armor_wallbuys, before the game makes the walls.
function start()
{
    level.cvp_max_frames_waiting_for_wall_text = 600;    // how long to wait for the game's own text function
    level.cvp_our_wall_text = &cvp_wall_text;            // armor_wallbuys gives it to walls that miss it
    level thread cvp_give_new_walls_our_text();
}

// A new wall takes its text function from one place, the game's shared function
// "wallbuy_armor" / "hash_eb2053cea864e5ab" (hashed name). We put ours there
// before any wall exists, so no wall can miss it.
function private cvp_give_new_walls_our_text()
{
    level endon( #"game_ended" );
    for ( frame = 0; frame < level.cvp_max_frames_waiting_for_wall_text && !isfunction( utility::getsharedfunc( #"wallbuy_armor", #"hash_eb2053cea864e5ab" ) ); frame++ )
    {
        waitframe();
    }
    if ( !isfunction( utility::getsharedfunc( #"wallbuy_armor", #"hash_eb2053cea864e5ab" ) ) )
    {
        cvp_debug_log_game::add_line( "ARMOR the game's wall text never appeared" );
        return;
    }
    // Only once: two mods that keep replacing each other would end up calling each other.
    level.cvp_game_wall_text = utility::getsharedfunc( #"wallbuy_armor", #"hash_eb2053cea864e5ab" );
    utility::registersharedfunc( #"wallbuy_armor", #"hash_eb2053cea864e5ab", &cvp_wall_text );
    cvp_debug_log_game::add_line( "ARMOR new walls get our text, walls so far: " + level.cvp_armor_walls.size );
}

// Returns the struct with everything the purchase prompt shows.
function private cvp_wall_text( armor_wall, player )
{
    if ( isfunction( armor_wall.cvp_previous_wall_text ) )
    {
        wall_text = [[ armor_wall.cvp_previous_wall_text ]]( armor_wall, player );
    }
    else
    {
        wall_text = [[ level.cvp_game_wall_text ]]( armor_wall, player );
    }
    if ( !level.cvp_is_start_without_vest_on )
    {
        return wall_text;
    }
    cvp_armor_wallbuys::remember_wall( armor_wall, "its text" );
    if ( !isdefined( wall_text ) || !isdefined( wall_text.title ) || !isplayer( player ) || !isdefined( player.platecarrierlevel ) )
    {
        return wall_text;
    }
    if ( player.platecarrierlevel != 0 || cvp_armor_players_vest_check::is_gold_only_relic_on() )
    {
        return wall_text;    // the game's own titles for level 2, 3 and gold
    }
    if ( !istrue( armor_wall.cvp_showed_level_1 ) )
    {
        armor_wall.cvp_showed_level_1 = 1;
        cvp_debug_log_game::add_line( "ARMOR the wall at " + cvp_armor_wallbuys::position_to_text( armor_wall.origin ) + " shows the level 1 title" );
    }
    // Only give the game text NAMES (&"..."). Plain text here is one of the
    // suspects for a crash we had (DEV ERROR 0x491B87DE).
    wall_text.title = &"shared_hintstrings/armor_vest_lv1_pickup";    // "Armor Vest: Lv1."
    return wall_text;
}
