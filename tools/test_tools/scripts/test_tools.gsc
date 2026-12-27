// Test Tools: helps us test Cursed Vanilla Plus. Not part of the mod. Works in every Zombies mode.
// Deploy with: .\deploy.ps1 -TestTools
//
// THIS FILE holds the switches, and starts the tests that are on. Each test has a script of its own,
// which explains what it does and how:
//
//   test_tools_wonder_weapons.gsc        Mystery Box: every spin gives the map's Wonder Weapon
//   test_tools_count_box_rolls.gsc       Mystery Box: counts thousands of rolls without spinning it
//   test_tools_damage.gsc                what every gun does to zombies
//   test_tools_drops.gsc                 counts what lands on the ground
//   test_tools_open_map.gsc              all doors, the power, the Pack-a-Punch machine
//   test_tools_essence_and_salvage.gsc   a lot of both
//   test_tools_smoke_grenade.gsc         gives Smoke Grenades, and writes what they do
//   test_tools_divide_by_zero.gsc        what the game makes of a division by 0
//   test_tools_log.gsc                   writes the results to kronos/test_tools/<name>.json
//
// The tests don't get in each other's way, but turn on only what you are testing. Not together:
//   - tt_test_ultra_gun and tt_test_wonder_weapons: the Wonder Weapon wins every spin.
//   - tt_test_damage and tt_test_wonder_weapons: then the box gives no Ray Gun to compare with.
//   - tt_test_smoke_grenade and any other test that writes a file: lines of one end up in the file of the other.
//
// Names: everything these tools add starts with tt_ (test tools). A name in capitals, GAME_..., is our label
// for a name of the game: src/core/scripts/game_names.gsc explains each one.

#using scripts\common\system;
#using scripts\mp\common\utility\game_utility;
#using custom_scripts\test_tools_count_box_rolls;
#using custom_scripts\test_tools_damage;
#using custom_scripts\test_tools_divide_by_zero;
#using custom_scripts\test_tools_drops;
#using custom_scripts\test_tools_essence_and_salvage;
#using custom_scripts\test_tools_log;
#using custom_scripts\test_tools_open_map;
#using custom_scripts\test_tools_smoke_grenade;
#using custom_scripts\test_tools_wonder_weapons;

#namespace test_tools;

function private autoexec __init__system__()
{
    system::register( #"test_tools", undefined, &init, undefined );
}

// SWITCHES: 1 = on, 0 = off
function private tt_set_switches()
{
    // Mystery Box
    level.tt_test_wonder_weapons = 0;     // every spin asks for the map's own Wonder Weapon
    level.tt_test_ultra_gun = 1;          // every spin gives the map's ultra gun from BO6, until you hold it (needs Carry Forward on)
    level.tt_test_ultra_odds = 0;         // count how often 3000 rolls per round give the ultra gun
    level.tt_test_ballistic_knife = 0;    // count the Ballistic Knives in 3000 rolls of each box list

    // Playing without preparing
    level.tt_give_essence = 1;            // every player gets level.tt_essence when round 1 starts
    level.tt_give_salvage = 1;            // every player gets level.tt_salvage then
    level.tt_open_doors = 1;              // all doors open at the start of round 1
    level.tt_power_on = 1;                // the power on, a few seconds later
    level.tt_open_pack_a_punch = 1;       // the Pack-a-Punch quest done: the machine is there (0 to test a quest)

    // Measuring
    level.tt_test_damage = 0;             // write what every gun does to zombies; then a Ray Gun from the box to compare
    level.tt_test_drops = 1;              // count what lands on the ground, by source and type
    level.tt_test_smoke_grenade = 0;      // give Smoke Grenades, and write what the game does with them
    level.tt_test_divide_by_zero = 0;     // divide by 0 once, and write what came out
}

function init()
{
    tt_set_switches();
    mode = game_utility::getgametype();
    if ( !isstring( mode ) || !issubstr( mode, "zm_" ) )
    {
        return;
    }
    tt_log::start();
    if ( level.tt_test_wonder_weapons )
    {
        tt_wonder_weapons::start( mode );
    }
    if ( level.tt_test_ultra_gun )
    {
        level.cvp_ultra_test_every_spin = 1;    // the ultra gun script of our mod reads it at every spin
    }
    if ( level.tt_test_ultra_odds || level.tt_test_ballistic_knife )
    {
        tt_count_box_rolls::start( mode );
    }
    if ( level.tt_test_damage )
    {
        tt_damage::start();
    }
    if ( level.tt_test_drops )
    {
        tt_drops::start( mode );
    }
    if ( level.tt_test_divide_by_zero )
    {
        tt_divide_by_zero::start( mode );
    }
    if ( level.tt_test_smoke_grenade )
    {
        tt_smoke_grenade::start( mode );
    }
    if ( level.tt_open_doors || level.tt_power_on || level.tt_open_pack_a_punch )
    {
        tt_open_map::start( mode );
    }
    if ( level.tt_give_essence || level.tt_give_salvage )
    {
        tt_essence_and_salvage::start();
    }
}
