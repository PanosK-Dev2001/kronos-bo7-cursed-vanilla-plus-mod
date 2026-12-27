// Cursed Vanilla Plus: is Mister Peeks Mayhem on?
// Asked by the armor prices and the ammo crate prices, as
// cvp_mister_peeks_mayhem_enabled::is_on(). Changes nothing in the game.

#namespace cvp_mister_peeks_mayhem_enabled;

// In Cursed, Mister Peeks Mayhem is a mode with its own name. In Cursed Survival
// the mode keeps the Survival name and only the rules change, so we look at a rule.
// level.gametypebundle: the game's rules of this mode.
//   GAME_MACHINE_TAKES_YOUR_GUN   the Pack-a-Punch machine takes your gun and you pick it
//                          up again: on in Mister Peeks Mayhem, off in the others
function is_on()
{
    if ( level.cvp_gametype == level.cvp_mode_mister_peeks_mayhem )
    {
        return true;
    }
    return isdefined( level.gametypebundle ) && istrue( level.gametypebundle.GAME_MACHINE_TAKES_YOUR_GUN );
}
