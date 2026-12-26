// Cursed Vanilla Plus: the workbench sells the Smoke Grenade, in every Zombies mode.
// Our UI file (cursed_vanilla_plus_smoke_grenade_workbench_tile_post.lua)
// adds a tile next to the other tacticals. Its number is one the game does not
// know, so the game ignores the purchase and we handle it here: the game's own
// Stun Grenade purchase, with the Smoke Grenade as the item. So the price, the
// limit, the dropping of what you held and "Buy One Get One" are the game's own.
//
// Started by the main file, cursed_vanilla_plus.gsc.

#using scripts\common\callbacks;
#using scripts\mp\common\utility\lui_game_event_aggregator;
#using scripts\mp\crafting_table;
#using scripts\mp\purchasemenu;
#using custom_scripts\cursed_vanilla_plus_debug_log_game;

#namespace cvp_smoke_grenade_workbench;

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
    level.cvp_smoke_workbench_number = 941;    // the number of our tile; the UI file has the same one
    // What a purchase can answer, the game's own numbers.
    level.cvp_workbench_bought = 1;
    level.cvp_workbench_too_expensive = 3;

    lui_game_event_aggregator::registeronluieventcallback( &cvp_on_workbench_purchase, "craft_purchase" );
}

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
