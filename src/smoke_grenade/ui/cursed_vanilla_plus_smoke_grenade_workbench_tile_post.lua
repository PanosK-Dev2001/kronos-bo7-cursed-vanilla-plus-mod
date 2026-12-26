-- Cursed Vanilla Plus: the Smoke Grenade on the workbench, during a match.
--
-- The workbench's menu builds its tiles from a list per tab: the items, each with
-- a name, a picture, a price and a number. Buying sends that number to the match
-- script. We add one item at the end of the tab that has the Stun Grenade: a copy of
-- the Stun Grenade's, so the price is always the same, with the Smoke Grenade's name,
-- picture and limit, and a number of our own. Our script
-- (cursed_vanilla_plus_smoke_grenade_workbench.gsc) sells it.
--
-- The game numbers the items of all tabs in one row, by counting. So our item goes in
-- when all tabs are done; any earlier and the items of the next tabs would get a wrong number.
--
-- The hook on the game function is in cursed_vanilla_plus_menu_fixes_loader_post.lua.

do
  local SMOKE = "equip_smoke"
  local STUN = "equip_concussion"
  local OUR_NUMBER = 941                 -- the same as level.cvp_smoke_workbench_number in the script
  local MOST_YOU_CARRY = 2               -- the Stun Grenade's tile says 4; the game adds the Mule Kick augment itself
  local SMOKE_PICTURE = "sat_ui_icon_tactical_grenade_smoke"
  -- The game's text is about Multiplayer. The same text as in cursed_vanilla_plus_smoke_grenade_loadout_post.lua.
  local SMOKE_DESCRIPTION = "Deploys a smoke screen. Zombies lose track of you inside it, unless one is already next to you."

  -- The game's names, as hashes.
  local TAB_ITEMS = "0x3e7884bf4f412c6f"
  local ITEM = {
    ref = "0x5d3bf36cd0208187",
    name = GAME_NAMES.ITEM_NAME,
    short_name = "0x9a661bb517690f26",
    description = GAME_NAMES.DESCRIPTION,
    picture = GAME_NAMES.PICTURE,
    most_you_carry = "0x8b4fb25579c73f53",
    number = "0x30ba635b40657d07",
    number_in_tab = "0xb7f04639fd95bc39",
    has_line_before = "0xaafcc2d7201b71ae",
    needs_unlock = "0xc7679b40127480c8",
    shown_by_game_value = "0xbad3f6f2a679497d",
  }
  -- EQUIPMENT: (ref) -> the game's data of a piece of equipment
  local GET_EQUIPMENT_DATA = GAME_NAMES.GET_EQUIPMENT_DATA
  local DATA_NAME = GAME_NAMES.NAME

  local fix = {
    module_name = "PurchaseMenuUtils",
    function_hash = "0x249daa49174b1bec",   -- (menu) -> all its tabs, or the one tab of a menu without tabs
  }

  local function key(hash) return fix.game_hash("PushXHash", hash) end

  local function smoke_data()
    local equipment = rawget(_G, "EQUIPMENT")
    local succeeded, data = pcall(function() return equipment[key(GET_EQUIPMENT_DATA)](SMOKE) end)
    return succeeded and type(data) == "table" and data or {}
  end

  local function add_smoke(tab, log_line)
    local items = type(tab) == "table" and tab[key(TAB_ITEMS)] or nil
    if type(items) ~= "table" then return end
    local stun
    for _, item in ipairs(items) do
      if item[key(ITEM.ref)] == SMOKE then return end
      if item[key(ITEM.ref)] == STUN then stun = item end
    end
    if stun == nil then return end

    local smoke = {}
    for field, value in pairs(stun) do smoke[field] = value end
    local data = smoke_data()
    smoke[key(ITEM.ref)] = SMOKE
    smoke[key(ITEM.name)] = data[key(DATA_NAME)] or "Smoke Grenade"
    smoke[key(ITEM.short_name)] = smoke[key(ITEM.name)]
    smoke[key(ITEM.description)] = SMOKE_DESCRIPTION
    smoke[key(ITEM.picture)] = SMOKE_PICTURE
    smoke[key(ITEM.most_you_carry)] = MOST_YOU_CARRY
    smoke[key(ITEM.number)] = OUR_NUMBER
    smoke[key(ITEM.number_in_tab)] = #items + 1
    smoke[key(ITEM.has_line_before)] = true
    smoke[key(ITEM.needs_unlock)] = nil
    smoke[key(ITEM.shown_by_game_value)] = nil
    items[#items + 1] = smoke
    log_line("Smoke Grenade added as item " .. #items .. (data[key(DATA_NAME)] and "" or ", with our own name"))
  end

  function fix.change_answers(answers, log_line)
    local tabs = answers[1]
    if type(tabs) ~= "table" then return end
    if tabs[key(TAB_ITEMS)] ~= nil then
      add_smoke(tabs, log_line)
      return
    end
    for _, tab in ipairs(tabs) do add_smoke(tab, log_line) end
  end

  local fixes = rawget(_G, "CursedVanillaPlusMenuFixes")
  if type(fixes) ~= "table" then
    fixes = {}
    rawset(_G, "CursedVanillaPlusMenuFixes", fixes)
  end
  fixes["smoke workbench"] = fix
end
