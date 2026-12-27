// Cursed Vanilla Plus: start without an armor vest. This file starts every armor part.
// In the Cursed modes, and in standard and Survival matches with the option "Armor - CVP
// rework in Standard" (CVP OPTIONS in the lobby), you spawn with no vest, and the armor wallbuy first sells
// a level 1 vest, then level 2 and level 3 as usual (and gold, when the match
// has it). The game's own purchase code does the selling; we only add what it
// misses: a price, a title, the right chalk color and a HUD without armor.
//
// Started by the main file, cursed_vanilla_plus.gsc.
//
// The parts, each in a file of its own (all confirmed in-game with the armor_wallbuy_diag test build):
//   armor_no_starting_vest       the starting vest is taken away. A vest you buy, get from a
//                                quest or had in a saved match stays.
//   armor_prices                 the game's price list has no level 1, so we add it, and level 2
//                                and 3 get our own price. Gold keeps the game's price.
//   armor_wallbuys               finds every armor wallbuy of the map.
//   armor_wallbuy_title          the wallbuy gets the text of the level 1 vest pickup. The UI file
//                                armor_level_1_title turns that into "Level I Armor Vest".
//   armor_wallbuy_chalk_colors   blue, purple, orange, and gold when gold is for sale.
//   armor_hide_hud_plates        no armor plates on the HUD while the player owns no vest.
//   armor_players_vest_check     who owns which vest? Asked by the others.
//   armor_old_saves              for a match saved without a vest, with the option off.
//
// "Vest level" is the game's player.platecarrierlevel: 0 none, 1, 2 or 3. Gold is
// level 3 plus a flag of its own.
//
// In all these files: keep local variables out of loops that wait, and never change one
// inside a foreach: they can come back undefined (see docs/DEVLOG.md). That is why some
// values live in level.cvp_ / self.cvp_ fields.

#using scripts\common\callbacks;
#using custom_scripts\cursed_vanilla_plus_debug_log_game;
#using custom_scripts\cursed_vanilla_plus_armor_wallbuys;
#using custom_scripts\cursed_vanilla_plus_armor_wallbuy_title;
#using custom_scripts\cursed_vanilla_plus_armor_no_starting_vest;
#using custom_scripts\cursed_vanilla_plus_armor_prices;
#using custom_scripts\cursed_vanilla_plus_armor_wallbuy_chalk_colors;
#using custom_scripts\cursed_vanilla_plus_armor_hide_hud_plates;

#namespace cvp_armor_main;

// Called once, by the main file or by armor_old_saves.
function start()
{
    level.cvp_is_start_without_vest_on = 0;    // 1 once the start without a vest runs
    level.cvp_seconds_between_vest_checks = 0.1;    // for the HUD plates, and for the starting vest until round 1

    // Right now, before the game makes the walls.
    cvp_armor_wallbuys::start();
    cvp_armor_wallbuy_title::start();

    level thread cvp_start_without_vest();
}

function private cvp_start_without_vest()
{
    level.cvp_is_start_without_vest_on = 1;
    cvp_debug_log_game::add_line( "ARMOR start without a vest" );

    level callback::add( #"player_spawned", &cvp_on_player_spawned );
    cvp_armor_no_starting_vest::start();
    cvp_armor_prices::start();
    cvp_armor_wallbuy_chalk_colors::start();

    // Players who spawned already.
    foreach ( player in level.players )
    {
        if ( isdefined( player ) )
        {
            player cvp_on_player_spawned();
        }
    }
}

// self = player. Runs at every spawn.
function private cvp_on_player_spawned( params )
{
    if ( !isplayer( self ) )
    {
        return;
    }
    if ( !istrue( self.cvp_armor_threads_running ) )
    {
        self.cvp_armor_threads_running = 1;
        self thread cvp_armor_wallbuy_chalk_colors::send_vest_number_for_wall();
        self thread cvp_armor_hide_hud_plates::hide_without_vest();
    }
    self cvp_armor_no_starting_vest::take_vest_at_spawn();
}
