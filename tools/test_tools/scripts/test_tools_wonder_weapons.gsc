// Test Tools, switch level.tt_test_wonder_weapons: every spin of the Mystery Box asks for the map's own
// Wonder Weapon, so a test does not wait for luck.
//
// How (public copy of the game's scripts, magicbox.gsc): after the roll, the box takes a forced item when
// level.GAME_BOX_FORCED_ITEM holds an item name, and adds "itemspawnentry:" in front. The game's training
// course uses the same field.
//
// It still goes through the box's own checks: when that Wonder Weapon is at its limit, or the player
// already holds it, the box rolls again from the normal weapons. So this also shows whether the limit
// lets the map's own Wonder Weapon out.
//
// In Survival our mod keeps the map's own Wonder Weapon out, and forcing it would go past that. So there
// every spin takes the Wonder Weapon roll instead: the box's chance table gets support 0, equipment 0 and
// Wonder Weapons 100. Then only Ray Guns should come out. Survival with Mister Peeks Mayhem is like the
// other modes for our mod, so there we force the map's own one too.


#namespace tt_wonder_weapons;

function start( mode )
{
    level thread tt_set_the_box( mode );
}

// Every second, the whole match: the box's rules may be read late.
function private tt_set_the_box( mode )
{
    level endon( #"game_ended" );
    while ( true )
    {
        is_mayhem = isdefined( level.gametypebundle ) && istrue( level.gametypebundle.GAME_MACHINE_TAKES_YOUR_GUN );
        if ( issubstr( mode, "survival" ) && !is_mayhem )
        {
            tt_every_spin_a_wonder_weapon_roll();
        }
        else
        {
            entry = tt_map_wonder_weapon_entry();
            if ( isdefined( entry ) )
            {
                level.GAME_BOX_FORCED_ITEM = entry;
            }
        }
        wait 1;
    }
}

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

// Survival: every spin takes the Wonder Weapon roll.
function private tt_every_spin_a_wonder_weapon_roll()
{
    if ( isdefined( level.s_magicbox_scaling ) && isarray( level.s_magicbox_scaling.GAME_BOX_CHANCES ) )
    {
        foreach ( chances in level.s_magicbox_scaling.GAME_BOX_CHANCES )
        {
            chances.supportchance = 0;
            chances.equipmentchance = 0;
            chances.ultrachance = 100;
        }
    }
}
