-- Cursed Vanilla Plus: menu parts the user does not want (2026-12-18), hidden:
--   - the level widget at the left of the menus' top bar (emblem, prestige level and
--     XP ring, "1000"). The two groups right of it stay: the menu buttons and the party.
--   - the box at the bottom right of the Black Ops 7 main menu that explains the
--     mode in focus ("ROUND BASED CO-OP SURVIVAL ...", with its picture).
--   - the double XP tokens at the bottom right of the PLAY tab in the Zombies lobby,
--     with their "View available tokens" button and the XP bonus beside them (2026-12-20).
--     Also in the lobby where a match is about to begin. Multiplayer has the same lobby
--     and keeps them.
--   - the challenges panel at the top left of the lobby where a match is about to begin
--     (2026-12-20). The Zombies lobby before it and the pause menu keep theirs. This one is
--     closed, not only hidden: it would still listen to its buttons "Next" and "All challenges".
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
-- The hook on the game function is in cursed_vanilla_plus_menu_fix_runner_post.lua.

do
  ---------------------------------------------------------------------------
  -- Settings: the widget types to hide (the game's names, hashes), each with a
  -- name for the log. Take one out of the list to show it again.
  -- With a "field" only that part of the widget is hidden, not the widget. The widget also
  -- forgets the part: the lobby moves and fades its parts when its state changes (such as
  -- the countdown), which would show it again. It does that only for parts it has.
  -- With "close" the part is taken off the screen for good, for parts that listen to buttons.
  -- With "only_in_zombies" other modes, which have the same widget, keep the part.
  ---------------------------------------------------------------------------
  local HIDDEN_PARTS = {
    { widget_type = "0xddc1f7838e9f0e4e", name = "level in the top bar",
      id = "0xdffc2cf2d66f1248", parent_id = "0x2e79be206b9120b3" },
    { widget_type = "0x3a8b7ba4b90a9302", name = "mode box of the main menu",
      id = "0x3a8b7ba4b90a9302", parent_id = "0xbf762ad5a72088ed" },
    { widget_type = "0x7b4082f076a1aac5", field = "0x3f5ce2c88a2f6a6d", name = "tokens of the Zombies lobby",
      id = "0x3f5ce2c88a2f6a6d", parent_id = "0x7b4082f076a1aac5" },
    -- LobbyPlayTab and PrelobbyMainTab: the LOBBY tab of a match that is about to begin.
    { widget_type = "0xfa33f32901703730", field = "0x3f5ce2c88a2f6a6d", name = "tokens of the match lobby",
      id = "0x3f5ce2c88a2f6a6d", parent_id = "0xfa33f32901703730", only_in_zombies = true },
    { widget_type = "0xe068147fcd4509ae", field = "0x3f5ce2c88a2f6a6d", name = "tokens of the second match lobby",
      id = "0x3f5ce2c88a2f6a6d", parent_id = "0xe068147fcd4509ae", only_in_zombies = true },
    { widget_type = "0xfa33f32901703730", field = "0xee20bb189595aaaf", name = "challenges of the match lobby",
      id = "0xee20bb189595aaaf", parent_id = "0xfa33f32901703730", only_in_zombies = true, close = true },
    { widget_type = "0xe068147fcd4509ae", field = "0xee20bb189595aaaf", name = "challenges of the second match lobby",
      id = "0xee20bb189595aaaf", parent_id = "0xe068147fcd4509ae", only_in_zombies = true, close = true },
  }
  local IS_ZOMBIES = "0x589367a5b3c4aa7f"   -- in GameModesUtils: is the chosen mode a Zombies one?
  -- Looking through the screen for parts built before the hook: every LOOK_EVERY_MS,
  -- until each part was found once or LOOK_FOR_MS has passed.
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

  -- "owner": the widget the part is in.
  local function hide_field(owner, part)
    local widget = owner[name_hash(part.field)]
    if widget == nil then return false end
    hide(widget)
    owner[name_hash(part.field)] = nil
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
            if menu_log ~= nil then menu_log.add_line("hidden " .. part.name .. ": hidden (built before the hook)") end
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
  local looked_ms = 0
  local function look_again()
    local succeeded, all_found = pcall(look_through_screen)
    looked_ms = looked_ms + LOOK_EVERY_MS
    if (succeeded and all_found) or looked_ms >= LOOK_FOR_MS then return end
    timer:Wait(LOOK_EVERY_MS).onComplete = look_again
  end
  look_again()
end
