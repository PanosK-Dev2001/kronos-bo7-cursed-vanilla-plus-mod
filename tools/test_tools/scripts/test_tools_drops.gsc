// Test Tools, switch level.tt_test_drops: counts every item that lands on the ground, by what dropped it and
// by type, and the kills. Changes no drop. Writes drops_<mode>.json.
//
// Made for our zombie drops (openspec/changes/archive/2026-12-27-cleaner-zombie-drops): can the loot of a
// killed zombie be told apart from everything else, by a mark we put on it before the game rolls it?
//
// The game calls level.GAME_WHO_SEES_ZOMBIE_LOOT just before it rolls the loot of a killed zombie, and once
// more for its ammo. We put our function in between (tt_before_zombie_loot) and leave the mark there.
//
// The lines:
//   KILLS            zombies that can give loot
//   ROLLS PREPARED   marks given, two per kill (loot and ammo)
//   DROP             source | type | item = how many. "stopped by our mod" = it did not land
//   FIRST            the first marked drops, one by one

#using scripts\common\callbacks;
#using scripts\common\weapon;
#using scripts\mp\loot\common_item;
#using custom_scripts\test_tools_log;

#namespace tt_drops;

function start( mode )
{
    level.tt_max_frames_for_hook = 1200;       // about a minute
    level.tt_max_first_drops = 40;
    level.tt_max_dead_zombies_noted = 80;      // then the oldest note is written over
    level.tt_seconds_between_drop_saves = 3;
    level thread tt_count_drops( mode );
}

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
    for ( frame = 0; frame < level.tt_max_frames_for_hook && !isdefined( level.GAME_WHO_SEES_ZOMBIE_LOOT ); frame++ )
    {
        waitframe();
    }
    if ( isdefined( level.GAME_WHO_SEES_ZOMBIE_LOOT ) )
    {
        level.tt_game_before_zombie_loot = level.GAME_WHO_SEES_ZOMBIE_LOOT;
        level.GAME_WHO_SEES_ZOMBIE_LOOT = &tt_before_zombie_loot;
        level.tt_drops_hook = "in place";
    }
    while ( true )
    {
        if ( level.tt_drops_changed )
        {
            level.tt_drops_changed = 0;
            tt_save_drops( mode );
        }
        wait level.tt_seconds_between_drop_saves;
    }
}

// ---------------------------------------------------------------------
// The killed zombie
// ---------------------------------------------------------------------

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

// "normal", "normal armored", "special", ... "own drop list": a boss fight or a quest gave the zombie one.
function private tt_zombie_kind( zombie )
{
    if ( !isdefined( zombie ) )
    {
        return "gone";
    }
    kind = tt_log::to_text( zombie.aicategory );
    if ( isstring( zombie.subclass ) && issubstr( zombie.subclass, "zombie_base_armored" ) )
    {
        kind += " armored";
    }
    if ( isdefined( zombie.GAME_ZOMBIE_OWN_DROP_LIST ) )
    {
        kind += " (own drop list)";
    }
    if ( isdefined( level.active_relic_challenge ) )
    {
        kind += " (relic challenge)";
    }
    return kind;
}

// self = the zombie. Counts only kills that can give loot, by the game's own rules.
function private tt_on_kill( params )
{
    note = spawnstruct();
    note.origin = self.origin;
    note.kind = tt_zombie_kind( self );
    level.tt_dead_zombies[ level.tt_next_dead_zombie ] = note;
    level.tt_next_dead_zombie = ( level.tt_next_dead_zombie + 1 ) % level.tt_max_dead_zombies_noted;
    if ( istrue( self.GAME_ZOMBIE_LEAVES_NOTHING ) || istrue( self.b_in_spawn_closet ) || !isdefined( params ) || !isweapon( params.sweapon ) || weapon::iskillstreakweapon( params.sweapon ) )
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

// ---------------------------------------------------------------------
// What lands on the ground
// ---------------------------------------------------------------------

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
    type = common_item::GAME_GET_ITEM_TYPE( item );
    marked = isdefined( params.spawnoptions ) && isdefined( params.spawnoptions.tt_zombie_loot );
    text = tt_drop_source( self, params, marked ) + " | " + tt_log::to_text( type ) + " | " + tt_log::to_text( item.ref );
    if ( istrue( level.cvp_stop_this_drop ) )
    {
        text += " (stopped by our mod)";
    }
    level.tt_drops[ text ] = ( isdefined( level.tt_drops[ text ] ) ? level.tt_drops[ text ] : 0 ) + 1;
    if ( marked && level.tt_first_drops.size < level.tt_max_first_drops )
    {
        level.tt_first_drops[ level.tt_first_drops.size ] = "t" + gettime() + " " + text + " type is text=" + isstring( type ) + " count=" + tt_log::to_text( params.count ) + " by name=" + isxhashasset( params.itembundle );
    }
    level.tt_drops_changed = 1;
}

// Says in words where a drop comes from.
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
    tt_log::save_lines( lines, "drops_" + mode );
}
