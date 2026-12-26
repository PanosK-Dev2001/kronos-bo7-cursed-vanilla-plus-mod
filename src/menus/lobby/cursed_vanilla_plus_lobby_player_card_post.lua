-- Cursed Vanilla Plus: the player card showcase in the player panel of the Zombies lobbies (2026-12-20).
--
-- THE PANEL on the right of the lobby, when your name in the party list is selected, shows
-- "YOU", your name, your Steam name and a box. In the box the game has your level card
-- ("LEVEL 1000"), below it the showcase: your calling cards, mastery badges and more
-- details, one after the other. Offline it writes "*No details on this player" instead.
--
-- WHY (public copy of the menu scripts, and a look inside the panel in-game, 2026-12-20):
-- the level card and the showcase are built with your data, then hidden for a player with a
-- platform name (Steam) but no Activision id, which is everyone in Kronos (the id is "0").
-- Online that is a player whose details the game can't fetch.
--   1. The panel (SocialPlayerInfos) makes the showcase see-through when
--      SOCIAL[0xc3d5eb1c731442cb] says yes.
--   2. Both parts are switched off, over and over (in-game: shown again, they flickered).
--      Not by code of the panel or of the Zombies play menu around it; the panel's own
--      "no details" clip is not played either (tested 2026-12-20).
--   3. The panel's header shows the "*No details" text when SOCIAL[0xb7df1d383652d1c6] says yes.
--
-- HOW, only for this panel: the showcase keeps alpha 1 and both parts stay switched on
-- whatever they are told: their own SetAlpha and SetVisible are replaced by ones that pass
-- the game our value. The "*No details" text stays switched off the same way. That was not
-- enough (2026-12-20): the two parts are switched off without their SetVisible, most likely
-- by an animation from a file. So they are put right after every such animation of the
-- panel or the parts, and also checked a few times a second while the panel is on the screen. The SOCIAL checks stay as they are: they also decide the name
-- lines of the panel's header and the store's gift button.
--
-- THE FULL CARD IN BOTH LOBBIES (2026-12-21): the box also has room for your emblem and calling
-- card (in the panel's header) and the lines "ONLINE" and "Party is closed" (Presence). The game
-- shows them in the lobby of a match about to begin, but hides them in the main Zombies lobby:
-- its "no details" check (3.) only passes for a member of a real lobby. The pictures come from the
-- player id, which is there in both. So they stay on too, and both lobbies show the same panel at its full height.
-- (Before, the box was made smaller; in the match lobby the card then lay on the level card.)
--
-- Zombies only: Multiplayer has the same panel. The log says how many pages the showcase has,
-- how often a part was told to switch off, and when the check found one off
-- ("[cvp] player showcase: ..." in cod25\poi_reg.log).
--
-- The hook on the game function is in cursed_vanilla_plus_menu_fixes_loader_post.lua.

do
  ---------------------------------------------------------------------------
  -- Names in the game (hashes)
  ---------------------------------------------------------------------------
  local PANELS = {
    { type = "0xcb92e10599bc6354", name = "player panel" },            -- SocialPlayerInfos
    { type = "0x48c0012e4265afd3", name = "restricted player panel" }, -- SocialPlayerRestrictedInfos
  }
  local SHOWCASE = "0xd7f8f87220a5dceb"      -- SocialShowcase: the field of both panels
  local IS_ZOMBIES = "0x589367a5b3c4aa7f"    -- in GameModesUtils: is the chosen mode a Zombies one?
  -- _DataSources[...][...][...]: the list of showcase pages; its field COUNT is how many.
  local SHOWCASE_PAGES = { "0x023986b8399c4f32", "0xce56e0959ab8ffd0", "0x714989bb0ae42fb9" }
  local COUNT = "0xb1e5e28e4479a274"
  local HEADER = "0x3a506cb501761960"        -- SocialPlayerProfileHeader
  -- The panel's parts, by their path of fields from the panel, and whether they stay on or off.
  -- solid: also never see-through. only_player_panel: left alone in the restricted panel.
  local LOCKED_PARTS = {
    { path = { SHOWCASE }, name = "showcase", shown = true, solid = true },
    { path = { "0xdffc2cf2d66f1248" }, name = "level card", shown = true },        -- Progression
    { path = { HEADER, "0x42b5bc3744982c89" }, name = "no details text", shown = false },   -- "*No details on this player"
    { path = { HEADER, "0x99ab8a015671d37b" }, name = "emblem", shown = true, solid = true, only_player_panel = true },
    { path = { HEADER, "0xe5a59957285a94b1" }, name = "calling card", shown = true, solid = true, only_player_panel = true },
    { path = { "0x2e0a485f7ffcf924" }, name = "online lines", shown = true, solid = true, only_player_panel = true },   -- Presence
  }
  local CHECK_EVERY_MS = 250
  -- Places in the player panel (500 wide, 820 high; SetAnchorsAndPosition, as the game
  -- writes them: four anchors, then left, right, top, bottom). These are the game's own, only the
  -- level card is moved a little. Above it in the box: emblem and calling card (113 to 206) and
  -- the online lines (206 to 300).
  local PLACES = {
    { path = { "0xdf1b346ca03f7d6c" }, name = "box", place = { 0, 1, 0, 1, 0, 500, 100, 464 } },
    -- 20 to the left: the big "LEVEL 1000" reaches further right than its own part.
    { path = { "0xdffc2cf2d66f1248" }, name = "level card", place = { 0, 1, 0, 1, -20, 480, 310, 444 } },
    { path = { SHOWCASE }, name = "showcase", place = { 0, 0, 0, 1, 0, 0, 480, 820 } },
  }
  local MAX_LOG_LINES_PER_PART = 3

  local function name_hash(name) return rawget(_G, "CLUA").PushXHash(name) end

  local function is_zombies()
    return rawget(_G, "GameModesUtils")[name_hash(IS_ZOMBIES)]() == true
  end

  -- How many pages the showcase has for this player; for the log only.
  local function page_count(player)
    local list = rawget(_G, "_DataSources")
    for _, name in ipairs(SHOWCASE_PAGES) do list = list[name_hash(name)] end
    return list[name_hash(COUNT)]:GetValue(player)
  end

  local function find_part(panel, path)
    local widget = panel
    for _, field in ipairs(path) do
      if widget == nil then return nil end
      widget = widget[name_hash(field)]
    end
    return widget
  end

  local function find_locked_part(panel, part)
    if part.only_player_panel and panel.id ~= name_hash(PANELS[1].type) then return nil end
    return find_part(panel, part.path)
  end

  -- Logs a few times per part and panel, then stays quiet.
  local function log_a_few(counts, key, log_line, text)
    counts[key] = (counts[key] or 0) + 1
    if counts[key] <= MAX_LOG_LINES_PER_PART then log_line(text .. " (time " .. counts[key] .. ")") end
  end

  -- The part's own SetVisible is replaced (and SetAlpha of a solid part): whatever it is told,
  -- the game gets our value.
  local function lock_part(widget, part, counts, log_line)
    local game_set_visible = widget.SetVisible
    widget.SetVisible = function(self, visible, ...)
      if visible ~= part.shown then log_a_few(counts, part.name .. " told", log_line, part.name .. " was told to switch " .. (visible and "on" or "off") .. ": kept " .. (part.shown and "on" or "off")) end
      return game_set_visible(self, part.shown, ...)
    end
    game_set_visible(widget, part.shown)
    if part.solid then
      local game_set_alpha = widget.SetAlpha
      widget.SetAlpha = function(self, alpha, ...)
        if alpha ~= 1 then log_a_few(counts, part.name .. " see-through", log_line, part.name .. " was told to be see-through (" .. tostring(alpha) .. "): kept solid") end
        return game_set_alpha(self, 1, ...)
      end
      game_set_alpha(widget, 1, 0)
    end
  end

  local timer_holder = LUI.UIElement.new()
  LUI.GetRoot():addElement(timer_holder)

  -- The places above; only the player panel (the restricted one has another layout).
  local function move_parts(panel)
    if panel.id ~= name_hash(PANELS[1].type) then return end
    for _, part in ipairs(PLACES) do
      local widget = find_part(panel, part.path)
      if widget ~= nil then widget:SetAnchorsAndPosition(unpack(part.place)) end
    end
  end

  -- Every part back as we want it; cause is for the log.
  local function put_parts_right(panel, counts, log_line, cause)
    move_parts(panel)
    for _, part in ipairs(LOCKED_PARTS) do
      local widget = find_locked_part(panel, part)
      if widget ~= nil and widget:IsVisible() ~= part.shown then
        widget:SetVisible(part.shown)
        log_a_few(counts, part.name .. " " .. cause, log_line, part.name .. " switched " .. (part.shown and "off" or "on") .. " by " .. cause .. ": put right")
      end
    end
  end

  -- The game switches the showcase and the level card off without their SetVisible, most likely
  -- with an animation from a file (AnimateSequenceBinary( file, number, count ), a method of
  -- each widget). After every such animation of the panel or of these parts, in the same
  -- moment, before the screen is drawn, the parts are put right.
  local function put_right_after_animations(panel, counts, log_line)
    local widgets = { { widget = panel, name = "the panel" } }
    for _, part in ipairs(LOCKED_PARTS) do
      if #part.path == 1 then widgets[#widgets + 1] = { widget = find_locked_part(panel, part), name = part.name } end
    end
    for _, entry in ipairs(widgets) do
      local widget = entry.widget
      local game_animate = widget ~= nil and widget.AnimateSequenceBinary
      if type(game_animate) == "function" then
        widget.AnimateSequenceBinary = function(self, file, number, ...)
          local answers = { game_animate(self, file, number, ...) }
          local succeeded, error_message = pcall(put_parts_right, panel, counts, log_line,
            "animation " .. tostring(number) .. " of " .. entry.name)
          if not succeeded then log_line("ERROR after an animation: " .. tostring(error_message)) end
          return unpack(answers)
        end
      end
    end
  end

  -- In case a part is switched on or off some other way: checked a few times a second while
  -- the panel is on the screen.
  local function keep_checking(panel, counts, log_line)
    local timer = LUI.UIElement.new()
    timer_holder:addElement(timer)
    local was_on_screen = false   -- the panel is built first and placed after: no parent yet
    local function check()
      local get_parent = panel.getParent
      if type(get_parent) == "function" then
        local on_screen = get_parent(panel) ~= nil
        if was_on_screen and not on_screen then
          log_line("the panel is gone: no more checks")
          return
        end
        was_on_screen = was_on_screen or on_screen
      end
      put_parts_right(panel, counts, log_line, "something else (found by the check)")
      timer:Wait(CHECK_EVERY_MS).onComplete = function()
        local succeeded, error_message = pcall(check)
        if not succeeded then log_line("ERROR checking the parts: " .. tostring(error_message)) end
      end
    end
    check()
  end

  local function fix_panel(panel, player, log_line)
    local counts, found = {}, {}
    for _, part in ipairs(LOCKED_PARTS) do
      local widget = find_locked_part(panel, part)
      if widget ~= nil then
        lock_part(widget, part, counts, log_line)
        found[#found + 1] = part.name
      end
    end
    local succeeded, count = pcall(page_count, player)
    log_line("parts locked: " .. table.concat(found, ", ") .. "; showcase pages: "
      .. (succeeded and tostring(count) or ("? " .. tostring(count))))
    put_right_after_animations(panel, counts, log_line)
    keep_checking(panel, counts, log_line)
  end

  local fixes = rawget(_G, "CursedVanillaPlusMenuFixes")
  if type(fixes) ~= "table" then
    fixes = {}
    rawset(_G, "CursedVanillaPlusMenuFixes", fixes)
  end

  for _, panel in ipairs(PANELS) do
    fixes["player showcase: " .. panel.name] = {
      module_name = "MenuBuilder",
      function_name = "BuildRegisteredType",   -- builds every widget of the game: (type, options) -> the widget
      only_for = panel.type,
      change_answers = function(answers, log_line, _, options)
        if answers[1] == nil or not is_zombies() then return end
        fix_panel(answers[1], type(options) == "table" and options.controllerIndex or 0, log_line)
      end,
    }
  end
end
