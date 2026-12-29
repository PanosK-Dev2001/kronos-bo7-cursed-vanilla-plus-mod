// Cursed Vanilla Plus: a weapon you knock out of the Mystery Box lies on the ground with your Zombie Build.
// In the box you see your build. Melee the box, and the weapon on the ground had other attachments and no camo.
//
// Why (public copy of the game's scripts, magicbox.gsc and common_item_weapon.gsc):
//  - The weapon in the box and the one on the ground are two items. For the one in the box the game puts your
//    build into the options of the new item (spawnoptions.weapon). For the one on the ground it leaves that
//    empty, so the item script makes a weapon with attachments of its own.
//
// How: just before the game makes any item, it calls "item_spawn_begin" with these options. When the box makes
// one for the ground, we put your build in. The ultra guns from the box use the same way.
//
// Left alone: weapons without a Zombie Build (Wonder Weapons too), ultra guns, equipment, scorestreaks, and
// builds with a charm that the Easter egg "roll" on Kowakujo counts. The rarity stays the one of the box.
// Co-op: it is the build of the player who opened the box. Who picks it up gets their own build, if they have one
// (cursed_vanilla_plus_weapon_pickup_zombie_builds.gsc).
//
// Quests checked (2026-12-29): the scripts that react to a dropped item look for Wonder Weapons, melee weapons
// or quest items by name. None reads the attachments. The Cursed modes' own script goes by the weapon's name too.
// Every Zombies mode (the user's decision, 2026-12-29).
//
// Started by the main file, cursed_vanilla_plus.gsc.

#using scripts\common\callbacks;
#using custom_scripts\cursed_vanilla_plus_debug_log_game;
#using custom_scripts\cursed_vanilla_plus_weapon_pickup_zombie_builds;

#namespace cvp_mystery_box_drop_zombie_builds;

// Called once by init() in the main file, in every Zombies mode.
function start()
{
    if ( !istrue( level.cvp_box_drops_use_zombie_build ) )
    {
        return;
    }
    level callback::add( #"item_spawn_begin", &cvp_on_item_announced );
}

// self = what makes the new item. When a weapon is knocked out of the box, that is the item in the box.
// Its .mdl_current_weapon is the model that floats there.
// params: itembundle (what is made), spawnoptions (how; .spawningentity = the player who opened the box).
function private cvp_on_item_announced( params )
{
    if ( !isdefined( params ) || !isdefined( params.spawnoptions ) || !isdefined( self ) || !isdefined( self.mdl_current_weapon ) )
    {
        return;    // not from the box
    }
    player = params.spawnoptions.spawningentity;
    if ( !isplayer( player ) || isdefined( params.spawnoptions.weapon ) )
    {
        return;    // the item in the box itself, or a weapon that is chosen already
    }
    if ( !isstruct( params.itembundle ) || !isdefined( params.itembundle.baseweapon ) )
    {
        return;    // equipment or a scorestreak
    }
    if ( istrue( self.mdl_current_weapon.GAME_BOX_IS_MAP_ONLY_GUN ) )
    {
        return;    // an ultra gun
    }
    weapon_mp_name = params.itembundle.baseweapon;
    if ( !isdefined( player.favoriteweapons ) || !isarray( player.favoriteweapons ) || !isdefined( player.favoriteweapons[ weapon_mp_name ] ) )
    {
        cvp_debug_log_game::add_line( "BOX DROP " + cvp_debug_log_game::to_text( weapon_mp_name ) + " left alone: no build for it" );
        return;
    }

    built_weapon = player [[ level.cvp_build_with_zombie_build_function ]]( weapon_mp_name );
    if ( !isdefined( built_weapon ) || !isweapon( built_weapon ) || isnullweapon( built_weapon ) )
    {
        cvp_debug_log_game::add_line( "BOX DROP " + cvp_debug_log_game::to_text( weapon_mp_name ) + " left alone: the build could not be made" );
        return;
    }
    if ( cvp_weapon_pickup_zombie_builds::has_easter_egg_charm( built_weapon ) )
    {
        cvp_debug_log_game::add_line( "BOX DROP " + built_weapon.basename + " left alone: your build has an Easter egg charm" );
        return;
    }
    params.spawnoptions.weapon = built_weapon;
    cvp_debug_log_game::add_line( "BOX DROP " + built_weapon.basename + " -> your build: attachments=" + cvp_debug_log_game::list_to_text( built_weapon.attachments ) );
}
