// Cursed Vanilla Plus: the prices of the armor vest, level 1, 2 and 3.
// Started by armor_main. The prices themselves are at the top, in cvp_choose_vest_prices().

#using custom_scripts\cursed_vanilla_plus_debug_log_game;
#using custom_scripts\cursed_vanilla_plus_mister_peeks_mayhem_enabled;

#namespace cvp_armor_prices;

function private cvp_choose_vest_prices()
{
    // SETTINGS (Essence). The game itself has no level 1 price, 4000 for level 2
    // and 10000 for level 3, in every Cursed mode.
    if ( cvp_mister_peeks_mayhem_enabled::is_on() )
    {
        level.cvp_level_1_vest_price = 2000;
        level.cvp_level_2_vest_price = 4000;
        level.cvp_level_3_vest_price = 8000;
    }
    else
    {
        level.cvp_level_1_vest_price = 2500;
        level.cvp_level_2_vest_price = 5000;
        level.cvp_level_3_vest_price = 10000;
    }
}

// Called once by armor_main.
function start()
{
    level.cvp_max_seconds_waiting_for_prices = 60;
    level thread cvp_set_vest_prices();
}

// level.var_139e91e252a2df0c (hashed name): the game's armor price list, one
// entry per vest level. The wallbuy reads entry [ vest level + 1 ].costbase.
// Level 1 is missing there. The other entries come from the game's data, so we
// put new entries in their place instead of writing into that data. Gold is not in
// this list.
function private cvp_set_vest_prices()
{
    level endon( #"game_ended" );
    for ( second = 0; second < level.cvp_max_seconds_waiting_for_prices && !isdefined( level.var_139e91e252a2df0c ); second++ )
    {
        wait 1;
    }
    if ( !isdefined( level.var_139e91e252a2df0c ) )
    {
        cvp_debug_log_game::add_line( "ARMOR price list never appeared, our prices are not set" );
        return;
    }
    cvp_choose_vest_prices();
    cvp_set_vest_price( 1, level.cvp_level_1_vest_price );
    cvp_set_vest_price( 2, level.cvp_level_2_vest_price );
    cvp_set_vest_price( 3, level.cvp_level_3_vest_price );
}

// costbase: the price to buy this level. costrefill: the price to repair it, as the
// game has it, but never more than buying it (level 1 has none: the same price).
function private cvp_set_vest_price( vest_level, price )
{
    game_entry = level.var_139e91e252a2df0c[ vest_level ];
    our_entry = spawnstruct();
    our_entry.armorlevel = vest_level;
    our_entry.costbase = price;
    our_entry.costrefill = price;
    if ( isdefined( game_entry ) && isdefined( game_entry.costrefill ) && game_entry.costrefill < price )
    {
        our_entry.costrefill = game_entry.costrefill;
    }
    level.var_139e91e252a2df0c[ vest_level ] = our_entry;
    cvp_debug_log_game::add_line( "ARMOR level " + vest_level + " costs " + price + ", repair " + our_entry.costrefill + ", the game's price was " + cvp_debug_log_game::to_text( isdefined( game_entry ) ? game_entry.costbase : undefined ) );
}
