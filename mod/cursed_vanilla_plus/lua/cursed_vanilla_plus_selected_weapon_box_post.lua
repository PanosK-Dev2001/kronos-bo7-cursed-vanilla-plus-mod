-- Cursed Vanilla Plus: the selected numeral box beside the ammo while a gun is in the
-- Pack-a-Punch machine of Mister Peeks Mayhem.
--
-- Beside the ammo the game draws a box for each gun: I, II and, with Mule Kick, III. The
-- box of the gun in your hands is lit. Which one that is, is one value of the game,
-- SELECTED_BOX_PATH: 1, 2 or 3, and 0 when you hold no gun.
--
-- The bug (the user, 2026-12-25): the game counts the guns you have now. With gun 1 in the
-- machine, gun 2 counts as the first one, so box I lit up instead of box II.
--
-- What we do: our script (scripts/cursed_vanilla_plus_pack_a_punch_fix.gsc) knows the real
-- place of the gun in your hands and puts it in the dvar BOX_DVAR while a gun is missing.
-- When the game's value is another one, we write the right one into it; every part of the
-- HUD that follows the value then moves by itself. 0 in the dvar = we do nothing.
--
-- Writes a log to cod25\poi_reg.log, lines "[cvp] selected weapon box: ...".

do
  local BOX_DVAR = "cvp_selected_box"
  -- Names in the game's screen files, as hashes. _DataSources . hud . <weapons> . <current weapon> . <its place>
  local SELECTED_BOX_PATH = {
    "0x95ee2f82995715a1", "0x331408192fb5b5c6", "0xe19ec7d571176e5f", "0x94a506bb1bf31add",
  }
  local CHECK_EVERY_MS = 30              -- short: a wrong box should not be seen
  local MAX_LOG_LINES = 100

  -- One table for every copy of this file: a copy loaded again takes over.
  local previous_copy = rawget(_G, "CursedVanillaPlusSelectedWeaponBox")
  if type(previous_copy) == "table" then previous_copy.active = false end
  local state = { active = true, log_lines = 0, waiting_lines = {}, logged_errors = {} }
  rawset(_G, "CursedVanillaPlusSelectedWeaponBox", state)

  ---------------------------------------------------------------------------
  -- Small helpers
  ---------------------------------------------------------------------------
  -- The log is a file of its own, which may load after this one: lines wait for it.
  local function log_line(message)
    if state.log_lines >= MAX_LOG_LINES then return end
    state.log_lines = state.log_lines + 1
    table.insert(state.waiting_lines, "selected weapon box: " .. message)
    local menu_log = rawget(_G, "CursedVanillaPlusMenuLog")
    if menu_log == nil then return end
    for _, waiting in ipairs(state.waiting_lines) do menu_log.add_line(waiting) end
    state.waiting_lines = {}
  end

  local function get_field(object, name)
    local succeeded, value = pcall(function() return object[name] end)
    if succeeded and value ~= nil then return value end
    succeeded, value = pcall(function() return object[rawget(_G, "xhash")(name)] end)
    return succeeded and value or nil
  end

  local function player_number()
    local succeeded, number = pcall(function() return get_field(rawget(_G, "Engine"), "GetFirstActiveController")() end)
    return succeeded and number or 0
  end

  -- 1, 2 or 3, or nil when the game may choose itself.
  local function wanted_box()
    local read_dvar = get_field(rawget(_G, "Dvar"), "GetDvarString")
    local succeeded, text = pcall(function() return read_dvar(rawget(_G, "xhashdvar")(BOX_DVAR)) end)
    local box = succeeded and tonumber(text) or nil
    if box == 1 or box == 2 or box == 3 then return box end
    return nil
  end

  ---------------------------------------------------------------------------
  -- Correct the game's value
  ---------------------------------------------------------------------------
  local function correct_selected_box()
    local box = wanted_box()
    if box ~= state.last_wanted then
      state.last_wanted = box
      log_line(box and ("the gun in your hands has box " .. box) or "left to the game")
    end
    if box == nil then return end
    local source = rawget(_G, "_DataSources")
    for _, hash in ipairs(SELECTED_BOX_PATH) do source = get_field(source, hash) end
    if source == nil then error("the game's value was not found") end
    local player = player_number()
    local game_box = source:GetValue(player)
    -- 0: no gun in the hands (yet), then no box is lit.
    if type(game_box) ~= "number" or game_box == 0 or game_box == box then return end
    source:SetValue(player, box)
    log_line("the game selected box " .. game_box .. ", now " .. tostring(source:GetValue(player)))
  end

  -- A timer is an empty widget of our own.
  local timer = LUI.UIElement.new()
  LUI.GetRoot():addElement(timer)
  local function check_again()
    if not state.active then return end
    local succeeded, error_message = pcall(correct_selected_box)
    if not succeeded and not state.logged_errors[tostring(error_message)] then
      state.logged_errors[tostring(error_message)] = true
      log_line("ERROR " .. tostring(error_message))
    end
    timer:Wait(CHECK_EVERY_MS).onComplete = check_again
  end
  log_line("ready")
  check_again()
end
