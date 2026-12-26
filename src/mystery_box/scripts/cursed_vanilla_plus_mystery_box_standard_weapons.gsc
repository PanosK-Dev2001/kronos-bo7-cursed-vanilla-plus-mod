// Cursed Vanilla Plus: in Cursed the Mystery Box gives the same weapons as in the standard
// mode (the user's decision, 2026-12-16).
// Cursed has its own box (magicbox_sat_zm_r_mod, named by the Cursed rules),
// whose weapon list is the standard one plus the Ballistic Knife (public game data). The box
// reads its weapon list from level.var_54989577c4e434aa (hashed name) at every spin; while
// the map loads, magicbox.gsc fills it from the box's own list, or else from the standard
// one: level.weaponmetadata[ "magicbox_settings" ].weaponitemspawnlist. We copy the
// standard one in. Checked: no quest needs the Ballistic Knife from the box; the game's
// scripts only change its damage (zombie_damage.gsc, a Kowakujo enemy).
//
// Started by the main file, cursed_vanilla_plus.gsc.

#using custom_scripts\cursed_vanilla_plus_debug_log_game;

#namespace cvp_mystery_box_standard_weapons;

// Called once by init() in the main file, in the Cursed modes only.
function start()
{
    level.cvp_seconds_between_list_checks = 1;    // CONSTANT
    if ( !istrue( level.cvp_box_same_weapons_as_standard ) )
    {
        return;
    }
    level.cvp_box_weapon_list_checked = 0;    // 1 once the box's list was read (log once)
    level thread cvp_keep_standard_weapon_list();
}

// Every second, the whole match: the box fills its list late, while the map loads.
function private cvp_keep_standard_weapon_list()
{
    level endon( #"game_ended" );
    while ( true )
    {
        standard_list = undefined;
        if ( isdefined( level.weaponmetadata ) && isdefined( level.weaponmetadata[ "magicbox_settings" ] ) )
        {
            standard_list = level.weaponmetadata[ "magicbox_settings" ].weaponitemspawnlist;
        }
        if ( isdefined( standard_list ) && isdefined( level.var_54989577c4e434aa ) )
        {
            if ( !level.cvp_box_weapon_list_checked )
            {
                level.cvp_box_weapon_list_checked = 1;
                cvp_debug_log_game::add_line( "BOX weapon list the same as standard=" + ( level.var_54989577c4e434aa == standard_list ) );
            }
            if ( level.var_54989577c4e434aa != standard_list )
            {
                level.var_54989577c4e434aa = standard_list;
                cvp_debug_log_game::add_line( "BOX weapon list: the standard one now, no Ballistic Knife" );
            }
        }
        wait level.cvp_seconds_between_list_checks;
    }
}
