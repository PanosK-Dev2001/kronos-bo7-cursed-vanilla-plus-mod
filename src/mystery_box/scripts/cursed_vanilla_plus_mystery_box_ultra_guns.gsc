// Cursed Vanilla Plus: an ultra rarity gun from Black Ops 6 in the Mystery Box, one per map.
// Totenreich, Kowakujo and Rex Infernus have ultra guns that only come from the box. The
// first three maps have none, so each gets one (the user's decision, 2026-12-21):
// the XM4 on Ashes of the Damned, the Maelstrom on Astra Malorum, the Krig C on Paradox
// Junction. Where a comment below says XM4, the same goes for the other two.
//
// Only with Kronos's Carry Forward on: without it the BO6 guns are not in the game, and
// then this file changes nothing. Not in Survival, not in Rogue Run (it has no box).
//
// How (public copy of the game's scripts, magicbox.gsc and common_item_weapon.gsc):
//  1. At every spin the box asks a list of functions if they want another item list
//     (Wonderbar and Respin Cycle work this way). The first answer wins and the rest are
//     not asked. Ours comes after theirs, so a GobbleGum always wins. Ours only rolls our
//     chance and gives no answer, with one exception: the box never gives a gun type you
//     hold, so with a normal XM4 it would refuse ours. It skips that check when it got a
//     list, so on a hit we then answer with the box's own normal list. Our gun is forced
//     anyway, so the list itself is not used. At the pickup the XM4 goes on the ground.
//  2. On a hit we write our item's name into the box's own field for map-only guns,
//     self.var_3c704de0975a27cf (hashed name), and clear it a frame later. The spin, the
//     prompt and the pickup stay the game's.
//  3. No ultra item exists for these guns, only legendary (rarity 4). As soon as the gun
//     lies in the box, we change what the item says about it: rarity 5 (ultra). At the
//     pickup the game copies these notes to the player, so the gun is ultra from the first
//     moment. The same notes go back on the ground when the gun is dropped.
//  4. The game announces every item just before it makes it ("item_spawn_begin"), and reads
//     the announcement again afterwards. We change two things there:
//     - the box wants to show the player's Zombie Build: we put the plain gun in.
//     - the prompt reads the rarity from here: we write 5.
//  5. Swapped for another gun, this gun was gone instead of lying on the ground (three tests,
//     2026-12-21). The game does choose it and takes it away, but its function that makes the
//     item from the gun gives nothing back (our own try with that function did the same). Why
//     is not known. So we look at every swap: if the gun is gone and the game made no item, we
//     make one from the item entry, as the box does. First as a player's drop, which lands in
//     front of you; if that gives nothing, at your feet, with exactly the options the box uses.
//     It is the gun as it was in your hands, so a Pack-a-Punched one keeps its camo, as the
//     game does with every other gun.
//  6. The game multiplies a gun's damage by its rarity: 4 for legendary, 5 for ultra (measured
//     2026-12-21). That makes our gun hardly better than its legendary version, and the user wants
//     about 2.5 times its damage. So we multiply it once more, by a number from the
//     settings file, in the game's list of guns with a damage function of their own
//     (the Ray Gun is in it too). Only bullets of the ultra one: hitting with the gun itself
//     has no rarity in the game either.
//  7. The name on the screen (such as Commando, Pack-a-Punched Predator) and the red prompt come from
//     cursed_vanilla_plus_ultra_gun_names_post.lua; we tell it the gun and the names in
//     the dvar cvp_ultra_gun_names, and the name of the one you carry in cvp_ultra_gun_carried.
//
//  8. In Mister Peeks Mayhem the Pack-a-Punch machine takes the gun, makes an item of it, and
//     you pick the packed gun up. The game's function that makes this item gives nothing back
//     for our gun (the same one as in 5), so the machine packed nothing: a stand-in model, and
//     no gun at the pickup (the user, 2026-12-25). Every gun it failed on was ultra, legendary
//     ones of the same type were fine. So our gun goes into the machine as a legendary one,
//     with the red look, and is ultra again at the pickup. Should the machine still come out
//     with an empty weapon, we put the packed gun into its item ourselves.
//
// Quests and other game scripts that use the box or a weapon's rarity (checked 2026-12-21,
// see the design of the OpenSpec change): none lowers a rarity. The bear quest on Ashes of
// the Damned takes your guns and gives them back with their rarity.
//
// Hashed names used here:
//   level.var_54989577c4e434aa      the box's weapon list; set once the box is ready
//   self.var_182083fc5337ebe9       the item the box chose
//   self.var_c472ba9c1811f8cf       1 = this spin is a map-only gun (also on a gun knocked out of the box)
//   item.var_6828becb300b1c44       the item's notes about its gun: rarity, attachments, camo
//   level.var_6781718da4f78d1c      the state of the rounds
//   level.var_f7d8c385fccc43b4      gun name -> function that changes its damage to zombies
//   level.gametypebundle.var_2a42ba6a1a4e260d   the Pack-a-Punch machine takes your gun (Mister Peeks Mayhem)
//   spawnoptions.var_8d4f327170228364           the item floats (in the machine), it does not lie on the ground
//   var_951c89546ec50477            on an item, and in the machine's message: the Pack-a-Punch level
//
// Started by the main file, cursed_vanilla_plus.gsc.

#using scripts\common\callbacks;
#using scripts\common\utility;
#using scripts\common\weapon;
#using scripts\mp\loot\common_item;
#using scripts\mp\loot\common_item_weapon;
#using scripts\mp\magicbox;
#using custom_scripts\cursed_vanilla_plus_debug_log_game;

#namespace cvp_mystery_box_ultra_guns;

// Called once by init() in the main file, in every Zombies mode.
function start()
{
    if ( !istrue( level.cvp_ultra_box_weapons ) || !cvp_mode_has_ultra_guns() )
    {
        return;
    }
    // CONSTANTS (set once here and never changed)
    level.cvp_rarity_ultra = 5;    // the game's number: 4 is legendary, 6 a Wonder Weapon
    level.cvp_rarity_legendary = 4;
    // Chance per spin in percent, as in the game's box tables with a map-only gun
    level.cvp_ultra_chance_to_round_15 = 1;
    level.cvp_ultra_chance_to_round_35 = 2;
    level.cvp_ultra_chance_later = 3;
    level.cvp_ultra_load_checks = 10;              // one a second: is the gun in the game?
    level.cvp_ultra_wait_for_item = 30000;         // milliseconds from the spin until the gun must lie in the box
    level.cvp_ultra_hit_without_rarity = 65536;    // the game's mark on a hit that must not be multiplied by rarity
    level.cvp_seconds_between_ultra_checks = 0.1;  // is a player carrying the gun, and is it Pack-a-Punched?

    cvp_choose_gun_for_this_map();
    if ( !isdefined( level.cvp_ultra_weapon ) )
    {
        return;
    }
    level thread cvp_add_the_gun_to_the_box();
}

// Standard, Directed, Cursed, Mister Peeks Mayhem and Starting Room. Survival has
// gametypes of its own, also with Mister Peeks Mayhem.
function private cvp_mode_has_ultra_guns()
{
    return level.cvp_gametype == level.cvp_mode_standard
        || level.cvp_gametype == level.cvp_mode_directed
        || level.cvp_gametype == level.cvp_mode_cursed
        || level.cvp_gametype == level.cvp_mode_mister_peeks_mayhem
        || level.cvp_gametype == level.cvp_mode_starting_room;
}

// The gun and its legendary box item, without "itemspawnentry:".
function private cvp_choose_gun_for_this_map()
{
    switch ( level.mapname )
    {
        case "zm_sat_firefly":    // Ashes of the Damned: XM4
            level.cvp_ultra_weapon = "t10_ar_p01_coslo723_mp";
            level.cvp_ultra_item_name = "zm_t10_item_weapon_ar_p01_coslo723_orange";
            // The user's names, 2026-12-21
            level.cvp_ultra_gun_name = "Commando";
            level.cvp_ultra_gun_name_packed = "Predator";
            level.cvp_ultra_damage = level.cvp_ultra_damage_commando;
            break;
        case "zm_sat_ruby":    // Astra Malorum: Maelstrom
            level.cvp_ultra_weapon = "t10_sh_p27_jhavana_mp";
            level.cvp_ultra_item_name = "zm_t10_item_weapon_sh_p27_jhavana_orange";
            level.cvp_ultra_gun_name = "Unbalanced";
            level.cvp_ultra_gun_name_packed = "Patch Pending";
            level.cvp_ultra_damage = level.cvp_ultra_damage_unbalanced;
            break;
        case "zm_sat_mantis":    // Paradox Junction, in both of its times: Krig C
            level.cvp_ultra_weapon = "t10_ar_p05_fable_mp";
            level.cvp_ultra_item_name = "zm_t10_item_weapon_ar_p05_fable_orange";
            level.cvp_ultra_gun_name = "Galil's Wrath";
            level.cvp_ultra_gun_name_packed = "Lamentation II";
            level.cvp_ultra_damage = level.cvp_ultra_damage_galils_wrath;
            break;
    }
}

function private cvp_add_the_gun_to_the_box()
{
    level endon( #"game_ended" );
    while ( !isdefined( level.var_54989577c4e434aa ) )
    {
        wait 0.5;
    }
    level.cvp_ultra_checks_done = 0;
    while ( !cvp_gun_is_in_the_game() )
    {
        level.cvp_ultra_checks_done++;
        if ( level.cvp_ultra_checks_done >= level.cvp_ultra_load_checks )
        {
            cvp_debug_log_game::add_line( "ULTRA " + level.cvp_ultra_weapon + " is not in the game (Carry Forward off?): the box stays as it is" );
            return;
        }
        wait 1;
    }
    level.cvp_ultra_item = hashcat( %"itemspawnentry:", level.cvp_ultra_item_name );
    level.cvp_ultra_item_info = getscriptbundle( level.cvp_ultra_item );
    if ( !isdefined( level.cvp_ultra_item_info ) )
    {
        cvp_debug_log_game::add_line( "ULTRA no box item " + level.cvp_ultra_item_name + ": the box stays as it is" );
        return;
    }
    cvp_debug_log_game::add_line( "ULTRA " + level.cvp_ultra_weapon + " is in the game; its item is for " + cvp_debug_log_game::to_text( level.cvp_ultra_item_info.baseweapon )
        + ", rarity " + cvp_debug_log_game::to_text( level.cvp_ultra_item_info.rarity ) );

    // The pickup asks this shared function which gun to give. Our pickup builds use it too
    // (cursed_vanilla_plus_weapon_pickup_zombie_builds.gsc): we come first and pass the rest on.
    level.cvp_ultra_earlier_pickup_function = utility::getsharedfunc( #"favorite_builds", #"hash_b2236b923c23b575" );
    utility::registersharedfunc( #"favorite_builds", #"hash_b2236b923c23b575", &cvp_on_weapon_pickup );
    // The box's list of functions to ask at every spin
    magicbox::function_1b154b89e87377fa( &cvp_on_spin );
    level callback::add( #"item_spawn_begin", &cvp_on_item_announced );
    level callback::add( #"item_weapon_drop", &cvp_on_gun_dropped );
    level callback::add( "on_pap_machine_purchase", &cvp_on_upgrade_bought );
    setdvar( "cvp_ultra_gun_names", level.cvp_ultra_weapon + ";" + level.cvp_ultra_gun_name + ";" + level.cvp_ultra_gun_name_packed );
    level thread cvp_follow_the_carried_gun();
    cvp_set_the_damage();
    // For tools/test_tools, which counts the hits of this roll: the same function the box uses.
    level.cvp_ultra_roll_function = &cvp_roll_hits;
}

// A gun that is not loaded comes back as "none" (Kronos's zm_bo6_pap.gsc asks the same way).
function private cvp_gun_is_in_the_game()
{
    level.cvp_ultra_test_gun = weapon::buildweapon( level.cvp_ultra_weapon, [] );
    return isdefined( level.cvp_ultra_test_gun ) && isweapon( level.cvp_ultra_test_gun ) && !isnullweapon( level.cvp_ultra_test_gun )
        && level.cvp_ultra_test_gun.basename == level.cvp_ultra_weapon;
}

// ---------------------------------------------------------------------
// The spin
// ---------------------------------------------------------------------

// The box asks this, on itself, before it chooses.
function private cvp_on_spin( player, forced_rarity, is_respin )
{
    if ( !isplayer( player ) || isdefined( forced_rarity ) || istrue( is_respin ) || self cvp_box_has_forced_item() )
    {
        return undefined;
    }
    player cvp_look_for_the_gun();
    if ( isdefined( player.cvp_ultra_name ) )
    {
        cvp_debug_log_game::add_line( "ULTRA spin: no roll, the player has the ultra gun already" );
        return undefined;
    }
    // Set by tools/test_tools only: every spin gives the gun.
    if ( !istrue( level.cvp_ultra_test_every_spin ) && !cvp_roll_hits( cvp_round_now() ) )
    {
        return undefined;
    }
    self.var_3c704de0975a27cf = level.cvp_ultra_item_name;
    self thread cvp_follow_the_spin( player );
    if ( isdefined( player.cvp_ultra_gun ) )
    {
        cvp_debug_log_game::add_line( "ULTRA spin: a hit with a normal one held, the box may give ours all the same" );
        return level.var_54989577c4e434aa;
    }
    return undefined;
}

// A quest, an event or a test already decides this spin. The box reads these fields of its
// own or of level (all hashed names): any item, Wonder Weapon, scorestreak, tool, map-only
// gun, equipment.
function private cvp_box_has_forced_item()
{
    return isdefined( self.var_a28a6b70b096f4e5 ) || isdefined( level.var_a28a6b70b096f4e5 )
        || isdefined( self.var_aef038a20b4915b3 ) || isdefined( level.var_aef038a20b4915b3 )
        || isdefined( self.var_1eb327601c5d083f ) || isdefined( level.var_1eb327601c5d083f )
        || isdefined( self.var_1d277c93fff5ec4d ) || isdefined( level.var_1d277c93fff5ec4d )
        || isdefined( self.var_3c704de0975a27cf ) || isdefined( level.var_3c704de0975a27cf )
        || isdefined( self.var_63e8ca608d91f693 ) || isdefined( level.var_63e8ca608d91f693 );
}

// One roll: 1 = the box gives our gun this spin.
function private cvp_roll_hits( round )
{
    return randomfloat( 100 ) < cvp_chance_for_round( round );
}

function private cvp_round_now()
{
    if ( isdefined( level.var_6781718da4f78d1c ) && isdefined( level.var_6781718da4f78d1c.roundnumber ) )
    {
        return level.var_6781718da4f78d1c.roundnumber;
    }
    return 1;
}

// In percent.
function private cvp_chance_for_round( round )
{
    if ( round <= 15 )
    {
        return level.cvp_ultra_chance_to_round_15;
    }
    if ( round <= 35 )
    {
        return level.cvp_ultra_chance_to_round_35;
    }
    return level.cvp_ultra_chance_later;
}

// self = the box. One frame later it has chosen; some seconds later the gun lies in it.
function private cvp_follow_the_spin( player )
{
    level endon( #"game_ended" );
    waitframe();
    self.var_3c704de0975a27cf = undefined;
    if ( !( self.var_182083fc5337ebe9 === level.cvp_ultra_item ) )
    {
        cvp_debug_log_game::add_line( "ULTRA spin: a hit, but the box chose something else" );
        return;
    }
    cvp_debug_log_game::add_line( "ULTRA spin: a hit, the box chose the gun" );
    // The box's own light: "ultra_red" is the game's name for map-only guns.
    self.str_weapon_rarity = "ultra_red";
    if ( isplayer( player ) )
    {
        player loadweaponsforplayer( [ level.cvp_ultra_test_gun ], 1 );    // so that it shows at once
    }
    give_up_at = gettime() + level.cvp_ultra_wait_for_item;
    while ( gettime() < give_up_at )
    {
        if ( self cvp_gun_lies_in_the_box() )
        {
            cvp_make_item_ultra( self.mdl_current_weapon.item, player, "in the box" );
            return;
        }
        waitframe();
    }
    cvp_debug_log_game::add_line( "ULTRA spin: the gun never lay in the box (Mister Peeks moved it?)" );
}

function private cvp_gun_lies_in_the_box()
{
    if ( !istrue( self.var_c472ba9c1811f8cf ) || !isdefined( self.mdl_current_weapon ) || !isdefined( self.mdl_current_weapon.item ) )
    {
        return 0;
    }
    weapon = self.mdl_current_weapon.item.weaponobj;
    return isdefined( weapon ) && isweapon( weapon ) && weapon.basename == level.cvp_ultra_weapon;
}

// ---------------------------------------------------------------------
// Making it ultra
// ---------------------------------------------------------------------

// Runs just before the game makes an item. self = what makes it: the box, or the player who drops.
// params.spawnoptions.weapon is the gun, metadatapayload[ 1 ] the rarity that the prompt reads.
function private cvp_on_item_announced( params )
{
    if ( !isdefined( params ) || !isdefined( params.spawnoptions ) )
    {
        return;
    }
    if ( cvp_is_item_of_the_machine( params.spawnoptions ) )
    {
        cvp_make_machine_item_look_right( params.spawnoptions );
        return;
    }
    if ( !self cvp_is_box_with_the_gun() )
    {
        return;
    }
    params.spawnoptions.weapon = istrue( self.cvp_ultra_we_drop_it ) ? self.cvp_ultra_gun_to_drop : level.cvp_ultra_test_gun;
    if ( isarray( params.spawnoptions.metadatapayload ) && params.spawnoptions.metadatapayload.size > 1 )
    {
        params.spawnoptions.metadatapayload[ 1 ] = level.cvp_rarity_ultra;
        cvp_debug_log_game::add_line( "ULTRA an item is made: our gun and ultra prompt put in" );
    }
}

// The box itself, the gun in it at the moment it is knocked out, or our own drop.
function private cvp_is_box_with_the_gun()
{
    if ( !isdefined( self ) )
    {
        return 0;
    }
    if ( istrue( self.cvp_ultra_we_drop_it ) )
    {
        return 1;    // a player whose swapped gun we put on the ground
    }
    if ( istrue( self.var_c472ba9c1811f8cf ) && self.var_182083fc5337ebe9 === level.cvp_ultra_item )
    {
        return 1;
    }
    return isdefined( self.mdl_current_weapon ) && istrue( self.mdl_current_weapon.var_c472ba9c1811f8cf ) && self.mdl_current_weapon.str_weapon_name === level.cvp_ultra_weapon;
}

// The plain gun and rarity 5 in the item's notes. player: who gets it (may have left).
function private cvp_make_item_ultra( item, player, where )
{
    notes = item.var_6828becb300b1c44;
    if ( !isdefined( notes ) )
    {
        cvp_debug_log_game::add_line( "ULTRA " + where + ": the item has no notes, the gun stays legendary" );
        return;
    }
    rarity_before = notes.rarity;
    attachments_before = cvp_debug_log_game::list_to_text( item.weaponobj.attachments );
    plain_gun = weapon::buildweapon( level.cvp_ultra_weapon, [] );
    if ( !isdefined( plain_gun ) || !isweapon( plain_gun ) || plain_gun.basename != level.cvp_ultra_weapon )
    {
        plain_gun = level.cvp_ultra_test_gun;
    }
    item.weaponobj = plain_gun;
    notes.rarity = level.cvp_rarity_ultra;
    notes.attachments = plain_gun.attachments;
    notes.variantid = plain_gun.variantid;
    notes.camoref = "camo_none";
    // Full ammo for the plain gun: the build's magazine can be bigger.
    item.count = common_item::function_598dd39282efb544( weaponclipsize( plain_gun ) );
    item.weaponstockammo = utility::get_max_stock_ammo( plain_gun );
    if ( isplayer( player ) )
    {
        player loadweaponsforplayer( [ plain_gun ], 1 );
    }
    cvp_debug_log_game::add_line( "ULTRA " + where + ": rarity " + cvp_debug_log_game::to_text( rarity_before ) + " -> " + notes.rarity
        + ", attachments before=" + attachments_before + " now=" + cvp_debug_log_game::list_to_text( plain_gun.attachments ) );
}

// The game's pickup asks this, on the player, before it gives the gun.
function private cvp_on_weapon_pickup( item, weapon )
{
    if ( self cvp_is_our_gun_from_the_machine( item, weapon ) )
    {
        return self cvp_take_the_gun_from_the_machine( item, weapon );
    }
    if ( isdefined( item ) && isweapon( weapon ) && weapon.basename == level.cvp_ultra_weapon && isdefined( item.var_6828becb300b1c44 ) )
    {
        if ( item.var_6828becb300b1c44.rarity === level.cvp_rarity_ultra )
        {
            cvp_debug_log_game::add_line( "ULTRA pickup: already ultra, stays as it is" );
            return [ item, weapon ];    // from the box, or dropped by a player: never the Zombie Build
        }
        if ( istrue( item.var_c472ba9c1811f8cf ) )
        {
            // Knocked out of the box: the game made a new, legendary item.
            cvp_make_item_ultra( item, self, "knocked out of the box" );
            return [ item, item.weaponobj ];
        }
    }
    // Also for a normal XM4: the game never lets you hold two guns of the same type.
    if ( isweapon( weapon ) )
    {
        self cvp_watch_the_swap( weapon );
    }
    if ( isfunction( level.cvp_ultra_earlier_pickup_function ) )
    {
        return self [[ level.cvp_ultra_earlier_pickup_function ]]( item, weapon );
    }
    return [ item, weapon ];
}

// ---------------------------------------------------------------------
// Its damage
// ---------------------------------------------------------------------

function private cvp_set_the_damage()
{
    if ( !isdefined( level.var_f7d8c385fccc43b4 ) )
    {
        level.var_f7d8c385fccc43b4 = [];
    }
    level.cvp_ultra_earlier_damage_function = level.var_f7d8c385fccc43b4[ level.cvp_ultra_weapon ];
    level.var_f7d8c385fccc43b4[ level.cvp_ultra_weapon ] = &cvp_damage_of_a_hit;
    cvp_debug_log_game::add_line( "ULTRA damage x" + level.cvp_ultra_damage + ", another function before ours=" + isdefined( level.cvp_ultra_earlier_damage_function ) );
}

// The game asks this at every hit with an XM4 of any rarity, after its own rarity,
// Pack-a-Punch and critical numbers. self = the zombie. Gives back the damage.
function private cvp_damage_of_a_hit( hit )
{
    if ( isfunction( level.cvp_ultra_earlier_damage_function ) )
    {
        hit.idamage = self [[ level.cvp_ultra_earlier_damage_function ]]( hit );
    }
    if ( !isplayer( hit.eattacker ) || hit.smeansofdeath === "MOD_MELEE" )
    {
        return hit.idamage;
    }
    if ( isdefined( hit.idflags ) && ( hit.idflags & level.cvp_ultra_hit_without_rarity ) )
    {
        return hit.idamage;
    }
    if ( !( hit.eattacker item_weapon::function_fb81bd2fe070faa6( hit.objweapon ) === level.cvp_rarity_ultra ) )
    {
        return hit.idamage;    // a normal XM4 keeps the game's own damage
    }
    return hit.idamage * level.cvp_ultra_damage;
}

// ---------------------------------------------------------------------
// Swapped for another gun: it must lie on the ground
// ---------------------------------------------------------------------

// self = the player, a moment before the game gives new_weapon and takes away an old one.
function private cvp_watch_the_swap( new_weapon )
{
    self cvp_look_for_the_gun();
    if ( !isdefined( self.cvp_ultra_name ) )
    {
        return;    // not carried, or a normal one: the game drops that itself
    }
    // What the gun on the ground must have. Its Pack-a-Punch level is in self.cvp_ultra_pap.
    self.cvp_ultra_gun_to_drop = self.cvp_ultra_gun getnoaltweapon();
    self.cvp_ultra_clip = self getweaponammoclip( self.cvp_ultra_gun );
    self.cvp_ultra_stock = self getweaponammostock( self.cvp_ultra_gun );
    self.cvp_ultra_ammo_mod = undefined;
    if ( utility::issharedfuncdefined( #"ammo_mod", #"hash_cf1012c4d313de70" ) )
    {
        self.cvp_ultra_ammo_mod = self utility::callsharedfunc( #"ammo_mod", #"hash_cf1012c4d313de70", self.cvp_ultra_gun );
    }
    cvp_debug_log_game::add_line( "ULTRA before a swap for " + new_weapon.basename + ": gun=" + cvp_debug_log_game::to_text( self.cvp_ultra_gun.basename )
        + " pap=" + cvp_debug_log_game::to_text( self.cvp_ultra_pap ) + " ammo=" + cvp_debug_log_game::to_text( self.cvp_ultra_clip ) + " / " + cvp_debug_log_game::to_text( self.cvp_ultra_stock )
        + " ammo_mod=" + cvp_debug_log_game::to_text( self.cvp_ultra_ammo_mod ) );
    self thread cvp_drop_the_gun_if_it_is_gone( gettime(), self.cvp_ultra_pap, new_weapon.basename == level.cvp_ultra_weapon );
}

// for_the_same_type: a normal XM4 was taken, so "is there still an XM4" says nothing.
function private cvp_drop_the_gun_if_it_is_gone( swapped_at, pap_level, for_the_same_type )
{
    level endon( #"game_ended" );
    self endon( #"disconnect" );
    waitframe();
    waitframe();
    self cvp_look_for_the_gun();
    if ( isdefined( self.cvp_ultra_name ) || ( !for_the_same_type && isdefined( self.cvp_ultra_gun ) ) )
    {
        return;    // another gun was swapped, or there was a free slot
    }
    if ( isdefined( self.cvp_ultra_dropped_at ) && self.cvp_ultra_dropped_at >= swapped_at )
    {
        return;    // the game dropped it
    }
    self cvp_make_the_dropped_gun( common_item::items_initspawnoptions_spawnfromentity( self ), pap_level );
    cvp_debug_log_game::add_line( "ULTRA swap: the gun was gone; dropped by the player: made=" + isdefined( self.cvp_ultra_item_dropped ) );
    if ( !isdefined( self.cvp_ultra_item_dropped ) )
    {
        // function_bc5ff2958b71a708 (hashed name): the options for a fixed place, as the box uses them
        self cvp_make_the_dropped_gun( common_item::function_bc5ff2958b71a708( self.origin, self.angles ), pap_level );
        cvp_debug_log_game::add_line( "ULTRA swap: at the player's feet: made=" + isdefined( self.cvp_ultra_item_dropped ) );
    }
    if ( !isdefined( self.cvp_ultra_item_dropped ) )
    {
        return;
    }
    if ( isdefined( self.cvp_ultra_item_dropped.var_6828becb300b1c44 ) )
    {
        self.cvp_ultra_item_dropped.var_6828becb300b1c44.rarity = level.cvp_rarity_ultra;
        self.cvp_ultra_item_dropped.var_6828becb300b1c44.camoref = "camo_none";
    }
    if ( isdefined( self.cvp_ultra_stock ) )
    {
        self.cvp_ultra_item_dropped.weaponstockammo = self.cvp_ultra_stock;
    }
    level thread cvp_log_dropped_gun( self.cvp_ultra_item_dropped, self );
}

// Fills self.cvp_ultra_item_dropped, or leaves it undefined. where: the game's options for a new item.
function private cvp_make_the_dropped_gun( where, pap_level )
{
    self.cvp_ultra_item_dropped = undefined;
    where.pastteam = self.team;
    where.spawningteam = self.team;
    where.originalowner = self;
    where.weapon = self.cvp_ultra_gun_to_drop;    // as it was in the hands: Pack-a-Punch camo and all
    if ( isdefined( pap_level ) && pap_level > 0 )
    {
        where.overridepaplvl = pap_level;
    }
    where.overrideammomod = self.cvp_ultra_ammo_mod;
    if ( isdefined( self.cvp_ultra_clip ) )
    {
        where.overridecount = common_item::function_598dd39282efb544( self.cvp_ultra_clip );
    }
    // The game's "make an item from its entry", as the box uses it.
    self.cvp_ultra_we_drop_it = 1;
    self.cvp_ultra_item_dropped = self common_item::function_61c2c0251e742ffd( level.cvp_ultra_item, undefined, where );
    self.cvp_ultra_we_drop_it = undefined;
}

// The game dropped a gun by itself. params: player, objweapon, instance (the item).
function private cvp_on_gun_dropped( params )
{
    if ( !isdefined( params ) || !isdefined( params.instance ) || !isweapon( params.objweapon ) || params.objweapon.basename != level.cvp_ultra_weapon )
    {
        return;
    }
    if ( !isdefined( params.instance.var_6828becb300b1c44 ) || !( params.instance.var_6828becb300b1c44.rarity === level.cvp_rarity_ultra ) )
    {
        cvp_debug_log_game::add_line( "ULTRA swap: the game dropped a normal one of this type" );
        return;
    }
    if ( isplayer( params.player ) )
    {
        params.player.cvp_ultra_dropped_at = gettime();
    }
    cvp_debug_log_game::add_line( "ULTRA swap: the game dropped the gun" );
    level thread cvp_log_dropped_gun( params.instance, params.player );
}

// ---------------------------------------------------------------------
// In the Pack-a-Punch machine of Mister Peeks Mayhem
// ---------------------------------------------------------------------

// The game calls this when a player has paid, just before the machine takes the gun.
// self = the player. params.weapon = the gun in their hands.
function private cvp_on_upgrade_bought( params )
{
    if ( !isplayer( self ) || !isdefined( params ) || !isweapon( params.weapon ) || params.weapon.basename != level.cvp_ultra_weapon )
    {
        return;
    }
    self.cvp_ultra_in_machine = undefined;
    if ( !isdefined( level.gametypebundle ) || !istrue( level.gametypebundle.var_2a42ba6a1a4e260d ) )
    {
        return;    // the game swaps the gun in your hands, that works
    }
    if ( !( self item_weapon::function_fb81bd2fe070faa6( params.weapon ) === level.cvp_rarity_ultra ) )
    {
        return;    // a normal one
    }
    self.cvp_ultra_in_machine = 1;
    self.cvp_ultra_machine_level = isdefined( params.var_951c89546ec50477 ) ? params.var_951c89546ec50477 : 1;
    level.cvp_ultra_machine_player = self;
    // The game's "set rarity"; the 0 = leave the HUD alone. The machine reads it right after this.
    self item_weapon::function_40e1cbd0e1f47d1a( params.weapon, level.cvp_rarity_legendary, 0 );
    cvp_debug_log_game::add_line( "ULTRA machine: takes the gun for level " + self.cvp_ultra_machine_level + ", as rarity "
        + cvp_debug_log_game::to_text( self item_weapon::function_fb81bd2fe070faa6( params.weapon ) ) );
}

// An item that floats, with our gun in it or with nothing, while our gun is in a machine.
function private cvp_is_item_of_the_machine( spawnoptions )
{
    if ( !isdefined( level.cvp_ultra_machine_player ) || !istrue( level.cvp_ultra_machine_player.cvp_ultra_in_machine ) )
    {
        return 0;
    }
    if ( !istrue( spawnoptions.var_8d4f327170228364 ) || !isweapon( spawnoptions.weapon ) )
    {
        return 0;
    }
    return cvp_is_empty_weapon( spawnoptions.weapon ) || spawnoptions.weapon.basename == level.cvp_ultra_weapon;
}

// What the machine makes when it packs nothing: a weapon called "none" (log, 2026-12-25).
function private cvp_is_empty_weapon( weapon )
{
    return isnullweapon( weapon ) || !isdefined( weapon.basename ) || weapon.basename == "none";
}

// The red look, and the packed gun where the machine has nothing.
function private cvp_make_machine_item_look_right( spawnoptions )
{
    cvp_debug_log_game::add_line( "ULTRA machine: makes an item, weapon=" + cvp_debug_log_game::to_text( spawnoptions.weapon.basename ) );
    if ( cvp_is_empty_weapon( spawnoptions.weapon ) )
    {
        spawnoptions.weapon = level.cvp_ultra_machine_player cvp_packed_gun( level.cvp_ultra_machine_player.cvp_ultra_machine_level );
    }
    if ( isarray( spawnoptions.metadatapayload ) && spawnoptions.metadatapayload.size > 1 )
    {
        spawnoptions.metadatapayload[ 1 ] = level.cvp_rarity_ultra;
    }
}

// The plain gun, Pack-a-Punched by the game's own function. self = the player.
function private cvp_packed_gun( pap_level )
{
    if ( utility::issharedfuncdefined( #"pack_a_punch", #"hash_902a07dfe723b1db" ) )
    {
        self.cvp_ultra_packed_gun = self utility::callsharedfunc( #"pack_a_punch", #"hash_902a07dfe723b1db", level.cvp_ultra_test_gun, pap_level );
        if ( isweapon( self.cvp_ultra_packed_gun ) && !cvp_is_empty_weapon( self.cvp_ultra_packed_gun ) )
        {
            return self.cvp_ultra_packed_gun;
        }
    }
    cvp_debug_log_game::add_line( "ULTRA machine: the game could not pack the gun, the plain one is used" );
    return level.cvp_ultra_test_gun;
}

// item.pap_owner: the machine it floats in.
function private cvp_is_our_gun_from_the_machine( item, weapon )
{
    return istrue( self.cvp_ultra_in_machine ) && isdefined( item ) && isdefined( item.pap_owner ) && isweapon( weapon )
        && ( cvp_is_empty_weapon( weapon ) || weapon.basename == level.cvp_ultra_weapon );
}

// Just before the game gives the gun. It copies the item's notes to the player, and packs the
// gun once more to the item's level, as it does with every gun from this machine.
function private cvp_take_the_gun_from_the_machine( item, weapon )
{
    self.cvp_ultra_in_machine = undefined;
    cvp_debug_log_game::add_line( "ULTRA machine: picked up, weapon=" + cvp_debug_log_game::to_text( weapon.basename )
        + " level=" + cvp_debug_log_game::to_text( item.var_951c89546ec50477 ) + " ammo_mod=" + cvp_debug_log_game::to_text( item.ammomod_name ) );
    gun = weapon;
    if ( cvp_is_empty_weapon( weapon ) )
    {
        if ( !isdefined( item.var_951c89546ec50477 ) || item.var_951c89546ec50477 < 1 )
        {
            item.var_951c89546ec50477 = self.cvp_ultra_machine_level;
        }
        gun = self cvp_packed_gun( item.var_951c89546ec50477 );
        item.weaponobj = gun;
        item.count = common_item::function_598dd39282efb544( weaponclipsize( gun ) );
        item.weaponstockammo = utility::get_max_stock_ammo( gun );
        // This machine gives a random ammo mod; the empty weapon could not hold it.
        if ( !isdefined( item.ammomod_name ) && utility::issharedfuncdefined( #"ammo_mod", #"get_random_ammo_mod" ) )
        {
            item.ammomod_name = utility::callsharedfunc( #"ammo_mod", #"get_random_ammo_mod" );
        }
    }
    if ( isdefined( item.var_6828becb300b1c44 ) )
    {
        item.var_6828becb300b1c44.rarity = level.cvp_rarity_ultra;
        item.var_6828becb300b1c44.baseweapon = gun.basename;
        item.var_6828becb300b1c44.attachments = gun.attachments;
        item.var_6828becb300b1c44.variantid = gun.variantid;
    }
    return [ item, gun ];
}

// ---------------------------------------------------------------------
// Which gun do you carry?
// ---------------------------------------------------------------------

// Tells the screen the name of the ultra gun a player carries, also when another gun is in
// the hands. A dvar is one value for the whole match: enough, because with Carry Forward on
// Kronos allows no other players.
function private cvp_follow_the_carried_gun()
{
    level endon( #"game_ended" );
    setdvar( "cvp_ultra_gun_carried", "" );
    level.cvp_ultra_name_told = "";
    while ( true )
    {
        if ( isdefined( level.players ) && level.players.size > 0 && isdefined( level.players[ 0 ] ) )
        {
            // In a thread of its own: an error there can't stop this loop.
            level.players[ 0 ] thread cvp_tell_the_screen();
        }
        wait level.cvp_seconds_between_ultra_checks;
    }
}

function private cvp_tell_the_screen()
{
    self cvp_look_for_the_gun();
    level.cvp_ultra_name_now = isdefined( self.cvp_ultra_name ) ? self.cvp_ultra_name : "";
    if ( level.cvp_ultra_name_now == level.cvp_ultra_name_told )
    {
        return;
    }
    level.cvp_ultra_name_told = level.cvp_ultra_name_now;
    setdvar( "cvp_ultra_gun_carried", level.cvp_ultra_name_now );
    cvp_debug_log_game::add_line( "ULTRA carried: name=" + level.cvp_ultra_name_now + " rarity=" + cvp_debug_log_game::to_text( self.cvp_ultra_rarity )
        + " pap=" + cvp_debug_log_game::to_text( self.cvp_ultra_pap ) );
}

// Fills self.cvp_ultra_gun, _rarity, _pap and _name; _name only for the ultra one.
function private cvp_look_for_the_gun()
{
    self.cvp_ultra_gun = undefined;
    self.cvp_ultra_rarity = undefined;
    self.cvp_ultra_pap = undefined;
    self.cvp_ultra_name = undefined;
    foreach ( weapon in self getweaponslistall() )
    {
        if ( isweapon( weapon ) && weapon.basename == level.cvp_ultra_weapon )
        {
            self.cvp_ultra_gun = weapon;
            break;
        }
    }
    if ( !isdefined( self.cvp_ultra_gun ) )
    {
        return;
    }
    self.cvp_ultra_rarity = self item_weapon::function_fb81bd2fe070faa6( self.cvp_ultra_gun );    // the game's "get rarity"
    if ( utility::issharedfuncdefined( #"pack_a_punch", #"get_pap_level" ) )
    {
        self.cvp_ultra_pap = self utility::callsharedfunc( #"pack_a_punch", #"get_pap_level", self.cvp_ultra_gun );
    }
    if ( !( self.cvp_ultra_rarity === level.cvp_rarity_ultra ) )
    {
        return;
    }
    self.cvp_ultra_name = level.cvp_ultra_gun_name;
    if ( isdefined( self.cvp_ultra_pap ) && self.cvp_ultra_pap > 0 )
    {
        self.cvp_ultra_name = level.cvp_ultra_gun_name_packed;
    }
}

// ---------------------------------------------------------------------
// Log only
// ---------------------------------------------------------------------

// A dropped ultra gun: is it there, and is it still there a little later?
function private cvp_log_dropped_gun( item, player )
{
    level endon( #"game_ended" );
    far = "unknown";
    if ( isplayer( player ) )
    {
        far = int( distance( item.origin, player.origin ) );
    }
    cvp_debug_log_game::add_line( "ULTRA on the ground: distance to the player=" + far );
    wait 1;
    cvp_debug_log_game::add_line( "ULTRA on the ground, 1 second later: there=" + isdefined( item ) );
}
