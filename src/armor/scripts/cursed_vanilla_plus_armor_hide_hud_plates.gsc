// Cursed Vanilla Plus: no armor plates on the HUD while you own no vest.
//
// The game's gold-only relic hides the armor plates next to the player card in
// two steps, and we do the same while the player owns no vest:
//   "ui_show_armor_global"           the player's own switch, 0 or 1
//   the event "toggle_squad_armor"   the game's code then switches the plates on
//                                    this player's card, for the whole squad
// This only changes the HUD: zombies still drop plates and you can craft them.
//
// armor_main starts hide_without_vest() for each player.

#using scripts\common\callbacks;
#using custom_scripts\cursed_vanilla_plus_debug_log_game;
#using custom_scripts\cursed_vanilla_plus_armor_players_vest_check;

#namespace cvp_armor_hide_hud_plates;

// self = player. Runs for the whole match.
function hide_without_vest()
{
    self endon( #"disconnect" );
    level endon( #"game_ended" );
    for ( ;; )
    {
        wait level.cvp_seconds_between_vest_checks;
        if ( !isdefined( self.platecarrierlevel ) )
        {
            continue;
        }
        if ( cvp_armor_players_vest_check::is_gold_only_relic_on() )
        {
            self.cvp_hud_armor_shown = undefined;    // the relic does it; decide again when it ends
            continue;
        }
        self.cvp_wanted_hud_armor = self.platecarrierlevel > 0 ? 1 : 0;
        if ( isdefined( self.cvp_hud_armor_shown ) && self.cvp_hud_armor_shown == self.cvp_wanted_hud_armor )
        {
            continue;
        }
        self.cvp_hud_armor_shown = self.cvp_wanted_hud_armor;
        self cvp_show_hud_armor( self.cvp_wanted_hud_armor );
    }
}

function private cvp_show_hud_armor( is_shown )
{
    self setclientomnvar( "ui_show_armor_global", is_shown );
    toggle = spawnstruct();
    toggle.player = self;
    toggle.activate = is_shown;
    self callback::callback( "toggle_squad_armor", toggle );
    cvp_debug_log_game::add_line( "ARMOR plates on the HUD of " + cvp_debug_log_game::to_text( self.name ) + " shown=" + is_shown );
}
