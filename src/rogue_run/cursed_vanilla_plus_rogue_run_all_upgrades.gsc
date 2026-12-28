// Cursed Vanilla Plus: every permanent upgrade of Rogue Run from the first match.
// Rogue Run has eight upgrades you earn for good by finishing its playlists: a better
// starting pistol (two steps), two more reward portals, and four rewards that can then
// turn up in the portals. The game reads them from eight online achievements. Kronos
// does not track those (they are not in its challenges.tsv), so here they stay locked.
//
// How (public copy of the game's script, zm_rb_echo.gsc):
//  - The game keeps a list on each player: name of the upgrade -> 1 when owned. It looks
//    there when it hands out the pistol, opens the portals and picks the rewards. We
//    write 1 for them when a player joins, before any of that.
//  - It also asks for the achievements and writes the answer in the same list. An
//    answer "no progress" would lock an upgrade again, so we set the achievement
//    number of each upgrade to 0: the game does not ask for those.
//    An upgrade the player left out keeps its number, so the game treats it as without the mod.
// Which ones: all eight, or with "Unlock Rogue Run Rewards" on Custom (debug options of the settings) only those
// that are on under Show More. With it Off this file is not started.
// Nothing is saved: without this mod the upgrades are as they were.
// The best weapon rarity and Pack-a-Punch level still follow the relics of the match.
//
// Started by the main file, cursed_vanilla_plus.gsc.

#using scripts\common\callbacks;
#using custom_scripts\cursed_vanilla_plus_debug_log_game;
#using custom_scripts\cursed_vanilla_plus_game_mode_rules;

#namespace cvp_rogue_run_all_upgrades;

// Called once by init() in the main file, only in Rogue Run.
function start()
{
    if ( !istrue( level.cvp_rogue_run_all_upgrades ) )
    {
        return;
    }
    // CONSTANTS (set once here and never changed). The names are the game's own. The order is that of the
    // switches in the menu, REWARD_ROWS in cursed_vanilla_plus_lobby_cvp_options_post.lua: keep them the same.
    level.cvp_all_rogue_run_upgrades = [];
    level.cvp_all_rogue_run_upgrades[ 0 ] = "start_pistol_uncommon";
    level.cvp_all_rogue_run_upgrades[ 1 ] = "start_pistol_rare";    // the game hands out the better one
    level.cvp_all_rogue_run_upgrades[ 2 ] = "unlock_armor_upgrade";
    level.cvp_all_rogue_run_upgrades[ 3 ] = "unlock_pap_crystals";
    level.cvp_all_rogue_run_upgrades[ 4 ] = "unlock_aether_tools";
    level.cvp_all_rogue_run_upgrades[ 5 ] = "unlock_wonder_weapons";
    level.cvp_all_rogue_run_upgrades[ 6 ] = "extra_portal";    // the menu calls it Augments: it also puts them among the rewards
    level.cvp_all_rogue_run_upgrades[ 7 ] = "extra_portal_2";    // a portal of its own, not a better extra_portal
    level.cvp_seconds_until_upgrade_check = 15;

    cvp_choose_upgrades();

    level callback::add( #"player_connect", &cvp_on_player_connect );
    level callback::add( #"player_spawned", &cvp_on_player_spawned );
    level thread cvp_stop_achievement_check();
}

// level.cvp_rogue_run_upgrades: the ones this match gives, by name.
function private cvp_choose_upgrades()
{
    level.cvp_rogue_run_upgrades = [];
    chosen_names = "";
    for ( place = 0; place < level.cvp_all_rogue_run_upgrades.size; place++ )
    {
        if ( cvp_game_mode_rules::is_rogue_run_reward_unlocked( place ) )
        {
            upgrade = level.cvp_all_rogue_run_upgrades[ place ];
            level.cvp_rogue_run_upgrades[ upgrade ] = upgrade;
            chosen_names = chosen_names + " " + upgrade;
        }
    }
    cvp_debug_log_game::add_line( "ROGUE RUN upgrades of this match=" + level.cvp_rogue_run_upgrades.size + ":" + chosen_names );
}

function private cvp_on_player_connect( params )
{
    self cvp_own_chosen_upgrades();
    cvp_debug_log_game::add_line( "ROGUE RUN upgrades given to " + cvp_debug_log_game::to_text( self.name ) + ", owned=" + self cvp_count_owned_upgrades() );
}

// self.GAME_UPGRADES_OWNED: the game's list of upgrades this player owns.
function private cvp_own_chosen_upgrades()
{
    if ( !isdefined( self.GAME_UPGRADES_OWNED ) )
    {
        self.GAME_UPGRADES_OWNED = [];
    }
    foreach ( upgrade in level.cvp_rogue_run_upgrades )
    {
        self.GAME_UPGRADES_OWNED[ upgrade ] = 1;
    }
}

function private cvp_count_owned_upgrades()
{
    owned = 0;
    foreach ( upgrade in level.cvp_rogue_run_upgrades )
    {
        if ( isdefined( self.GAME_UPGRADES_OWNED ) && istrue( self.GAME_UPGRADES_OWNED[ upgrade ] ) )
        {
            owned++;
        }
    }
    return owned;
}

// level.GAME_ALL_UPGRADES: the game's list of the eight upgrades, each
// with its achievement number. The game makes it later in the match load than our start().
function private cvp_stop_achievement_check()
{
    level.cvp_frames_waited_for_upgrade_list = 0;
    while ( !isdefined( level.GAME_ALL_UPGRADES ) )
    {
        if ( level.cvp_frames_waited_for_upgrade_list >= level.cvp_max_frames_waiting_for_game_hook )
        {
            cvp_debug_log_game::add_line( "ROGUE RUN upgrade list not found, the achievement check stays on" );
            return;
        }
        level.cvp_frames_waited_for_upgrade_list++;
        waitframe();
    }
    cvp_clear_achievement_numbers();
}

function private cvp_clear_achievement_numbers()
{
    foreach ( upgrade in level.GAME_ALL_UPGRADES )
    {
        if ( isdefined( level.cvp_rogue_run_upgrades[ upgrade.key ] ) )
        {
            upgrade.achievement_id = 0;
        }
    }
    cvp_debug_log_game::add_line( "ROGUE RUN achievement check off, upgrades in the game's list=" + level.GAME_ALL_UPGRADES.size + ", frames waited=" + level.cvp_frames_waited_for_upgrade_list );
}

// For the log only: are the chosen ones all still owned some time after a spawn?
function private cvp_on_player_spawned( params )
{
    self thread cvp_log_upgrades_later();
}

function private cvp_log_upgrades_later()
{
    self endon( #"disconnect" );
    wait level.cvp_seconds_until_upgrade_check;
    cvp_debug_log_game::add_line( "ROGUE RUN check: " + cvp_debug_log_game::to_text( self.name ) + " owns " + self cvp_count_owned_upgrades() + " of " + level.cvp_rogue_run_upgrades.size );
}
