// Test Tools, switches level.tt_give_essence and level.tt_give_salvage: every player gets a lot of both once,
// to check prices and to craft without playing for it.
//
// We give it 1 s after round 1 has started (the game's flag "begin_round_logic"): earlier, the game could
// still set the starting Essence over ours.

#using scripts\common\callbacks;
#using scripts\common\utility;
#using scripts\mp\currency;

#namespace tt_essence_and_salvage;

function start()
{
    level.tt_essence = 900000;    // the game's own maximum is 999999
    level.tt_salvage = 50000;
    level callback::add( #"player_spawned", &tt_on_player_spawned );
}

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
