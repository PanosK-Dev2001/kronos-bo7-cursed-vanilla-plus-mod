// Cursed Vanilla Plus: no armor vest until the player buys one.
// The game gives everybody a level 1 vest at the start. We take it away. A vest you
// buy, get from a quest or had in a saved match stays.
//
// Started by armor_main, which also calls take_vest_at_spawn() for each player.

#using scripts\common\callbacks;
#using scripts\common\utility;
#using scripts\mp\armor;
#using custom_scripts\cursed_vanilla_plus_debug_log_game;
#using custom_scripts\cursed_vanilla_plus_game_mode_rules;
#using custom_scripts\cursed_vanilla_plus_armor_players_vest_check;
#using custom_scripts\cursed_vanilla_plus_armor_wallbuys;

#namespace cvp_armor_no_starting_vest;

// Called once by armor_main.
function start()
{
    level callback::add( "wallbuy_armor_purchased", &cvp_on_armor_purchased );
}

// self = player. Called by armor_main at every spawn.
function take_vest_at_spawn()
{
    if ( cvp_game_mode_rules::is_loading_saved_round() || istrue( level.cvp_is_saved_match_rescue ) )
    {
        self.cvp_is_starting_vest_gone = 1;    // the game gives the saved vest back, not a starting one
        self thread cvp_check_saved_vest();
        return;
    }
    self thread cvp_take_unearned_vest();
}

// Saved without a vest: the game gives back vest level 0, but leaves room for armor
// points, and a plate would then be divided over 0 levels. The saved plates stay.
function private cvp_check_saved_vest()
{
    self endon( #"disconnect" );
    level endon( #"game_ended" );
    level utility::flag_wait( "begin_round_logic" );
    wait 1;
    cvp_debug_log_game::add_line( "ARMOR saved match, vest of " + cvp_debug_log_game::to_text( self.name ) + ": level=" + cvp_debug_log_game::to_text( self.platecarrierlevel ) + " points=" + cvp_debug_log_game::to_text( self.armorhealth ) + " of " + cvp_debug_log_game::to_text( self.maxarmorhealth ) );
    if ( self cvp_armor_players_vest_check::has_no_vest() )
    {
        self.platecarrierlevel = 0;    // a plain number, whatever the save gave
        self cvp_remove_armor_points();
    }
}

// The game hands out the starting armor a few frames after the spawn, and may do
// it again before round 1. Until the round starts, take it away each time.
// "begin_round_logic": the game's flag for "round 1 has started".
function private cvp_take_unearned_vest()
{
    self notify( #"cvp_take_unearned_vest" );    // stop the one of an earlier spawn
    self endon( #"cvp_take_unearned_vest" );
    self endon( #"disconnect" );
    level endon( #"game_ended" );
    while ( !level utility::flag( "begin_round_logic" ) )
    {
        self cvp_take_vest_if_unearned();
        wait level.cvp_seconds_between_vest_checks;
    }
    wait 1;
    self cvp_take_vest_if_unearned();
    self.cvp_is_starting_vest_gone = 1;
}

// Also after a respawn without a vest: the game then gives armor points and
// plates again, but no vest. A vest found after the starting one is gone was bought,
// or came from a quest, a pickup or a GobbleGum: the player keeps it.
function private cvp_take_vest_if_unearned()
{
    if ( !isdefined( self.platecarrierlevel ) )
    {
        return;    // no armor handed out yet
    }
    // Gold bought with the gold-only relic can leave the vest level at 0.
    if ( ( istrue( self.cvp_has_earned_vest ) || istrue( self.cvp_is_starting_vest_gone ) ) && ( self.platecarrierlevel > 0 || self cvp_armor_players_vest_check::has_gold_vest() ) )
    {
        return;
    }
    if ( self.platecarrierlevel == 0 && ( self.armorhealth ?? 0 ) == 0 )
    {
        return;    // nothing to take
    }
    cvp_debug_log_game::add_line( "ARMOR take vest of " + cvp_debug_log_game::to_text( self.name ) + ", level=" + self.platecarrierlevel + " points=" + cvp_debug_log_game::to_text( self.armorhealth ) );
    self.platecarrierlevel = 0;
    self setclientomnvar( "ui_armor_current_level", 0 );    // the vest number the HUD gets
    self cvp_remove_armor_points();
    self armor::external_setarmorplates( 0 );               // the plates the player carries
}

// With room for 0 points the game sees the armor as full, so no plate can be used.
function private cvp_remove_armor_points()
{
    self.maxarmorhealth = 0;
    self armor::setarmorhealth( 0, 1, 1 );
}

// The game's "wallbuy_armor_purchased" callback. self = the player who bought.
function private cvp_on_armor_purchased( params )
{
    if ( !isplayer( self ) )
    {
        return;
    }
    self.cvp_has_earned_vest = 1;
    cvp_debug_log_game::add_line( "ARMOR " + cvp_debug_log_game::to_text( self.name ) + " bought level " + cvp_debug_log_game::to_text( params.armor_level ) + " for " + cvp_debug_log_game::to_text( params.cost ) + ", standing at " + cvp_armor_wallbuys::position_to_text( self.origin ) );
}
