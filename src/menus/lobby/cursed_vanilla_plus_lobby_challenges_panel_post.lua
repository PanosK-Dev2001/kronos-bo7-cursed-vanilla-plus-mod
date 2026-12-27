-- Cursed Vanilla Plus: the challenges panel of Zombies, on the PLAY tab, in the lobby where a
-- match is about to begin and in the pause menu (2026-12-20).
--
-- Two changes:
--   1. NO WEEKLY PAGE: the panel shows one page at a time (daily challenges, weekly
--      challenges, ...) and "Next" goes to the next one. The weekly page is left out. The
--      panel puts its pages in a list a moment after it was built, in a function it hands
--      to the game to run later. The weekly page goes in when the game's condition "weekly
--      challenges are on" says yes. We wrap that one function: while it runs, the
--      condition says no. Everywhere else the condition stays as it is.
--   2. NO EMPTY SPACE: the box around a page is as high as the page says it is. The daily
--      page always says 430, but its rows end at about 344. We measure where the last row
--      ends and give the box that height, plus the same space as above the first row. The
--      game moves the buttons under the box along.
--
-- The PLAY tab has its own widget in Zombies (ZMPlayMenu). The match lobby (LobbyPlayTab) and
-- the pause menu (GlobalPanelBase) are shared with Multiplayer, so there we ask the game for
-- the mode. Only Zombies: Multiplayer has the same panel and keeps all of it.
--
-- The hooks on the game functions are in cursed_vanilla_plus_menu_fixes_loader_post.lua.
-- Log lines "[cvp] challenges panel: ..." in cod25\poi_reg.log.

do
  ---------------------------------------------------------------------------
  -- Settings
  ---------------------------------------------------------------------------
  local HIDE_WEEKLY_PAGE = true
  local FIT_BOX_TO_DAILY_ROWS = true
  local FIRST_HEIGHT = 358                                -- before the rows could be measured: right for four rows (log, 2026-12-20)
  local CHECK_EVERY_MS, SLOW_CHECK_EVERY_MS = 100, 1000   -- the rows may come a little later than the page
  local FAST_CHECKS = 30                                  -- 3 seconds, then slowly
  local MAX_CHANGES = 20                                  -- for each time the page shows; then we leave the box
  local SMALL_DIFFERENCE = 1.5
  local STANDS_STILL = 0.1                                -- the box moved less than this since the last check
  local MAX_ROWS = 20                                     -- safety stop when going through the rows

  ---------------------------------------------------------------------------
  -- Names in the game (hashes)
  ---------------------------------------------------------------------------
  local PLAY_TAB_WIDGET = GAME_NAMES.PLAY_TAB_WIDGET -- ZMPlayMenu: the PLAY tab of the Zombies lobby
  local CHALLENGES_PANEL = GAME_NAMES.CHALLENGES_PANEL -- ChallengePlaylistContainer: its id, and the field of the tab it is in
  local DAILY_PAGE = "0x54a9060fff3b97eb"          -- ChallengesDailyCore: the id of the daily page
  local WEEKLY_PAGE = "0x8843477f2e779b31"         -- WeeklyChallengesSlide: in the panel when the game builds all pages at once
  local BOX = "0x3fc85cd08d4bc988"                 -- in the panel: the box around the page
  local ROWS = "0x7214997f83f34938"                -- in the daily page: the list of rows
  local RUN_LATER = "0xe63f17cb67ff4bed"           -- in WEAPON: ( widget, function, milliseconds )
  local ARE_WEEKLY_CHALLENGES_ON = "0xf6b62727dc4f49ec"   -- in CONDITIONS
  local IS_ZOMBIES = GAME_NAMES.IS_ZOMBIES                -- in GameModesUtils: is the chosen mode a Zombies one?

  local function name_hash(name) return rawget(_G, "CLUA").PushXHash(name) end

  -- The most values a method of the game gives back: a rectangle has four.
  local MAX_RESULTS = 4

  local function call_method(object, method_name, ...)
    local succeeded, method = pcall(function() return object[method_name] end)
    if not succeeded or type(method) ~= "function" then return nil end
    local results = { pcall(method, object, ...) }
    if results[1] then return unpack(results, 2, 1 + MAX_RESULTS) end
    return nil
  end

  -- The widget's rectangle on the screen, or nil while it has none.
  local function measure(widget)
    local left, top, right, bottom = call_method(widget, "getCurrentGlobalRect")
    if type(left) ~= "number" or type(top) ~= "number" or type(right) ~= "number" or type(bottom) ~= "number" then return nil end
    if right - left < 1 or bottom - top < 1 then return nil end
    return { left = left, top = top, right = right, bottom = bottom }
  end

  local fixes = rawget(_G, "CursedVanillaPlusMenuFixes")
  if type(fixes) ~= "table" then
    fixes = {}
    rawset(_G, "CursedVanillaPlusMenuFixes", fixes)
  end

  ---------------------------------------------------------------------------
  -- 1. No weekly page
  ---------------------------------------------------------------------------
  local is_our_panel_being_built = false                  -- a panel of Zombies
  local our_panels = setmetatable({}, { __mode = "k" })   -- the panels we change: panel -> true once its box is watched
  local watch_box                                         -- function( panel, log_line ), in part 2

  -- The same function, but "weekly challenges are on" says no while it runs.
  local function without_weekly_page(add_pages, log_line)
    return function(panel, ...)
      local conditions, condition = rawget(_G, "CONDITIONS"), name_hash(ARE_WEEKLY_CHALLENGES_ON)
      local game_condition = conditions[condition]
      conditions[condition] = function() return false end
      local succeeded, error_message = pcall(add_pages, panel, ...)
      conditions[condition] = game_condition
      if not succeeded then error(error_message, 0) end
      call_method(panel[name_hash(WEEKLY_PAGE)], "SetVisible", false)
      log_line("weekly page left out")
    end
  end

  local pages_fix = { module_name = "WEAPON", function_hash = RUN_LATER }
  -- inputs: widget, function, milliseconds.
  function pages_fix.change_inputs(inputs, log_line)
    local panel = inputs[1]
    if panel == nil or panel.id ~= name_hash(CHALLENGES_PANEL) or type(inputs[2]) ~= "function" then return end
    if not is_our_panel_being_built and not our_panels[panel] then return end
    -- Now, not when the tab is ready: once the weapon data is there the game does not wait
    -- but runs the function at once, and that sets the height of the box too.
    watch_box(panel, log_line)
    if HIDE_WEEKLY_PAGE then inputs[2] = without_weekly_page(inputs[2], log_line) end
  end
  fixes["challenges panel: pages"] = pages_fix

  ---------------------------------------------------------------------------
  -- 2. The box as high as the rows
  ---------------------------------------------------------------------------
  -- The height found last, used at once when the daily page shows. Without a first one the
  -- box showed at the game's 430 for a moment when the menu opened (the user, 2026-12-20).
  local last_height = FIRST_HEIGHT

  -- The height (bottom edge, counted from the top of the panel) that leaves as much space
  -- under the last row as above the first, the number of rows, and the height the box
  -- really has now. nil while that can't be measured.
  local function height_for_rows(panel, page)
    local box = panel[name_hash(BOX)]
    local box_rectangle, place = measure(box), call_method(box, "GetAnchorsAndPosition")
    if box_rectangle == nil or type(place) ~= "table" or type(place.top) ~= "number"
      or type(place.left) ~= "number" or type(place.right) ~= "number" or place.right - place.left < 1 then return nil end
    local scale = (box_rectangle.right - box_rectangle.left) / (place.right - place.left)   -- the screen may scale the menu
    local first_top, last_bottom, count = nil, nil, 0
    local row = call_method(page[name_hash(ROWS)], "getFirstChild")
    while row ~= nil and count < MAX_ROWS do
      local rectangle = measure(row)
      if rectangle ~= nil then
        first_top = math.min(first_top or rectangle.top, rectangle.top)
        last_bottom = math.max(last_bottom or rectangle.bottom, rectangle.bottom)
        count = count + 1
      end
      row = call_method(row, "getNextSibling")
    end
    if count < 2 then return nil end    -- no rows yet
    local space_above = first_top - box_rectangle.top
    if space_above < 0 then return nil end
    return place.top + (last_bottom - box_rectangle.top + space_above) / scale, count,
      place.top + (box_rectangle.bottom - box_rectangle.top) / scale
  end

  local function fit_box(panel, log_line)
    local game_update_height = panel.UpdateContainerHeight
    if type(game_update_height) ~= "function" then log_line("box: no height function") return end
    local daily_page, seen_height, checks, changes = nil, nil, 0, 0
    local timer, is_checking = nil, false

    -- The game only asks the page for its rectangle: we answer with the height we want.
    local function set_height(new_height)
      game_update_height(panel, { getLocalRect = function() return 0, 0, 0, new_height end })
    end

    local function check()
      if daily_page == nil then return end
      checks = checks + 1
      local new_height, rows, box_height = height_for_rows(panel, daily_page)
      local _, page_top, _, page_bottom = call_method(daily_page, "getLocalRect")
      local game_height = type(page_top) == "number" and type(page_bottom) == "number" and math.abs(page_bottom - page_top) or nil
      if new_height ~= nil and game_height ~= nil then
        new_height = math.min(new_height, game_height)    -- never higher than the game has it
        -- The game slides the box to a new height: wait until it stands still.
        local is_still = seen_height ~= nil and math.abs(box_height - seen_height) < STANDS_STILL
        seen_height = box_height
        if is_still and changes < MAX_CHANGES and math.abs(new_height - box_height) > SMALL_DIFFERENCE then
          changes = changes + 1
          set_height(new_height)
          last_height = new_height
          log_line(string.format("box was %.0f high, now %.0f for %d rows", box_height, new_height, rows))
        end
      end
    end

    local function keep_checking()
      local succeeded, error_message = pcall(check)
      if not succeeded then log_line("ERROR in the box: " .. tostring(error_message)) end
      is_checking = succeeded and daily_page ~= nil
      if not is_checking then return end
      timer:Wait(checks < FAST_CHECKS and CHECK_EVERY_MS or SLOW_CHECK_EVERY_MS).onComplete = keep_checking
    end

    -- The game calls this at every change of page, with the new page.
    panel.UpdateContainerHeight = function(self, page, ...)
      if page == nil or page.id ~= name_hash(DAILY_PAGE) then
        daily_page = nil
        return game_update_height(self, page, ...)
      end
      daily_page, seen_height, checks, changes = page, nil, 0, 0
      set_height(last_height)
      if is_checking then return end    -- the checks of last time still run and take this page
      is_checking = true
      -- An empty widget of our own in the panel: it goes when the panel goes.
      if timer == nil then
        timer = LUI.UIElement.new()
        panel:addElement(timer)
      end
      timer:Wait(CHECK_EVERY_MS).onComplete = keep_checking
    end
    log_line("box: ready")
  end

  watch_box = function(panel, log_line)
    if not FIT_BOX_TO_DAILY_ROWS or our_panels[panel] then our_panels[panel] = true return end
    our_panels[panel] = true
    fit_box(panel, log_line)
  end

  local tab_fix = {
    module_name = "MenuBuilder",
    function_name = "BuildRegisteredType",   -- builds every widget of the game: (type, options) -> the widget
    only_for = PLAY_TAB_WIDGET,
  }
  function tab_fix.before_call() is_our_panel_being_built = true end
  -- answers: the new PLAY tab.
  function tab_fix.change_answers(answers, log_line)
    is_our_panel_being_built = false
    local panel = answers[1] and answers[1][name_hash(CHALLENGES_PANEL)]
    if panel == nil then log_line("no challenges panel on this tab") return end
    watch_box(panel, log_line)    -- normally done already, when its pages went in
  end
  fixes["challenges panel"] = tab_fix

  -- Every other place: the panel itself, when the chosen mode is a Zombies one.
  local function is_zombies()
    return rawget(_G, "GameModesUtils")[name_hash(IS_ZOMBIES)]() == true
  end

  local panel_fix = { module_name = "MenuBuilder", function_name = "BuildRegisteredType", only_for = CHALLENGES_PANEL }
  function panel_fix.before_call()
    if is_zombies() then is_our_panel_being_built = true end
  end
  -- answers: the new panel.
  function panel_fix.change_answers(answers, log_line)
    if not is_zombies() then return end
    is_our_panel_being_built = false
    if answers[1] == nil then log_line("no panel") return end
    watch_box(answers[1], log_line)    -- normally done already, when its pages went in
  end
  fixes["challenges panel: match lobby and pause menu"] = panel_fix
end
