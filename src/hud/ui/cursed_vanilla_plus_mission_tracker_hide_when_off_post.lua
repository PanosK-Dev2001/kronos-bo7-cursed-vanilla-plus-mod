-- Cursed Vanilla Plus: the Mission Tracker setting is kept in Zombies matches.
--
-- The HUD settings have "Mission Tracker" On / Off. In a Zombies match the quest tracker
-- on the left (and its splash, shown when a quest step changes) follow one value of the
-- game, ALLOWED_PATH: true with the setting On (and always in Directed, which forces it),
-- false with it Off. Both widgets hide themselves when that value changes to false.
--
-- The bug (user, 2026-12-21): with the setting Off the tracker still showed in a match, until
-- you switched it On and Off again. The value was false the whole match (seen in the log),
-- but at the start of every Zombies match the HUD plays an intro: it shows each listed widget
-- and fades its parts in. The quest tracker and its splash are on that list, and the intro
-- does not ask the setting. The value never changes afterwards, so nothing hides them again;
-- switching the setting is a change, which is why that helped.
--
-- This file catches both widgets when the game builds them. While the value is false it keeps
-- the widget itself see-through (alpha 0): the intro only animates the parts inside it. When the
-- value is true again it gives the widget its own alpha back. In every Zombies mode except Directed:
-- there the tracker always stays on (the user, 2026-12-21), so this file never hides it, nor when it
-- cannot tell the mode.
--
-- Log lines "[cvp] mission tracker: ..." in cod25\poi_reg.log (lines written before the log
-- file is ready wait for it).

do
  local CHECK_EVERY_MS = 100              -- short: the intro starts some seconds into the match
  local MAX_LOG_LINES = 40

  -- Names in the game's screen files, as hashes:
  local TRACKER_WIDGETS = {
    "0x5985ec6e703283a7",                 -- ZMQuestTrackingWidget: the quest tracker on the left
    "0x50d71334f6777714",                 -- ZMQuestTrackingSplashWidget: its splash on a new quest step
  }
  local ALLOWED_PATH = {                  -- _DataSources . zm . <quests>: the tracker is allowed (setting On, or Directed)
    "0x08f73707b5922e00", "0x95ee2f82995715a1", "0x1b4410b3fe3102ca", "0x9c41304e1a49a6bf", "0xef49e4376f2fa46c",
  }
  local IS_DIRECTED = "0x6522dee3cc14ee84"   -- CONDITIONS: () -> the match is Directed (game type zm_guided)
  local GAME_TYPE = "0x0c37e66052207fed"     -- Game: () -> the game type, such as zm_rb
  local DIRECTED_GAME_TYPE = "zm_guided"     -- its hash 0x16d85a674413b1f5

  -- One table for every copy of this file: a copy loaded again takes over.
  local previous_copy = rawget(_G, "CursedVanillaPlusMissionTracker")
  if type(previous_copy) == "table" and type(previous_copy.stop) == "function" then
    pcall(previous_copy.stop)
  end
  local state = {
    active = true,
    trackers = {},                        -- by widget and player: { widget, player, own_alpha = nil or the alpha we took away }
    log_lines = 0,
    waiting_lines = {},
    logged_errors = {},
  }
  rawset(_G, "CursedVanillaPlusMissionTracker", state)

  ---------------------------------------------------------------------------
  -- Small helpers
  ---------------------------------------------------------------------------
  -- The log is a file of its own, which may load after this one: lines wait for it.
  local function write_waiting_lines()
    local menu_log = rawget(_G, "CursedVanillaPlusMenuLog")
    if menu_log == nil or #state.waiting_lines == 0 then return end
    for _, waiting in ipairs(state.waiting_lines) do menu_log.add_line(waiting) end
    state.waiting_lines = {}
  end

  local function log_line(message)
    if state.log_lines >= MAX_LOG_LINES then return end
    state.log_lines = state.log_lines + 1
    table.insert(state.waiting_lines, "mission tracker: " .. message)
    write_waiting_lines()
  end

  local function key(hash) return rawget(_G, "CLUA").PushXHash(hash) end

  local function keep_all_results(...) return { count = select("#", ...), ... } end

  -- true, false, or nil when it cannot be read (then the widget is left alone).
  local function tracker_allowed(player)
    local source = rawget(_G, "_DataSources")
    for _, hash in ipairs(ALLOWED_PATH) do source = source[key(hash)] end
    local value = source:GetValue(player)
    if type(value) == "boolean" then return value end
    return nil
  end

  -- Directed always keeps its tracker (the user, 2026-12-21). true, false, or nil when it cannot be told.
  local function is_directed()
    local succeeded, answer = pcall(function() return rawget(_G, "CONDITIONS")[key(IS_DIRECTED)]() end)
    if succeeded and type(answer) == "boolean" then return answer end
    local game_type
    succeeded, game_type = pcall(function() return tostring(rawget(_G, "Game")[key(GAME_TYPE)]()) end)
    if not succeeded or game_type == nil or game_type == "nil" then return nil end
    return game_type == DIRECTED_GAME_TYPE or game_type:find("16d85a674413b1f5", 1, true) ~= nil
  end

  ---------------------------------------------------------------------------
  -- 1. Catch the two widgets when the game builds them. Every widget built by
  -- name goes through MenuBuilder.BuildRegisteredType.
  ---------------------------------------------------------------------------
  local menu_builder, original_build, our_build

  local function hook_widget_builder()
    menu_builder = rawget(_G, "MenuBuilder")
    if menu_builder == nil or type(menu_builder.BuildRegisteredType) ~= "function" then return end
    original_build = menu_builder.BuildRegisteredType
    local wanted = {}
    for _, hash in ipairs(TRACKER_WIDGETS) do wanted[tostring(key(hash))] = true end
    our_build = function(widget_name, options, ...)
      local results = keep_all_results(original_build(widget_name, options, ...))
      if state.active and results[1] ~= nil and wanted[tostring(widget_name)] then
        local player = type(options) == "table" and options.controllerIndex or 0
        -- One of each per HUD: a new one replaces the one of an earlier match.
        state.trackers[tostring(widget_name) .. " " .. tostring(player)] = { widget = results[1], player = player }
        log_line("quest tracker built: " .. tostring(widget_name))
      end
      return unpack(results, 1, results.count)
    end
    menu_builder.BuildRegisteredType = our_build
    log_line("ready")
  end

  ---------------------------------------------------------------------------
  -- 2. Keep them hidden while the setting is Off
  ---------------------------------------------------------------------------
  local function follow_setting(tracker)
    -- In Directed, or when we cannot tell, the tracker is never hidden by us.
    local directed = is_directed()
    if directed ~= state.last_directed then
      state.last_directed = directed
      log_line("Directed: " .. tostring(directed) .. (directed == false and "" or ", the tracker is left to the game"))
    end
    local allowed = true
    if directed == false then allowed = tracker_allowed(tracker.player) end
    if allowed == false then
      local alpha = tracker.widget:GetAlpha()
      if alpha == 0 then return end
      -- Every time, not once: the game may show it again.
      if tracker.own_alpha == nil then
        tracker.own_alpha = alpha
        log_line("hidden, the setting is Off: " .. tostring(tracker.widget.id))
      end
      tracker.widget:SetAlpha(0, 0)
    elseif allowed == true and tracker.own_alpha ~= nil then
      tracker.widget:SetAlpha(tracker.own_alpha, 0)
      tracker.own_alpha = nil
      log_line("given back, the setting is On: " .. tostring(tracker.widget.id))
    end
  end

  local function run(step, ...)
    local succeeded, error_message = pcall(step, ...)
    if succeeded or state.logged_errors[tostring(error_message)] then return end
    state.logged_errors[tostring(error_message)] = true
    log_line("ERROR: " .. tostring(error_message))
  end

  ---------------------------------------------------------------------------
  -- Start, and undo (used when this file is loaded again)
  ---------------------------------------------------------------------------
  function state.stop()
    state.active = false
    if our_build ~= nil and menu_builder.BuildRegisteredType == our_build then
      menu_builder.BuildRegisteredType = original_build
    end
  end

  -- A timer is an empty widget of our own.
  local timer = LUI.UIElement.new()
  LUI.GetRoot():addElement(timer)
  local function check_again()
    if not state.active then return end
    if our_build == nil then run(hook_widget_builder) end    -- MenuBuilder may come later than this file
    for _, tracker in pairs(state.trackers) do run(follow_setting, tracker) end
    pcall(write_waiting_lines)
    timer:Wait(CHECK_EVERY_MS).onComplete = check_again
  end
  check_again()
end
