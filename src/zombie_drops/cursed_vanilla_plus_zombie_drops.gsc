// Cursed Vanilla Plus: killed zombies drop no lethals, tacticals and scorestreaks, so the
// floor stays readable (the user's decision, 2026-12-26). They keep dropping salvage, armor
// plates, ammo and the rare self-revive kit. Half of the drops we stop become a normal
// salvage pile, the others leave nothing: equipment now comes from the workbench, which
// costs salvage, and from the loot of the map.
//
// How the game drops a zombie's loot (public copy of loot_drops.gsc and common_item.gsc,
// confirmed in a match on 2026-12-26, docs/NOTES.md "What zombies drop"):
//  1. The zombie dies. The game picks a list of possible drops and waits for its turn.
//  2. It calls level.GAME_WHO_SEES_ZOMBIE_LOOT ("who sees this loot") with the
//     spawnoptions, its notes for the coming drop. Nothing but a zombie's loot does that,
//     so there we write our mark into the spawnoptions.
//  3. It rolls the list, and tells the callback "item_spawn_begin" what will drop. We see
//     our mark there, and can change the item. The callback "item_spawn_allowed" right after it can stop it.
//
// The GobbleGum Dead Drop makes the game roll the list a second time, without step 2. We stop the
// equipment there too, so it brings more salvage, plates and ammo (the user, 2026-12-26). See cvp_before_second_rolls().
//
// Without a mark, so never touched: Vulture Aid and its augments (Picky Eater drops what you
// hold), the 3 % extra salvage of a suppressor, quest items (Oscar's special Death Machine
// and the trinket of the Bongo side quest on Astra Malorum), crystals, rewards, the box.
// We also give no mark:
//  - when a boss fight or a quest gave the zombie a list of its own,
//  - during a challenge that unlocks a relic: one of them needs the explosives zombies drop.
//
// Which modes: zombies_drop_no_equipment() in cursed_vanilla_plus_game_mode_rules.gsc.
// Started by the main file, cursed_vanilla_plus.gsc.

#using scripts\common\callbacks;
#using scripts\mp\loot\common_item;
#using custom_scripts\cursed_vanilla_plus_debug_log_game;

#namespace cvp_zombie_drops;

// Called once by init() in the main file, in every Zombies mode, before the Smoke Grenade
// part: a drop we turned into salvage is no tactical any more when that part looks at it.
// no_equipment: 1 = stop the equipment, 0 = the game's own drops (only writes the log).
function start( no_equipment )
{
    level.cvp_stop_this_drop = 0;    // 1 = the item that is about to drop is stopped; the Smoke Grenade part reads it too
    if ( !istrue( no_equipment ) || !istrue( level.cvp_zombie_drops_no_equipment ) )
    {
        cvp_debug_log_game::add_line( "DROPS zombies drop what the game gives them" );
        return;
    }
    // CONSTANTS (set once here and never changed)
    level.cvp_stopped_item_types = [ "lethal", "tactical", "killstreak" ];    // the game's names; killstreak = scorestreak
    level.cvp_max_stopped_drops_in_log = 25;    // one line each, after that only the totals
    level.cvp_stopped_drops_per_total = 25;     // a line with the totals after this many
    level.cvp_max_dead_zombie_notes = 80;       // more than ever wait for their loot at the same time; then the oldest is written over

    level.cvp_stopped_drops = 0;
    level.cvp_stopped_drops_to_salvage = 0;
    level.cvp_dead_zombie_notes = [];
    level.cvp_next_dead_zombie_note = 0;
    level.cvp_second_rolls_time = -1;    // when the game last asked who gets a second roll
    level callback::add( #"on_ai_killed", &cvp_on_zombie_killed );
    level callback::add( #"item_spawn_begin", &cvp_on_item_drop );
    level callback::add( #"item_spawn_allowed", &cvp_is_item_allowed );
    level thread cvp_mark_zombie_loot();
}

// self = the zombie. Note what it is, in a list of our own: the loot of dead zombies waits for its
// turn, and by then the game has cleared everything scripts wrote on the zombie (matches of
// 2026-12-26). The place where it died tells later whose loot it is.
function private cvp_on_zombie_killed( params )
{
    note = spawnstruct();
    note.origin = self.origin;
    note.kind = isdefined( self.aicategory ) ? self.aicategory : "unknown";    // "normal", "special", "elite"
    // GAME_ZOMBIE_OWN_DROP_LIST: a function that gives this zombie's own list, set by boss fights and quests.
    note.has_own_drop_list = isdefined( self.GAME_ZOMBIE_OWN_DROP_LIST );
    level.cvp_dead_zombie_notes[ level.cvp_next_dead_zombie_note ] = note;
    level.cvp_next_dead_zombie_note = ( level.cvp_next_dead_zombie_note + 1 ) % level.cvp_max_dead_zombie_notes;
}

// spawnoptions.baseorigin: the place where the zombie died, written down by the game before the wait.
function private cvp_find_dead_zombie_note( spawnoptions )
{
    foreach ( note in level.cvp_dead_zombie_notes )
    {
        if ( isdefined( spawnoptions.baseorigin ) && note.origin == spawnoptions.baseorigin )
        {
            return note;
        }
    }
    return undefined;
}

// Puts our function in the place of the game's, which may get there after our init().
function private cvp_mark_zombie_loot()
{
    level endon( #"game_ended" );
    for ( frame = 0; frame < level.cvp_max_frames_waiting_for_game_hook && !isdefined( level.GAME_WHO_SEES_ZOMBIE_LOOT ); frame++ )
    {
        waitframe();
    }
    if ( !isdefined( level.GAME_WHO_SEES_ZOMBIE_LOOT ) )
    {
        cvp_debug_log_game::add_line( "DROPS ERROR: the game's function was not found, zombies drop what the game gives them" );
        return;
    }
    level.cvp_game_before_zombie_loot = level.GAME_WHO_SEES_ZOMBIE_LOOT;
    level.GAME_WHO_SEES_ZOMBIE_LOOT = &cvp_before_zombie_loot;
    cvp_go_first_before_second_rolls();
    cvp_debug_log_game::add_line( "DROPS no lethals, tacticals and scorestreaks from zombies, " + level.cvp_stopped_drops_to_salvage_percent + " % of them become salvage" );
}

// self = the zombie. The game's own function first, then our mark.
function private cvp_before_zombie_loot( spawnoptions, players, origin )
{
    result = self [[ level.cvp_game_before_zombie_loot ]]( spawnoptions, players, origin );
    note = cvp_find_dead_zombie_note( spawnoptions );
    if ( !cvp_keeps_the_games_drops( note ) )
    {
        spawnoptions.cvp_zombie_loot = isdefined( note ) ? note.kind : "not noted";
    }
    return result;
}

// level.GAME_ASK_FOR_SECOND_LOOT_ROLL: functions the game asks, one after the other, right after a zombie's
// loot; for each one that says yes it rolls the list again at once. Dead Drop has the only one. Ours goes
// first and always says no: it only notes that second rolls may follow in this moment.
function private cvp_go_first_before_second_rolls()
{
    functions = [ &cvp_before_second_rolls ];
    if ( isarray( level.GAME_ASK_FOR_SECOND_LOOT_ROLL ) )
    {
        foreach ( game_function in level.GAME_ASK_FOR_SECOND_LOOT_ROLL )
        {
            functions[ functions.size ] = game_function;
        }
    }
    level.GAME_ASK_FOR_SECOND_LOOT_ROLL = functions;
}

function private cvp_before_second_rolls( params )
{
    level.cvp_second_rolls_time = gettime();
    return 0;
}

// The kind of zombie whose random loot this is, or undefined: not a zombie's random loot.
function private cvp_kind_of_zombie_loot( params )
{
    if ( isdefined( params.spawnoptions.cvp_zombie_loot ) )
    {
        return params.spawnoptions.cvp_zombie_loot;
    }
    // A second roll: in the same moment, at the place where a zombie died, and without a count, which quest items have.
    if ( level.cvp_second_rolls_time != gettime() || isdefined( params.count ) )
    {
        return undefined;
    }
    note = cvp_find_dead_zombie_note( params.spawnoptions );
    if ( !isdefined( note ) || cvp_keeps_the_games_drops( note ) )
    {
        return undefined;
    }
    return "second roll, " + note.kind;
}

// level.active_relic_challenge: there only while such a challenge runs.
function private cvp_keeps_the_games_drops( note )
{
    return ( isdefined( note ) && note.has_own_drop_list ) || isdefined( level.active_relic_challenge );
}

// The game runs this just before any item lands on the ground, and reads the item again after it.
function private cvp_on_item_drop( params )
{
    level.cvp_stop_this_drop = 0;
    if ( !isdefined( params ) || !isdefined( params.itembundle ) || !isdefined( params.spawnoptions ) )
    {
        return;
    }
    zombie_kind = cvp_kind_of_zombie_loot( params );
    if ( !isdefined( zombie_kind ) )
    {
        return;
    }
    // The item's data, or only its name.
    item = isxhashasset( params.itembundle ) ? getscriptbundle( params.itembundle ) : params.itembundle;
    if ( !isdefined( item ) )
    {
        return;
    }
    // The item's type as text: "lethal", "armor", "currency" (salvage), "ammo", "revive", ...
    type = common_item::GAME_GET_ITEM_TYPE( item );
    if ( !isdefined( type ) || !arraycontains( level.cvp_stopped_item_types, type ) )
    {
        return;
    }
    level.cvp_stopped_drops++;
    becomes_salvage = randomintrange( 0, 100 ) < level.cvp_stopped_drops_to_salvage_percent;
    if ( becomes_salvage )
    {
        level.cvp_stopped_drops_to_salvage++;
        params.itembundle = %"itemspawnentry:zm_t10_item_salvage_green";    // the pile of 50 zombies already drop
    }
    else
    {
        level.cvp_stop_this_drop = 1;
    }
    cvp_log_stopped_drop( zombie_kind, type, item.ref, becomes_salvage );
}

// The game asks this right after the callback above, for every item. 1 = it drops, 0 = it does not.
function private cvp_is_item_allowed( params )
{
    return level.cvp_stop_this_drop ? 0 : 1;
}

// Log only.
function private cvp_log_stopped_drop( zombie_kind, type, item_name, becomes_salvage )
{
    if ( level.cvp_stopped_drops <= level.cvp_max_stopped_drops_in_log )
    {
        cvp_debug_log_game::add_line( "DROPS " + zombie_kind + " zombie: " + type + " " + cvp_debug_log_game::to_text( item_name ) + ( becomes_salvage ? " became salvage" : " stopped" ) );
    }
    if ( level.cvp_stopped_drops % level.cvp_stopped_drops_per_total == 0 )
    {
        cvp_debug_log_game::add_line( "DROPS total: " + level.cvp_stopped_drops + " stopped, " + level.cvp_stopped_drops_to_salvage + " of them became salvage" );
    }
}
