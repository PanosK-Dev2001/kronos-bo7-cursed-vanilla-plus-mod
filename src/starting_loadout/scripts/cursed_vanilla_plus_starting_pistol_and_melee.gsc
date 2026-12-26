// Cursed Vanilla Plus: you start with your own pistol and melee weapon.
// In Cursed, Cursed Survival and Mister Peeks Mayhem the game forces the 1911
// and the knife. We hand out the pistol and melee picked in the pregame Zombies
// loadout instead, with the player's full Zombie Build (all attachments).
//
// How (all confirmed in-game with the starting_loadout_diag test build):
//  1. At spawn the game calls its "loadout built" callback with the player's
//     loadout (starting weapon + melee). We remember the pistol / melee pick.
//  2. ~1 s after spawn the game builds the 1911 and the knife to hand them
//     out. Every weapon build goes through the game's "add base attachments"
//     hook. Ours wraps it, sees those two requests first and returns the
//     picked weapon (with its Zombie Build) instead.
//  3. Nothing found / anything fails: the request continues down the chain
//     unchanged, so the worst case is the normal 1911 / knife.
//
// The lethal and tactical: cursed_vanilla_plus_starting_lethal_and_tactical.gsc.
// The menu part, which opens the cards: cursed_vanilla_plus_loadout_unlock_slots_post.lua.
// Started by the main file, cursed_vanilla_plus.gsc.

#using scripts\common\callbacks;
#using scripts\common\utility;
#using scripts\mp\weaponmetadata;
#using custom_scripts\cursed_vanilla_plus_debug_log_game;
#using custom_scripts\cursed_vanilla_plus_starting_lethal_and_tactical;

#namespace cvp_starting_pistol_and_melee;

// Called once by init() in the main file, in the Cursed modes only.
function start()
{
    // CONSTANTS (set once here and never changed)
    // The weapons the Cursed modes force at spawn.
    level.cvp_weapon_1911 = "sat_pi_alcor";
    level.cvp_weapon_knife = "sat_me_knife";

    // Weapon name prefixes: BO7 weapons start with sat_, BO6 weapons with t10_.
    level.cvp_pistol_prefix_bo7 = "sat_pi_";
    level.cvp_pistol_prefix_bo6 = "t10_pi_";
    level.cvp_melee_prefix_bo7 = "sat_me_";
    level.cvp_melee_prefix_bo6 = "t10_me_";
    level.cvp_not_a_pistol = "raygun";    // the Ray Gun is a Wonder Weapon, not a pistol pick
    level.cvp_not_a_melee = "fists";      // bare fists are not a melee pick

    level callback::add( #"player_spawned", &cvp_on_player_spawned );
    level thread cvp_hook_loadout_built_callback();
    level thread cvp_hook_add_base_attachments();
}

function private cvp_is_pistol( weapon_name )
{
    if ( !isstring( weapon_name ) || issubstr( weapon_name, level.cvp_not_a_pistol ) )
    {
        return 0;
    }
    return issubstr( weapon_name, level.cvp_pistol_prefix_bo7 ) || issubstr( weapon_name, level.cvp_pistol_prefix_bo6 );
}

function private cvp_is_melee( weapon_name )
{
    if ( !isstring( weapon_name ) || issubstr( weapon_name, level.cvp_not_a_melee ) )
    {
        return 0;
    }
    return issubstr( weapon_name, level.cvp_melee_prefix_bo7 ) || issubstr( weapon_name, level.cvp_melee_prefix_bo6 );
}

// Built weapons and Zombie Build lookups use the weapon name with "_mp" added
// ("sat_pi_alcor" -> "sat_pi_alcor_mp"); the loadout gives names without it.
function private cvp_mp_name( weapon_name )
{
    return weapon_name + "_mp";
}

// ---------------------------------------------------------------------
// 1. Remember the loadout picks
// ---------------------------------------------------------------------

// level.var_1f72e89d9af3c430: the game's "loadout built" callback (hashed name,
// the real one is unknown). Called at spawn with self = the player and the
// player's loadout as its argument. Kronos's BO6 loadout script already uses
// it, so we wrap it: keep the previous function and call it first.
function private cvp_hook_loadout_built_callback()
{
    // Kronos sets the callback from an autoexec: wait so we wrap its function.
    waitframe();
    waitframe();
    level.cvp_previous_loadout_built_callback = level.var_1f72e89d9af3c430;
    level.var_1f72e89d9af3c430 = &cvp_on_loadout_built;
}

// Loadout fields used (the game's names):
//   loadoutPrimary         starting weapon name, e.g. "sat_pi_timir"
//   loadoutTertiary        melee weapon name, e.g. "sat_me_ballisticknife"
//   var_94d0f8ea18599de3   the starting weapon, already built (hashed name)
//   var_9dcef9a8722c3abb   the melee weapon, already built (hashed name)
function private cvp_on_loadout_built( loadout_struct )
{
    previous_callback = level.cvp_previous_loadout_built_callback;
    if ( isfunction( previous_callback ) )
    {
        self [[ previous_callback ]]( loadout_struct );
    }
    if ( !isdefined( loadout_struct ) || !isdefined( self ) || !isplayer( self ) )
    {
        return;
    }

    self.cvp_pistol_name = undefined;
    self.cvp_pistol_loadout_weapon = undefined;
    self.cvp_melee_name = undefined;
    self.cvp_melee_loadout_weapon = undefined;
    if ( cvp_is_pistol( loadout_struct.loadoutPrimary ) )
    {
        self.cvp_pistol_name = loadout_struct.loadoutPrimary;
        self.cvp_pistol_loadout_weapon = loadout_struct.var_94d0f8ea18599de3;
    }
    else
    {
        // Starting weapon is not a pistol: keep the 1911, but with this
        // player's own 1911 Zombie Build (plain 1911 if there is none).
        self.cvp_pistol_name = level.cvp_weapon_1911;
    }
    if ( cvp_is_melee( loadout_struct.loadoutTertiary ) )
    {
        self.cvp_melee_name = loadout_struct.loadoutTertiary;
        self.cvp_melee_loadout_weapon = loadout_struct.var_9dcef9a8722c3abb;
    }
    else
    {
        // No melee pick: keep the knife, with the knife Zombie Build.
        self.cvp_melee_name = level.cvp_weapon_knife;
    }
    cvp_debug_log_game::add_line( "LOADOUT " + cvp_debug_log_game::to_text( self.name ) + " primary=" + cvp_debug_log_game::to_text( loadout_struct.loadoutPrimary ) + " tertiary=" + cvp_debug_log_game::to_text( loadout_struct.loadoutTertiary ) + " -> pistol=" + cvp_debug_log_game::to_text( self.cvp_pistol_name ) + " melee=" + cvp_debug_log_game::to_text( self.cvp_melee_name ) );
}

// ---------------------------------------------------------------------
// 2. At spawn, arm a one-time swap (same conditions as Cursed's 1911 build)
// ---------------------------------------------------------------------
function private cvp_on_player_spawned( params )
{
    if ( !isplayer( self ) )
    {
        return;
    }
    self.cvp_pistol_swap_pending = undefined;
    self.cvp_melee_swap_pending = undefined;
    if ( !cvp_mode_forces_starting_weapons() )
    {
        cvp_debug_log_game::add_line( "SPAWN " + cvp_debug_log_game::to_text( self.name ) + " no starting override, nothing to do" );
        return;
    }
    if ( cvp_is_loading_saved_round() )
    {
        cvp_debug_log_game::add_line( "SPAWN " + cvp_debug_log_game::to_text( self.name ) + " saved round load, nothing to do" );
        return;
    }
    if ( isdefined( self.cvp_pistol_name ) )
    {
        self.cvp_pistol_swap_pending = 1;
    }
    if ( isdefined( self.cvp_melee_name ) )
    {
        self.cvp_melee_swap_pending = 1;
    }
    cvp_debug_log_game::add_line( "SPAWN " + cvp_debug_log_game::to_text( self.name ) + " armed pistol=" + istrue( self.cvp_pistol_swap_pending ) + " melee=" + istrue( self.cvp_melee_swap_pending ) );
    self thread cvp_cancel_swap_after_window();
    // With Mister Peeks Mayhem also the lethal and tactical: cursed_vanilla_plus_starting_lethal_and_tactical.gsc.
    self cvp_starting_lethal_and_tactical::give_after_hand_out();
}

// level.zm_mode_modifiers.var_a551bdc7e905a4fd (hashed name): true when the
// mode replaces the loadout with forced starting weapons (the 1911 + knife).
function private cvp_mode_forces_starting_weapons()
{
    return isdefined( level.zm_mode_modifiers ) && istrue( level.zm_mode_modifiers.var_a551bdc7e905a4fd );
}

// True while a saved game is being loaded (the player gets their saved
// weapons back, so there is nothing to swap).
function private cvp_is_loading_saved_round()
{
    return utility::issharedfuncdefined( #"zombie", #"is_loading_saved_round" ) && istrue( utility::callsharedfunc( #"zombie", #"is_loading_saved_round" ) );
}

// If the game's 1911 / knife hand-out never comes, cancel the swap, so a
// later 1911 / knife (Mystery Box, wall-buy) is never touched.
function private cvp_cancel_swap_after_window()
{
    self notify( #"cvp_cancel_swap_after_window" );    // stop the timer of an earlier spawn
    self endon( #"cvp_cancel_swap_after_window" );
    self endon( #"disconnect" );
    wait level.cvp_swap_window_seconds;
    if ( istrue( self.cvp_pistol_swap_pending ) || istrue( self.cvp_melee_swap_pending ) )
    {
        cvp_debug_log_game::add_line( "EXPIRE " + cvp_debug_log_game::to_text( self.name ) + " hand-out not seen (pistol=" + istrue( self.cvp_pistol_swap_pending ) + " melee=" + istrue( self.cvp_melee_swap_pending ) + ")" );
    }
    self.cvp_pistol_swap_pending = undefined;
    self.cvp_melee_swap_pending = undefined;
}

// ---------------------------------------------------------------------
// 3. Swap the 1911 / knife when the game builds them
// ---------------------------------------------------------------------

// level.addbaseattachments: the game's "add base attachments" hook. Called
// every time a weapon is built (self = whoever it is for), it returns the
// weapon to use. We wrap it so we see the 1911 / knife requests first.
function private cvp_hook_add_base_attachments()
{
    level endon( #"game_ended" );
    for ( frame = 0; frame < level.cvp_max_frames_waiting_for_game_hook && !isdefined( level.addbaseattachments ); frame++ )
    {
        waitframe();
    }
    if ( !isdefined( level.addbaseattachments ) )
    {
        cvp_debug_log_game::add_line( "HOOK addbaseattachments never defined, mod inactive" );
        return;
    }
    level.cvp_previous_add_base_attachments = level.addbaseattachments;
    level.addbaseattachments = &cvp_on_add_base_attachments;
    cvp_debug_log_game::add_line( "HOOK installed" );
}

// Our add base attachments hook. Same calling convention as the game's:
// self = the caller's self, returns the weapon to use.
function private cvp_on_add_base_attachments( requested_weapon )
{
    if ( isdefined( self ) && isplayer( self ) && isweapon( requested_weapon ) )
    {
        if ( istrue( self.cvp_melee_swap_pending ) && requested_weapon.basename == cvp_mp_name( level.cvp_weapon_knife ) )
        {
            self.cvp_hand_out_seen = 1;    // for the starting equipment
        }
        if ( istrue( self.cvp_pistol_swap_pending ) && requested_weapon.basename == cvp_mp_name( level.cvp_weapon_1911 ) )
        {
            // Cancel FIRST: building the replacement calls this hook again.
            self.cvp_pistol_swap_pending = undefined;
            swapped_weapon = self cvp_swap_weapon( "pistol", self.cvp_pistol_name, self.cvp_pistol_loadout_weapon );
            if ( isdefined( swapped_weapon ) )
            {
                return swapped_weapon;
            }
        }
        else if ( istrue( self.cvp_melee_swap_pending ) && requested_weapon.basename == cvp_mp_name( level.cvp_weapon_knife ) )
        {
            self.cvp_melee_swap_pending = undefined;
            swapped_weapon = self cvp_swap_weapon( "melee", self.cvp_melee_name, self.cvp_melee_loadout_weapon );
            if ( isdefined( swapped_weapon ) )
            {
                return swapped_weapon;
            }
        }
    }

    // Not ours (or the swap failed): pass the request down the chain unchanged.
    previous_hook = level.cvp_previous_add_base_attachments;
    if ( isfunction( previous_hook ) )
    {
        return self [[ previous_hook ]]( requested_weapon );
    }
    return requested_weapon;
}

// Returns the weapon to hand out instead of the 1911 / knife, or undefined to
// let the 1911 / knife through. slot is "pistol" or "melee".
function private cvp_swap_weapon( slot, weapon_name, loadout_weapon )
{
    weapon_mp_name = cvp_mp_name( weapon_name );

    // First choice: the player's Zombie Build. Second: the weapon the loadout
    // already built (BO6 builds arrive too late, and some weapons have no build).
    swapped_weapon = self build_with_zombie_build( weapon_mp_name );
    source = "zombie build";
    if ( !cvp_is_usable_weapon( swapped_weapon ) )
    {
        swapped_weapon = undefined;
        if ( cvp_is_usable_weapon( loadout_weapon ) && loadout_weapon.basename == weapon_mp_name )
        {
            swapped_weapon = loadout_weapon;
            source = "loadout weapon";
        }
    }

    if ( !isdefined( swapped_weapon ) )
    {
        cvp_debug_log_game::add_line( "SWAP " + slot + " " + weapon_mp_name + " failed, keeping the default" );
        return undefined;
    }
    cvp_debug_log_game::add_line( "SWAP " + slot + " -> " + cvp_debug_log_game::to_text( swapped_weapon.basename ) + " (" + source + ")" );
    return swapped_weapon;
}

// Builds the weapon from the player's saved Zombie Build. Also used for weapons picked up
// from the ground (level.cvp_build_with_zombie_build_function, set by the main file).
//   self.favoriteweapons[ "<weapon>_mp" ]: the player's saved Zombie Builds.
//   weaponmetadata::function_c68204eff69ed046( name ) (hashed name): the
//     game's "build this weapon from my Zombie Build" call; undefined if none.
function build_with_zombie_build( weapon_mp_name )
{
    return self weaponmetadata::function_c68204eff69ed046( weapon_mp_name );
}

// Defined, really a weapon, and not the game's "no weapon" placeholder.
function private cvp_is_usable_weapon( candidate_weapon )
{
    return isdefined( candidate_weapon ) && isweapon( candidate_weapon ) && !isnullweapon( candidate_weapon );
}
