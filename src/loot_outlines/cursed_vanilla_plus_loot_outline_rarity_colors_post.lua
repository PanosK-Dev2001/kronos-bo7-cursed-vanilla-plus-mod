-- Cursed Vanilla Plus: dropped items get the outline of their rarity in Cursed Survival,
-- Rogue Run and Starting Room too, instead of a white one (the user, 2026-12-28).
--
-- The game has a setting that must be on for this. Its own Zombies playlists (standard,
-- Cursed, Survival, Directed) turn it on before the match. Kronos starts the three modes
-- above without a playlist, and turns it off for them. We turn it on again, after Kronos
-- wrote its settings and before the match starts.
--
-- We never put it back: Kronos sets it anew for every match it starts. A resumed match is
-- the exception, Kronos writes no settings there. So we turn it on for those as well.
--
-- How we found it: docs/NOTES.md, "White loot outlines". Log lines "[cvp] loot outlines: ..."
-- in cod25\poi_reg.log.

do
  ---------------------------------------------------------------------------
  -- Settings
  ---------------------------------------------------------------------------
  -- Kronos's names of the three modes it starts without a playlist of the game.
  local MODES_WITH_WHITE_OUTLINES = {
    local_zm_rb_r_mod_survival = "Cursed Survival",
    local_zm_rb_echo = "Rogue Run",
    local_zm_rb_startroom = "Starting Room",
  }
  local CHECK_EVERY_MS = 50       -- Kronos waits 500 ms between its settings and the start

  ---------------------------------------------------------------------------
  -- Names of the game and of Kronos
  ---------------------------------------------------------------------------
  -- The setting (dvar), without its 0x. Nobody knows its real name. The inventory reads it
  -- too, to find the colors of an item.
  local RARITY_COLORS_SETTING = "f7c13201f7e94b73"
  local ON = "1"
  local SETTING_EXISTS = "0xe1fab6d9a30481f8"     -- Dvar: (dvar) -> true or false
  local SETTING_AS_TEXT = "0x254084d7ca2317bb"    -- Dvar: (dvar) -> its value as text
  -- Kronos's global table about the match it is starting. Its field "request" is that match;
  -- request.written exists once Kronos wrote its settings.
  local KRONOS_MATCH_START = "LUMEN_ZM_LOCAL_START"

  ---------------------------------------------------------------------------
  -- State. If this file runs again (UI reload), the old copy is stopped first.
  ---------------------------------------------------------------------------
  local previous_copy = rawget(_G, "CursedVanillaPlusLootOutlines")
  if type(previous_copy) == "table" and type(previous_copy.stop) == "function" then
    pcall(previous_copy.stop)
  end

  local state = {
    active = true,
    handled_request = nil,      -- the match start we already looked at
    timer_number = 0,           -- only the newest timer runs
    checks = 0,
    checks_at_last_menu = -1,
  }
  rawset(_G, "CursedVanillaPlusLootOutlines", state)

  ---------------------------------------------------------------------------
  -- Helpers
  ---------------------------------------------------------------------------
  local function log_line(message)
    local menu_log = rawget(_G, "CursedVanillaPlusMenuLog")
    if menu_log ~= nil then menu_log.add_line("loot outlines: " .. message) end
  end

  -- The game keeps most functions under the hash of their name, some under the name itself.
  local function get_function(owner, name)
    if type(owner) ~= "table" then return nil end
    local found = rawget(owner, name)
    if found == nil then
      local succeeded, hash = pcall(function() return CLUA.PushXHash(name) end)
      if succeeded and hash ~= nil then found = rawget(owner, hash) end
    end
    if type(found) == "function" then return found end
    return nil
  end

  -- The setting's value as text, or nil when the game does not know it.
  local function read_setting()
    local settings = rawget(_G, "Dvar")
    local exists, as_text = get_function(settings, SETTING_EXISTS), get_function(settings, SETTING_AS_TEXT)
    if exists == nil or as_text == nil then return nil end
    local succeeded, value = pcall(function()
      local setting = CLUA.PushXHashDvar("0x" .. RARITY_COLORS_SETTING)
      if exists(setting) ~= true then return nil end
      return as_text(setting)
    end)
    if succeeded then return value end
    return nil
  end

  ---------------------------------------------------------------------------
  -- Turn the setting on
  ---------------------------------------------------------------------------
  local function turn_on_rarity_colors(request, mode_name)
    local run_command = get_function(rawget(_G, "Engine"), "ExecNow")
    if run_command == nil then
      log_line("ERROR: the game's ExecNow is missing, outlines stay white")
      return
    end
    local before = read_setting()
    -- "#x3" and the hash is how the game's console names a setting without a known name.
    local succeeded, problem = pcall(run_command, "set #x3" .. RARITY_COLORS_SETTING .. " " .. ON, request.controller or 0)
    if not succeeded then
      log_line("ERROR: " .. tostring(problem))
      return
    end
    log_line(mode_name .. ": rarity colors were " .. tostring(before) .. ", now " .. tostring(read_setting()))
  end

  local function check_match_start()
    local match_start = rawget(_G, KRONOS_MATCH_START)
    local request = type(match_start) == "table" and match_start.request or nil
    if type(request) ~= "table" or type(request.record) ~= "table" or request == state.handled_request then return end
    local mode_name = MODES_WITH_WHITE_OUTLINES[request.record.source_gametype]
    if mode_name ~= nil and request.written == nil then return end    -- too soon: Kronos would turn it off again
    state.handled_request = request
    if mode_name ~= nil then turn_on_rarity_colors(request, mode_name) end
  end

  ---------------------------------------------------------------------------
  -- Start. The menus can be rebuilt after a match, and our timer is gone then. So when the
  -- game builds a menu and nothing was checked since the menu before, we start a new timer.
  ---------------------------------------------------------------------------
  local menu_builder, original_build_menu, our_build_menu
  local hook_menu_builder

  local function start_timer()
    state.timer_number = state.timer_number + 1
    local this_timer = state.timer_number
    -- A timer is an empty widget of our own.
    local timer = LUI.UIElement.new()
    LUI.GetRoot():addElement(timer)
    local function check_again()
      if not state.active or state.timer_number ~= this_timer then return end
      if our_build_menu == nil then hook_menu_builder() end    -- MenuBuilder may come later than this file
      state.checks = state.checks + 1
      local succeeded, problem = pcall(check_match_start)
      if not succeeded then log_line("ERROR: " .. tostring(problem)) end
      timer:Wait(CHECK_EVERY_MS).onComplete = check_again
    end
    timer:Wait(CHECK_EVERY_MS).onComplete = check_again
  end

  hook_menu_builder = function()
    menu_builder = rawget(_G, "MenuBuilder")
    original_build_menu = type(menu_builder) == "table" and menu_builder.buildMenu or nil
    if type(original_build_menu) ~= "function" then return end
    our_build_menu = function(...)
      if state.active then
        if state.checks == state.checks_at_last_menu then pcall(start_timer) end
        state.checks_at_last_menu = state.checks
      end
      return original_build_menu(...)
    end
    menu_builder.buildMenu = our_build_menu
  end

  -- Undo (used when this file is loaded again)
  function state.stop()
    state.active = false
    if our_build_menu ~= nil and menu_builder.buildMenu == our_build_menu then menu_builder.buildMenu = original_build_menu end
  end

  hook_menu_builder()
  start_timer()
end
