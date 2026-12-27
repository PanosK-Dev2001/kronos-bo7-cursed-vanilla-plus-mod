// Test Tools, switch level.tt_test_damage: what does every gun you shoot zombies with do, per hit and per
// second? Also writes the game's own numbers for the gun. Writes damage_<map>.json, with these lines:
//   HEALTH   how much health a normal zombie has in rounds 10 to 60
//   GUN      a gun with its rarity and Pack-a-Punch level: damage per second of shooting
//   HIT      the same gun split by kind of hit (which zombie, critical or not, armor or not)
//
// To compare, the Mystery Box also gives a Ray Gun once you hold an ultra gun. On the maps with ultra guns
// of their own (Totenreich, Kowakujo, Rex Infernus) every spin gives one of those first.

#using scripts\common\callbacks;
#using scripts\common\utility;
#using scripts\mp\loot\common_item_weapon;
#using scripts\mp\magicbox;
#using custom_scripts\test_tools_log;

#namespace tt_damage;

function start()
{
    level.tt_rarity_ultra = 5;                 // the game's number for ultra
    level.tt_ray_gun_item = "zm_t10_item_weapon_pi_raygun";
    level.tt_first_hits = 6;                   // this many hits of each kind are written one by one
    level.tt_longest_pause = 1000;             // milliseconds without a hit that still count as shooting
    level.tt_first_health_round = 10;          // zombie health is written for every 10th round, up to 60
    level.tt_last_health_round = 60;
    level.tt_rounds_between_health = 10;
    level.tt_seconds_between_damage_saves = 2;

    level.tt_guns = [];                        // gun with rarity and level -> its total, its time
    level.tt_hits = [];                        // kind of hit -> how many, total, least, most
    level.tt_damage_changed = 0;
    level callback::add( "on_zombie_ai_damaged", &tt_on_zombie_damaged );
    level thread tt_damage_log();
}

// self = the zombie. hit.idamage is what the game takes off, also when it had less health.
function private tt_on_zombie_damaged( hit )
{
    if ( !isdefined( hit ) || !isplayer( hit.eattacker ) || !isweapon( hit.objweapon ) || isnullweapon( hit.objweapon ) )
    {
        return;
    }
    player = hit.eattacker;
    weapon = hit.objweapon;
    rarity = tt_log::to_text( player item_weapon::GAME_GET_RARITY( weapon ) );
    pap_level = "none";
    if ( utility::issharedfuncdefined( #"pack_a_punch", #"get_pap_level" ) )
    {
        pap_level = tt_log::to_text( player utility::callsharedfunc( #"pack_a_punch", #"get_pap_level", weapon ) );
    }
    gun = weapon.basename + " rarity=" + rarity + " pap=" + pap_level;
    if ( !isdefined( level.tt_guns[ gun ] ) )
    {
        level.tt_guns[ gun ] = spawnstruct();
        level.tt_guns[ gun ].text = gun + tt_own_numbers( weapon );
        level.tt_guns[ gun ].total = 0;
        level.tt_guns[ gun ].time = 0;
        level.tt_guns[ gun ].last_hit = gettime();
    }
    row = level.tt_guns[ gun ];
    pause = gettime() - row.last_hit;
    if ( pause <= level.tt_longest_pause )
    {
        row.time += pause;
    }
    row.last_hit = gettime();
    row.total += hit.idamage;

    kind = gun + " " + tt_log::to_text( hit.smeansofdeath ) + " on " + tt_log::to_text( self.aicategory ) + " critical=" + istrue( hit.biscritical )
        + " armor=" + ( istrue( hit.GAME_HIT_ARMOR ) || istrue( hit.bshielded ) );
    if ( !isdefined( level.tt_hits[ kind ] ) )
    {
        level.tt_hits[ kind ] = spawnstruct();
        level.tt_hits[ kind ].text = kind;
        level.tt_hits[ kind ].count = 0;
        level.tt_hits[ kind ].total = 0;
        level.tt_hits[ kind ].least = hit.idamage;
        level.tt_hits[ kind ].most = hit.idamage;
        level.tt_hits[ kind ].first = "";
    }
    row = level.tt_hits[ kind ];
    row.count++;
    row.total += hit.idamage;
    row.least = min( row.least, hit.idamage );
    row.most = max( row.most, hit.idamage );
    if ( row.count <= level.tt_first_hits )
    {
        row.first += " " + int( hit.idamage );
    }
    level.tt_damage_changed = 1;
}

// The game's own numbers on a gun: times what for legendary and ultra, and for each Pack-a-Punch level.
// "undefined" = the gun has none, the game's general table counts.
function private tt_own_numbers( weapon )
{
    return " own legendary=" + tt_log::to_text( weapon.GAME_GUN_RARITY_DAMAGE.GAME_DAMAGE_LEGENDARY )
        + " own ultra=" + tt_log::to_text( weapon.GAME_GUN_RARITY_DAMAGE.GAME_DAMAGE_ULTRA )
        + " own pap=" + tt_log::to_text( weapon.GAME_GUN_PAP_DAMAGE.GAME_DAMAGE_PAP_1 ) + "/" + tt_log::to_text( weapon.GAME_GUN_PAP_DAMAGE.GAME_DAMAGE_PAP_2 )
        + "/" + tt_log::to_text( weapon.GAME_GUN_PAP_DAMAGE.GAME_DAMAGE_PAP_3 ) + " clip=" + weaponclipsize( weapon );
}

function private tt_damage_log()
{
    level endon( #"game_ended" );
    level utility::flag_wait( "begin_round_logic" );
    wait 2;
    // The box asks our function for a list at every spin, as it asks the GobbleGums.
    magicbox::GAME_ASK_AT_EVERY_SPIN( &tt_on_spin );
    level.tt_health = "HEALTH of a normal zombie:";
    if ( utility::issharedfuncdefined( #"zombie", #"health_scaling_get_subclass_health" ) )
    {
        for ( round = level.tt_first_health_round; round <= level.tt_last_health_round; round += level.tt_rounds_between_health )
        {
            level.tt_round_health = utility::callsharedfunc( #"zombie", #"health_scaling_get_subclass_health", "zombie_base", round );
            level.tt_health += " round " + round + "=" + tt_log::to_text( level.tt_round_health );
        }
    }
    level.tt_damage_changed = 1;
    while ( true )
    {
        tt_ray_gun_after_the_ultra_gun();
        if ( level.tt_damage_changed )
        {
            level.tt_damage_changed = 0;
            tt_save_damage();
        }
        wait level.tt_seconds_between_damage_saves;
    }
}

function private tt_save_damage()
{
    lines = [];
    lines[ 0 ] = level.tt_health;
    foreach ( row in level.tt_guns )
    {
        per_second = "?";
        if ( row.time > 0 )
        {
            per_second = int( row.total * 1000 / row.time );    // the time is in milliseconds
        }
        lines[ lines.size ] = "GUN " + row.text + " per second=" + per_second + " (" + row.time + " ms of shooting)";
    }
    foreach ( row in level.tt_hits )
    {
        lines[ lines.size ] = "HIT " + row.text + " hits=" + row.count + " average=" + int( row.total / row.count ) + " least=" + int( row.least )
            + " most=" + int( row.most ) + " first=" + row.first;
    }
    tt_log::save_lines( lines, "damage_" + level.mapname );
}

// ---------------------------------------------------------------------
// Guns from the box to compare with
// ---------------------------------------------------------------------

// On the maps with ultra guns of their own: their list, so that every spin gives one.
// Not on the first three maps, which have no such list.
function private tt_on_spin( player, forced_rarity, is_respin )
{
    if ( !isplayer( player ) || !isdefined( level.GAME_BOX_ULTRA_GUN_LIST ) || player tt_holds_an_ultra_gun() )
    {
        return undefined;
    }
    return level.GAME_BOX_ULTRA_GUN_LIST;
}

function private tt_holds_an_ultra_gun()
{
    foreach ( weapon in self getweaponslistall() )
    {
        if ( isweapon( weapon ) && self item_weapon::GAME_GET_RARITY( weapon ) === level.tt_rarity_ultra )
        {
            return 1;
        }
    }
    return 0;
}

// Every few seconds: the first player holds an ultra gun but no Ray Gun, so the box gives a Ray Gun next.
function private tt_ray_gun_after_the_ultra_gun()
{
    if ( level.tt_test_wonder_weapons || !isdefined( level.players ) || !isdefined( level.players[ 0 ] ) )
    {
        return;
    }
    has_ray_gun = 0;
    foreach ( weapon in level.players[ 0 ] getweaponslistall() )
    {
        if ( isweapon( weapon ) && issubstr( weapon.basename, "raygun" ) )
        {
            has_ray_gun = 1;
        }
    }
    level.GAME_BOX_FORCED_ITEM = undefined;
    if ( !has_ray_gun && level.players[ 0 ] tt_holds_an_ultra_gun() )
    {
        level.GAME_BOX_FORCED_ITEM = level.tt_ray_gun_item;
    }
}
