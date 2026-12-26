# GobbleGums

All GobbleGums of Black Ops 7 Zombies, by rarity. How to read this file, and how sure each fact is: [README.md](README.md).

## How GobbleGums work

- Each one has a small script of its own (`hashed/script/script_<number>.gsc`) that calls `bgb::register( name, kind, ... )`. The common code is `script_aa3bac81ad4fc8e.gsc`. More on this, with what our logs showed, in
  "GobbleGums that give a power-up" in [NOTES.md](../NOTES.md).
- **Three kinds:** *at once* (`activated`), *for a time* (`time`, in seconds), *waits* (`event`: stays on until the thing it waits for happens).
- Is one running: `player bgb::is_enabled( "<name>" )`. Callback on use: `on_gobblegum_activated`.
- **Not every GobbleGum exists at the start of a match:** some are registered about 1 s later (seen in-game).
- The times below come from the scripts. The data files have a `duration` too, which is often wrong (60 for Dead Drop, which runs 300 s): don't use it.
- **Dead Ops Arcade** gives the same GobbleGums other effects. Those are left out here.
- **Our mod** makes six of them drop their power-up in front of you instead of starting it: Kill Joy, Who's Keeping Score?, Cache Back, On The House, Power Keg, Immolation Liquidation.

## Ultra

| GobbleGum | Name in the scripts | Kind | What it does |
|---|---|---|---|
| Fully Packed | `fully_packed` | at once | Packs the gun in your hands to level III. It calls `pack_a_punch::pap_weapon`, so it does not go through the Mister Peeks machine |
| Gift Card | `gift_card` | at once | 30,000 Essence, given as a score event |
| Hidden Power | `hidden_power` | at once | Makes the gun in your hands legendary. Not Wonder Weapons |
| Near Death Experience | `near_death_experience` | 180 s | Players near each other revive each other, 5 times at most, and keep their perks. Only with 2 players or more |
| Perkaholic | `perkaholic` | at once | Gives every perk |
| Reign Drops | `reign_drops` | at once | Drops nine power-ups around you: Full Power, Bonus Points, Nuke, Max Armor, Random Perk, Fire Sale, Insta-Kill, Max Ammo, Double Points |
| Time Out | `time_out` | 180 s | Pauses the rounds and removes the zombies, except elite ones, HVTs and bosses |
| Wonderbar! | `wonderbar` | waits | The next spin of the Mystery Box gives a Wonder Weapon |

- **Perkaholic** is stopped by `allow_zm_perks` (switched off by some steps) and when you already have every perk. With the Vril Sphere relic (4 perks at most): not checked.
- **Wonderbar!** chooses the list `level.var_8b6bf63f61fe01f9`. Our "map's own Wonder Weapon in the box" works on the box as well: test them together after a change to either.
- **Hidden Power** and ultra guns: it sets rarity 4, legendary. What it does to our ultra box guns is not checked.

## Legendary

| GobbleGum | Name in the scripts | Kind | What it does |
|---|---|---|---|
| Armor Gettin' | `armor_gettin` | at once | A level 3 vest with full plates. Not with the Mannequin Turret relic |
| Crate Power | `crate_power` | waits | The next gun from the Mystery Box is packed |
| Flavor Hex | `flavor_hex` | at once | Becomes a random ultra GobbleGum that you don't carry |
| Hellping Hound | `helping_hound` | 300 s | A friendly Hellhound fights for you |
| Idle Eyes | `idle_eyes` | 30 s | Zombies stand still and ignore everyone |
| Immolation Liquidation | `immolation_liquidation` | at once | Fire Sale |
| Modified Chaos | `modified_chaos` | 60 s | Ammo mods wait only 1 s. Needs an ammo mod on the gun you hold |
| On The House | `on_the_house` | at once | Random Perk power-up |
| Phoenix Up | `phoenix_up` | at once | Revives everyone, who keep their perks |
| Round Off | `round_off` | waits | The round number stands still for 2 rounds |
| Support Group | `support_group` | at once | Four scorestreaks, one after the other: ARC-XD, Mangler Cannon, Sentry Turret, Disciple Injection. Gives your own back afterwards |
| Wall Power | `wall_power` | waits | The next gun from the wall is packed |
| Wall To Wall Clearance | `wall_to_wall_clearance` | 30 s | Guns on the wall cost 10 Essence |

- **Armor Gettin'** sets the level (`platecarrierlevel = 3`) and points (669) itself, without the armor wall. It is a way past our level 1, 2, 3 order at the wall, as in the game.
- **Round Off** and Time Out shut each other out, also between players.
- **Support Group** goes through `common_item` and `killstreaks`: a change to scorestreak items could stop it. It saves your own streak in `bgb_support_group_killstreak_save`, which the save file knows too (`zm_save.gsc`).

## Epic

| GobbleGum | Name in the scripts | Kind | What it does |
|---|---|---|---|
| Dead Drop | `dead_drop` | 300 s | Every zombie you kill rolls its loot list a second time |
| Elemental Exposure | `elementary` | 180 s | Your guns always do the damage the zombie is weak to |
| Exit Strategy | `exit_strategy` | at once | Takes you out of the match (exfil) |
| Explosive Flourish | `explosive_flourish` | 120 s | Reloading makes an explosion, 100 to 575 damage, more with an emptier magazine |
| Free Fire | `free_fire` | 60 s | Shooting costs no ammo. Not with Wonder Weapons, scorestreaks and grenade launchers under a gun |
| Nowhere But There | `nowhere_but_there` | at once | Takes you to a player who is down, and revives those around |
| Power Vacuum | `power_vacuum` | 300 s | Power-ups drop more often |
| Profit Sharing | `profit_sharing` | 120 s | Players near each other share the Essence they earn. Only with 2 players or more |
| REquipment | `requipment` | 300 s | One more lethal and tactical, then again every 20 s |
| Respin Cycle | `respin_cycle` | at once | Spins the weapon in the Mystery Box again, equal rarity or better |
| Soda Fountain | `soda_fountain` | waits | The next perk you buy comes with a random second one |
| Who's Keeping Score? | `whos_keeping_score` | at once | Double Points |

- **Dead Drop** hooks into the loot code with `loot_drops::function_935f8b619d093b69`. That second roll does **not** call `level.var_597f31ee570896c0`, so a drop change that hooks only there misses it.
- **REquipment** skips Monkey Bombs (`equip_monkey_bomb`) and `equip_blackhole_bomb` in one of its two steps.
- **Respin Cycle:** a gun whose rarity stands as `hash_22aea56c1711fd5` in the script stays "ultra" after a respin.
- **Profit Sharing** and **Gift Card** change Essence: think of them with every points change.

## Rare

| GobbleGum | Name in the scripts | Kind | What it does |
|---|---|---|---|
| Aftertaste | `aftertaste` | waits | You keep all perks the next time you are revived |
| Anywhere But Here | `anywhere_but_here` | at once | Takes you to a random place and knocks the zombies there away |
| Arsenal Accelerator | `arsenal_accelerator` | 300 s | The field upgrade charges 1.5 times as fast |
| Cache Back | `cache_back` | at once | Max Ammo |
| Flavorless Gum | `mr_peeks` | at once | Nothing: what you get when you are out of the GobbleGum you chose |
| Kill Joy | `kill_joy` | at once | Insta-Kill |
| Power Keg | `power_keg` | at once | Full Power. Needs a player with a field upgrade |
| Shields Up | `shields_up` | 180 s | Repairs your armor, and armor loses half as much. Not with the Mannequin Turret relic |
| Stock Option | `stock_option` | 60 s | Shots come from your stock ammo, no reloads |
| Tactical Diffusion | `tactical_diffusion` | waits | The next Nuke you take gives everyone 2000 Essence instead of its explosion |
| Temporal Gift | `temporal_gift` | waits | The next power-up with a timer lasts 30 s longer |
| Turncoat | `turn_coat` | at once | Up to 5 zombies within 256 units fight for you for 30 s |

- **Flavorless Gum** is called `mr_peeks` in the scripts. It has nothing to do with Mister Peeks.
- **Shields Up** repairs only a vest you have; without one it still halves the damage to a vest you buy in those 3 minutes.
- **Temporal Gift** uses `level.powerup_timeout_override`, one single place: a script of ours that writes there would switch it off.

## Whimsical

Only looks and sounds, no change to the game.

| GobbleGum | Name in the scripts | Kind | What it does |
|---|---|---|---|
| Die Pitched | `die_pitched` | 180 s | Funny voices |
| Holiday Cheer | `holiday_cheer` | 180 s | New zombies wear a wreath |
| Indiegestion | `indiegestion` | 180 s | Another sound when zombies die |
| Jacked Lanterns | `all_hallows_eve` | 180 s | New zombies have pumpkin heads |
| Newtonian Negation | `newtonian_negation` | 180 s | Dead zombies float up |
| Quacknarok | `quacknarok` | 180 s | New zombies wear a rubber duck |
| Rainburps | `rainburps` | 180 s | Dying zombies burp rainbows |
| Slaylist | `slaylist` | at once | Plays one of 23 songs |

Holiday Cheer, Jacked Lanterns and Quacknarok hang a model on a zombie as it spawns, only on `zombie_base`. Jacked Lanterns also takes its hat off.

## Not in every mode

From the lists in the data files (the modes each GobbleGum is kept out of):

| Mode | Not there |
|---|---|
| Rogue Run (`zm_rb_echo`) | Anywhere But Here, Crate Power, Exit Strategy, Flavor Hex, Immolation Liquidation, Nowhere But There, Respin Cycle, Soda Fountain, Wall Power, Wall To Wall Clearance; by the game's own text also Time Out and Wonderbar! |
| Starting Room (`zm_rb_startroom`, `sat_zm_rb_startroom`) | Exit Strategy |

## Quests and other scripts that name GobbleGums

| Where | Which |
|---|---|
| Boss fights of Kowakujo and Rex Infernus | Idle Eyes, Near Death Experience, Perkaholic: only in the developers' own test start, not in a match |
| Wonder Weapon quest of Ashes of the Damned | Anywhere But Here |
| Wonder Weapon quest of Totenreich | Anywhere But Here, Nowhere But There |
| Side quest of Kowakujo | Hellping Hound |
| Main quest of Kowakujo | Wonderbar! |
| Assault rounds of Kowakujo | Round Off, Time Out |
| Relic trials of Ashes of the Damned | Time Out |
| T.E.D.D. tasks | Support Group |
| Zombies challenges (`zombie_challenges.gsc`) | Anywhere But Here, Free Fire, Idle Eyes, Perkaholic, Shields Up; and every use of a GobbleGum |
| Z-Tron arcade game (`ztron_gobblegums.gsc`) | Puts its own effects on many of them |
| Training course | Cache Back, Kill Joy, On The House, Reign Drops, Who's Keeping Score? |

What the quests do with them is in the file of each map: [quests/](quests/README.md).
