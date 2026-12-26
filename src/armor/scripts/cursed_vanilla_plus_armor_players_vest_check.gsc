// Cursed Vanilla Plus: which player owns which armor vest?
// Only answers questions of the other armor files. Changes nothing in the game.

#namespace cvp_armor_players_vest_check;

// self = player. int(): what comes back from a save may be text instead of a number.
function has_no_vest()
{
    return isdefined( self.platecarrierlevel ) && int( self.platecarrierlevel ) == 0 && !self has_gold_vest();
}

// player.var_a1faa64d8c07872e (hashed name): true while the player owns gold.
function has_gold_vest()
{
    return istrue( self.var_a1faa64d8c07872e );
}

// No local variable here, only "return" from inside the loop (rule 5 in src/armor/README.md).
function is_anyone_without_vest()
{
    if ( is_gold_only_relic_on() )
    {
        return false;
    }
    foreach ( player in level.players )
    {
        if ( isdefined( player ) && isalive( player ) && player has_no_vest() )
        {
            return true;
        }
    }
    return false;
}

// No local variable here, only "return" from inside the loop (rule 5 in src/armor/README.md).
function everybody_has_vest_level( vest_level )
{
    foreach ( player in level.players )
    {
        if ( isdefined( player ) && ( player.platecarrierlevel ?? 0 ) < vest_level )
        {
            return false;
        }
    }
    return level.players.size > 0;
}

// level.zm_mode_modifiers.var_2dc492758425fa76 (hashed name): true while the
// relic that takes all armor except gold is on.
function is_gold_only_relic_on()
{
    return isdefined( level.zm_mode_modifiers ) && istrue( level.zm_mode_modifiers.var_2dc492758425fa76 );
}
