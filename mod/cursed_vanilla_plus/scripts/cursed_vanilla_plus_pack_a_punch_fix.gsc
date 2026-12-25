// Cursed Vanilla Plus: three fixes for the Pack-a-Punch machine of Mister Peeks Mayhem.
// There the machine takes your gun and you pick the upgraded one up again.
//
// 1. No second gun. A bug of the game: akimbo pistols can also be held as one
// pistol (select fire). Upgrade them like that, and you kept the old gun as well.
//
// Why: for the game, "one pistol out" is an alternate version of the weapon, like
// a grenade launcher under a rifle. The function that takes the gun away only
// accepts the normal version and does nothing for an alternate one. So right after
// that moment we look for the old gun in the player's weapons and take it.
//
// Don't ask "hasweapon( normal version )": the game says no while the player holds
// the alternate one (log, 2026-12-15). Look through the weapon list instead.
//
// 2. Your other gun in your hands, not the melee weapon. After the knuckle crack the
// game wants to give you the last gun you held. That one is in the machine, so it took
// the first weapon of its list, often the melee weapon. While your gun is in the
// machine we name your other gun as the last one you held; the game does the rest.
//
// 3. Your guns on their own numeral boxes beside the ammo. With gun 1 in the machine the
// game counts gun 2 as the first one: its colour and the selected box moved to box I (the
// user, 2026-12-25). Until you have your gun back we show every gun on its real box.
//
// Started by the main file, cursed_vanilla_plus.gsc.

#using scripts\common\callbacks;
#using scripts\mp\loot\common_item_weapon;
#using custom_scripts\cursed_vanilla_plus_debug_log;

#namespace cvp_pack_a_punch_fix;

// Called once by init() in the main file, in the Cursed modes only.
function start()
{
    // "on_pap_machine_purchase": the game's callback when a player pays for an
    // upgrade, just before the machine takes the gun.
    level callback::add( "on_pap_machine_purchase", &cvp_on_upgrade_bought );
}

// self = the player. params.weapon = the weapon in their hands.
function private cvp_on_upgrade_bought( params )
{
    if ( !isplayer( self ) || !isdefined( params ) || !isweapon( params.weapon ) || !cvp_machine_takes_the_gun() )
    {
        return;
    }
    self thread cvp_name_other_gun_as_last( params.weapon );
    self thread cvp_follow_boxes();
    if ( params.weapon == params.weapon getnoaltweapon() )
    {
        return;    // the normal version: the game does it right
    }
    cvp_debug_log::add_line( "PAP FIX " + cvp_debug_log::to_text( self.name ) + " upgrades an alternate version of " + cvp_debug_log::to_text( params.weapon.basename ) );
    self thread cvp_take_old_gun( params.weapon );
}

// level.gametypebundle: the game's rules of this mode. Hashed name:
//   var_2a42ba6a1a4e260d   the machine takes your gun and you pick it up again.
//                          Off: the game swaps the gun in your hands, no bug there
function private cvp_machine_takes_the_gun()
{
    return isdefined( level.gametypebundle ) && istrue( level.gametypebundle.var_2a42ba6a1a4e260d );
}

// held_gun: the alternate version the player held when they paid.
function private cvp_take_old_gun( held_gun )
{
    self endon( #"disconnect" );
    waitframe();    // the machine first reads the ammo and rarity of the gun
    self cvp_log_weapons( "before" );
    if ( !isdefined( self cvp_find_gun( held_gun ) ) )
    {
        cvp_debug_log::add_line( "PAP FIX the old gun was already gone" );
        return;
    }

    // First the way the machine does it, with the normal version, so the game also
    // forgets the gun's rarity. In a thread of its own: it stops with an error when
    // it can't find the gun.
    self thread cvp_ask_game_to_take( held_gun getnoaltweapon() );
    waitframe();
    self cvp_log_weapons( "after the game's way" );

    if ( isdefined( self cvp_find_gun( held_gun ) ) )
    {
        self takeweapon( self cvp_find_gun( held_gun ) );
        waitframe();
        self cvp_log_weapons( "after taking it ourselves" );
    }
}

// The same request the machine makes. Hashed name:
//   var_5156a93210ad2807   don't give bare fists for the missing gun
function private cvp_ask_game_to_take( gun )
{
    request = spawnstruct();
    request.weapon = gun;
    request.dontdrop = 1;
    request.var_5156a93210ad2807 = 1;
    self item_weapon::items_weapon_removeweapon( request );
}

// The gun as it is in the player's weapon list, in either version, or undefined.
// The upgraded gun can't be mistaken for it: the machine hands it out seconds later.
function private cvp_find_gun( gun )
{
    foreach ( weapon in self getweaponslistall() )
    {
        if ( weapon == gun || weapon getnoaltweapon() == gun getnoaltweapon() )
        {
            return weapon;
        }
    }
    // The game may build the two versions a little differently: then the gun in hand,
    // if that is an alternate one too (a second, normal 1911 is not the old gun).
    weapon_in_hand = self getcurrentweapon();
    if ( isweapon( weapon_in_hand ) && weapon_in_hand.basename == gun.basename && weapon_in_hand != weapon_in_hand getnoaltweapon() )
    {
        return weapon_in_hand;
    }
    return undefined;
}

// inventorytype: "primary" for a normal gun. isalternate: 1 for the alternate version.
function private cvp_log_weapons( moment )
{
    foreach ( weapon in self getweaponslistall() )
    {
        cvp_debug_log::add_line( "PAP FIX " + moment + ": " + cvp_debug_log::to_text( weapon.basename ) + " type=" + cvp_debug_log::to_text( weapon.inventorytype ) + " alternate=" + cvp_debug_log::to_text( weapon.isalternate ) );
    }
    cvp_debug_log::add_line( "PAP FIX " + moment + ": in hand " + cvp_debug_log::to_text( self getcurrentweapon().basename ) );
}

// Makes the game switch to the other gun after the knuckle crack (2.5 s after paying).
// sold_gun: the gun the machine takes. The game's own field:
//   lastdroppableweaponobj   the last gun the player held. The game also writes the bare
//                            hands of the knuckle crack into it, so naming our gun once
//                            is not enough (log, 2026-12-25)
function private cvp_name_other_gun_as_last( sold_gun )
{
    self endon( #"disconnect" );
    self endon( #"death" );
    other_gun = self cvp_find_other_gun( sold_gun );
    if ( !isdefined( other_gun ) )
    {
        cvp_debug_log::add_line( "PAP SWITCH no other gun, the game chooses" );
        return;
    }
    end_time = gettime() + 4000;
    while ( gettime() < end_time && self hasweapon( other_gun ) )
    {
        // After the knuckle crack a gun the player chose themselves stays.
        if ( self cvp_must_name_other_gun( other_gun ) )
        {
            cvp_debug_log::add_line( "PAP SWITCH last gun held: " + self cvp_last_gun_name() + " -> " + cvp_debug_log::to_text( other_gun.basename ) );
            self.lastdroppableweaponobj = other_gun;
        }
        waitframe();
    }
    cvp_debug_log::add_line( "PAP SWITCH after the machine took " + cvp_debug_log::to_text( sold_gun.basename ) + ": in hand " + cvp_debug_log::to_text( self getcurrentweapon().basename ) );
}

// True when the game would not find our gun: during the knuckle crack always (nobody can
// switch then), else only when the gun it names is gone. The game's own fields:
//   is_crafting      1 during the knuckle crack
//   gunnlessweapon   the bare hands, a weapon of its own (the game's spelling)
function private cvp_must_name_other_gun( other_gun )
{
    if ( !isdefined( self.lastdroppableweaponobj ) )
    {
        return true;
    }
    if ( self.lastdroppableweaponobj == other_gun )
    {
        return false;
    }
    return istrue( self.is_crafting ) || isdefined( self.gunnlessweapon ) || !self hasweapon( self.lastdroppableweaponobj );
}

function private cvp_last_gun_name()
{
    if ( !isdefined( self.lastdroppableweaponobj ) )
    {
        return "-";
    }
    return cvp_debug_log::to_text( self.lastdroppableweaponobj.basename );
}

// The first gun of the player that is not the sold one, or undefined if there is none.
function private cvp_find_other_gun( sold_gun )
{
    foreach ( weapon in self getweaponslistprimaries() )
    {
        if ( self cvp_is_gun( weapon ) && weapon.basename != sold_gun.basename )
        {
            return weapon;
        }
    }
    return undefined;
}

// True for a gun with a numeral box of its own, in its normal version. Not for the melee
// weapon, bare fists and the bare hands of the knuckle crack. Hashed name:
//   var_cc1262e66dbb1c79   the player's melee weapon
function private cvp_is_gun( weapon )
{
    if ( weapon != weapon getnoaltweapon() )
    {
        return false;
    }
    // Our mod swaps the melee weapon at the start, so we also look at its name: "sat_me_...".
    if ( issubstr( weapon.basename, "_me_" ) || issubstr( weapon.basename, "gunless" ) )
    {
        return false;
    }
    if ( isdefined( self.var_cc1262e66dbb1c79 ) && weapon.basename == self.var_cc1262e66dbb1c79.basename )
    {
        return false;
    }
    return !isdefined( level.defaultfist ) || weapon != level.defaultfist;
}

// Keeps every gun on its own numeral box while a gun is missing: its rarity colour, and
// the box of the gun in your hands as the selected one. The selected box is a value of the
// screen, so for that we only tell our screen part, in the dvar "cvp_selected_box":
// lua/cursed_vanilla_plus_selected_weapon_box_post.lua. A dvar is one value for the whole
// match, so only for the first player; the others keep the game's own boxes.
function private cvp_follow_boxes()
{
    self notify( #"cvp_follow_boxes" );    // only one at a time
    self endon( #"cvp_follow_boxes" );
    self endon( #"disconnect" );
    self endon( #"death" );
    if ( !isdefined( level.players ) || !isdefined( level.players[ 0 ] ) || self != level.players[ 0 ] )
    {
        return;
    }
    self.cvp_follows_boxes = 1;
    level thread cvp_forget_selected_box( self );
    self cvp_keep_boxes_by_place();
    self.cvp_follows_boxes = 0;
}

// Gives the selected box back to the game when we are done, also when the player died or left.
function private cvp_forget_selected_box( player )
{
    level notify( #"cvp_forget_selected_box" );
    level endon( #"cvp_forget_selected_box" );
    while ( isdefined( player ) && isalive( player ) && istrue( player.cvp_follows_boxes ) )
    {
        waitframe();
    }
    cvp_select_box( 0 );
}

// Ends when the player has as many guns as before (picked up again, or a new one took the
// free place: the game's own count is right then), or loses another one.
// The guns are kept on the player, not in local variables: our first version did that and
// read "undefined" for their number, so it never coloured anything (log, 2026-12-25).
function private cvp_keep_boxes_by_place()
{
    self cvp_remember_boxes();    // the machine has not taken the gun yet
    cvp_debug_log::add_line( "PAP BOXES before: " + self cvp_boxes_to_text() );
    if ( self.cvp_box_guns.size < 2 )
    {
        return;    // no other gun
    }
    // An akimbo pistol held as one pistol goes a few frames later, see cvp_take_old_gun().
    end_time = gettime() + 1000;
    while ( self cvp_count_guns() >= self.cvp_box_guns.size )
    {
        if ( gettime() > end_time )
        {
            cvp_debug_log::add_line( "PAP BOXES no gun went missing" );
            return;
        }
        waitframe();
    }
    cvp_debug_log::add_line( "PAP BOXES a gun is missing, now: " + self cvp_boxes_to_text() );
    while ( self cvp_count_guns() == self.cvp_box_guns.size - 1 )
    {
        self cvp_write_box_colours();
        cvp_select_box( self cvp_box_in_hand() );
        waitframe();
    }
    cvp_debug_log::add_line( "PAP BOXES done, guns now: " + self cvp_count_guns() );
    // The new gun gets its rarity a moment later. Then the game colours all boxes once more.
    // Hashed name: function_cf9036e07d207279 = write the colours of the boxes.
    self cvp_follow_new_places( 500 );
    self item_weapon::function_cf9036e07d207279( self getcurrentweapon() );
    self cvp_follow_new_places( 500 );
    cvp_debug_log::add_line( "PAP BOXES after: " + self cvp_boxes_to_text() );
}

// The screen may still show the box we chose, so we stay until the game has caught up.
function private cvp_follow_new_places( milliseconds )
{
    end_time = gettime() + milliseconds;
    while ( gettime() < end_time )
    {
        self cvp_remember_boxes();
        cvp_select_box( self cvp_box_in_hand() );
        waitframe();
    }
}

// 1, 2 or 3: the box of the gun in the player's hands. 0 for the melee weapon and bare hands.
function private cvp_box_in_hand()
{
    weapon_in_hand = self getcurrentweapon();
    if ( !isweapon( weapon_in_hand ) )
    {
        return 0;
    }
    for ( place = 0; place < self.cvp_box_guns.size; place++ )
    {
        if ( weapon_in_hand.basename == self.cvp_box_guns[ place ] )
        {
            return place + 1;
        }
    }
    return 0;
}

// box: 1, 2 or 3, or 0 = the game's own choice.
function private cvp_select_box( box )
{
    if ( isdefined( level.cvp_selected_box_told ) && level.cvp_selected_box_told == box )
    {
        return;
    }
    level.cvp_selected_box_told = box;
    setdvar( "cvp_selected_box", "" + box );
    cvp_debug_log::add_line( "PAP BOXES selected box: " + box );
}

// self.cvp_box_guns: the names of the player's guns, in the order of boxes I, II and III.
function private cvp_remember_boxes()
{
    self.cvp_box_guns = [];
    foreach ( weapon in self getweaponslistprimaries() )
    {
        if ( self cvp_is_gun( weapon ) )
        {
            self.cvp_box_guns[ self.cvp_box_guns.size ] = weapon.basename;
        }
    }
}

function private cvp_count_guns()
{
    self.cvp_gun_count = 0;
    foreach ( weapon in self getweaponslistprimaries() )
    {
        if ( self cvp_is_gun( weapon ) )
        {
            self.cvp_gun_count++;
        }
    }
    return self.cvp_gun_count;
}

// "ui_..._weapon_rarity": the numbers behind the colours of boxes I, II and III.
function private cvp_write_box_colours()
{
    self setclientomnvar( "ui_primary_weapon_rarity", self cvp_box_rarity( 0 ) );
    self setclientomnvar( "ui_secondary_weapon_rarity", self cvp_box_rarity( 1 ) );
    if ( self.cvp_box_guns.size > 2 )
    {
        self setclientomnvar( "ui_tertiary_weapon_rarity", self cvp_box_rarity( 2 ) );
    }
}

// The rarity of the gun of this box, 0 when it has none. place: 0 is box I.
// Hashed name: function_fb81bd2fe070faa6 = get the rarity of a weapon.
function private cvp_box_rarity( place )
{
    if ( place >= self.cvp_box_guns.size )
    {
        return 0;
    }
    foreach ( weapon in self getweaponslistprimaries() )
    {
        if ( self cvp_is_gun( weapon ) && weapon.basename == self.cvp_box_guns[ place ] )
        {
            return self item_weapon::function_fb81bd2fe070faa6( weapon );
        }
    }
    return 0;
}

// Log only: "I=<gun> rarity <number>, II=...".
function private cvp_boxes_to_text()
{
    return "I=" + self cvp_box_to_text( 0 ) + ", II=" + self cvp_box_to_text( 1 ) + ", III=" + self cvp_box_to_text( 2 ) + ", guns=" + self cvp_count_guns();
}

function private cvp_box_to_text( place )
{
    if ( place >= self.cvp_box_guns.size )
    {
        return "-";
    }
    return self.cvp_box_guns[ place ] + " rarity " + self cvp_box_rarity( place );
}
