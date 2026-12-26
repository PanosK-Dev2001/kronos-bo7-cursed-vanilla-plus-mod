// Cursed Vanilla Plus: finds every armor wallbuy of the map.
// The title and the chalk colors need them: level.cvp_armor_walls holds them all.
// Each one also gets our title function (armor_wallbuy_title) when it has another one.
//
// Started by armor_main.

#using scripts\common\callbacks;
#using scripts\mp\interaction;
#using custom_scripts\cursed_vanilla_plus_debug_log_game;

#namespace cvp_armor_wallbuys;

// Called once by armor_main, before the game makes the walls.
function start()
{
    level.cvp_armor_walls = [];    // every armor wall of the map

    // "on_variant_wallbuy_spawn": the game's callback for each new armor wall.
    level callback::add( "on_variant_wallbuy_spawn", &cvp_on_wall_created );
}

// self = the new wall.
function private cvp_on_wall_created( params )
{
    if ( is_armor_wall( self ) )
    {
        remember_wall( self, "created" );
    }
}

function is_armor_wall( interactable )
{
    return isdefined( interactable ) && isdefined( interactable.variant_type ) && ( interactable.variant_type == "armor" || interactable.variant_type == #"armor" );
}

// A second way to find the walls: level.interacts, the game's list of everything
// you can interact with. On its own it missed a wall (see docs/DEVLOG.md).
function remember_walls_in_game_list()
{
    if ( !isdefined( level.interacts ) )
    {
        return;
    }
    foreach ( interactable in level.interacts )
    {
        if ( is_armor_wall( interactable ) )
        {
            remember_wall( interactable, "game list" );
        }
    }
}

// found_by: for the log only.
function remember_wall( armor_wall, found_by )
{
    if ( istrue( armor_wall.cvp_is_remembered ) )
    {
        return;
    }
    armor_wall.cvp_is_remembered = 1;
    level.cvp_armor_walls[ level.cvp_armor_walls.size ] = armor_wall;

    // interact_hint_callback: the wall's text function. Normally ours already; a
    // wall that is older than ours, or that another mod changed, still needs it.
    armor_wall.cvp_had_our_text = isfunction( armor_wall.interact_hint_callback ) && armor_wall.interact_hint_callback == level.cvp_our_wall_text;
    if ( !armor_wall.cvp_had_our_text && isfunction( armor_wall.interact_hint_callback ) )
    {
        armor_wall.cvp_previous_wall_text = armor_wall.interact_hint_callback;
        armor_wall interaction::set_interact_hint_callback( level.cvp_our_wall_text );
    }
    cvp_debug_log_game::add_line( "ARMOR wall " + level.cvp_armor_walls.size + " at " + position_to_text( armor_wall.origin ) + ", found by: " + found_by + ", had our text=" + armor_wall.cvp_had_our_text );
}

function position_to_text( position )
{
    return int( position[ 0 ] ) + " " + int( position[ 1 ] );
}
