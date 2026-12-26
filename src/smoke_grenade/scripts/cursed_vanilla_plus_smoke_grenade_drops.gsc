// Cursed Vanilla Plus: zombies and other random loot drop the Smoke Grenade, in every Zombies mode.
// The game has it ready for Zombies, but gives players no way to get it: it is in
// the list of random drops without a chance, and it is missing from the workbench
// and the loadout menu. Once you hold it, the game does the rest: zombies ignore you
// in its smoke, swapping, Max Ammo, Picky Eater and the Mule Kick augments
// (seen in matches and read in the public copy of the game's scripts, 2026-12-20).
//
// Random loot: zombies (where they still drop equipment, see cursed_vanilla_plus_zombie_drops.gsc), crystals, dig sites, barnacles, Easter egg rewards, Vulture
// Aid. When it gives a common tactical, it is a Smoke Grenade one time
// in four. That makes it as common as the Stun Grenade: the Stun Grenade is one in
// three of them, keeps three quarters of that, so both end up at one in four.
//
// Quests: only random loot changes. An item a quest puts down comes with a count, and
// so does everything a player drops (also by Picky Eater): left alone. Kowakujo's trap
// gives Decoys, Ashes of the Damned has quest Stun Grenades. Lethals never change: T.E.D.D.'s tasks and a relic
// challenge hand those out for their explosive kills.
//
// The other parts: smoke_grenade_workbench, smoke_grenade_medal, and the loadout menu
// in cursed_vanilla_plus_smoke_grenade_loadout_post.lua.
// Started by the main file, cursed_vanilla_plus.gsc.

#using scripts\common\callbacks;
#using custom_scripts\cursed_vanilla_plus_debug_log_game;

#namespace cvp_smoke_grenade_drops;

// Called once by init() in the main file, in every Zombies mode.
function start()
{
    if ( !istrue( level.cvp_smoke_grenade ) )
    {
        return;
    }
    // CONSTANTS (set once here and never changed)
    // The tacticals that can turn into smoke; the first is the Stun Grenade. Not the rare ones: Cymbal Monkey, Gersch Device, Gas Grenade.
    level.cvp_common_tacticals = [ "equip_concussion", "equip_decoy", "equip_shockstick", "equip_adrenaline", "equip_smart_seeker" ];
    level.cvp_smoke_drop_percent = 25;    // the drop list's chances: Stun Grenade 200, the other four 100 each. 200 / ( 600 + 200 )

    level callback::add( #"item_spawn_begin", &cvp_on_item_drop );
}

// The game runs this just before an item lands on the ground, and reads the item again after it.
// self = what drops it: the zombie, the level or a player (Vulture Aid).
function private cvp_on_item_drop( params )
{
    // A zombie's equipment that will not drop, see cursed_vanilla_plus_zombie_drops.gsc.
    if ( istrue( level.cvp_stop_this_drop ) )
    {
        return;
    }
    // Only random loot comes without a count. A player's own drop and a quest's item have one.
    if ( isdefined( params.count ) || !isdefined( params.itembundle ) )
    {
        return;
    }
    // The item's data, or only its name: dig sites, barnacles and Easter egg rewards give the name.
    item = isxhashasset( params.itembundle ) ? getscriptbundle( params.itembundle ) : params.itembundle;
    if ( !isdefined( item ) || !isstring( item.ref ) || !arraycontains( level.cvp_common_tacticals, item.ref ) )
    {
        return;
    }
    dropped = item.ref + ( isxhashasset( params.itembundle ) ? " (by name)" : "" );
    if ( randomintrange( 0, 100 ) < level.cvp_smoke_drop_percent )
    {
        params.itembundle = %"itemspawnentry:zm_sat_item_smoke";
        cvp_debug_log_game::add_line( "SMOKE drop: " + dropped + " became a Smoke Grenade" );
        return;
    }
    cvp_debug_log_game::add_line( "SMOKE drop: " + dropped + " stays" );
}
