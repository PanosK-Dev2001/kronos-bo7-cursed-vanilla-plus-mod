-- Cursed Vanilla Plus: the Smoke Grenade in the tactical list of the Zombies loadout.
--
-- One game function builds the list the tactical and lethal pickers show. It leaves
-- the Smoke Grenade out in Zombies, because its Zombies data misses the mark
-- "show in the menu". The match itself accepts it. We add it to the list, at the
-- place its own order number gives it.
--
-- Only where the Stun Grenade in the list is the Zombies one, so the lists of
-- Multiplayer and Warzone stay as they are. Where the game locks the tactical slot
-- (Cursed), it stays locked.
--
-- The panel with an item's details does not use that list for the description. In the
-- tactical picker it reads the text out of the item's data. Other screens ask one of two
-- functions, one for equipment and one for any item. For the Smoke Grenade we give our
-- own text in all three, also only with the Zombies equipment.
--
-- The hooks on the game functions are in cursed_vanilla_plus_menu_fixes_loader_post.lua.

do
  local SMOKE = "equip_smoke"
  local STUN = "equip_concussion"
  local ZOMBIES_STUN_WEAPON = "sat_concussion_grenade_zm"
  -- The game's text is about Multiplayer ("blocks vision and automated targeting systems").
  local SMOKE_DESCRIPTION = "Deploys a smoke screen. Zombies lose track of you inside it, unless one is already next to you."

  -- The game's names, as hashes. EQUIPMENT:
  local GET_EQUIPMENT_DATA = GAME_NAMES.GET_EQUIPMENT_DATA -- (ref) -> the game's data of a piece of equipment
  local IS_EQUIPPED = "0xce030565af62a482"         -- (controller, ref) -> in the loadout being edited?
  -- Fields of that data (the Stun Grenade's weapon also tells us we have the Zombies equipment):
  local DATA = {
    name = GAME_NAMES.NAME,
    picture = GAME_NAMES.PICTURE,
    weapon = "0x84553caac3243e18",
    model = "0x9de543933e6e703a",
    order = "0xdb2ad75398f1bcbd",
    loot_number = GAME_NAMES.LOOT_ID,
  }

  local fix = {
    module_name = "EQUIPMENT",
    function_hash = GAME_NAMES.GET_EQUIPMENT_LIST, -- (controller) -> the list of the slot being edited
  }

  -- The descriptions, see the top of this file.
  local equipment_text = {
    module_name = "EQUIPMENT",
    function_hash = "0x2792b7f52ad7cc62",   -- (ref, game mode or nothing) -> the description
  }
  local item_text = {
    module_name = "LOOT",
    function_hash = "0x5417e90e7479211a",   -- (kind, ref, loot number, game mode or nothing) -> the description
  }
  local data_text = {
    module_name = "LOOT",
    function_hash = "0x8aed306887947ea1",   -- (controller, the item's data) -> the description
  }

  local function key(hash) return rawget(_G, "CLUA").PushXHash(hash) end

  local function is_zombies_smoke(ref, game_mode)
    if ref ~= SMOKE then return false end
    local stun = rawget(_G, "EQUIPMENT")[key(GET_EQUIPMENT_DATA)](STUN, game_mode)
    return type(stun) == "table" and stun[key(DATA.weapon)] == ZOMBIES_STUN_WEAPON
  end

  function equipment_text.change_answers(answers, log_line, ref, game_mode)
    if not is_zombies_smoke(ref, game_mode) then return end
    answers[1] = SMOKE_DESCRIPTION
    log_line("our description shown")
  end

  function item_text.change_answers(answers, log_line, _, ref, _, game_mode)
    if not is_zombies_smoke(ref, game_mode) then return end
    answers[1] = SMOKE_DESCRIPTION
    log_line("our description shown")
  end

  -- Here we only get the item's data, so its weapon has to tell us it is the Smoke Grenade.
  function data_text.change_answers(answers, log_line, _, item_data)
    local weapon = type(item_data) == "table" and item_data[key(DATA.weapon)]
    if not weapon then return end
    local smoke_data = rawget(_G, "EQUIPMENT")[key(GET_EQUIPMENT_DATA)](SMOKE)
    if type(smoke_data) ~= "table" or smoke_data[key(DATA.weapon)] ~= weapon then return end
    if not is_zombies_smoke(SMOKE) then return end
    answers[1] = SMOKE_DESCRIPTION
    log_line("our description shown")
  end

  function fix.change_answers(answers, log_line, controller)
    local list = answers[1]
    if type(list) ~= "table" then return end
    local stun
    for _, entry in ipairs(list) do
      if entry.ref == SMOKE then return end
      if entry.ref == STUN then stun = entry end
    end
    if stun == nil then return end                      -- the lethal list
    if stun.useWeapon ~= ZOMBIES_STUN_WEAPON then
      log_line("left alone, not the Zombies list: " .. tostring(stun.useWeapon))
      return
    end

    local equipment = rawget(_G, "EQUIPMENT")
    local data = equipment[key(GET_EQUIPMENT_DATA)](SMOKE)
    if type(data) ~= "table" then
      log_line("no data of the Smoke Grenade")
      return
    end
    local smoke = {}
    for field, value in pairs(stun) do smoke[field] = value end
    smoke.ref = SMOKE
    smoke.nameRef = data[key(DATA.name)] or "Smoke Grenade"
    smoke.desc = SMOKE_DESCRIPTION
    smoke.image = data[key(DATA.picture)] or ""
    smoke.useWeapon = data[key(DATA.weapon)] or ""
    smoke.model = data[key(DATA.model)] or ""
    smoke.uiOrder = data[key(DATA.order)] or 0
    smoke.order = tonumber(smoke.uiOrder) or 0
    smoke.lootID = data[key(DATA.loot_number)] or stun.lootID
    smoke.isEquipped = equipment[key(IS_EQUIPPED)](controller, SMOKE)
    smoke.isRestricted = false
    smoke.isUnlocked = true
    smoke.unlockCriteria = nil

    -- The list goes by order number, with the locked ones at the end.
    local place = #list + 1
    for position, entry in ipairs(list) do
      if not entry.isUnlocked or entry.isRestricted or (tonumber(entry.order) or 0) > smoke.order then
        place = position
        break
      end
    end
    table.insert(list, place, smoke)
    log_line("Smoke Grenade added at place " .. place .. " of " .. #list)
  end

  local fixes = rawget(_G, "CursedVanillaPlusMenuFixes")
  if type(fixes) ~= "table" then
    fixes = {}
    rawset(_G, "CursedVanillaPlusMenuFixes", fixes)
  end
  fixes["smoke loadout"] = fix
  fixes["smoke equipment text"] = equipment_text
  fixes["smoke item text"] = item_text
  fixes["smoke picker text"] = data_text
end
