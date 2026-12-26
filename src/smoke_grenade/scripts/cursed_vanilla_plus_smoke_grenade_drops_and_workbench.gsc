// Cursed Vanilla Plus: the Smoke Grenade in Zombies, in every mode.
// The game has it ready for Zombies, but gives players no way to get it: it is in
// the list of random drops without a chance, and it is missing from the workbench
// and the loadout menu. Once you hold it, the game does the rest: zombies ignore you
// in its smoke, swapping, Max Ammo, Picky Eater and the Mule Kick augments
// (seen in matches and read in the public copy of the game's scripts, 2026-12-20).
//
// This file does three things:
//  1. Random loot: zombies, crystals, dig sites, barnacles, Easter egg rewards, Vulture
//     Aid. When it gives a common tactical, it is a Smoke Grenade one time
//     in four. That makes it as common as the Stun Grenade: the Stun Grenade is one in
//     three of them, keeps three quarters of that, so both end up at one in four.
//  2. The workbench. Our menu part (cursed_vanilla_plus_smoke_grenade_workbench_tile_post.lua)
//     adds a tile next to the other tacticals. Its number is one the game does not
//     know, so the game ignores the purchase and we handle it here: the game's own
//     Stun Grenade purchase, with the Smoke Grenade as the item. So the price, the
//     limit, the dropping of what you held and "Buy One Get One" are the game's own.
//  3. The "Smoked Out" medal, for 5 kills in one smoke. The game counts them, but
//     leaves this one medal out in standard and Cursed. (Cursed shows no medals at all.)
//
// The loadout menu: cursed_vanilla_plus_smoke_grenade_loadout_post.lua.
//
// Quests: only random loot changes. An item a quest puts down comes with a count, and
// so does everything a player drops (also by Picky Eater): left alone. Kowakujo's trap
// gives Decoys, Ashes of the Damned has quest Stun Grenades. Lethals never change: T.E.D.D.'s tasks and a relic
// challenge hand those out for their explosive kills.
//
// Started by the main file, cursed_vanilla_plus.gsc.

#using scripts\common\callbacks;
#using scripts\common\utility;
#using scripts\mp\common\utility\lui_game_event_aggregator;
#using scripts\mp\crafting_table;
#using scripts\mp\events;
#using scripts\mp\purchasemenu;
#using custom_scripts\cursed_vanilla_plus_debug_log_game;

#namespace cvp_smoke_grenade_drops_and_workbench;

// Called once by init() in the main file, in every Zombies mode.
function start()
{
    if ( !istrue( level.cvp_smoke_grenade ) )
    {
        return;
    }
    // CONSTANTS (set once here and never changed)
    level.cvp_smoke_ref = "equip_smoke";
    level.cvp_stun_ref = "equip_concussion";
    // The tacticals that can turn into smoke. Not the rare ones: Cymbal Monkey, Gersch Device, Gas Grenade.
    level.cvp_common_tacticals = [ level.cvp_stun_ref, "equip_decoy", "equip_shockstick", "equip_adrenaline", "equip_smart_seeker" ];
    level.cvp_smoke_drop_percent = 25;    // the drop list's chances: Stun Grenade 200, the other four 100 each. 200 / ( 600 + 200 )
    level.cvp_smoke_workbench_number = 941;    // the number of our tile; the menu part has the same one
    // What a purchase can answer, the game's own numbers.
    level.cvp_workbench_bought = 1;
    level.cvp_workbench_too_expensive = 3;
    level.cvp_max_frames_waiting_for_medals = 600;

    level callback::add( #"item_spawn_begin", &cvp_on_item_drop );
    lui_game_event_aggregator::registeronluieventcallback( &cvp_on_workbench_purchase, "craft_purchase" );
    level thread cvp_bring_back_smoked_out_medal();
}

// ---------------------------------------------------------------------
// 1. Drops
// ---------------------------------------------------------------------

// The game runs this just before an item lands on the ground, and reads the item again after it.
// self = what drops it: the zombie, the level or a player (Vulture Aid).
function private cvp_on_item_drop( params )
{
    // Only random loot comes without a count. A player's own drop and a quest's item have one.
    if ( isdefined( params.count ) || !isdefined( params.itembundle ) )
    {
        return;
    }
    // The item's data, or only its name: dig sites, barnacles and Easter egg rewards give the name.
    item = isxhashasset( params.itembundle ) ? getscriptbundle( params.itembundle ) : params.itembundle;
    if ( !isdefined( item ) || !isstring( item.ref ) || !arraycontains( level.cvp_common_tacticals, item.ref ) )
    {
        return;
    }
    dropped = item.ref + ( isxhashasset( params.itembundle ) ? " (by name)" : "" );
    if ( randomintrange( 0, 100 ) < level.cvp_smoke_drop_percent )
    {
        params.itembundle = %"itemspawnentry:zm_sat_item_smoke";
        cvp_debug_log_game::add_line( "SMOKE drop: " + dropped + " became a Smoke Grenade" );
        return;
    }
    cvp_debug_log_game::add_line( "SMOKE drop: " + dropped + " stays" );
}

// ---------------------------------------------------------------------
// 2. The workbench
// ---------------------------------------------------------------------

// The menu sends the number of the tile you bought. self = the player.
function private cvp_on_workbench_purchase( channel, number )
{
    // crafting_table_active: the workbench this player has open.
    if ( !isdefined( number ) || int( number ) != level.cvp_smoke_workbench_number || !isdefined( self.crafting_table_active ) )
    {
        return;
    }
    // var_d1b557dbfbe1e196 (hashed name): another list of items than the normal one, for this player or for all.
    menu_name = self.var_d1b557dbfbe1e196 ?? level.var_d1b557dbfbe1e196 ?? #"crafting_table";
    stun_number = cvp_number_of_stun_grenade( menu_name );
    normal_menu = purchasemenu::get_purchasemenu( #"crafting_table" );
    // var_6819427fe9874956 (hashed name): the function that sells this item.
    if ( !isdefined( stun_number ) || !isdefined( normal_menu ) || !isdefined( normal_menu.items[ stun_number ] ) || !isfunction( normal_menu.items[ stun_number ].var_6819427fe9874956 ) )
    {
        cvp_debug_log_game::add_line( "SMOKE workbench: no Stun Grenade here, nothing sold" );
        return;
    }
    item = purchasemenu::create_item_struct( menu_name, stun_number );
    item.itemref = level.cvp_smoke_ref;
    answer = self [[ normal_menu.items[ stun_number ].var_6819427fe9874956 ]]( item );
    cvp_debug_log_game::add_line( "SMOKE workbench: price=" + item.cost + " answer=" + ( answer ?? "none" ) );

    // From here the same as the game does after a purchase: sound, sparks, and the menu's answer.
    // The two hashed fields are the sounds for "bought" and "not enough Salvage".
    if ( answer == level.cvp_workbench_bought )
    {
        if ( isdefined( item.var_9281c8f5b1f3b37a ) )
        {
            self playsoundtoplayer( item.var_9281c8f5b1f3b37a, self );
        }
        // var_7fac639c5e7fd54 (hashed name): the workbench's model.
        if ( isdefined( self.crafting_table_active ) && isdefined( self.crafting_table_active.struct ) && isdefined( self.crafting_table_active.struct.var_7fac639c5e7fd54 ) )
        {
            self.crafting_table_active.struct.var_7fac639c5e7fd54 thread crafting_table::set_crafting_table_vfx( "activate" );
        }
        params = spawnstruct();
        params.item = item;
        params.currency = item.currency;
        params.cost = item.cost;
        callback::callback( "on_crafting_item_success", params );
    }
    else if ( answer == level.cvp_workbench_too_expensive && isdefined( item.var_ac7c10eb14c9d6e0 ) )
    {
        self playsoundtoplayer( item.var_ac7c10eb14c9d6e0, self );
    }
    // function_93f934ea2f1c06f8 (hashed name): tells the menu how it went.
    purchasemenu::function_93f934ea2f1c06f8( answer );
}

function private cvp_number_of_stun_grenade( menu_name )
{
    menu = purchasemenu::get_purchasemenu( menu_name );
    if ( !isdefined( menu ) || !isdefined( menu.items ) )
    {
        return undefined;
    }
    foreach ( number, entry in menu.items )
    {
        item = purchasemenu::create_item_struct( menu_name, number );
        if ( isdefined( item ) && isdefined( item.itemref ) && item.itemref == level.cvp_stun_ref )
        {
            return number;
        }
    }
    return undefined;
}

// ---------------------------------------------------------------------
// 3. The medal
// ---------------------------------------------------------------------

// Gives the game the missing entry of the medal, the same as the one of the "Popcorn" medal
// with the picture and text of "Smoked Out". Hashed names:
//   level.var_c03337b0d81a9e27    the medals this mode leaves out
//   level.var_bbf4f9dff7b0244e    the medals this mode has
//   function_592cb76dd6724256     reads one entry of the game's medal list
//   entry.var_bda491f912fe911a    show it on the screen
function private cvp_bring_back_smoked_out_medal()
{
    frames_waited = 0;
    while ( !istrue( level.var_bbf4f9dff7b0244e[ #"medal_popcorn" ] ) )
    {
        if ( frames_waited >= level.cvp_max_frames_waiting_for_medals )
        {
            cvp_debug_log_game::add_line( "SMOKE medal: this mode has no equipment medals" );
            return;
        }
        frames_waited++;
        waitframe();
    }
    if ( istrue( level.var_bbf4f9dff7b0244e[ #"medal_smokedout" ] ) )
    {
        cvp_debug_log_game::add_line( "SMOKE medal: the game has it" );
        return;
    }
    if ( isdefined( level.var_c03337b0d81a9e27 ) )
    {
        level.var_c03337b0d81a9e27[ #"medal_smokedout" ] = undefined;
    }
    entry = spawnstruct();
    entry.ref = #"medal_smokedout";
    entry.xp = 25;
    entry.isaward = 1;
    entry.forceinit = 1;
    entry.group = #"medal";
    entry.splashbundle = %"splash:scoreevent_splash_zm_smoke_smokedout";
    entry.var_bda491f912fe911a = 1;
    events::function_592cb76dd6724256( entry );
    cvp_debug_log_game::add_line( "SMOKE medal: added, is a medal now=" + istrue( level.var_bbf4f9dff7b0244e[ #"medal_smokedout" ] ) );
}
