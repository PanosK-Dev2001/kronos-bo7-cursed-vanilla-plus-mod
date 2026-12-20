# Design

## Context

Read in the public scripts and menu files (2026-12-20):

- The player spawns with the whole loadout. One second later `zombie_mode_modifiers` takes it all and gives the 1911, the knife and two `sat_frag_grenade_zm`. It has no tactical to give. Cursed and Mister Peeks Mayhem share this.
- `self.loadoutequipmentprimary` (lethal) and `self.loadoutequipmentsecondary` (tactical) keep the loadout's picks.
- `ZMRELIC[0xd2720f9b536bb057]( controller )` says if Mister Peeks Mayhem is chosen in the lobby. Kronos asks the same for Cursed and Cursed Survival.

## Decisions

- **After the hand-out, not instead of it.** We wait until the game builds the knife (our hook sees that already), then two frames, then call the game's `giveequipment`. If the hand-out never comes (a loaded save, a reconnect), we give nothing, so saved equipment stays.
- **The game's own count.** `giveequipment` sets it, as for any equipment. We do not force two.
- **An empty slot stays as the game leaves it**, so the lethal is then two Frags.
- **At every spawn**, also after bleeding out, because the game repeats its hand-out then too.

## Quests

`sat_frag_grenade_zm` is named only in the Cursed mode's own script, so no quest uses the Frags you start with. The Mister Peeks events do not touch equipment.

## Risks

- The card may keep its old look when Mister Peeks Mayhem is switched while the loadout screen is open → test it.
