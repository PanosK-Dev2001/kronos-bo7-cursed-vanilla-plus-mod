-- Names of the game that two or more of our menu and HUD files use, each in one place.
--
-- The game's makers gave every part, function and field a readable name. The finished game
-- only keeps a hash of it: a fixed number made from the name. The word on the left is our
-- own label for what it is; the real name stands beside it where we know it.
--
-- How a file uses one:   local IS_ZOMBIES = GAME_NAMES.IS_ZOMBIES
-- This file does not go into the game. build.ps1 writes the hash in the place of
-- GAME_NAMES.<label>, so no file has to wait until another one is loaded. It stops with an
-- error for a label that is not here, and for a hash of this list written out in a file.
--
-- A hash that only one file uses stays at the top of that file, beside the code that needs it.

local GAME_NAMES = {
  -- Functions. In front of the colon: the game's module it is in.
  IS_ZOMBIES = "0x589367a5b3c4aa7f",                -- GameModesUtils: () -> is the chosen mode a Zombies one?
  USING_MOUSE_AND_KEYBOARD = "0x63f8d1201ea0ad95",  -- LUI: (controller) -> is the player on mouse and keyboard?
  GAME_TABS_ON = "0xfb636265a05082e6",              -- LOADOUT: () -> are the game's own game tabs on? No in Zombies
  GET_EQUIPPED_WEAPON = "0x5332ce251602c7a1",       -- LOADOUT: (controller, slot) -> name of the equipped weapon
  GET_EQUIPMENT_DATA = "0x15b97d8cf426b333",        -- EQUIPMENT: (ref) -> the game's data of a piece of equipment
  GET_EQUIPMENT_LIST = "0xaa07c09d38fa4e9e",        -- EQUIPMENT: (controller) -> the list of the slot being edited
  GET_SETTINGS_PAGE = "0xfec7d49c20195a9e",         -- OPTIONS: (player, page id) -> a new table with the page
  GET_SETTINGS_ROW = "0xe7686f7a9907efd8",          -- OPTIONS: (row id) -> what the row is: its name, kind...

  -- Screens and parts of them
  PLAY_TAB_WIDGET = "0x7b4082f076a1aac5",           -- ZMPlayMenu: the PLAY tab of the Zombies lobby
  MATCH_LOBBY_PAGE = "0xfa33f32901703730",          -- LobbyPlayTab: the LOBBY tab of a match about to begin, also in Multiplayer
  CHALLENGES_PANEL = "0xee20bb189595aaaf",          -- ChallengePlaylistContainer: its id, and the field of the tab it is in
  LEVEL_CARD = "0xdffc2cf2d66f1248",                -- Progression: your level, in the top bar and in the player panel
  HQ_HOME_PAGE = "0x4ee904189cbd65f9",              -- CODHQHome: the page HOME of Call of Duty HQ
  OPERATOR_SCREEN = "0x6f5877a0229c03a2",           -- SoloOperatorSelect: the page OPERATORS
  GAME_TAB_ROW = "0x80d06d74ad5d2a5c",              -- the game's own row of game tabs, a part of the weapon list and the operator screen
  WEAPON_CORNER_WIDGET = "0x05671cb57eb82497",      -- ZMHUDLoadoutWidget: the weapon corner of the HUD in Zombies
  HEADER = "0x3a506cb501761960",                    -- the title part of a panel: of the player panel, and of the prompt of an item

  -- Events a widget gets
  RIGHT_STICK_EVENT = "0xdbc220b2d867b42c",         -- while the right stick is pushed
  CLICK_EVENT = "0xe6b5f268c17d0d24",               -- when a mouse click ends; its field "inside": was the pointer over the widget?

  -- Fields of the game's data
  ID = "0x08b72e07b55c3ac0",                        -- of a part of a screen: its own name. Of a settings page: its id
  NAME = "0xc4bcadba8e631b86",                      -- of equipment and of settings
  ITEM_NAME = "0x455f116bf695c8f6",                 -- of a workbench tile and of the gun in the weapon corner
  DESCRIPTION = "0x0cc44970c8397929",               -- of a workbench tile and of a settings row
  PICTURE = "0x2ab612888528489a",                   -- of equipment and of an operator
  LOOT_ID = "0x8028887f70bf5eba",                   -- the game's number of a weapon, camo or piece of equipment
  COUNT = "0xb1e5e28e4479a274",                     -- of a list: how many it holds
  LABEL = "0x39f7fcec8fcb623d",                     -- the text of a menu button and of a heading in a list
  SETTINGS_LIST = "0xde7843f98867b161",             -- of a page: the name of its list. Of a section or group: what is in it
  SETTINGS_LIST_FUNCTION = "0xae7778960a1afa85",    -- of a page: the name of the OPTIONS function that gives its sections
  SETTINGS_ROW_ID = "0x7228576e3216368b",

  -- The first three steps from _DataSources to the values of the weapon and camo lists
  WEAPON_MENU_DATA_1 = "0x08a94a07b5502cf8",
  WEAPON_MENU_DATA_2 = "0x41cbd901b87fabb6",
  WEAPON_MENU_DATA_3 = "0xf5e2f4190ce482de",
}
