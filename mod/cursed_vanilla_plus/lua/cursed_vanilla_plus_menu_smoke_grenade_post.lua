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
-- The hook on the game function is in cursed_vanilla_plus_menu_fix_runner_post.lua.

do
  local SMOKE = "equip_smoke"
  local STUN = "equip_concussion"
  local ZOMBIES_STUN_WEAPON = "sat_concussion_grenade_zm"
  -- The game's text is about Multiplayer ("blocks vision and automated targeting systems").
  local SMOKE_DESCRIPTION = "Deploys a smoke screen. Zombies lose track of you inside it, unless one is already next to you."

  -- The game's names, as hashes. EQUIPMENT:
  local EQUIPMENT_DATA = "0x15b97d8cf426b333"      -- (ref) -> the game's data of a piece of equipment
  local IS_EQUIPPED = "0xce030565af62a482"         -- (controller, ref) -> in the loadout being edited?
  -- Fields of that data:
  local DATA = {
    name = "0xc4bcadba8e631b86",
    picture = "0x2ab612888528489a",
    weapon = "0x84553caac3243e18",
    model = "0x9de543933e6e703a",
    order = "0xdb2ad75398f1bcbd",
    loot_number = "0x8028887f70bf5eba",
  }

  local fix = {
    module_name = "EQUIPMENT",
    function_hash = "0xaa07c09d38fa4e9e",   -- (controller) -> the list of the slot being edited
  }

  local function key(hash) return fix.game_hash("PushXHash", hash) end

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
    local data = equipment[key(EQUIPMENT_DATA)](SMOKE)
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
end
