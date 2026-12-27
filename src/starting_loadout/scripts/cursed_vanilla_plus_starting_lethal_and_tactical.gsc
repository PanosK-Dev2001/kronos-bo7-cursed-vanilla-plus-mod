// Cursed Vanilla Plus: start with the lethal and tactical of your loadout, only in
// Cursed and Cursed Survival with Mister Peeks Mayhem on (the user's decision, 2026-12-20).
// The plain Cursed modes keep the game's start: two Frags and no tactical.
//
// What the game does: you spawn with your whole loadout. One second later the Cursed
// modes take everything away and hand out the 1911, the knife and two Frags.
// What we do: right after that hand-out we give your own lethal and tactical again,
// the same way the game gives any equipment, so with the game's own count.
// A slot you left empty stays as the game leaves it.
//
// cursed_vanilla_plus_starting_pistol_and_melee.gsc tells us when the hand-out happens: it sees the knife being
// built (see cvp_on_add_base_attachments there). No hand-out, such as in a loaded
// save or after a reconnect, means we give nothing.
//
// The menu part, which opens the two cards: cursed_vanilla_plus_loadout_unlock_slots_post.lua.
// Quests: none uses the Frags you start with (public scripts searched, 2026-12-20).

#using scripts\mp\equipment;
#using custom_scripts\cursed_vanilla_plus_debug_log_game;
#using custom_scripts\cursed_vanilla_plus_mister_peeks_mayhem_enabled;

#namespace cvp_starting_lethal_and_tactical;

// Called by cursed_vanilla_plus_starting_pistol_and_melee.gsc at every spawn in a Cursed mode, with self = the player.
function give_after_hand_out()
{
    if ( !istrue( level.cvp_mayhem_starting_equipment ) || !cvp_mister_peeks_mayhem_enabled::is_on() )
    {
        return;
    }
    self thread cvp_wait_and_give();
}

// self.cvp_hand_out_seen: set by cursed_vanilla_plus_starting_pistol_and_melee.gsc when the game builds the knife.
function private cvp_wait_and_give()
{
    self notify( #"cvp_starting_equipment" );    // stop the wait of an earlier spawn
    self endon( #"cvp_starting_equipment" );
    self endon( #"disconnect" );
    self endon( #"death" );
    level endon( #"game_ended" );

    self.cvp_hand_out_seen = undefined;
    for ( waited = 0; waited < level.cvp_swap_window_seconds && !istrue( self.cvp_hand_out_seen ); waited += level.cvp_seconds_per_script_frame )
    {
        wait level.cvp_seconds_per_script_frame;
    }
    if ( !istrue( self.cvp_hand_out_seen ) )
    {
        cvp_debug_log_game::add_line( "EQUIPMENT hand-out not seen, nothing given" );
        return;
    }
    // The game gives its Frags right after the knife, then switches to the pistol one frame later.
    waitframe();
    waitframe();
    // The loadout's picks, the game's own fields. "primary" is the lethal slot, "secondary" the tactical one.
    self cvp_give( "primary", self.loadoutequipmentprimary );
    self cvp_give( "secondary", self.loadoutequipmentsecondary );
}

function private cvp_give( slot, ref )
{
    before = self cvp_slot_text( slot );
    if ( isstring( ref ) && ref != "" && ref != "none" )
    {
        self equipment_mp::giveequipment( ref, slot );
    }
    cvp_debug_log_game::add_line( "EQUIPMENT " + slot + " loadout=" + cvp_debug_log_game::to_text( ref ) + " game gave " + before + ", now " + self cvp_slot_text( slot ) );
}

// "equip_frag x2", for the log.
function private cvp_slot_text( slot )
{
    return cvp_debug_log_game::to_text( self equipment_mp::getcurrentequipment( slot ) ) + " x" + cvp_debug_log_game::to_text( self equipment_mp::getequipmentslotammo( slot ) );
}
