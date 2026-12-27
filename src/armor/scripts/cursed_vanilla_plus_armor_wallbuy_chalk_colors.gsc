// Cursed Vanilla Plus: the chalk color of the armor wallbuy.
//
// The wall picks its drawing from the vest number the HUD gets,
// "ui_armor_current_level":
//   0         a blue outline the normal game never shows
//   1         blue, as in a normal match
//   2 and 3   purple; 3 is gold when the match sells gold
// So near a wall we send the vest level the wall sells:
//   no vest, selling level 1         number 1, blue
//   level 1 vest, selling level 2    number 2, purple
//   level 2 vest, selling level 3    no number is orange, so the wall itself gets
//                                    its own "orange" look
//   gold for sale, or owned          number 3 with the normal look, gold
// The number also feeds the armor on the HUD, so away from the walls the player
// gets the real one back.
//
// Started by armor_main, which also starts send_vest_number_for_wall() for each player.

#using scripts\common\utility;
#using custom_scripts\cursed_vanilla_plus_debug_log_game;
#using custom_scripts\cursed_vanilla_plus_armor_players_vest_check;
#using custom_scripts\cursed_vanilla_plus_armor_wallbuys;

#namespace cvp_armor_wallbuy_chalk_colors;

// Called once by armor_main.
function start()
{
    // The vest numbers the wall draws in these colors, see the top of this file.
    level.cvp_vest_number_purple = 2;
    level.cvp_vest_number_gold = 3;    // with the wall's normal look
    level.cvp_seconds_until_vest_is_taken = 2;    // after round 1 has started
    level.cvp_seconds_between_wall_checks = 0.25;
    level.cvp_near_wall_distance = 1000;    // about 25 m
    level.cvp_max_looks_per_wall = 30;      // stop changing a wall's look after this many times
    level thread cvp_keep_wall_look_right();
}

// self = player. Runs for the whole match.
function send_vest_number_for_wall()
{
    self endon( #"disconnect" );
    level endon( #"game_ended" );
    level utility::flag_wait( "begin_round_logic" );
    wait level.cvp_seconds_until_vest_is_taken;
    for ( ;; )
    {
        wait level.cvp_seconds_between_wall_checks;
        if ( !isdefined( self.platecarrierlevel ) )
        {
            continue;
        }
        self.cvp_wanted_vest_number = self cvp_is_near_a_wall() ? self cvp_vest_number_near_wall() : self cvp_real_vest_number();
        if ( self getclientomnvar( "ui_armor_current_level" ) != self.cvp_wanted_vest_number )
        {
            self setclientomnvar( "ui_armor_current_level", self.cvp_wanted_vest_number );
        }
    }
}

function private cvp_vest_number_near_wall()
{
    if ( cvp_armor_players_vest_check::is_gold_only_relic_on() )
    {
        return level.cvp_vest_number_gold;
    }
    if ( self.platecarrierlevel < level.cvp_vest_number_purple )
    {
        return self.platecarrierlevel + 1;
    }
    return self.platecarrierlevel;
}

// What the game itself would send. The gold-only relic sends 0 until you own
// gold, but leaves platecarrierlevel as it was.
function private cvp_real_vest_number()
{
    if ( cvp_armor_players_vest_check::is_gold_only_relic_on() && !self cvp_armor_players_vest_check::has_gold_vest() )
    {
        return 0;
    }
    return self.platecarrierlevel;
}

function private cvp_is_near_a_wall()
{
    foreach ( armor_wall in level.cvp_armor_walls )
    {
        if ( isdefined( armor_wall ) && distance2d( self.origin, armor_wall.origin ) < level.cvp_near_wall_distance )
        {
            return true;
        }
    }
    return false;
}

// "universal" is the wall's normal look, where the game picks the drawing.
function private cvp_keep_wall_look_right()
{
    level endon( #"game_ended" );
    level utility::flag_wait( "begin_round_logic" );
    wait level.cvp_seconds_until_vest_is_taken;
    for ( ;; )
    {
        cvp_armor_wallbuys::remember_walls_in_game_list();
        cvp_set_wall_look( cvp_is_orange_needed() ? "orange" : "universal" );
        wait level.cvp_seconds_between_wall_checks;
    }
}

// The wall's look is the same for all players, unlike the number. Orange only
// while the wall sells level 3, or after level 3 in a match without gold.
function private cvp_is_orange_needed()
{
    if ( cvp_armor_players_vest_check::is_gold_only_relic_on() || !cvp_armor_players_vest_check::everybody_has_vest_level( 2 ) )
    {
        return false;
    }
    // level.zm_relic_tier: 0 without relics. From 1 on, the wall sells gold after level 3.
    return ( level.zm_relic_tier ?? 0 ) < 1 || !cvp_armor_players_vest_check::everybody_has_vest_level( 3 );
}

// Reads what the wall shows now instead of remembering what we set: the
// gold-only relic sets "orange" by itself.
function private cvp_set_wall_look( look )
{
    foreach ( armor_wall in level.cvp_armor_walls )
    {
        if ( !isdefined( armor_wall ) || armor_wall getscriptablepartstate( "wallbuy" ) == look )
        {
            continue;
        }
        // A stop, in case reading the look ever fails: never set it endlessly.
        armor_wall.cvp_looks_set = ( armor_wall.cvp_looks_set ?? 0 ) + 1;
        if ( armor_wall.cvp_looks_set > level.cvp_max_looks_per_wall )
        {
            continue;
        }
        cvp_debug_log_game::add_line( "ARMOR wall look " + look + " at " + cvp_armor_wallbuys::position_to_text( armor_wall.origin ) );
        armor_wall setscriptablepartstate( "wallbuy", look );
    }
}
