// Names of the game that our scripts (.gsc) use, in src/ and in tools/, each with a label a person can read.
//
// The finished game keeps only a hash of many of its names, such as var_54989577c4e434aa. In our
// scripts we write the label:   level.GAME_BOX_WEAPON_LIST
// This file does not go into the game: build.ps1 writes the hash in the place of the label. It stops with
// an error for a GAME_ label that is not here, and for a hash written out in a script's code.
//
// The labels are our own words. In front of a colon: where the name is found (level, a player, a script::).
// The menu and HUD files (.lua) have their own list: core/ui/shared_game_names.lua.

// ---- Modes and rounds ----
GAME_ROUND_STATE = var_6781718da4f78d1c;                    // level: the state of the rounds; .roundnumber is the round
GAME_MACHINE_TAKES_YOUR_GUN = var_2a42ba6a1a4e260d;         // level.gametypebundle: the Pack-a-Punch machine takes your gun and you pick it up again. Only Mister Peeks Mayhem
GAME_MODE_FORCES_STARTING_WEAPONS = var_a551bdc7e905a4fd;   // level.zm_mode_modifiers: you start with the 1911 and the knife
GAME_MODE_ONLY_GOLD_VEST = var_2dc492758425fa76;            // level.zm_mode_modifiers: the relic that lets only the gold vest work
GAME_MODE_NO_BOX = var_7d3d84e96a1a43b5;                    // level.zm_mode_modifiers: no Mystery Box
GAME_MODE_NO_AMMO_CRATE = var_3177d46e962e42e5;             // level.zm_mode_modifiers: no ammo crate
GAME_MODE_NO_ARSENAL = var_e07d21157dd37afb;                // level.zm_mode_modifiers: no Arsenal

// ---- Loadout and Zombie Builds ----
GAME_ON_LOADOUT_BUILT = var_1f72e89d9af3c430;               // level: callback, runs when a player's loadout is built
GAME_LOADOUT_STARTING_WEAPON = var_94d0f8ea18599de3;        // loadout struct: the starting weapon, already built
GAME_LOADOUT_MELEE = var_9dcef9a8722c3abb;                  // loadout struct: the melee weapon, already built
GAME_LOADOUT_SECOND_WEAPON = var_c817e40959fa971b;          // loadout struct: the second weapon, already built
GAME_MELEE_WEAPON = var_cc1262e66dbb1c79;                   // player: the melee weapon
GAME_BUILD_FROM_ZOMBIE_BUILD = function_c68204eff69ed046;   // weaponmetadata:: ( name with _mp ) -> the weapon with the player's Zombie Build, or undefined
GAME_KRONOS_ZOMBIE_BUILDS = var_9b26c9a8c154627;            // player: the list Kronos writes the Zombie Builds to. The same one as .favoriteweapons
GAME_WHICH_WEAPON_TO_PICK_UP = hash_b2236b923c23b575;       // shared function "favorite_builds": ( item, weapon ) -> [ item, weapon ]. Empty in the game

// ---- Items on the ground, and guns ----
GAME_ITEM_GUN_NOTES = var_6828becb300b1c44;                 // item: what the game knows about its gun: rarity, attachments, camo. Missing on a weapon a script put down
GAME_PAP_LEVEL = var_951c89546ec50477;                      // item, and the message of the Pack-a-Punch machine: the Pack-a-Punch level
GAME_IS_CAROUSEL_WEAPON = var_b9ee5f4f2da11ed6;             // item: a weapon of the Cursed carousel
GAME_ITEM_FLOATS = var_8d4f327170228364;                    // spawnoptions: the item floats (in the machine), it does not lie on the ground
GAME_GET_ITEM_TYPE = function_16e8c106491eeaca;             // common_item:: ( item ) -> its type as text: "lethal", "tactical", "currency"...
GAME_ITEM_COUNT_OF_CLIP = function_598dd39282efb544;        // common_item:: ( bullets in the magazine ) -> the count an item stores
GAME_OPTIONS_FOR_A_PLACE = function_bc5ff2958b71a708;       // common_item:: ( origin, angles ) -> options for a new item at that place
GAME_MAKE_ITEM = function_61c2c0251e742ffd;                 // common_item:: ( item entry, nothing, options ) -> the new item
GAME_GET_RARITY = function_fb81bd2fe070faa6;                // item_weapon:: on a player: ( weapon ) -> its rarity
GAME_SET_RARITY = function_40e1cbd0e1f47d1a;                // item_weapon:: on a player: ( weapon, rarity, update the HUD )
GAME_GIVE_RARITY = hash_e546039029657cd5;                   // shared function "zombie": ( weapon, rarity ): give this weapon a rarity
GAME_GET_AMMO_MOD = hash_cf1012c4d313de70;                  // shared function "ammo_mod": ( weapon ) -> its ammo mod
GAME_PACK_GUN = hash_902a07dfe723b1db;                      // shared function "pack_a_punch": ( weapon, level ) -> the packed weapon
GAME_NO_BARE_FISTS = var_5156a93210ad2807;                  // request to take a gun away: do not give bare fists for it
GAME_GUN_DAMAGE_FUNCTIONS = var_f7d8c385fccc43b4;           // level: gun name -> function that changes its damage to zombies. The Ray Gun is in it too

// ---- Damage ----
GAME_HIT_ARMOR = var_4f9d5587bf9a2b1e;                      // a hit: it landed on armor
GAME_GUN_RARITY_DAMAGE = var_192285613ae5c1d3;              // weapon: its own damage per rarity, when it has one. The next two are in it
GAME_DAMAGE_LEGENDARY = var_624115c7e1aa4478;
GAME_DAMAGE_ULTRA = var_7d9779d9e7b4db6b;
GAME_GUN_PAP_DAMAGE = var_9bcd339f8886ba09;                 // weapon: its own damage per Pack-a-Punch level, when it has one. The next three are in it
GAME_DAMAGE_PAP_1 = var_4a86dfc10defb0eb;
GAME_DAMAGE_PAP_2 = var_7de2bfbb7e8a0508;
GAME_DAMAGE_PAP_3 = var_89325e970f236b5;

// ---- Mystery Box ----
GAME_BOX_WEAPON_LIST = var_54989577c4e434aa;                // level: the box's normal weapon list, read at every spin. Set once the box is ready
GAME_BOX_LIMITS = var_8d848b3dc37f33a9;                     // level: item -> .itemmax and .spawneditems, how many of it may be out
GAME_BOX_ULTRA_GUN_LIST = var_85de712d04e11e60;             // level: the box's list of ultra guns. Missing on the first three maps
GAME_BOX_CHANCES = var_e706c54ff9d8cadc;                    // level.s_magicbox_scaling: per range of rounds .supportchance, .equipmentchance and .ultrachance (Wonder Weapons)
GAME_BOX_HIDES_MAP_WONDER_WEAPON = var_20cf5eda0c956d52;    // level: the switch: 1 = the map's own Wonder Weapon is left out
GAME_HIDE_MAP_WONDER_WEAPON = function_2e49cd8681e36211;    // magicbox:: ( 1 or 0 ): sets that switch; the quests use it too
GAME_ASK_AT_EVERY_SPIN = function_1b154b89e87377fa;         // magicbox:: ( function ): adds a function the box asks at every spin
GAME_BOX_CHOSEN_ITEM = var_182083fc5337ebe9;                // box: the item it chose
GAME_BOX_IS_MAP_ONLY_GUN = var_c472ba9c1811f8cf;            // box: this spin is a map-only gun. Also on a gun knocked out of the box
// What a quest, an event or a test makes the box give, on one box or on level for all. Read in this order.
GAME_BOX_FORCED_ITEM = var_a28a6b70b096f4e5;                // any item
GAME_BOX_FORCED_WONDER_WEAPON = var_aef038a20b4915b3;
GAME_BOX_FORCED_SCORESTREAK = var_1eb327601c5d083f;
GAME_BOX_FORCED_TOOL = var_1d277c93fff5ec4d;                // a quest's own thing, such as the Coin Purse on Kowakujo
GAME_BOX_FORCED_MAP_ONLY_GUN = var_3c704de0975a27cf;
GAME_BOX_FORCED_EQUIPMENT = var_63e8ca608d91f693;

// ---- Armor ----
GAME_HAS_GOLD_VEST = var_a1faa64d8c07872e;                  // player: owns the gold vest
GAME_VEST_PRICES = var_139e91e252a2df0c;                    // level: the armor price list, one entry per vest level
GAME_ONE_WALL_SELLS_ALL = function_3401a0a7b55ffbdb;        // wallbuy:: () -> does one armor wall sell every level in turn?
GAME_COUNT_PLATES = function_22290101992e4874;              // armor:: on a player: () -> how many plates the player carries
GAME_ARMOR_VALUES = var_1e9e024bcfca2274;                   // level: the armor values of the mode. The next four are in it
GAME_ARMOR_POINTS_LEVEL_1 = var_3839236eb9dabdc4;
GAME_ARMOR_POINTS_LEVEL_2 = var_ba2fc513d06dd9d5;
GAME_ARMOR_POINTS_LEVEL_3 = var_c02aad60bddb8f16;
GAME_STARTING_PLATES = var_794dfc5af7dde3a0;
GAME_ARMOR_WALL_TEXT = hash_eb2053cea864e5ab;               // shared function "wallbuy_armor": the text at the wall

// ---- Essence ----
GAME_POINTS_CHANGE = hash_f2c6034e2393f380;                 // shared function "zombie": the last change of the points, after Double Points. On a player: ( score event info, points ) -> points
GAME_HAS_AUGMENT = hash_3930894d8d2f0ee6;                   // shared function "zombie": on a player: ( kind, augment ) -> does the player have it?
GAME_QUEST_DOUBLE_MELEE_ESSENCE = var_655852b1b8481deb;     // player: the bear quest reward on Ashes of the Damned, double Essence for melee kills
GAME_FOURTH_MISSION_KILL = hash_2a7922a73e6eb69;            // a kind of kill that pays 10, like zombie_kia_mission_kill. Its real name is not known

// ---- Ammo crate: level._ammo_cache_info. The price of a normal weapon that is not upgraded is .cost ----
GAME_AMMO_PRICE_PAP_1 = var_b73cf47f78dc7922;
GAME_AMMO_PRICE_PAP_2 = var_b73cf37f78dc76ef;
GAME_AMMO_PRICE_PAP_3 = var_b73cf27f78dc74bc;
GAME_AMMO_PRICE_PAP_4 = var_b73cf17f78dc7289;
GAME_AMMO_PRICE_WONDER_WEAPON = var_cecc0a1d213a5866;       // a Wonder Weapon that is not upgraded
GAME_AMMO_PRICE_WONDER_WEAPON_PAP_1 = var_89de21b8a22ba0e3;
GAME_AMMO_PRICE_WONDER_WEAPON_PAP_2 = var_89de22b8a22ba316;
GAME_AMMO_PRICE_WONDER_WEAPON_PAP_3 = var_89de23b8a22ba549;
GAME_AMMO_PRICE_WONDER_WEAPON_PAP_4 = var_89de24b8a22ba77c;

// ---- GobbleGums ----
GAME_GUM_USE_FUNCTION = var_eeaed1eb223197cd;               // level.bgb[ name ]: what the GobbleGum does when used. On the player, no arguments
GAME_DROP_POWER_UP = hash_6a2d092be9b7041e;                 // shared function "bgb": ( power-up, place, safe ). Without place and safe: in front of the player, or at once

// ---- Der Wunderfizz: rules of the mode, in level.gametypebundle ----
GAME_WUNDERFIZZ_WAITS = var_c0e626638c3cdd4c;               // it comes later; without this it stands there from the start
GAME_WUNDERFIZZ_ROUND = var_7910192e66e7774c;               // the round it comes in (20)
GAME_WUNDERFIZZ_PERKS = var_d2a7b8fafa40d741;               // bought perks that bring it earlier, plus one per player (3)
GAME_ENOUGH_PERKS_BOUGHT = var_865fa84b8f7cc220;            // level: the mark that they were bought; the Rex Infernus boss rush sets it too. Saved with the match
GAME_PERKS_BOUGHT = var_af8e5ce115d7696f;                   // level: how many the team bought. Saved with the match

// ---- Perk machines ----
GAME_CLOSE_PERK_MACHINE = function_d3eec0146d52a887;        // perk_machines:: ( spot of the machine ): no power and unusable, so it shows no box. Rogue Run closes them with it

// ---- Drops of zombies ----
GAME_WHO_SEES_ZOMBIE_LOOT = var_597f31ee570896c0;           // level: function, runs with the spawnoptions of a zombie's drop, and of nothing else
GAME_ASK_FOR_SECOND_LOOT_ROLL = var_a3ae2cc77a6db23;        // level: functions the game asks right after a zombie's loot; for each that says yes it rolls the list again (Dead Drop)
GAME_ZOMBIE_OWN_DROP_LIST = var_50c96a5c56dab386;           // zombie: a function that gives its own list of drops, set by boss fights and quests
GAME_ZOMBIE_LEAVES_NOTHING = var_a13bed1ac47e1b2c;          // zombie: it leaves no loot
GAME_DROP_ITEM = function_57b88e025e5fb03e;                 // common_item:: ( item entry, how many, options ) -> the item on the ground

// ---- Workbench ----
GAME_OTHER_WORKBENCH_LIST = var_d1b557dbfbe1e196;           // player or level: another list of items than the normal one
GAME_WORKBENCH_SELL = var_6819427fe9874956;                 // entry of the list: the function that sells it
GAME_SOUND_BOUGHT = var_9281c8f5b1f3b37a;                   // item: the sound for "bought"
GAME_SOUND_TOO_EXPENSIVE = var_ac7c10eb14c9d6e0;            // item: the sound for "not enough Salvage"
GAME_WORKBENCH_MODEL = var_7fac639c5e7fd54;                 // workbench: its model
GAME_TELL_MENU_THE_ANSWER = function_93f934ea2f1c06f8;      // purchasemenu:: ( answer ): tells the menu how the purchase went
GAME_MADE_AT_WORKBENCH = var_90cdc5dbcd319e5d;              // spawnoptions: the mark on an item that you drop because the workbench gave you a new one

// ---- Medals ----
GAME_MEDALS_LEFT_OUT = var_c03337b0d81a9e27;                // level: the medals this mode leaves out
GAME_MEDALS = var_bbf4f9dff7b0244e;                         // level: the medals this mode has
GAME_READ_MEDAL_ENTRY = function_592cb76dd6724256;          // events:: ( entry ): reads one entry of the medal list
GAME_SHOW_MEDAL = var_bda491f912fe911a;                     // entry: show it on the screen
GAME_MEDAL_TEXT_SHOWN = var_34bd1761d511a113;               // level: the medals whose text is shown
GAME_SHOW_MEDAL_TEXT = hash_582866801a05178b;               // rank::registerscoreinfo: the name of the value "show its text"

// ---- HUD and Intel ----
GAME_SCORE_FEED_OFF = var_f5062c36d13e920c;                 // level: 1 turns the kill texts in the middle of the screen off ("+150 Critical Melee Kill")
GAME_INTEL_PLACES = var_d269a296de42db6b;                   // level: the places for intel on the map

// ---- Quests ----
GAME_COMPLETE_STEP_AS_SKIPPED = function_e65609834444650c;  // zm_quest:: ( step ): completes a quest step as "skipped"
GAME_TAKE_PROMPT_AWAY = function_9170db4686f796e2;          // zm_quest:: on an interaction: takes its prompt away
GAME_PARADOX_UPGRADE_QUEST = var_ebfb26f91bd45893;          // level: the upgrade quest of the Wonder Weapon on Paradox Junction
GAME_PARADOX_UPGRADE_STEP = var_1e5d943acb8a2ef8;           // that quest: what its first step keeps, such as .crafting_table_charges
GAME_PARADOX_BUILD_STEP = var_1e5d983acb8a37c4;             // level.mantis_ww_quest: what its build step keeps, such as .ww_crafting_table
GAME_PARADOX_PARTS_ON_WORKBENCH = var_6afd41378ae2cf21;     // that build step: the parts shown on the workbench
GAME_ASHES_POWER_QUEST = var_759d027eca7a10d1;              // level: the power quest of Ashes of the Damned; .steps

// ---- Rogue Run ----
GAME_UPGRADES_OWNED = var_e0b80cc615b06c35;                 // player: the permanent upgrades they own
GAME_ALL_UPGRADES = var_d0ac5374bbc2b3a0;                   // level: the list of the eight upgrades
GAME_WALLBUY_SPOTS = var_caf65b937e9cbfaf;                  // level: every wallbuy spot of the map, weapons and armor

// ---- Doors, power and the Pack-a-Punch machine ----
GAME_POWER_DOORS_ARE_FREE = var_1f0b531f139f7db0;           // level: doors that need power open without it. Ashes of the Damned keeps it on
GAME_DOOR_KEPT_SHUT = var_df00f5fbf4a6d195;                 // door.interact: Survival keeps this door shut, at the edge of its area
GAME_FLIP_POWER_SWITCHES = function_2d462dbfcc76b0db;       // electric_power_switch:: ( 1 ): turns on every power switch of the map that is still off
GAME_TELL_POWER_DOORS = function_f036c23977df35fc;          // doorbuy:: ( 1 ): tells the doors that need power that it is on
GAME_PAP_MACHINES = var_db52bcfd04d45a7a;                   // level: the Pack-a-Punch machines of the map
