// Cursed Vanilla Plus: tells the HUD files what to show in this match.
// The HUD itself is changed by the Lua files (this folder, and the GobbleGum and ultra gun
// ones). They cannot see the mode or the settings, so we pass them on in dvars: values that
// scripts and screen share. "1" is on, "0" is off.
//
// Started by the main file, cursed_vanilla_plus.gsc.

#using custom_scripts\cursed_vanilla_plus_debug_log_game;
#using custom_scripts\cursed_vanilla_plus_game_mode_rules;

#namespace cvp_hud_switches;

// Called by init() in the main file, in every match, Multiplayer too:
// off first, so no other mode keeps the 1 of an earlier match.
function switch_everything_off()
{
    setdvar( "cvp_self_revive_icon_on_portrait", "0" );
    setdvar( "cvp_show_only_area_name", "0" );
    setdvar( "cvp_bright_weapon_slot_numerals", "0" );
    setdvar( "cvp_our_hud", "0" );
    setdvar( "cvp_game_hud", "0" );
    setdvar( "cvp_ultra_gun_names", "" );
    setdvar( "cvp_ultra_gun_carried", "" );
}

// Called once by init() in the main file, in every Zombies mode.
function start()
{
    // The area name without the compass, the self-revive icon on the portrait, and the
    // ammo in the weapon circle. Not in every mode, see cvp_game_mode_rules::shows_our_hud(),
    // and only with the Aetherium theme (the Lua files check that).
    setdvar( "cvp_our_hud", cvp_game_mode_rules::shows_our_hud() ? "1" : "0" );
    // Directed, and standard, Survival, Rogue Run and Starting Room with the HUD option off: the game's own HUD. This also turns
    // off the hidden empty GobbleGum slots. Only two fixes stay: the place of the
    // START :: EQUIPPED frame and the bright numeral boxes (the user's decision, 2026-12-18).
    if ( cvp_game_mode_rules::shows_game_hud() )
    {
        setdvar( "cvp_game_hud", "1" );
        level thread cvp_bring_back_game_score_feed();
    }
    setdvar( "cvp_self_revive_icon_on_portrait", level.cvp_self_revive_icon_on_portrait ? "1" : "0" );
    setdvar( "cvp_show_only_area_name", level.cvp_show_only_area_name ? "1" : "0" );
    // With every HUD theme (2026-12-17): the Roman numeral boxes beside the ammo
    // all as bright: cursed_vanilla_plus_weapon_numeral_brightness_post.lua.
    setdvar( "cvp_bright_weapon_slot_numerals", level.cvp_bright_weapon_slot_numerals ? "1" : "0" );
}

// Kills in the middle of the screen again ("+150 Critical Melee Kill").
// level.var_f5062c36d13e920c (hashed name): 1 turns that text off. The game sets it in
// Cursed only; Kronos (cursedpointshud.gscc) sets it in the other modes too, once, in a
// later step of the match load than ours. So we wait until it has. The other half, the numbers Kronos
// draws beside the player card: cursed_vanilla_plus_score_feed_original_post.lua.
function private cvp_bring_back_game_score_feed()
{
    level.cvp_frames_waited_for_score_feed = 0;
    while ( !istrue( level.var_f5062c36d13e920c ) )
    {
        if ( level.cvp_frames_waited_for_score_feed >= level.cvp_max_frames_waiting_for_game_hook )
        {
            cvp_debug_log_game::add_line( "SCORE FEED nobody turned the game's own off" );
            return;
        }
        level.cvp_frames_waited_for_score_feed++;
        waitframe();
    }
    level.var_f5062c36d13e920c = 0;
    cvp_debug_log_game::add_line( "SCORE FEED the game's own is back, frames waited=" + level.cvp_frames_waited_for_score_feed );
}
