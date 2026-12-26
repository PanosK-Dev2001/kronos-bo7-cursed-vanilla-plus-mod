// Test Tools: test tools, not part of Cursed Vanilla Plus. Every Zombies mode.
// Deploy with: .\deploy.ps1 -TestTools
// (Before 2026-12-17 two tools: test_box and test_essence.)
//
// Eleven tests, each with its switches below (1 = on, 0 = off). They don't get in each
// other's way, but turn on only what you are testing:
// - Wonder Weapons: every spin of the Mystery Box asks for the map's own Wonder
//   Weapon, so a test does not wait for luck.
// - Ultra gun: every spin gives the ultra BO6 gun of our mod, until you hold it. Not
//   together with Wonder Weapons: a forced item wins over it.
// - Ballistic Knife: counts the Ballistic Knives in 3000 rolls of each box weapon
//   list, without spinning the box. Writes kronos/test_tools/rolls_<mode>.json.
// - Damage: what every gun you shoot zombies with does per hit and per second, and the
//   game's own numbers for it. Writes kronos/test_tools/damage_<map>.json. With it on, the
//   box also gives a Ray Gun once you hold an ultra gun, to compare.
// - Ultra gun odds: counts how often our mod's roll gives its ultra gun in 3000 rolls for
//   rounds 1, 10, 15, 16, 20, 35, 36 and 40, with the mod's own roll function, without
//   spinning the box. Needs Carry Forward on and one of the three maps that have the gun.
//   Writes kronos/test_tools/odds_<map>.json.
// - Open map: three switches. All doors open, the power on, the Pack-a-Punch machine
//   there, a few seconds into round 1. Writes what it found and did to
//   kronos/test_tools/open_map_<map>.json. Not in Rogue Run or Starting Room.
// - Essence: every player gets a lot of Essence once, when round 1 starts, to
//   check prices without playing for it.
// - Salvage: the same for salvage (the game's currency #"salvage"), to craft
//   without playing for it.
// - Drops: counts every item that lands on the ground, by what dropped it and by type, and the
//   kills. Changes no drop. Writes kronos/test_tools/drops_<mode>.json.
// - Dividing by 0: two minutes after round 1 starts, divides by 0 the way the Scarab
//   boss fight does for a player without a vest, and writes what came out.
//   Writes kronos/test_tools/divide_<mode>.json.
// - Smoke Grenade: is it in the game's Zombies equipment list, can it be held and
//   thrown, do zombies lose you in the smoke, and does its pickup work.
//   Writes kronos/test_tools/smoke_<mode>.json. Not together with the Ballistic Knife
//   test: both write the same keys (l000, l001, ...).
// Everything this tool adds starts with tt_.
//
// WONDER WEAPONS. How (public copy of the game's scripts, magicbox.gsc): after the
// roll, the box takes a forced item when level.var_a28a6b70b096f4e5 (hashed name)
// holds an item name, and adds "itemspawnentry:" in front. The game's training
// course uses the same field. The forced item still goes through the box's own
// checks: when that Wonder Weapon is at its limit, or the player already holds it,
// the box rolls again from the normal weapons. So this shows whether the limit lets
// the map's own Wonder Weapon out. Each map's entry is "zm_sat_item_weapon_ww_<map>":
// the compiler gives the same hashes the map scripts use.
// In Survival (a gametype with "survival" in its name) our mod keeps the map's own
// Wonder Weapon out, and forcing it would go past that. So there every spin takes
// the Wonder Weapon roll instead: the box's chance table
// (level.s_magicbox_scaling.var_e706c54ff9d8cadc, hashed name) gets support 0,
// equipment 0 and Wonder Weapons 100. Then only Ray Guns should come out. Survival
// with Mister Peeks Mayhem is like the other modes for our mod, so there it forces
// the map's own one too. Mayhem in Survival is a rule:
// level.gametypebundle.var_2a42ba6a1a4e260d (hashed name), read every second.
//
// BALLISTIC KNIFE. Forcing the knife would prove nothing: the forced item above is
// built from its name after the roll, so it skips the weapon list. Instead: each
// spin the box rolls one item with common_item::items_selectfromlist( list, 1 ),
// which only picks from the list: it spawns nothing and counts nothing. This makes
// the same roll 3000 times for three lists and counts the knives:
// - the list the box uses now: level.var_54989577c4e434aa (hashed name)
// - the box's own list: magicbox::get_magicbox_bundle().weaponitemspawnlist
//   (Cursed: the standard one plus the knife; standard mode: none, it uses the next)
// - the standard list: level.weaponmetadata[ "magicbox_settings" ].weaponitemspawnlist
// The knife is about 1 roll in 100 in the Cursed list, so about 30 in 3000.
//
// ESSENCE. Given 1 s after the game's flag "begin_round_logic" (round 1 has
// started): earlier, the game could still set the starting Essence over ours.

// OPEN MAP. How (public copy of the game's scripts, 2026-12-25): the game has a developer
// function for this, zm_utility::open_sesame(). It turns the power on, opens the doors,
// gives money and sets the level flag "open_sesame". We do the same steps one by one, so
// that each has its own switch:
// - Doors: doorbuy::open_all_doorbuys(), as Rogue Run does on Ashes of the Damned. Costs
//   nothing. A door that Survival keeps shut (the edge of its area) stays shut.
// - Pack-a-Punch: the flag "open_sesame". The Pack-a-Punch quest of every map listens for
//   it and then completes its own steps as skipped. Totenreich only does so if its quest has
//   already started (4 s into round 1), so we wait for that on every map. The flag does more
//   than the machine: on Ashes of the Damned it also turns on the three generators and the
//   garage, on Astra Malorum it opens the portal to Mars. So turn it off to test a quest.
// - Power: the map's power switches, on Ashes of the Damned its power quest, and otherwise
//   the flag "power_on". Astra Malorum, Kowakujo and Rex Infernus turn the power on at the
//   end of their Pack-a-Punch quest, so there Pack-a-Punch brings the power with it. It has
//   to come first: on Kowakujo the quest stops listening once the power is on.

// DROPS. For openspec/changes/archive/2026-12-27-cleaner-zombie-drops: is the loot of a killed zombie told apart from
// everything else by a mark we put on it before the game rolls it (see tt_before_zombie_loot)?
// The lines: KILLS = zombies that can give loot. ROLLS PREPARED = marks given, two per kill (loot
// and ammo). DROP = source | type | item = how many; "stopped by our mod" = it did not land. FIRST = the first marked drops, one by one.

// DIVIDING BY 0. The Scarab boss has an attack that takes one vest level of armor:
// int( maxarmorhealth / platecarrierlevel ) (public copy of the game's scripts). Without a
// vest both are 0. If the game stops a script there, the fight would break. Each
// division runs in a thread of its own, so one that stops does not stop the other:
// a line "started" without a line "result" means the script was stopped.

// SMOKE GRENADE. The public copy of the game's data says the Zombies equipment list has
// it: name "equip_smoke", weapon "sat_smoke_grenade_mp", tactical slot, radius 330, 13 s.
// Proved 2026-12-20 in Cursed and standard: it loads and works, and zombies ignore you in it.
// There is a ready Zombies pickup too, "zm_sat_item_smoke" ("zm_t10_item_smoke" is the one of
// Black Ops 6: no entry, so nothing drops). In order, after round 1 starts:
//   2 s   writes the list's entry for it, next to the Stun Grenade's to compare
//   4 s   gives every player two, as the crafting table does. Empty for 5 s: two new ones
//   12 s  medal 1: "Popcorn", one that works, to see how a medal looks in this mode
//   18 s  medal 2: "Smoked Out" as the game has it. Nothing should show: the score event
//         lists of standard and Cursed mark only this one of the equipment medals "omitted"
//   24 s  medal 3: "Smoked Out" again, after copying what the game knows about Popcorn to it
//   30 s  drops the pickup in front of the first player
// It also writes every equipment item that lands on the ground (the game's callback
// "item_spawn_begin"): who dropped it and how, to tell a zombie's drop from a player's.
// The log is saved after every line, so the last line shows where the game stopped if it
// crashes. After that it writes a line each time something about a player changes:
// tactical and count, in the smoke or not (self.smoke_end_time, set by the game's zm.gsc),
// ignored by zombies or not (self.ignoreme), kills from the smoke (self.smoke_kills, the
// game's "Smoked Out" medal comes at 5), enemies within 60 units (the game ignores you
// only when there are none).

#using scripts\common\callbacks;
#using scripts\common\system;
#using scripts\common\utility;
#using scripts\common\weapon;
#using scripts\mp\common\utility\game_utility;
#using scripts\mp\currency;
#using scripts\mp\doorbuy;
#using scripts\mp\electric_power_switch;
#using scripts\mp\equipment;
#using scripts\mp\loot\common_item;
#using scripts\mp\loot\common_item_weapon;
#using scripts\mp\magicbox;
#using scripts\mp\rank;
#using scripts\mp\zm\points;
#using scripts\mp\zm\systems\zm_quest;

#namespace test_tools;

function private autoexec __init__system__()
{
    system::register( #"test_tools", undefined, &init, undefined );
}

function init()
{
    // SWITCHES: 1 = on, 0 = off
    level.tt_test_wonder_weapons = 0;     // every box spin asks for the map's own Wonder Weapon
    level.tt_test_ultra_gun = 1;          // every box spin gives the map's ultra gun from BO6 (needs Carry Forward on)
    level.tt_test_ultra_odds = 0;         // count the hits of the ultra gun's roll in 3000 rolls per round
    level.tt_test_damage = 0;             // write what every gun does to zombies; then a Ray Gun from the box to compare
    level.tt_test_ballistic_knife = 0;    // count Ballistic Knives in 3000 rolls of each box list
    level.tt_give_essence = 1;            // every player gets level.tt_essence when round 1 starts
    level.tt_give_salvage = 1;            // every player gets level.tt_salvage then
    level.tt_open_doors = 1;              // all doors open at the start of round 1
    level.tt_power_on = 1;                // the power on, a few seconds later
    level.tt_open_pack_a_punch = 1;       // the Pack-a-Punch quest done: the machine is there (0 to test a quest)

    level.tt_test_drops = 1;              // count what lands on the ground, by source and type
    level.tt_test_divide_by_zero = 0;     // divide by 0 once, and write what came out
    level.tt_test_smoke_grenade = 0;      // give Smoke Grenades, and write what the game does with them

    // SETTINGS
    level.tt_essence = 900000;    // the game's own maximum is 999999
    level.tt_salvage = 50000;

    // CONSTANTS
    level.tt_rolls_per_list = 3000;
    level.tt_rolls_between_waits = 100;    // a short wait now and then, so the game does not stall
    level.tt_seconds_after_box_is_set = 5;    // our mod puts the standard list in within 1 s
    level.tt_log_store = "test_tools";    // kronos/test_tools/
    level.tt_smoke = "equip_smoke";       // the game's name for the Smoke Grenade
    level.tt_smoke_count = 2;
    level.tt_max_smoke_lines = 300;
    level.tt_rarity_ultra = 5;
    level.tt_ray_gun_item = "zm_t10_item_weapon_pi_raygun";
    level.tt_odds_rounds = [ 1, 10, 15, 16, 20, 35, 36, 40 ];
    level.tt_odds_wait_for_roll = 60;    // seconds: our mod sets its roll once the gun is loaded
    level.tt_first_hits = 6;              // this many hits of each kind are written one by one
    level.tt_longest_pause = 1000;        // milliseconds without a hit that still count as shooting
    level.tt_max_frames_for_hook = 1200;  // about a minute
    level.tt_max_first_drops = 40;
    level.tt_seconds_for_quest_start = 30;
    level.tt_seconds_for_quest_end = 60;
    level.tt_seconds_for_quest_power = 40;    // Rex Infernus lowers its forge first
    level.tt_mode_rogue_run = "zm_rb_echo";
    level.tt_mode_starting_room = "zm_rb_startroom";

    mode = game_utility::getgametype();
    if ( !isstring( mode ) || !issubstr( mode, "zm_" ) )
    {
        return;
    }
    if ( level.tt_test_wonder_weapons )
    {
        level thread tt_set_the_box( mode );
    }
    if ( level.tt_test_ultra_gun )
    {
        level.cvp_ultra_test_every_spin = 1;    // our mod reads it at every spin
    }
    if ( level.tt_test_ultra_odds )
    {
        level thread tt_count_ultra_odds();
    }
    if ( level.tt_test_damage )
    {
        level.tt_guns = [];
        level.tt_hits = [];
        level.tt_damage_changed = 0;
        level callback::add( "on_zombie_ai_damaged", &tt_on_zombie_damaged );
        level thread tt_damage_log();
    }
    if ( level.tt_test_ballistic_knife )
    {
        level.tt_lines = [];
        level thread tt_count_knives( mode );
    }
    if ( level.tt_test_drops )
    {
        level thread tt_count_drops( mode );
    }
    if ( level.tt_test_divide_by_zero )
    {
        level thread tt_divide_by_zero( mode );
    }
    if ( level.tt_test_smoke_grenade )
    {
        level.tt_smoke_lines = [];
        level.tt_smoke_file = "smoke_" + mode;
        level callback::add( #"item_spawn_begin", &tt_on_item_spawn );
        level thread tt_test_smoke( mode );
    }
    if ( ( level.tt_open_doors || level.tt_power_on || level.tt_open_pack_a_punch ) && mode != level.tt_mode_rogue_run && mode != level.tt_mode_starting_room )
    {
        level.tt_map_lines = [];
        level thread tt_open_map( mode );
    }
    if ( level.tt_give_essence || level.tt_give_salvage )
    {
        level callback::add( #"player_spawned", &tt_on_player_spawned );
    }
}

// ---------------------------------------------------------------------
// Wonder Weapons
// ---------------------------------------------------------------------

// The box's entry for this map's own Wonder Weapon, or undefined.
function private tt_map_wonder_weapon_entry()
{
    switch ( level.mapname )
    {
        case "zm_sat_firefly":
            return "zm_sat_item_weapon_ww_firefly";
        case "zm_sat_hornet":
            return "zm_sat_item_weapon_ww_hornet";
        case "zm_sat_locust":
            return "zm_sat_item_weapon_ww_locust";
        case "zm_sat_mantis":
            return "zm_sat_item_weapon_ww_mantis";
        case "zm_sat_ruby":
            return "zm_sat_item_weapon_ww_ruby";
        case "zm_sat_scarab":
            return "zm_sat_item_weapon_ww_scarab";
    }
    return undefined;
}

// Every second, the whole match: the box's rules may be read late.
function private tt_set_the_box( mode )
{
    level endon( #"game_ended" );
    while ( true )
    {
        is_mayhem = isdefined( level.gametypebundle ) && istrue( level.gametypebundle.var_2a42ba6a1a4e260d );
        if ( issubstr( mode, "survival" ) && !is_mayhem )
        {
            tt_every_spin_a_wonder_weapon_roll();
        }
        else
        {
            entry = tt_map_wonder_weapon_entry();
            if ( isdefined( entry ) )
            {
                level.var_a28a6b70b096f4e5 = entry;
            }
        }
        wait 1;
    }
}

// Survival: every spin takes the Wonder Weapon roll.
function private tt_every_spin_a_wonder_weapon_roll()
{
    if ( isdefined( level.s_magicbox_scaling ) && isarray( level.s_magicbox_scaling.var_e706c54ff9d8cadc ) )
    {
        foreach ( chances in level.s_magicbox_scaling.var_e706c54ff9d8cadc )
        {
            chances.supportchance = 0;
            chances.equipmentchance = 0;
            chances.ultrachance = 100;
        }
    }
}

// ---------------------------------------------------------------------
// Ballistic Knife
// ---------------------------------------------------------------------

function private tt_count_knives( mode )
{
    level endon( #"game_ended" );
    while ( !isdefined( level.var_54989577c4e434aa ) )
    {
        wait 1;
    }
    wait level.tt_seconds_after_box_is_set;

    standard_list = undefined;
    if ( isdefined( level.weaponmetadata ) && isdefined( level.weaponmetadata[ "magicbox_settings" ] ) )
    {
        standard_list = level.weaponmetadata[ "magicbox_settings" ].weaponitemspawnlist;
    }
    box_bundle = magicbox::get_magicbox_bundle();
    own_list = undefined;
    if ( isdefined( box_bundle ) )
    {
        own_list = box_bundle.weaponitemspawnlist;
    }

    tt_add_line( "mode=" + mode + " map=" + level.mapname + " rolls per list=" + level.tt_rolls_per_list );
    tt_add_line( "the box's own list: " + tt_list_state( own_list ) + ", the same as standard=" + tt_same( own_list, standard_list ) );
    tt_add_line( "the list the box uses now, the same as standard=" + tt_same( level.var_54989577c4e434aa, standard_list ) );
    tt_save( mode );
    tt_add_line( "knives from the list the box uses now: " + tt_count_in_rolls( level.var_54989577c4e434aa ) );
    tt_save( mode );
    if ( isdefined( own_list ) )
    {
        tt_add_line( "knives from the box's own list: " + tt_count_in_rolls( own_list ) );
        tt_save( mode );
    }
    if ( isdefined( standard_list ) )
    {
        tt_add_line( "knives from the standard list: " + tt_count_in_rolls( standard_list ) );
    }
    tt_add_line( "done" );
    tt_save( mode );
}

// "<knives> (rolls with no item: <n>)"
function private tt_count_in_rolls( list )
{
    if ( !isdefined( list ) )
    {
        return "no list";
    }
    knife_entry = %"itemspawnentry:zm_sat_item_weapon_me_ballisticknife";
    knives = 0;
    empty_rolls = 0;
    for ( roll = 1; roll <= level.tt_rolls_per_list; roll++ )
    {
        rolled = common_item::items_selectfromlist( list, 1 );
        if ( !isarray( rolled ) || rolled.size == 0 || !isdefined( rolled[ 0 ] ) )
        {
            empty_rolls++;
        }
        else if ( rolled[ 0 ] == knife_entry )
        {
            knives++;
        }
        if ( roll % level.tt_rolls_between_waits == 0 )
        {
            wait 0.05;
        }
    }
    return knives + " (rolls with no item: " + empty_rolls + ")";
}

function private tt_list_state( list )
{
    if ( isdefined( list ) )
    {
        return "set";
    }
    return "none (the box uses the standard one)";
}

function private tt_same( list, standard_list )
{
    if ( !isdefined( list ) || !isdefined( standard_list ) )
    {
        return "-";
    }
    return "" + ( list == standard_list );
}

function private tt_add_line( text )
{
    level.tt_lines[ level.tt_lines.size ] = "t" + gettime() + " " + text;
}

// nengine_store_set / nengine_store_save: Kronos's storage functions; they write
// cod25/kronos/<store>/<file>.json (keys l000, l001, ...).
function private tt_save( mode )
{
    nengine_store_set( level.tt_log_store, "count", level.tt_lines.size );
    for ( line_number = 0; line_number < level.tt_lines.size; line_number++ )
    {
        key = "l00" + line_number;
        if ( line_number >= 10 )
        {
            key = "l0" + line_number;
        }
        nengine_store_set( level.tt_log_store, key, level.tt_lines[ line_number ] );
    }
    nengine_store_save( level.tt_log_store, "rolls_" + mode );
}

// ---------------------------------------------------------------------
// Damage
// ---------------------------------------------------------------------

// self = the zombie. hit.idamage is what the game takes off, also when it had less health.
function private tt_on_zombie_damaged( hit )
{
    if ( !isdefined( hit ) || !isplayer( hit.eattacker ) || !isweapon( hit.objweapon ) || isnullweapon( hit.objweapon ) )
    {
        return;
    }
    player = hit.eattacker;
    weapon = hit.objweapon;
    rarity = tt_text( player item_weapon::function_fb81bd2fe070faa6( weapon ) );
    pap_level = "none";
    if ( utility::issharedfuncdefined( #"pack_a_punch", #"get_pap_level" ) )
    {
        pap_level = tt_text( player utility::callsharedfunc( #"pack_a_punch", #"get_pap_level", weapon ) );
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

    kind = gun + " " + tt_text( hit.smeansofdeath ) + " on " + tt_text( self.aicategory ) + " critical=" + istrue( hit.biscritical )
        + " armor=" + ( istrue( hit.var_4f9d5587bf9a2b1e ) || istrue( hit.bshielded ) );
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

// The game's own numbers on a gun: times what for legendary and ultra, and for each
// Pack-a-Punch level (all hashed names; "undefined" = the general table counts).
function private tt_own_numbers( weapon )
{
    return " own legendary=" + tt_text( weapon.var_192285613ae5c1d3.var_624115c7e1aa4478 )
        + " own ultra=" + tt_text( weapon.var_192285613ae5c1d3.var_7d9779d9e7b4db6b )
        + " own pap=" + tt_text( weapon.var_9bcd339f8886ba09.var_4a86dfc10defb0eb ) + "/" + tt_text( weapon.var_9bcd339f8886ba09.var_7de2bfbb7e8a0508 )
        + "/" + tt_text( weapon.var_9bcd339f8886ba09.var_89325e970f236b5 ) + " clip=" + weaponclipsize( weapon );
}

function private tt_damage_log()
{
    level endon( #"game_ended" );
    level utility::flag_wait( "begin_round_logic" );
    wait 2;
    // The box asks our function for a list at every spin, as it asks the GobbleGums.
    magicbox::function_1b154b89e87377fa( &tt_on_spin );
    level.tt_health = "HEALTH of a normal zombie:";
    if ( utility::issharedfuncdefined( #"zombie", #"health_scaling_get_subclass_health" ) )
    {
        for ( round = 10; round <= 60; round += 10 )
        {
            level.tt_round_health = utility::callsharedfunc( #"zombie", #"health_scaling_get_subclass_health", "zombie_base", round );
            level.tt_health += " round " + round + "=" + tt_text( level.tt_round_health );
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
        wait 2;
    }
}

// On the maps with ultra guns of their own: their list, so that every spin gives one.
// Not on the first three maps, which have no such list.
function private tt_on_spin( player, forced_rarity, is_respin )
{
    if ( !isplayer( player ) || !isdefined( level.var_85de712d04e11e60 ) || player tt_holds_an_ultra_gun() )
    {
        return undefined;
    }
    return level.var_85de712d04e11e60;
}

function private tt_holds_an_ultra_gun()
{
    foreach ( weapon in self getweaponslistall() )
    {
        if ( isweapon( weapon ) && self item_weapon::function_fb81bd2fe070faa6( weapon ) === level.tt_rarity_ultra )
        {
            return 1;
        }
    }
    return 0;
}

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
    level.var_a28a6b70b096f4e5 = undefined;
    if ( !has_ray_gun && level.players[ 0 ] tt_holds_an_ultra_gun() )
    {
        level.var_a28a6b70b096f4e5 = level.tt_ray_gun_item;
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
            per_second = int( row.total * 1000 / row.time );
        }
        lines[ lines.size ] = "GUN " + row.text + " per second=" + per_second + " (" + row.time + " ms of shooting)";
    }
    foreach ( row in level.tt_hits )
    {
        lines[ lines.size ] = "HIT " + row.text + " hits=" + row.count + " average=" + int( row.total / row.count ) + " least=" + int( row.least )
            + " most=" + int( row.most ) + " first=" + row.first;
    }
    tt_save_lines( lines, "damage_" + level.mapname );
}

// Writes kronos/test_tools/<file_name>.json, keys l000, l001, ...
function private tt_save_lines( lines, file_name )
{
    nengine_store_set( level.tt_log_store, "count", lines.size );
    for ( line_number = 0; line_number < lines.size; line_number++ )
    {
        key = "l" + line_number;
        if ( line_number < 10 )
        {
            key = "l00" + line_number;
        }
        else if ( line_number < 100 )
        {
            key = "l0" + line_number;
        }
        nengine_store_set( level.tt_log_store, key, lines[ line_number ] );
    }
    nengine_store_save( level.tt_log_store, file_name );
}

// ---------------------------------------------------------------------
// Ultra gun odds
// ---------------------------------------------------------------------

// Uses our mod's own roll (level.cvp_ultra_roll_function), so it counts what the box gets.
function private tt_count_ultra_odds()
{
    level endon( #"game_ended" );
    lines = [];
    waited = 0;
    while ( !isfunction( level.cvp_ultra_roll_function ) && waited < level.tt_odds_wait_for_roll )
    {
        wait 1;
        waited++;
    }
    if ( !isfunction( level.cvp_ultra_roll_function ) )
    {
        lines[ 0 ] = "ODDS no roll: no ultra gun on this map, Carry Forward off, or Cursed Vanilla Plus off";
        tt_save_lines( lines, "odds_" + level.mapname );
        return;
    }
    foreach ( round in level.tt_odds_rounds )
    {
        hits = 0;
        for ( roll = 1; roll <= level.tt_rolls_per_list; roll++ )
        {
            if ( [[ level.cvp_ultra_roll_function ]]( round ) )
            {
                hits++;
            }
            if ( roll % level.tt_rolls_between_waits == 0 )
            {
                waitframe();
            }
        }
        lines[ lines.size ] = "ODDS round " + round + ": " + hits + " hits in " + level.tt_rolls_per_list + " rolls";
        tt_save_lines( lines, "odds_" + level.mapname );
    }
    lines[ lines.size ] = "ODDS expected: about 30 up to round 15, 60 for rounds 16 to 35, 90 from round 36";
    tt_save_lines( lines, "odds_" + level.mapname );
}

// ---------------------------------------------------------------------
// Dividing by 0
// ---------------------------------------------------------------------

// The numbers live in level fields, so the compiler cannot work them out beforehand.
function private tt_divide_by_zero( mode )
{
    level endon( #"game_ended" );
    level utility::flag_wait( "begin_round_logic" );
    wait 120;
    level.tt_vest_level = 0;
    level.tt_no_points = 0;
    level.tt_some_points = 375;
    level.tt_divide_file = "divide_" + mode;
    level thread tt_divide_no_points();
    level thread tt_divide_some_points();
}

function private tt_divide_no_points()
{
    tt_write_division( "0 / 0", "started" );
    level.tt_result_no_points = int( level.tt_no_points / level.tt_vest_level );
    tt_write_division( "0 / 0", "result " + ( level.tt_result_no_points ?? "undefined" ) );
}

function private tt_divide_some_points()
{
    wait 1;
    tt_write_division( "375 / 0", "started" );
    level.tt_result_some_points = int( level.tt_some_points / level.tt_vest_level );
    tt_write_division( "375 / 0", "result " + ( level.tt_result_some_points ?? "undefined" ) );
}

function private tt_write_division( division, text )
{
    nengine_store_set( level.tt_log_store, division, text );
    nengine_store_save( level.tt_log_store, level.tt_divide_file );
}

// ---------------------------------------------------------------------
// Smoke Grenade
// ---------------------------------------------------------------------

function private tt_test_smoke( mode )
{
    level endon( #"game_ended" );
    level utility::flag_wait( "begin_round_logic" );
    wait 2;
    tt_smoke_line( "mode=" + mode + " map=" + level.mapname + " entries in the equipment list=" + level.equipment.table.size );
    tt_smoke_line( "Smoke Grenade: " + tt_equipment_entry( level.tt_smoke ) );
    tt_smoke_line( "Stun Grenade: " + tt_equipment_entry( "equip_concussion" ) );
    if ( !isdefined( level.equipment.table[ level.tt_smoke ] ) )
    {
        tt_smoke_line( "not in the list: nothing to give, test stops" );
        return;
    }
    wait 2;
    foreach ( player in level.players )
    {
        player thread tt_smoke_player();
    }
    wait 8;
    tt_test_smoke_medal();
    wait 6;
    tt_drop_smoke_pickup( level.players[ 0 ] );
}

// The list's entry in words. objweapon is the weapon the game made from the name.
function private tt_equipment_entry( equipment_name )
{
    entry = level.equipment.table[ equipment_name ];
    if ( !isdefined( entry ) )
    {
        return "NOT in the list";
    }
    return "id=" + tt_text( entry.id ) + " slot=" + tt_text( entry.defaultslot ) + " weapon=" + tt_weapon_text( entry.objweapon ) + " radius=" + tt_text( entry.bundle.smokeradius ) + " seconds=" + tt_text( entry.bundle.smokeduration );
}

// self = player. Gives the grenades, then follows this player to the end of the match.
function private tt_smoke_player()
{
    self endon( #"disconnect" );
    level endon( #"game_ended" );
    self tt_give_smoke();
    self.tt_last_state = "";
    empty_since = undefined;
    while ( true )
    {
        state = self tt_smoke_state();
        if ( state != self.tt_last_state )
        {
            self.tt_last_state = state;
            tt_smoke_line( self.name + ": " + state );
        }
        if ( !self tt_out_of_smoke_grenades() )
        {
            empty_since = undefined;
        }
        else if ( !isdefined( empty_since ) )
        {
            empty_since = gettime();
        }
        else if ( gettime() - empty_since > 5000 )
        {
            empty_since = undefined;
            self tt_give_smoke();
        }
        wait 0.1;
    }
}

// True with no tactical, or with Smoke Grenades used up. Another tactical stays.
function private tt_out_of_smoke_grenades()
{
    if ( !isalive( self ) )
    {
        return 0;
    }
    tactical = self equipment_mp::getcurrentequipment( "secondary" );
    if ( !isdefined( tactical ) )
    {
        return 1;
    }
    return tactical == level.tt_smoke && ( self equipment_mp::getequipmentslotammo( "secondary" ) ?? 0 ) == 0;
}

// "secondary" is the game's name for the tactical slot.
function private tt_give_smoke()
{
    tt_smoke_line( self.name + ": giving " + level.tt_smoke_count + ", had " + tt_text( self equipment_mp::getcurrentequipment( "secondary" ) ) );
    self equipment_mp::giveequipment( level.tt_smoke, "secondary" );
    self equipment_mp::setequipmentslotammo( "secondary", level.tt_smoke_count );
    tt_smoke_line( self.name + ": given, most you can carry=" + tt_text( self equipment_mp::getequipmentmaxammo( level.tt_smoke ) ) );
}

function private tt_smoke_state()
{
    in_smoke = isdefined( self.smoke_end_time );
    enemies_close = 0;
    if ( in_smoke )
    {
        foreach ( ai in getaiarrayinradius( self.origin, 60 ) )
        {
            if ( isdefined( ai.team ) && ai.team != self.team )
            {
                enemies_close++;
            }
        }
    }
    return "tactical=" + tt_text( self equipment_mp::getcurrentequipment( "secondary" ) ) + " count=" + tt_text( self equipment_mp::getequipmentslotammo( "secondary" ) ) + " in_smoke=" + in_smoke + " ignored=" + tt_text( self.ignoreme ) + " smoke_kills=" + tt_text( self.smoke_kills ) + " enemies_close=" + enemies_close;
}

// 100 units in front of the player. function_57b88e025e5fb03e (hashed name) is the game's
// "drop this item": item, how many, where.
function private tt_drop_smoke_pickup( player )
{
    if ( !isdefined( player ) )
    {
        return;
    }
    place = player.origin + anglestoforward( player.angles ) * 100;
    tt_smoke_line( "dropping the pickup" );
    level.tt_smoke_pickup = common_item::function_57b88e025e5fb03e( %"itemspawnentry:zm_sat_item_smoke", 1, common_item::items_initspawnoptions_spawnfromposition( place, player.angles ) );
    tt_smoke_line( "pickup dropped=" + isdefined( level.tt_smoke_pickup ) );
}

// Shows three medals, 6 s apart (see SMOKE GRENADE at the top).
function private tt_test_smoke_medal()
{
    tt_show_medal( "medal 1, Popcorn", #"medal_popcorn" );
    wait 6;
    tt_show_medal( "medal 2, Smoked Out as it is", #"medal_smokedout" );
    wait 6;
    tt_repair_smoke_medal();
    tt_show_medal( "medal 3, Smoked Out repaired", #"medal_smokedout" );
}

function private tt_show_medal( title, medal )
{
    tt_smoke_line( title + ": " + tt_medal_text( medal ) );
    foreach ( player in level.players )
    {
        player points::zm_do_score_event( medal );
    }
}

// What the game knows about a medal. Hashed level lists, one value per score event:
// var_bbf4f9dff7b0244e = is a medal ("isaward"), var_34bd1761d511a113 = show its text,
// var_c03337b0d81a9e27 = blocked.
function private tt_medal_text( medal )
{
    return "is_medal=" + tt_text( level.var_bbf4f9dff7b0244e[ medal ] ) + " show_text=" + tt_text( level.var_34bd1761d511a113[ medal ] ) + " blocked=" + tt_text( level.var_c03337b0d81a9e27[ medal ] ) + " points=" + tt_text( level.scoreinfo_value[ medal ] ) + " xp=" + tt_text( level.scoreinfo_xp[ medal ] ) + " group=" + isdefined( level.scoreinfo_group[ medal ] );
}

// Gives "Smoked Out" the same values as "Popcorn", with the game's own function.
// #"hash_582866801a05178b" is its name for "show its text".
function private tt_repair_smoke_medal()
{
    if ( isdefined( level.var_c03337b0d81a9e27[ #"medal_smokedout" ] ) )
    {
        level.var_c03337b0d81a9e27[ #"medal_smokedout" ] = undefined;
    }
    rank::registerscoreinfo( #"medal_smokedout", #"isaward", level.var_bbf4f9dff7b0244e[ #"medal_popcorn" ] ?? 1 );
    if ( isdefined( level.var_34bd1761d511a113[ #"medal_popcorn" ] ) )
    {
        rank::registerscoreinfo( #"medal_smokedout", #"hash_582866801a05178b", level.var_34bd1761d511a113[ #"medal_popcorn" ] );
    }
    if ( isdefined( level.scoreinfo_value[ #"medal_popcorn" ] ) )
    {
        rank::registerscoreinfo( #"medal_smokedout", #"value", level.scoreinfo_value[ #"medal_popcorn" ] );
    }
    if ( isdefined( level.scoreinfo_xp[ #"medal_popcorn" ] ) )
    {
        rank::registerscoreinfo( #"medal_smokedout", #"xp", level.scoreinfo_xp[ #"medal_popcorn" ] );
    }
    if ( isdefined( level.scoreinfo_group[ #"medal_popcorn" ] ) )
    {
        rank::registerscoreinfo( #"medal_smokedout", #"group", level.scoreinfo_group[ #"medal_popcorn" ] );
    }
}

// Runs before an item lands on the ground. self = what dropped it. Only equipment is written.
// by_table: the mark the crafting table puts on the item it makes you drop
// (var_90cdc5dbcd319e5d, hashed name).
function private tt_on_item_spawn( params )
{
    item = params.itembundle;
    if ( isxhashasset( item ) )
    {
        item = getscriptbundle( item );
    }
    if ( !isdefined( item ) || !isdefined( item.ref ) || !issubstr( "" + item.ref, "equip_" ) )
    {
        return;
    }
    options = params.spawnoptions;
    tt_smoke_line( "on the ground: " + item.ref + " count=" + tt_text( params.count ) + " self_is_player=" + isplayer( self ) + " from_entity=" + isdefined( options.spawningentity ) + " from_player=" + ( isdefined( options.spawningentity ) && isplayer( options.spawningentity ) ) + " by_table=" + tt_text( options.var_90cdc5dbcd319e5d ) );
}

function private tt_weapon_text( weapon )
{
    if ( !isweapon( weapon ) )
    {
        return "none";
    }
    return weapon.basename;
}

function private tt_text( value )
{
    if ( !isdefined( value ) )
    {
        return "undefined";
    }
    return "" + value;
}

// Adds a line and saves at once.
function private tt_smoke_line( text )
{
    line_number = level.tt_smoke_lines.size;
    if ( line_number >= level.tt_max_smoke_lines )
    {
        return;
    }
    level.tt_smoke_lines[ line_number ] = "t" + gettime() + " " + text;
    key = "l" + line_number;
    if ( line_number < 10 )
    {
        key = "l00" + line_number;
    }
    else if ( line_number < 100 )
    {
        key = "l0" + line_number;
    }
    nengine_store_set( level.tt_log_store, "count", level.tt_smoke_lines.size );
    nengine_store_set( level.tt_log_store, key, level.tt_smoke_lines[ line_number ] );
    nengine_store_save( level.tt_log_store, level.tt_smoke_file );
}

// ---------------------------------------------------------------------
// Open map: doors, power, Pack-a-Punch
// ---------------------------------------------------------------------

function private tt_open_map( mode )
{
    level endon( #"game_ended" );
    level utility::flag_wait( "begin_round_logic" );
    wait 1;
    tt_map_line( "mode=" + mode + " map=" + level.mapname + " switches: doors=" + level.tt_open_doors + " power=" + level.tt_power_on + " pack_a_punch=" + level.tt_open_pack_a_punch );
    tt_map_state( "before" );

    if ( level.tt_open_doors )
    {
        tt_open_the_doors();
        wait 2;    // some doors open after a short wait
        tt_map_state( "doors opened" );
    }
    quest_skipped = 0;
    if ( level.tt_open_pack_a_punch )
    {
        quest_skipped = tt_skip_pack_a_punch_quest();
        tt_map_state( "Pack-a-Punch done" );
    }
    if ( level.tt_power_on )
    {
        tt_turn_the_power_on( quest_skipped );
        wait 2;
        tt_map_state( "power done" );
    }
    tt_doors_still_closed();
    tt_map_line( "done" );
}

// level.var_1f0b531f139f7db0 (hashed name): doors that need power open without it.
// open_all_doorbuys() sets it and then clears it, but Ashes of the Damned keeps it on.
function private tt_open_the_doors()
{
    if ( !isdefined( level.a_s_doorbuys ) )
    {
        tt_map_line( "no doors in this mode" );
        return;
    }
    value_of_the_map = level.var_1f0b531f139f7db0;
    doorbuy::open_all_doorbuys();
    level.var_1f0b531f139f7db0 = value_of_the_map;
}

// Returns 1 if the quest was skipped. See OPEN MAP at the top.
function private tt_skip_pack_a_punch_quest()
{
    quest = tt_pack_a_punch_quest();
    for ( second = 0; second < level.tt_seconds_for_quest_start && isdefined( quest ) && !istrue( quest.started ) && !istrue( quest.completed ); second++ )
    {
        wait 1;
    }
    if ( !isdefined( quest ) || ( !istrue( quest.started ) && !istrue( quest.completed ) ) )
    {
        tt_map_line( "no Pack-a-Punch quest here, left alone" );
        return 0;
    }
    if ( istrue( quest.completed ) )
    {
        tt_map_line( "Pack-a-Punch quest already done" );
        return 0;
    }
    wait 2;    // the quest's first step sets itself up
    level utility::flag_set( "open_sesame" );
    for ( second = 0; second < level.tt_seconds_for_quest_end && !istrue( quest.completed ); second++ )
    {
        wait 1;
    }
    tt_map_line( "Pack-a-Punch quest skipped, completed=" + istrue( quest.completed ) + " after " + second + " s" );
    return 1;
}

// The map's Pack-a-Punch quest, or undefined.
function private tt_pack_a_punch_quest()
{
    if ( !isdefined( level.zm_quests ) )
    {
        return undefined;
    }
    switch ( level.mapname )
    {
        case "zm_sat_firefly":    // Ashes of the Damned
            return level.zm_quests[ #"firefly_pap_quest" ];
        case "zm_sat_ruby":       // Astra Malorum
            return level.zm_quests[ #"ruby_pap" ];
        case "zm_sat_mantis":     // Paradox Junction
            return level.zm_quests[ #"mantis_pap_quest" ];
        case "zm_sat_locust":     // Totenreich
            return level.zm_quests[ #"locust_quest_pap" ];
        case "zm_sat_hornet":     // Kowakujo
            return level.zm_quests[ #"hornet_pap_quest" ];
        case "zm_sat_scarab":     // Rex Infernus
            return level.zm_quests[ #"scarab_pap_quest" ];
    }
    return undefined;
}

// quest_skipped: the Pack-a-Punch quest may still be turning the power on itself.
function private tt_turn_the_power_on( quest_skipped )
{
    for ( second = 0; second < level.tt_seconds_for_quest_power && quest_skipped && !utility::flag( "power_on" ); second++ )
    {
        wait 1;
    }
    // Ashes of the Damned: level.var_759d027eca7a10d1 (hashed name) is its power quest.
    // Skipped, it turns on all three generators. The same as our mod does in Rogue Run.
    if ( isdefined( level.var_759d027eca7a10d1 ) && isdefined( level.var_759d027eca7a10d1.steps ) )
    {
        for ( second = 0; second < level.tt_seconds_for_quest_start && !istrue( level.var_759d027eca7a10d1.started ); second++ )
        {
            wait 1;
        }
        foreach ( step in level.var_759d027eca7a10d1.steps )
        {
            if ( !istrue( step.completed ) )
            {
                zm_quest::function_e65609834444650c( step );    // complete it as skipped
            }
        }
    }
    // Flips every power switch of the map that is still off (hashed name; 1 = on).
    electric_power_switch::function_2d462dbfcc76b0db( 1 );
    wait 1;
    if ( !utility::flag( "power_on" ) )
    {
        tt_map_line( "no switch turned the power on, setting the flag power_on" );
        level utility::flag_set( "power_on" );
        level thread doorbuy::function_f036c23977df35fc( 1 );    // tells the power doors
    }
}

// One line: doors open of all, the power flags, the Pack-a-Punch quest and machines.
// level.var_db52bcfd04d45a7a (hashed name): the map's Pack-a-Punch machines.
function private tt_map_state( title )
{
    doors = 0;
    doors_open = 0;
    if ( isdefined( level.a_s_doorbuys ) )
    {
        foreach ( door in level.a_s_doorbuys )
        {
            doors++;
            if ( tt_door_is_open( door ) )
            {
                doors_open++;
            }
        }
    }
    machines = 0;
    if ( isdefined( level.var_db52bcfd04d45a7a ) )
    {
        machines = level.var_db52bcfd04d45a7a.size;
    }
    quest_text = "none";
    quest = tt_pack_a_punch_quest();
    if ( isdefined( quest ) )
    {
        quest_text = "started=" + istrue( quest.started ) + " completed=" + istrue( quest.completed );
    }
    tt_map_line( "STATE " + title + ": doors open=" + doors_open + " of " + doors
        + "; power_on=" + utility::flag( "power_on" ) + " power_on1=" + utility::flag( "power_on1" ) + " power_on2=" + utility::flag( "power_on2" ) + " power_on3=" + utility::flag( "power_on3" )
        + "; Pack-a-Punch quest " + quest_text + ", machines=" + machines );
}

// door.interact: what you hold the button on. The game deletes it or marks it once bought.
function private tt_door_is_open( door )
{
    return !isdefined( door.interact ) || istrue( door.interact.b_doorbuy_opened );
}

// kept_shut (var_df00f5fbf4a6d195, hashed name): the mark Survival puts on the edge of its area.
function private tt_doors_still_closed()
{
    if ( !isdefined( level.a_s_doorbuys ) )
    {
        return;
    }
    foreach ( door in level.a_s_doorbuys )
    {
        if ( !tt_door_is_open( door ) )
        {
            tt_map_line( "STILL CLOSED " + tt_text( door.script_flag_set ) + " kept_shut=" + istrue( door.interact.var_df00f5fbf4a6d195 ) + " kind=" + tt_text( door.script_noteworthy ) + " at " + door.origin );
        }
    }
}

// Adds a line and saves at once, so the last line shows where it stopped.
function private tt_map_line( text )
{
    level.tt_map_lines[ level.tt_map_lines.size ] = "t" + gettime() + " " + text;
    tt_save_lines( level.tt_map_lines, "open_map_" + level.mapname );
}

// ---------------------------------------------------------------------
// Drops
// ---------------------------------------------------------------------

// The game calls level.var_597f31ee570896c0 (hashed name; "who sees this loot") just before it rolls
// the loot of a killed zombie, and once more for its ammo. We put ours in between.
function private tt_count_drops( mode )
{
    level endon( #"game_ended" );
    level.tt_kills = [];
    level.tt_prepared = [];
    level.tt_drops = [];
    level.tt_first_drops = [];
    level.tt_dead_zombies = [];    // notes of the last kills: where and what
    level.tt_next_dead_zombie = 0;
    level.tt_drops_changed = 1;
    waitframe();    // our mod adds its callback in the first frame: this one then sees what it made of a drop
    level callback::add( #"on_ai_killed", &tt_on_kill );
    level callback::add( #"item_spawn_begin", &tt_on_drop );

    level.tt_drops_hook = "never found: no drop gets a mark";
    for ( frame = 0; frame < level.tt_max_frames_for_hook && !isdefined( level.var_597f31ee570896c0 ); frame++ )
    {
        waitframe();
    }
    if ( isdefined( level.var_597f31ee570896c0 ) )
    {
        level.tt_game_before_zombie_loot = level.var_597f31ee570896c0;
        level.var_597f31ee570896c0 = &tt_before_zombie_loot;
        level.tt_drops_hook = "in place";
    }
    while ( true )
    {
        if ( level.tt_drops_changed )
        {
            level.tt_drops_changed = 0;
            tt_save_drops( mode );
        }
        wait 3;
    }
}

// self = the killed zombie. Marks the loot that is about to be rolled; the game passes the
// same spawnoptions on to tt_on_drop.
function private tt_before_zombie_loot( spawnoptions, players, origin )
{
    result = self [[ level.tt_game_before_zombie_loot ]]( spawnoptions, players, origin );
    // The game has cleared the zombie's category by now, so take the note made at the kill. It is
    // found by the place where the zombie died, which the game wrote down before the wait.
    kind = tt_zombie_kind( self ) + " (not noted)";
    foreach ( note in level.tt_dead_zombies )
    {
        if ( isdefined( spawnoptions.baseorigin ) && note.origin == spawnoptions.baseorigin )
        {
            kind = note.kind;
        }
    }
    spawnoptions.tt_zombie_loot = kind;
    level.tt_prepared[ kind ] = ( isdefined( level.tt_prepared[ kind ] ) ? level.tt_prepared[ kind ] : 0 ) + 1;
    level.tt_drops_changed = 1;
    return result;
}

// "normal", "normal armored", "special", ... var_50c96a5c56dab386 (hashed name) is the drop list a
// boss fight or a quest gives a zombie.
function private tt_zombie_kind( zombie )
{
    if ( !isdefined( zombie ) )
    {
        return "gone";
    }
    kind = tt_text( zombie.aicategory );
    if ( isstring( zombie.subclass ) && issubstr( zombie.subclass, "zombie_base_armored" ) )
    {
        kind += " armored";
    }
    if ( isdefined( zombie.var_50c96a5c56dab386 ) )
    {
        kind += " (own drop list)";
    }
    if ( isdefined( level.active_relic_challenge ) )
    {
        kind += " (relic challenge)";
    }
    return kind;
}

// self = the zombie. Counts only kills that can give loot, by the game's own rules
// (var_a13bed1ac47e1b2c, hashed name: this zombie leaves nothing).
function private tt_on_kill( params )
{
    note = spawnstruct();
    note.origin = self.origin;
    note.kind = tt_zombie_kind( self );
    level.tt_dead_zombies[ level.tt_next_dead_zombie ] = note;
    level.tt_next_dead_zombie = ( level.tt_next_dead_zombie + 1 ) % 80;
    if ( istrue( self.var_a13bed1ac47e1b2c ) || istrue( self.b_in_spawn_closet ) || !isdefined( params ) || !isweapon( params.sweapon ) || weapon::iskillstreakweapon( params.sweapon ) )
    {
        return;
    }
    kind = tt_zombie_kind( self );
    if ( params.sweapon issilenced() )    // what the game asks before its roll for extra salvage
    {
        kind += ", silenced gun";
    }
    if ( tt_has_suppressor( params.sweapon ) )
    {
        kind += ", suppressor by name";
    }
    level.tt_kills[ kind ] = ( isdefined( level.tt_kills[ kind ] ) ? level.tt_kills[ kind ] : 0 ) + 1;
    level.tt_drops_changed = 1;
}

// Black Ops 7 has three: "..._suppressor_...", "..._mono_suppressor_..." (Monolithic Suppressor) and
// "..._muzzle_hybrid_..." (Redwell Shade-X Suppressor). All say "Chance to drop extra salvage".
function private tt_has_suppressor( weapon )
{
    if ( !isarray( weapon.attachments ) )
    {
        return 0;
    }
    foreach ( attachment in weapon.attachments )
    {
        if ( isstring( attachment ) && ( issubstr( attachment, "suppressor" ) || issubstr( attachment, "muzzle_hybrid" ) ) )
        {
            return 1;
        }
    }
    return 0;
}

// Runs just before any item lands on the ground. self = what drops it. Changes nothing.
function private tt_on_drop( params )
{
    if ( !isdefined( params ) || !isdefined( params.itembundle ) )
    {
        return;
    }
    item = isxhashasset( params.itembundle ) ? getscriptbundle( params.itembundle ) : params.itembundle;
    if ( !isdefined( item ) )
    {
        return;
    }
    // The item's type in the game's data: "lethal", "tactical", "killstreak", "armor", "currency", ...
    type = common_item::function_16e8c106491eeaca( item );
    marked = isdefined( params.spawnoptions ) && isdefined( params.spawnoptions.tt_zombie_loot );
    text = tt_drop_source( self, params, marked ) + " | " + tt_text( type ) + " | " + tt_text( item.ref );
    if ( istrue( level.cvp_stop_this_drop ) )
    {
        text += " (stopped by our mod)";
    }
    level.tt_drops[ text ] = ( isdefined( level.tt_drops[ text ] ) ? level.tt_drops[ text ] : 0 ) + 1;
    if ( marked && level.tt_first_drops.size < level.tt_max_first_drops )
    {
        level.tt_first_drops[ level.tt_first_drops.size ] = "t" + gettime() + " " + text + " type is text=" + isstring( type ) + " count=" + tt_text( params.count ) + " by name=" + isxhashasset( params.itembundle );
    }
    level.tt_drops_changed = 1;
}

function private tt_drop_source( dropper, params, marked )
{
    if ( marked )
    {
        return "ZOMBIE LOOT " + params.spawnoptions.tt_zombie_loot;
    }
    with_count = isdefined( params.count ) ? ", with a count" : "";
    if ( !isdefined( dropper ) )
    {
        return "no mark, dropper gone" + with_count;
    }
    if ( isplayer( dropper ) )
    {
        return "no mark, player" + with_count;    // without a count: Vulture Aid; with one: Picky Eater, the player's own drops
    }
    if ( isdefined( dropper.subclass ) )    // still there on a dead zombie
    {
        // Our mod notes the moment before the second rolls of the GobbleGum Dead Drop; the suppressor's roll comes before that.
        if ( isdefined( level.cvp_second_rolls_time ) && level.cvp_second_rolls_time == gettime() )
        {
            return "no mark, zombie, second roll (Dead Drop)" + with_count;
        }
        return "no mark, zombie" + with_count;    // the suppressor's extra salvage; with a count: quests such as Oscar's
    }
    return "no mark, other" + with_count;         // crystals, rewards, quests
}

function private tt_save_drops( mode )
{
    lines = [];
    lines[ 0 ] = "mode=" + mode + " map=" + level.mapname + " time=" + gettime() + " hook " + level.tt_drops_hook;
    foreach ( kind, number in level.tt_kills )
    {
        lines[ lines.size ] = "KILLS " + kind + " = " + number;
    }
    foreach ( kind, number in level.tt_prepared )
    {
        lines[ lines.size ] = "ROLLS PREPARED (loot and ammo) " + kind + " = " + number;
    }
    foreach ( text, number in level.tt_drops )
    {
        lines[ lines.size ] = "DROP " + text + " = " + number;
    }
    foreach ( text in level.tt_first_drops )
    {
        lines[ lines.size ] = "FIRST " + text;
    }
    tt_save_lines( lines, "drops_" + mode );
}

// ---------------------------------------------------------------------
// Essence and salvage
// ---------------------------------------------------------------------

// self = player. Runs at every spawn; gives once per player.
function private tt_on_player_spawned( params )
{
    if ( !isplayer( self ) || istrue( self.tt_got_essence ) )
    {
        return;
    }
    self.tt_got_essence = 1;
    self thread tt_give_essence();
}

function private tt_give_essence()
{
    self endon( #"disconnect" );
    level endon( #"game_ended" );
    level utility::flag_wait( "begin_round_logic" );
    wait 1;
    if ( level.tt_give_essence )
    {
        self currency::add_currency_amount( #"essence", level.tt_essence, #"test_tools" );
    }
    if ( level.tt_give_salvage )
    {
        self currency::add_currency_amount( #"salvage", level.tt_salvage, #"test_tools" );
    }
}
