-- Cursed Vanilla Plus: menu parts the user does not want (2026-12-18), hidden:
--   - the level widget at the left of the menus' top bar (emblem, prestige level and
--     XP ring, "1000"). The two groups right of it stay: the menu buttons and the party.
--   - the box at the bottom right of the Black Ops 7 main menu that explains the
--     mode in focus ("ROUND BASED CO-OP SURVIVAL ...", with its picture).
--   - the double XP tokens at the bottom right of the PLAY tab in the Zombies lobby,
--     with their "View available tokens" button and the XP bonus beside them (2026-12-20).
--     Also in the lobby where a match is about to begin. Multiplayer has the same lobby
--     and keeps them. Also on the loading screen of every Zombies match and in the pause
--     menu's side panel (2026-12-21).
--   - the challenges panel at the top left of the lobby where a match is about to begin
--     (2026-12-20). The Zombies lobby before it and the pause menu keep theirs. This one is
--     closed, not only hidden: it would still listen to its buttons "Next" and "All challenges".
--   - in Call of Duty HQ (2026-12-27): the season at the top left ("SEASON 1 COMING SOON"), and the
--     arrow at the right edge of HOME, which goes to ALL GAMES. Right on the last game went to it, and
--     so to ALL GAMES; the controller does not go to a hidden part. The bumpers change the page.
--
-- How: the game builds every widget with MenuBuilder.BuildRegisteredType(type,
-- options). When it builds one of these types we hide the new widget: invisible and
-- see-through, and it takes no mouse clicks. The UI inspector found the types
-- (tools/ui_inspector, 2026-12-18): the level widget is built inside the top bar's
-- right group, the mode box inside the main menu.
--
-- The first top bar can be built before the hook is ready (seen 2026-12-18: the level
-- showed for a few seconds after start, until the top bar was built again). So for a
-- while after start we also look through the screen for these parts by their name in
-- their parent (id), and hide the ones already there.
--
-- The hook on the game function is in cursed_vanilla_plus_menu_fixes_loader_post.lua.

do
  ---------------------------------------------------------------------------
  -- Settings: the widget types to hide (the game's names, hashes), each with a
  -- name for the log. Take one out of the list to show it again.
  -- With a "field" only that part of the widget is hidden, not the widget. The widget also
  -- forgets the part: the lobby moves and fades its parts when its state changes (such as
  -- the countdown), which would show it again. It does that only for parts it has.
  -- With "keep_field" the widget keeps the part, locked hidden, for widgets that measure it
  -- again later (they would stop with an error without it).
  -- With "close" the part is taken off the screen for good, for parts that listen to buttons.
  -- With "only_in_zombies" other modes, which have the same widget, keep the part.
  ---------------------------------------------------------------------------
  local HIDDEN_PARTS = {
    { widget_type = "0xddc1f7838e9f0e4e", name = "level in the top bar",
      id = GAME_NAMES.LEVEL_CARD, parent_id = "0x2e79be206b9120b3" },
    { widget_type = "0x3a8b7ba4b90a9302", name = "mode box of the main menu",
      id = "0x3a8b7ba4b90a9302", parent_id = "0xbf762ad5a72088ed" },
    { widget_type = GAME_NAMES.PLAY_TAB_WIDGET, field = "0x3f5ce2c88a2f6a6d", name = "tokens of the Zombies lobby",
      id = "0x3f5ce2c88a2f6a6d", parent_id = GAME_NAMES.PLAY_TAB_WIDGET },
    -- LobbyPlayTab and PrelobbyMainTab: the LOBBY tab of a match that is about to begin.
    { widget_type = GAME_NAMES.MATCH_LOBBY_PAGE, field = "0x3f5ce2c88a2f6a6d", name = "tokens of the match lobby",
      id = "0x3f5ce2c88a2f6a6d", parent_id = GAME_NAMES.MATCH_LOBBY_PAGE, only_in_zombies = true },
    { widget_type = "0xe068147fcd4509ae", field = "0x3f5ce2c88a2f6a6d", name = "tokens of the second match lobby",
      id = "0x3f5ce2c88a2f6a6d", parent_id = "0xe068147fcd4509ae", only_in_zombies = true },
    { widget_type = GAME_NAMES.MATCH_LOBBY_PAGE, field = GAME_NAMES.CHALLENGES_PANEL, name = "challenges of the match lobby",
      id = GAME_NAMES.CHALLENGES_PANEL, parent_id = GAME_NAMES.MATCH_LOBBY_PAGE, only_in_zombies = true, close = true },
    { widget_type = "0xe068147fcd4509ae", field = GAME_NAMES.CHALLENGES_PANEL, name = "challenges of the second match lobby",
      id = GAME_NAMES.CHALLENGES_PANEL, parent_id = "0xe068147fcd4509ae", only_in_zombies = true, close = true },
    -- LoadingParallax: the loading screen of a match, in every mode and on every map.
    { widget_type = "0x1cd72da255210708", field = "0x3f5ce2c88a2f6a6d", name = "tokens of the loading screen",
      id = "0x3f5ce2c88a2f6a6d", parent_id = "0x1cd72da255210708", only_in_zombies = true },
    -- GlobalPanelNavigation: the NAVIGATION page of the side panel the pause menu opens. When a
    -- setting changes it measures the tokens to place a part beside them, so it keeps them.
    { widget_type = "0x9b5f10de5ca4516e", field = "0x3f5ce2c88a2f6a6d", name = "tokens of the pause menu",
      id = "0x3f5ce2c88a2f6a6d", parent_id = "0x9b5f10de5ca4516e", only_in_zombies = true, keep_field = true },
    -- CODHQMenuTitle: the top of Call of Duty HQ. The season counts down with a timer, so it is closed.
    { widget_type = "0x7d6b7c790fca0085", field = "0xc8e0a77a33b16f2e", name = "season in Call of Duty HQ",
      id = "0xc8e0a77a33b16f2e", parent_id = "0x7d6b7c790fca0085", close = true },
    -- The page switches the arrow on each time a game is selected, so it stays, locked hidden.
    { widget_type = GAME_NAMES.HQ_HOME_PAGE, field = "0x9c3e3bdecc4d2acf", name = "arrow to ALL GAMES",
      id = "0x9c3e3bdecc4d2acf", parent_id = GAME_NAMES.HQ_HOME_PAGE, keep_field = true },
  }
  local IS_ZOMBIES = GAME_NAMES.IS_ZOMBIES  -- in GameModesUtils: is the chosen mode a Zombies one?
  -- Looking through the screen for parts built before the hook: every LOOK_FAST_EVERY_MS for
  -- the first LOOK_FAST_FOR_MS (when a match loads, its loading screen is built while the
  -- menu code starts again: 2026-12-21, its tokens showed for 1-2 seconds), then every
  -- LOOK_EVERY_MS, until each part was found once or LOOK_FOR_MS has passed.
  local LOOK_FAST_EVERY_MS, LOOK_FAST_FOR_MS = 100, 10000
  local LOOK_EVERY_MS, LOOK_FOR_MS = 1000, 180000
  local MAX_NODES = 20000

  local function call_method(object, method_name, ...)
    local method = object and object[method_name]
    if type(method) ~= "function" then return nil end
    local succeeded, answer = pcall(method, object, ...)
    if succeeded then return answer end
    return nil
  end

  local function hide(widget)
    call_method(widget, "SetVisible", false)
    call_method(widget, "SetAlpha", 0, 0)        -- 0: at once
    call_method(widget, "SetHandleMouse", false)
  end

  local function name_hash(name) return rawget(_G, "CLUA").PushXHash(name) end

  local function belongs_to_this_mode(part)
    return not part.only_in_zombies or rawget(_G, "GameModesUtils")[name_hash(IS_ZOMBIES)]() == true
  end

  -- A part its widget keeps: its own SetVisible and SetAlpha are replaced by ones that always
  -- hide it, and after each animation from a file (AnimateSequenceBinary, which can switch a
  -- part on without SetVisible) it is hidden again at once.
  local kept_hidden = setmetatable({}, { __mode = "k" })   -- widget -> true once locked
  local function keep_hidden(widget)
    if kept_hidden[widget] then return end
    kept_hidden[widget] = true
    local game_set_visible, game_set_alpha = widget.SetVisible, widget.SetAlpha
    local game_animate = widget.AnimateSequenceBinary
    if type(game_set_visible) == "function" then
      widget.SetVisible = function(self, _, ...) return game_set_visible(self, false, ...) end
    end
    if type(game_set_alpha) == "function" then
      widget.SetAlpha = function(self, _, ...) return game_set_alpha(self, 0, ...) end
    end
    if type(game_animate) == "function" then
      widget.AnimateSequenceBinary = function(self, ...)
        local answers = { game_animate(self, ...) }
        hide(self)
        return unpack(answers)
      end
    end
  end

  -- "owner": the widget the part is in.
  local function hide_field(owner, part)
    local widget = owner[name_hash(part.field)]
    if widget == nil then return false end
    hide(widget)
    if part.keep_field then
      keep_hidden(widget)
    else
      owner[name_hash(part.field)] = nil
    end
    if part.close then call_method(widget, "closeTree") end
    return true
  end

  local fixes = rawget(_G, "CursedVanillaPlusMenuFixes")
  if type(fixes) ~= "table" then
    fixes = {}
    rawset(_G, "CursedVanillaPlusMenuFixes", fixes)
  end

  for _, part in ipairs(HIDDEN_PARTS) do
    local fix = {
      module_name = "MenuBuilder",
      function_name = "BuildRegisteredType",   -- builds every widget of the game: (type, options) -> the widget
      only_for = part.widget_type,
    }
    -- answers: the new widget.
    function fix.change_answers(answers, log_line)
      local widget = answers[1]
      if widget == nil or not belongs_to_this_mode(part) then return end
      if part.field == nil then
        hide(widget)
      elseif not hide_field(widget, part) then
        return
      end
      log_line("hidden")
    end
    fixes["hidden " .. part.name] = fix
  end
  -- Hooked now, not at the hook code's next try a second later. When that file loads after
  -- this one, it finds them itself.
  local loader = rawget(_G, "CursedVanillaPlusMenuFixesLoader")
  if type(loader) == "table" and type(loader.hook_now) == "function" then loader.hook_now() end

  ---------------------------------------------------------------------------
  -- Parts built before the hook
  ---------------------------------------------------------------------------
  local function to_hash(name)
    local xhash = rawget(_G, "xhash")
    if type(xhash) ~= "function" then return nil end
    local succeeded, hash = pcall(xhash, name)
    if succeeded then return tostring(hash) end
    return nil
  end

  local function id_of(widget)
    local succeeded, id = pcall(function() return widget.id end)
    if succeeded and id ~= nil then return tostring(id) end
    return nil
  end

  local found = {}             -- part -> true once found
  local looked_ms = 0          -- time since this file loaded, roughly
  local function look_through_screen()
    local wanted = {}           -- id -> the parts with that id
    for _, part in ipairs(HIDDEN_PARTS) do
      local id = to_hash(part.id)
      if id ~= nil and not found[part] then
        wanted[id] = wanted[id] or {}
        table.insert(wanted[id], part)
      end
    end
    if next(wanted) == nil then return true end
    local root = rawget(_G, "LUI") and LUI.GetRoot()
    local stack, nodes = { root }, 0
    while #stack > 0 and nodes < MAX_NODES do
      local widget = table.remove(stack)
      nodes = nodes + 1
      local child = call_method(widget, "getFirstChild")
      while child ~= nil do
        local next_child = call_method(child, "getNextSibling")    -- asked first: a closed part has none
        for _, part in ipairs(wanted[id_of(child) or ""] or {}) do
          if not found[part] and id_of(widget) == to_hash(part.parent_id) and belongs_to_this_mode(part) then
            hide(child)
            if part.field ~= nil then pcall(hide_field, widget, part) end
            found[part] = true
            local menu_log = rawget(_G, "CursedVanillaPlusMenuLog")
            if menu_log ~= nil then menu_log.add_line("hidden " .. part.name .. ": hidden (built before the hook, found after " .. looked_ms .. " ms)") end
          end
        end
        stack[#stack + 1] = child
        child = next_child
      end
    end
    for _, part in ipairs(HIDDEN_PARTS) do
      if not found[part] then return false end
    end
    return true
  end

  -- A timer is an empty widget of our own.
  local timer = LUI.UIElement.new()
  LUI.GetRoot():addElement(timer)
  local function look_again()
    local succeeded, all_found = pcall(look_through_screen)
    local wait_ms = looked_ms < LOOK_FAST_FOR_MS and LOOK_FAST_EVERY_MS or LOOK_EVERY_MS
    looked_ms = looked_ms + wait_ms
    if (succeeded and all_found) or looked_ms >= LOOK_FOR_MS then return end
    timer:Wait(wait_ms).onComplete = look_again
  end
  look_again()
end
