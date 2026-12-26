-- Cursed Vanilla Plus: the name and colour of our ultra guns on the screen.
--
-- Our ultra guns from the Mystery Box (cursed_vanilla_plus_mystery_box_ultra_guns.gsc) are
-- Black Ops 6 guns that also exist as normal guns. The game knows no ultra version of them, so
-- it shows "XM4" for ours too, and a prompt in the colour of the normal gun. The user wants
-- (2026-12-21): the ultra XM4 is called Commando, and Predator once it is Pack-a-Punched; the
-- Maelstrom Unbalanced and Patch Pending, the Krig C Galil's Wrath and Lamentation II. The
-- normal guns keep their names. The names themselves stand in the script.
--
-- How:
--   1. The name beside the ammo is a text of the Zombies weapon corner, ZMHUDLoadoutWidget (found
--      2026-12-21; before we only followed the widget WeaponName, which this corner does not
--      have). The game writes the name into it
--      when the gun changes. We sit in front of that text's setText: with our gun in the
--      hands, our name goes in. If it is the ultra one, and which name it has now, comes from
--      our script (dvar CARRIED_DVAR). A check every CHECK_EVERY_MS corrects the text when that
--      arrives after the name.
--   2. The prompt of a gun in the box or on the ground is the widget ZMInteractiveLootCard. Its
--      title gets the same treatment, with the item you look at.
--   3. The prompt takes its colour from the item entry for "this gun at this rarity". For ultra
--      there is none and the game falls back to another rarity. We hand out that entry with
--      rarity 5 on it, so the game itself picks its red pictures.
--
-- Our script says which gun it is, in the dvar SWITCH_DVAR: "weapon;name;packed name", or empty
-- in every match without such a gun. Then nothing is changed.
--
-- Writes a log to cod25\poi_reg.log, lines "[cvp] ultra gun names: ...".

do
  ---------------------------------------------------------------------------
  -- Names in the game (all hashed: the real names come from the public dump
  -- of the game's screen files, the hashes are what the game uses)
  ---------------------------------------------------------------------------
  local SWITCH_DVAR = "cvp_ultra_gun_names"
  local CARRIED_DVAR = "cvp_ultra_gun_carried"      -- the name of the ultra gun you carry, or empty
  local WEAPON_CORNER_WIDGET = GAME_NAMES.WEAPON_CORNER_WIDGET -- ZMHUDLoadoutWidget: the weapon corner in Zombies
  local CORNER_NAME = "0x2989878a1c3a5cd1"          -- in it: the text with the gun's name
  -- Where the corner reads that name: steps from _DataSources
  local CORNER_NAME_SOURCE = { "0x08a25107b54a1a2f", "0x4580fab03b7eb9c0", "0xa55a4e6de0bb623a", GAME_NAMES.ITEM_NAME }
  local NAME_WIDGET = "0xc602170082c1a2ba"          -- WeaponName, in other HUDs; its text is a field with the same name
  local CARD_WIDGET = "0xe9b31c304386da44"          -- ZMInteractiveLootCard: the prompt of an item
  local CARD_TITLE = GAME_NAMES.HEADER           -- in it: the text with the item's name
  local ITEM_LOOKED_AT = "0x9196f372d8c10ca1"       -- Game: ( player ) -> the item of the prompt
  local ENTRY_FOR_RARITY = "0xa0065fcadf0733a5"     -- COMMON_ITEM: ( gun, rarity ) -> the item entry
  local ENTRY_RARITY = "0x63a56ef37819b0ca"         -- field of an item entry: its rarity
  local ULTRA = 5

  ---------------------------------------------------------------------------
  -- Timings and limits
  ---------------------------------------------------------------------------
  local CHECK_EVERY_MS = 100
  local MAX_KEPT_TEXTS = 20             -- of each kind; older ones are dropped
  local MAX_LOG_LINES = 60

  ---------------------------------------------------------------------------
  -- State. If this file runs again (UI reload), the old copy is undone first.
  ---------------------------------------------------------------------------
  local previous_copy = rawget(_G, "CursedVanillaPlusUltraGunNames")
  if type(previous_copy) == "table" and type(previous_copy.stop) == "function" then
    pcall(previous_copy.stop)
  end

  local state = {
    active = true,                      -- false once a newer copy of this file took over
    texts = {},                         -- { text, set, wanted_name, game_text, shown }
    log_lines = 0,
  }
  rawset(_G, "CursedVanillaPlusUltraGunNames", state)

  ---------------------------------------------------------------------------
  -- Small helpers (the same as in cursed_vanilla_plus_weapon_numeral_brightness_post.lua)
  ---------------------------------------------------------------------------
  -- The log is a file of its own, which may load after this one.
  local waiting_lines = {}
  local function log_line(message)
    if state.log_lines >= MAX_LOG_LINES then return end
    state.log_lines = state.log_lines + 1
    local menu_log = rawget(_G, "CursedVanillaPlusMenuLog")
    if menu_log == nil then
      waiting_lines[#waiting_lines + 1] = message
      return
    end
    for _, waiting in ipairs(waiting_lines) do menu_log.add_line("ultra gun names: " .. waiting) end
    waiting_lines = {}
    menu_log.add_line("ultra gun names: " .. message)
  end

  local function to_hash(name)
    local xhash = rawget(_G, "xhash")
    if type(xhash) ~= "function" then return nil end
    local succeeded, hash = pcall(xhash, name)
    if succeeded then return hash end
    return nil
  end

  local function get_field(object, name)
    if object == nil then return nil end
    local succeeded, value = pcall(function() return object[name] end)
    if succeeded and value ~= nil then return value end
    local hash = to_hash(name)
    if hash == nil then return nil end
    succeeded, value = pcall(function() return object[hash] end)
    if succeeded then return value end
    return nil
  end

  local function keep_all_results(...) return { count = select("#", ...), ... } end

  local function player_number()
    local number = 0
    pcall(function() number = get_field(rawget(_G, "Engine"), "GetFirstActiveController")() or 0 end)
    return number
  end

  local function read_value(source)
    if source == nil then return nil end
    local succeeded, value = pcall(function() return source:GetValue(player_number()) end)
    if succeeded then return value end
    return nil
  end

  ---------------------------------------------------------------------------
  -- Our gun, from the script: { weapon = "t10_..._mp", base = "t10_...", name, packed_name } or nil
  ---------------------------------------------------------------------------
  local our_gun
  local last_dvar = ""

  local function dvar_text(name)
    local xhashdvar = rawget(_G, "xhashdvar")
    local read_dvar = get_field(rawget(_G, "Dvar"), "GetDvarString")
    if type(xhashdvar) ~= "function" or type(read_dvar) ~= "function" then return "" end
    local succeeded, value = pcall(function() return read_dvar(xhashdvar(name)) end)
    return succeeded and type(value) == "string" and value or ""
  end

  local function read_our_gun()
    local value = dvar_text(SWITCH_DVAR)
    if value == last_dvar then return end
    last_dvar = value
    local weapon, name, packed_name = value:match("^([^;]+);([^;]+);([^;]+)$")
    our_gun = weapon and { weapon = weapon, base = weapon:gsub("_mp$", ""), name = name, packed_name = packed_name } or nil
    log_line(our_gun and ("on for " .. value) or "off")
  end

  local function is_our_weapon(full_name)
    return our_gun ~= nil and type(full_name) == "string" and full_name:sub(1, #our_gun.weapon) == our_gun.weapon
  end

  local function name_for(full_name, pap_level)
    local packed = (type(pap_level) == "number" and pap_level > 0) or full_name:find("_pack", 1, true) ~= nil
    return packed and our_gun.packed_name or our_gun.name
  end

  -- Our name for the gun in your hands, or nil when it is another gun or not ultra.
  local function name_in_hands()
    if our_gun == nil then return nil end
    local source = get_field(get_field(get_field(rawget(_G, "DataSources"), "alwaysLoaded"), "player"), "currentWeapon")
    local full_name = read_value(get_field(source, "name"))
    if not is_our_weapon(full_name) then return nil end
    local name = dvar_text(CARRIED_DVAR)
    return name ~= "" and name or nil
  end

  -- The name the game has for the gun in your hands now.
  local function game_name_in_corner()
    local source = rawget(_G, "_DataSources")
    for _, step in ipairs(CORNER_NAME_SOURCE) do source = get_field(source, step) end
    return read_value(source)
  end

  -- Our name for the item whose prompt shows, or nil.
  local function name_looked_at()
    if our_gun == nil then return nil end
    local read_item = get_field(rawget(_G, "Game"), ITEM_LOOKED_AT)
    if type(read_item) ~= "function" then return nil end
    local succeeded, item = pcall(read_item, player_number())
    if not succeeded or item == nil then return nil end
    local full_name = get_field(item, "customWeaponName")
    if not is_our_weapon(full_name) then return nil end
    local notes = get_field(item, "commonItemMetaData")
    if get_field(notes, "rarity") ~= ULTRA then return nil end
    return name_for(full_name, get_field(notes, "papLevel"))
  end

  ---------------------------------------------------------------------------
  -- 1. and 2. Sit in front of the texts that show a gun's name.
  ---------------------------------------------------------------------------
  -- first_text: what the game wrote before we came, if we can know it.
  local function follow_text(text, wanted_name, what, first_text)
    if text == nil then log_line(what .. ": text not found"); return end
    local set_text = get_field(text, "setText")
    if type(set_text) ~= "function" then log_line(what .. ": setText not found"); return end
    local entry = { text = text, set = set_text, wanted_name = wanted_name, what = what, game_text = first_text }
    local our_set_text = function(self, new_text, ...)
      if self ~= text or not state.active then return set_text(self, new_text, ...) end
      entry.game_text = new_text
      local succeeded, name = pcall(wanted_name)
      name = succeeded and name or nil
      entry.shown = name
      return set_text(self, name or new_text, ...)
    end
    if not pcall(function() text.setText = our_set_text end) then log_line(what .. ": could not follow the text"); return end
    entry.our_set_text = our_set_text
    -- Kept per kind: prompts are built again and again, and must not push out the name
    -- beside the ammo (third test, 2026-12-21).
    local of_this_kind, oldest = 0, nil
    for place, other in ipairs(state.texts) do
      if other.what == what then
        of_this_kind = of_this_kind + 1
        oldest = oldest or place
      end
    end
    if of_this_kind >= MAX_KEPT_TEXTS then table.remove(state.texts, oldest) end
    state.texts[#state.texts + 1] = entry
    if of_this_kind == 0 then log_line(what .. ": following its text") end
  end

  -- The rarity or the Pack-a-Punch level came later than the name, or the gun is gone.
  local function correct(entry)
    if entry.game_text == nil then return end      -- the game wrote no name yet
    local name = entry.wanted_name()
    if name ~= entry.shown then
      entry.shown = name
      pcall(entry.set, entry.text, name or entry.game_text, 0)
    end
    if name ~= nil and name ~= entry.logged then
      entry.logged = name
      log_line(entry.what .. " shows " .. name)
    end
  end

  local menu_builder, original_build, our_build

  local function hook_widget_builder()
    menu_builder = rawget(_G, "MenuBuilder")
    original_build = get_field(menu_builder, "BuildRegisteredType")
    if type(original_build) ~= "function" then original_build = nil; return end
    local corner_widget = tostring(to_hash(WEAPON_CORNER_WIDGET))
    local name_widget, card_widget = tostring(to_hash(NAME_WIDGET)), tostring(to_hash(CARD_WIDGET))
    our_build = function(widget_name, options, ...)
      local results = keep_all_results(original_build(widget_name, options, ...))
      if state.active and results[1] ~= nil then
        pcall(function()
          local built = tostring(widget_name)
          if built == corner_widget then
            follow_text(get_field(results[1], CORNER_NAME), name_in_hands, "name in the corner", game_name_in_corner())
          elseif built == name_widget then
            follow_text(get_field(results[1], NAME_WIDGET), name_in_hands, "name beside the ammo")
          elseif built == card_widget then
            follow_text(get_field(results[1], CARD_TITLE), name_looked_at, "prompt")
          end
        end)
      end
      return unpack(results, 1, results.count)
    end
    menu_builder.BuildRegisteredType = our_build
    log_line("ready")
  end

  ---------------------------------------------------------------------------
  -- 3. The item entry of our gun at ultra rarity, for the prompt's colour.
  ---------------------------------------------------------------------------
  local common_item, original_entry, our_entry

  local function hook_item_entries()
    common_item = rawget(_G, "COMMON_ITEM")
    original_entry = get_field(common_item, ENTRY_FOR_RARITY)
    if type(original_entry) ~= "function" then original_entry = nil; return end
    local logged = false
    our_entry = function(gun, rarity, ...)
      local entry = original_entry(gun, rarity, ...)
      if not state.active or our_gun == nil or rarity ~= ULTRA or entry == nil then return entry end
      local gun_name = tostring(gun)
      local ours = gun_name == our_gun.base or gun_name == our_gun.weapon
      if not logged then
        logged = true
        log_line("item entry asked for " .. gun_name .. " at ultra: " .. (ours and "ours" or "not ours"))
      end
      if not ours then return entry end
      -- Everything as in the game's entry, only the rarity is ultra.
      return setmetatable({ [to_hash(ENTRY_RARITY)] = ULTRA }, { __index = entry })
    end
    local succeeded = pcall(function() common_item[to_hash(ENTRY_FOR_RARITY)] = our_entry end)
    log_line(succeeded and "prompt colour ready" or "prompt colour: the game's table is locked")
  end

  ---------------------------------------------------------------------------
  -- Start, and undo (used when this file is loaded again)
  ---------------------------------------------------------------------------
  function state.stop()
    state.active = false
    if our_build ~= nil and menu_builder.BuildRegisteredType == our_build then
      menu_builder.BuildRegisteredType = original_build
    end
    pcall(function()
      local key = to_hash(ENTRY_FOR_RARITY)
      if our_entry ~= nil and common_item[key] == our_entry then common_item[key] = original_entry end
    end)
    for _, entry in ipairs(state.texts) do
      pcall(function()
        if entry.text.setText == entry.our_set_text then entry.text.setText = entry.set end
        if entry.shown ~= nil then entry.set(entry.text, entry.game_text, 0) end
      end)
    end
    state.texts = {}
  end

  -- A timer is an empty widget of our own.
  local timer = LUI.UIElement.new()
  LUI.GetRoot():addElement(timer)

  local last_error
  local function check_again()
    if not state.active then return end
    local succeeded, error_message = pcall(function()
      if original_build == nil then hook_widget_builder() end    -- these may come later than this file
      if original_entry == nil then hook_item_entries() end
      read_our_gun()
      for _, entry in ipairs(state.texts) do correct(entry) end
    end)
    if not succeeded and tostring(error_message) ~= last_error then
      last_error = tostring(error_message)
      log_line("ERROR " .. last_error)
    end
    timer:Wait(CHECK_EVERY_MS).onComplete = check_again
  end
  check_again()
end
