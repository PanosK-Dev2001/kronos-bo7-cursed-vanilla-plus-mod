-- Cursed Vanilla Plus: the menu of the Zombies lobby as one list of buttons (2026-12-20).
--
-- The game has the tabs PLAY, WEAPONS, OPERATORS and CAREER at the top centre, the
-- challenges panel at the top left and SELECT MATCH at the bottom left. Here:
--   1. NO TABS AT THE TOP: they are moved above the edge of the screen. They still work:
--      the bumpers of a controller go from one to the next, as before.
--   2. ONE LIST at the top left: WEAPONS, OPERATORS, CAREER, CVP OPTIONS and SELECT MATCH.
--      The first three open the same pages as the tabs: they tell the game's own tabs to
--      go there. Back on such a page returns to the lobby, which is the game's own doing.
--   3. THE CHALLENGES PANEL at the bottom left, where SELECT MATCH was.
--
-- Only this lobby. The lobby where a match is about to begin is another screen of the
-- game and keeps its tabs. Multiplayer and Warzone have screens of their own too.
--
-- Safety: without tabs and without our buttons there would be no way to the other pages.
-- So the tabs go only when our buttons are there, and come back when building those failed.
--
-- Another file adds a button by putting it in the global table CursedVanillaPlusLobbyButtons:
-- name -> { text = "...", on_press = function( player ) }, and its name in MENU_ORDER below.
--
-- The hooks on the game functions are in cursed_vanilla_plus_menu_fix_runner_post.lua.
-- Log lines "[cvp] lobby menu: ..." in cod25\poi_reg.log.

do
  ---------------------------------------------------------------------------
  -- Settings. The PLAY tab is 1920 wide and 1080 high; all places are in those units.
  ---------------------------------------------------------------------------
  -- From top to bottom. "select match" is the game's own button, the others are ours.
  local MENU_ORDER = { "weapons", "operators", "career", "cvp options", "select match" }
  local MENU_LEFT, MENU_TOP, MENU_WIDTH = 90, 130, 430
  local BUTTON_HEIGHT, SPACE_BETWEEN = 46, 10
  local SELECT_MATCH_HEIGHT = 89                   -- the game's own
  local SPACE_ABOVE_SELECT_MATCH = 47              -- its small decorations start 37 above it
  local TEXT_SIZE = 33                             -- the game has 36 on its buttons of 50 high
  -- The panel was at 130. With the daily challenges its lowest part, the NEXT button, ends
  -- 382 below its top: so at 946, where SELECT MATCH ended before.
  local CHALLENGES_PLACE = { left = 84, top = 564, width = 424, height = 360 }
  local HIDE_TABS = true
  local CHECK_EVERY_MS = 500
  local MAX_LOG_LINES = 40

  ---------------------------------------------------------------------------
  -- Names in the game (hashes)
  ---------------------------------------------------------------------------
  local LOBBY_SCREEN = "0x89e9918304f5ed42"        -- ZMMainMenu: the whole screen, with the tabs
  local TAB_PART = "0xa4b3acf19c88894f"            -- MainMenuTabs, a field of that screen: the top bar and the open page
  local TABS = "0xd92753ef0779b5cd"                -- a field of that: the row of tabs itself
  local PLAY_TAB_WIDGET = "0x7b4082f076a1aac5"     -- ZMPlayMenu: the page of the PLAY tab
  -- Fields of that page.
  local SELECT_MATCH = "0x7440db132e41f482"
  local CHALLENGES_PANEL = "0xee20bb189595aaaf"
  local BESIDE_SELECT_MATCH = "0x446209285fa7465f" -- a small button right of SELECT MATCH; not always there
  local FEATURED_BOXES = { "0xfb2b8544672caf8c", "0x7298fab469cf283d" }  -- a box at 615 to 825, only with an online event
  -- The pages our buttons open: the game's names of the tabs.
  local WEAPONS_PAGE, OPERATORS_PAGE = "0x422b75235c38fd23", "0x6f5877a0229c03a2"
  local CAREER_PAGE = "0x3744606a3e0acbbc"
  -- MPWeaponMenuButton: the button of LOADOUT, AUGMENTS and FIRING RANGE. It brings its own
  -- frame, centred text, colours when selected and sounds, at any size.
  local BUTTON_WIDGET = "0x5347348e83c176eb"
  local BUTTON_LABEL = "0x39f7fcec8fcb623d"        -- its text, a field of the button
  -- (0xb0a3c7cac3e03af5 is "got the focus", not "pressed": it fires on passing over.)
  local PRESSED_EVENT = "0xe7eefe998522ec88"
  local DOES_BACK_GO_ONE_TAB_LEFT = "0x5ece094f00432c2d"   -- in MAINMENUTABS; no: back goes to PLAY
  -- The row of tabs: centred, 8 to 88 from the top in the game.
  local TABS_LEFT, TABS_RIGHT = -449.5, 450.5
  local TABS_SHOWN = { top = 8, bottom = 88 }
  local TABS_HIDDEN = { top = -300, bottom = -220 }

  local function name_hash(name) return rawget(_G, "CLUA").PushXHash(name) end

  -- One table for every copy of this file: a copy loaded again takes over.
  local shared = rawget(_G, "CursedVanillaPlusLobbyMenu") or {}
  rawset(_G, "CursedVanillaPlusLobbyMenu", shared)
  shared.copy = (shared.copy or 0) + 1
  local this_copy = shared.copy

  local lobby_buttons = rawget(_G, "CursedVanillaPlusLobbyButtons")
  if type(lobby_buttons) ~= "table" then
    lobby_buttons = {}
    rawset(_G, "CursedVanillaPlusLobbyButtons", lobby_buttons)
  end

  local already_logged, log_lines = {}, 0
  local function log_line(message)
    local menu_log = rawget(_G, "CursedVanillaPlusMenuLog")
    if menu_log == nil or already_logged[message] or log_lines >= MAX_LOG_LINES then return end
    already_logged[message] = true
    log_lines = log_lines + 1
    menu_log.add_line("lobby menu: " .. message)
  end

  ---------------------------------------------------------------------------
  -- The game's tabs
  ---------------------------------------------------------------------------
  -- The part with the tabs is somewhere above the PLAY page. nil while the page is not shown.
  local function find_tab_part()
    local widget = shared.screen
    while widget ~= nil do
      local tab_part = widget[name_hash(TAB_PART)]
      if tab_part ~= nil then return tab_part end
      if widget[name_hash(TABS)] ~= nil then return widget end
      widget = widget:getParent()
    end
    return nil
  end

  -- Moved away, not made invisible: the game shows the tabs again by itself at times, and
  -- its own "hide the tabs" also stops the bumpers.
  local function place_tabs(tab_part, place)
    local tabs = tab_part ~= nil and tab_part[name_hash(TABS)]
    if not tabs then return end
    tabs:SetAnchorsAndPosition(0.5, 0.5, 0, 1, TABS_LEFT, TABS_RIGHT, place.top, place.bottom)
    shared.tab_part_without_tabs = place == TABS_HIDDEN and tab_part or nil
    log_line(place == TABS_HIDDEN and "tabs hidden" or "tabs shown")
  end

  local function open_page(page, text)
    local tab_part = find_tab_part()
    if tab_part == nil then log_line("ERROR: " .. text .. ": no tabs found") return end
    -- Active: as a click on the tab, with its sound. The answer is false for a tab the game has switched off.
    local opened = tab_part:FocusTabByID(name_hash(page), rawget(_G, "FocusType").Active)
    log_line((opened and "" or "ERROR: ") .. text .. (opened and " opened" or " did not open"))
  end

  local OUR_BUTTONS = {
    weapons = { text = "WEAPONS", page = WEAPONS_PAGE },
    operators = { text = "OPERATORS", page = OPERATORS_PAGE },
    career = { text = "CAREER", page = CAREER_PAGE },
  }
  for name, button in pairs(OUR_BUTTONS) do
    lobby_buttons[name] = { text = button.text, on_press = function() open_page(button.page, button.text) end }
  end

  ---------------------------------------------------------------------------
  -- The list of buttons
  ---------------------------------------------------------------------------
  local function build_button(name, player)
    local button = rawget(_G, "MenuBuilder").BuildRegisteredType(name_hash(BUTTON_WIDGET), { controllerIndex = player })
    button.id = "cvp_lobby_button_" .. name:gsub(" ", "_")
    local label = button[name_hash(BUTTON_LABEL)]
    label:SetFontSize(TEXT_SIZE * (tonumber(rawget(_G, "_PT")) or 1))
    label:setText(lobby_buttons[name].text)
    button:addEventHandler(name_hash(PRESSED_EVENT), function(_, event)
      local presser = type(event) == "table" and event.controller or player
      local succeeded, error_message = pcall(lobby_buttons[name].on_press, presser)
      if not succeeded then log_line("ERROR after a press on " .. name .. ": " .. tostring(error_message)) end
      return true
    end)
    return button
  end

  local function place_widget(widget, left, top, width, height)
    widget:SetAnchorsAndPosition(0, 1, 0, 1, left, left + width, top, top + height)
  end

  -- Puts the whole list on the PLAY page. Answers the buttons from top to bottom, SELECT
  -- MATCH among them.
  local function build_menu(screen, player)
    local select_match = screen[name_hash(SELECT_MATCH)]
    if select_match == nil then error("no SELECT MATCH on this page") end
    -- All built before the first is shown: when one fails the page stays as the game made it.
    local buttons = {}
    for _, name in ipairs(MENU_ORDER) do
      if name == "select match" then
        buttons[#buttons + 1] = select_match
      elseif lobby_buttons[name] ~= nil then
        buttons[#buttons + 1] = build_button(name, player)
      else
        log_line("ERROR: no button called " .. name)
      end
    end
    local top = MENU_TOP
    for number, button in ipairs(buttons) do
      if button == select_match then
        if number > 1 then top = top - SPACE_BETWEEN + SPACE_ABOVE_SELECT_MATCH end
        place_widget(button, MENU_LEFT, top, MENU_WIDTH, SELECT_MATCH_HEIGHT)
        local beside = screen[name_hash(BESIDE_SELECT_MATCH)]
        if beside ~= nil then place_widget(beside, 540, top + 41, 133, 48) end
        top = top + SELECT_MATCH_HEIGHT + SPACE_BETWEEN
      else
        place_widget(button, MENU_LEFT, top, MENU_WIDTH, BUTTON_HEIGHT)
        screen:addElement(button)
        top = top + BUTTON_HEIGHT + SPACE_BETWEEN
      end
    end
    local panel, place = screen[name_hash(CHALLENGES_PANEL)], CHALLENGES_PLACE
    if panel ~= nil then place_widget(panel, place.left, place.top, place.width, place.height) end
    for _, box in ipairs(FEATURED_BOXES) do
      if screen[name_hash(box)] ~= nil then log_line("the game shows its event box too: it may lie under the challenges") end
    end
    return buttons
  end

  -- The controller: up and down go through the list. Left and right of every button, and up
  -- from the first, go where SELECT MATCH went. The game writes the routes of SELECT MATCH
  -- again at times, in a new table, so the timer looks every time.
  local function link_buttons()
    local select_match = shared.screen[name_hash(SELECT_MATCH)]
    local routes = select_match.navigation
    if type(routes) ~= "table" or routes == shared.linked_routes then return end
    local up_from_first, buttons = routes.up, shared.buttons
    for number, button in ipairs(buttons) do
      if button ~= select_match then button.navigation = { left = routes.left, right = routes.right } end
      button.navigation.up = buttons[number - 1] or up_from_first
      button.navigation.down = buttons[number + 1]
    end
    shared.linked_routes = routes
    log_line("controller: " .. #buttons .. " buttons linked")
  end

  ---------------------------------------------------------------------------
  -- Start: the hooks and the timer
  ---------------------------------------------------------------------------
  local fixes = rawget(_G, "CursedVanillaPlusMenuFixes")
  if type(fixes) ~= "table" then
    fixes = {}
    rawset(_G, "CursedVanillaPlusMenuFixes", fixes)
  end

  fixes["lobby menu: play page"] = {
    module_name = "MenuBuilder",
    function_name = "BuildRegisteredType",   -- builds every widget of the game: (type, options) -> the widget
    only_for = PLAY_TAB_WIDGET,
    change_answers = function(answers, _, _, options)
      local screen = answers[1]
      local player = type(options) == "table" and options.controllerIndex or 0
      local succeeded, buttons = pcall(build_menu, screen, player)
      shared.failed = not succeeded
      if not succeeded then
        shared.screen, shared.buttons = nil, nil
        place_tabs(shared.tab_part_without_tabs, TABS_SHOWN)
        error(buttons, 0)
      end
      shared.screen, shared.buttons, shared.linked_routes = screen, buttons, nil
      log_line("menu built")
      link_buttons()
    end,
  }

  -- The whole lobby. Here the tabs go before they are ever drawn.
  fixes["lobby menu: lobby screen"] = {
    module_name = "MenuBuilder",
    function_name = "BuildRegisteredType",
    only_for = LOBBY_SCREEN,
    change_answers = function(answers)
      local runner = rawget(_G, "CursedVanillaPlusMenuFixRunner")
      local will_have_buttons = type(runner) == "table" and runner.hooks["lobby menu: play page"] ~= nil and not shared.failed
      if HIDE_TABS and will_have_buttons and answers[1] ~= nil then
        place_tabs(answers[1][name_hash(TAB_PART)], TABS_HIDDEN)
      end
      local tab_functions = rawget(_G, "MAINMENUTABS")
      log_line("back goes to " .. (tab_functions[name_hash(DOES_BACK_GO_ONE_TAB_LEFT)]() and "the tab before" or "the lobby"))
    end,
  }

  local function check_lobby()
    if shared.screen == nil or shared.screen:getParent() == nil then return end
    link_buttons()
    -- A lobby built before our hook was ready still has its tabs.
    local tab_part = HIDE_TABS and find_tab_part() or nil
    if tab_part ~= nil and tab_part ~= shared.tab_part_without_tabs then place_tabs(tab_part, TABS_HIDDEN) end
  end

  local timer = LUI.UIElement.new()
  LUI.GetRoot():addElement(timer)
  local function check_again()
    if shared.copy ~= this_copy then return end
    local succeeded, error_message = pcall(check_lobby)
    if not succeeded then log_line("ERROR: " .. tostring(error_message)) end
    timer:Wait(CHECK_EVERY_MS).onComplete = check_again
  end
  check_again()
end
