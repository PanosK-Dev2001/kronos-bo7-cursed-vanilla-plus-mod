-- Cursed Vanilla Plus: the menus of the two Zombies lobbies as one list of buttons (2026-12-20).
--
-- THE LOBBY has the tabs PLAY, WEAPONS, OPERATORS and CAREER at the top centre, the
-- challenges panel at the top left and SELECT MATCH at the bottom left. Here:
--   1. NO TABS AT THE TOP: they are moved above the edge of the screen. The bumpers of a
--      controller do nothing any more, in the lobby and on the other pages.
--   2. ONE LIST at the top left: SELECT MATCH, WEAPONS, OPERATORS, CAREER and CVP OPTIONS.
--      WEAPONS, OPERATORS and CAREER open the same pages as the tabs: they tell the game's own
--      tabs to go there. Back on such a page returns to the lobby, which is the game's own
--      doing. The button of the page you came from is then selected, not SELECT MATCH.
--   3. THE CHALLENGES PANEL at the bottom left, where SELECT MATCH was.
--
-- THE MATCH LOBBY, where a match is about to begin, is another screen of the game. The same
-- there, with WEAPONS, OPERATORS and CAREER only. The game switches the tab WEAPONS off in
-- that lobby: a button whose tab is off is grey and does nothing. (Its challenges panel goes
-- in cursed_vanilla_plus_menu_hidden_parts_post.lua.)
--
-- Multiplayer has the same match lobby page and keeps it. Its other screens are its own.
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
  -- Settings. The pages are 1920 wide and 1080 high; all places are in those units.
  ---------------------------------------------------------------------------
  -- From top to bottom. "select match" is the game's own button, the others are ours.
  local MENU_ORDER = { "select match", "weapons", "operators", "career", "cvp options" }
  local MATCH_LOBBY_ORDER = { "weapons", "operators", "career" }
  local MENU_LEFT, MENU_TOP, MENU_WIDTH = 90, 140, 430
  local BUTTON_HEIGHT, SPACE_BETWEEN = 46, 22      -- the corners of a button's outline reach 9 below it
  local SELECT_MATCH_HEIGHT = 89                   -- the game's own
  local SPACE_ABOVE_SELECT_MATCH = 47              -- its small decorations start 37 above it
  local SPACE_BELOW_SELECT_MATCH = 30
  local TEXT_SIZE = 33                             -- the game has 36 on its buttons of 50 high
  local GREY_BUTTON_ALPHA = 0.35                   -- how solid a button is that can't be used now
  -- The panel was at 130. With the daily challenges its lowest part, the NEXT button, ends
  -- 382 below its top: so at 946, where SELECT MATCH ended before.
  local CHALLENGES_PLACE = { left = 84, top = 564, width = 424, height = 360 }
  local HIDE_TABS = true
  local BUMPERS_OFF = true                         -- only together with HIDE_TABS
  local SELECT_BUTTON_OF_LAST_PAGE = true
  local CHECK_EVERY_MS = 500
  local MAX_LOG_LINES = 60

  ---------------------------------------------------------------------------
  -- Names in the game (hashes)
  ---------------------------------------------------------------------------
  local LOBBY_SCREEN = "0x89e9918304f5ed42"        -- ZMMainMenu: the whole screen, with the tabs
  local LOBBY_PAGE = "0x7b4082f076a1aac5"          -- ZMPlayMenu: the page of its PLAY tab
  local MATCH_LOBBY_SCREEN = "0x5581b8d8a3324627"  -- ZMPublicLobby: the screen of a match about to begin
  local MATCH_LOBBY_PAGE = "0xfa33f32901703730"    -- LobbyPlayTab: the page of its LOBBY tab, also in Multiplayer
  local IS_ZOMBIES = "0x589367a5b3c4aa7f"          -- in GameModesUtils: is the chosen mode a Zombies one?
  local TAB_PART = "0xa4b3acf19c88894f"            -- MainMenuTabs, a field of both screens: the top bar and the open page
  local TABS = "0xd92753ef0779b5cd"                -- a field of that: the row of tabs itself
  -- Fields of the two pages.
  local SELECT_MATCH = "0x7440db132e41f482"        -- in the match lobby the box "MATCH IS ABOUT TO BEGIN"
  local PLAYER_LIST = "0x48c322a0c381e5de"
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
  -- In ACTIONS, both used by the game on SELECT MATCH when it builds the page:
  local SELECT_FIRST = "0x64668e5bfbaf4efc"        -- ( page, button ): the button selected when the page opens
  local SELECT_NOW = "0xe421f7cd8120e08d"          -- ( button, player, with sound )
  local DOES_BACK_GO_ONE_TAB_LEFT = "0x5ece094f00432c2d"   -- in MAINMENUTABS; no: back goes to the lobby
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

  -- The two lobbies. While one is open its table also holds:
  --   page, buttons     its page and the buttons on it, from top to bottom
  --   tab_part          the part with its tabs, once we hid those
  --   linked_to         what the controller routes were made for
  --   is_being_built    the game is building the whole screen anew
  --   failed            our buttons could not be built
  shared.lobbies = shared.lobbies or { {}, {} }
  local LOBBY, MATCH_LOBBY = shared.lobbies[1], shared.lobbies[2]
  LOBBY.log_name, LOBBY.order = "", MENU_ORDER
  LOBBY.screen_type, LOBBY.page_type = LOBBY_SCREEN, LOBBY_PAGE
  MATCH_LOBBY.log_name, MATCH_LOBBY.order = "match lobby: ", MATCH_LOBBY_ORDER
  MATCH_LOBBY.screen_type, MATCH_LOBBY.page_type = MATCH_LOBBY_SCREEN, MATCH_LOBBY_PAGE
  MATCH_LOBBY.only_in_zombies = true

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
  -- The part with the tabs is somewhere above the page. nil while the page is not shown.
  local function find_tab_part(lobby)
    local widget = lobby.page
    while widget ~= nil do
      local tab_part = widget[name_hash(TAB_PART)]
      if tab_part ~= nil then return tab_part end
      if widget[name_hash(TABS)] ~= nil then return widget end
      widget = widget:getParent()
    end
    return nil
  end

  -- Moved away, not made invisible: the game shows the tabs again by itself at times.
  -- The bumpers go with them, by the game's own switch on the row of tabs. Our buttons and
  -- Back still change the page.
  local function hide_tabs(lobby, tab_part)
    local tabs = tab_part ~= nil and tab_part[name_hash(TABS)]
    if not tabs then return end
    if lobby.tab_part ~= tab_part then
      tabs:SetAnchorsAndPosition(0.5, 0.5, 0, 1, TABS_LEFT, TABS_RIGHT, TABS_HIDDEN.top, TABS_HIDDEN.bottom)
      lobby.tab_part = tab_part
      log_line(lobby.log_name .. "tabs hidden")
    end
    if BUMPERS_OFF and not tabs._isAllDisabled then
      tabs:DisableAll()
      log_line(lobby.log_name .. "bumpers off")
    end
  end

  local function show_tabs(lobby)
    local tabs = lobby.tab_part ~= nil and lobby.tab_part[name_hash(TABS)]
    lobby.tab_part = nil
    if not tabs then return end
    tabs:SetAnchorsAndPosition(0.5, 0.5, 0, 1, TABS_LEFT, TABS_RIGHT, TABS_SHOWN.top, TABS_SHOWN.bottom)
    if BUMPERS_OFF then tabs:EnableAll() end
    log_line(lobby.log_name .. "tabs shown")
  end

  local PAGE_BUTTONS = {
    weapons = { text = "WEAPONS", page = WEAPONS_PAGE },
    operators = { text = "OPERATORS", page = OPERATORS_PAGE },
    career = { text = "CAREER", page = CAREER_PAGE },
  }

  local function open_page(lobby, page_button)
    local text, tab_part = lobby.log_name .. page_button.text, find_tab_part(lobby)
    if tab_part == nil then log_line("ERROR: " .. text .. ": no tabs found") return end
    -- Active: as a click on the tab, with its sound. The answer is false for a tab the game has switched off.
    local opened = tab_part:FocusTabByID(name_hash(page_button.page), rawget(_G, "FocusType").Active)
    log_line((opened and "" or "ERROR: ") .. text .. (opened and " opened" or " did not open"))
  end

  ---------------------------------------------------------------------------
  -- The list of buttons
  ---------------------------------------------------------------------------
  local function build_button(lobby, name, player)
    local button = rawget(_G, "MenuBuilder").BuildRegisteredType(name_hash(BUTTON_WIDGET), { controllerIndex = player })
    local page_button = PAGE_BUTTONS[name]
    button.id = "cvp_lobby_button_" .. name:gsub(" ", "_")
    button.cvp_page_button = page_button
    local label = button[name_hash(BUTTON_LABEL)]
    label:SetFontSize(TEXT_SIZE * (tonumber(rawget(_G, "_PT")) or 1))
    label:setText(page_button and page_button.text or lobby_buttons[name].text)
    button:addEventHandler(name_hash(PRESSED_EVENT), function(_, event)
      if button.cvp_is_grey then return true end
      local presser = type(event) == "table" and event.controller or player
      local succeeded, error_message
      if page_button then
        succeeded, error_message = pcall(open_page, lobby, page_button)
      else
        succeeded, error_message = pcall(lobby_buttons[name].on_press, presser)
      end
      if not succeeded then log_line("ERROR after a press on " .. name .. ": " .. tostring(error_message)) end
      return true
    end)
    return button
  end

  local function place_widget(widget, left, top, width, height)
    widget:SetAnchorsAndPosition(0, 1, 0, 1, left, left + width, top, top + height)
  end

  -- Puts the whole list on the page. Answers the buttons from top to bottom, SELECT MATCH
  -- among them if it is in the list.
  local function build_menu(lobby, page, player)
    local select_match = page[name_hash(SELECT_MATCH)]
    if select_match == nil then error("no SELECT MATCH on this page") end
    -- All built before the first is shown: when one fails the page stays as the game made it.
    local buttons = {}
    for _, name in ipairs(lobby.order) do
      if name == "select match" then
        buttons[#buttons + 1] = select_match
      elseif PAGE_BUTTONS[name] ~= nil or lobby_buttons[name] ~= nil then
        buttons[#buttons + 1] = build_button(lobby, name, player)
      else
        log_line("ERROR: no button called " .. name)
      end
    end
    local top = MENU_TOP
    for number, button in ipairs(buttons) do
      if button == select_match then
        if number > 1 then top = top - SPACE_BETWEEN + SPACE_ABOVE_SELECT_MATCH end
        place_widget(button, MENU_LEFT, top, MENU_WIDTH, SELECT_MATCH_HEIGHT)
        local beside = page[name_hash(BESIDE_SELECT_MATCH)]
        if beside ~= nil then place_widget(beside, 540, top + 41, 133, 48) end
        top = top + SELECT_MATCH_HEIGHT + SPACE_BELOW_SELECT_MATCH
      else
        place_widget(button, MENU_LEFT, top, MENU_WIDTH, BUTTON_HEIGHT)
        page:addElement(button)
        top = top + BUTTON_HEIGHT + SPACE_BETWEEN
      end
    end
    return buttons
  end

  local function move_challenges(page)
    local panel, place = page[name_hash(CHALLENGES_PANEL)], CHALLENGES_PLACE
    if panel ~= nil then place_widget(panel, place.left, place.top, place.width, place.height) end
    for _, box in ipairs(FEATURED_BOXES) do
      if page[name_hash(box)] ~= nil then log_line("the game shows its event box too: it may lie under the challenges") end
    end
  end

  -- A button whose tab the game has switched off (WEAPONS in the match lobby) is grey and
  -- does nothing, for mouse and controller. It comes back when the game switches the tab on.
  local function grey_out_buttons(lobby, tab_part)
    local tabs = tab_part ~= nil and tab_part[name_hash(TABS)]
    if not tabs then return end
    for _, button in ipairs(lobby.buttons or {}) do
      local page_button = button.cvp_page_button
      local tab = page_button and tabs:GetTabElementById(name_hash(page_button.page))
      if page_button ~= nil then
        local is_grey = tab == nil or not tab:IsEnabled()
        if is_grey ~= (button.cvp_is_grey or false) then
          button.cvp_is_grey = is_grey
          button:SetButtonDisabled(is_grey)
          button:SetHandleMouse(not is_grey)
          button:SetAlpha(is_grey and GREY_BUTTON_ALPHA or 1, 0)
          lobby.linked_to = nil    -- the controller skips grey buttons
          log_line(lobby.log_name .. page_button.text .. (is_grey and " is grey: its tab is switched off" or " can be used again"))
        end
      end
    end
  end

  -- Back from WEAPONS, OPERATORS or CAREER the game builds the lobby page again and selects
  -- its own button. The tabs remember which page was open before: we select its button.
  local function select_button_of_last_page(lobby, player)
    local tabs, page = lobby.tab_part[name_hash(TABS)], lobby.page
    local last_page = tabs.previousTabIndex ~= nil and (lobby.tab_part._tabsData or {})[tabs.previousTabIndex + 1]
    if not last_page then return end
    for _, button in ipairs(lobby.buttons) do
      local page_button = button.cvp_page_button
      if page_button ~= nil and name_hash(page_button.page) == last_page.id then
        local actions, player_list = rawget(_G, "ACTIONS"), page[name_hash(PLAYER_LIST)]
        page[name_hash(SELECT_MATCH)]:SetDefaultFocusFlag(false)
        if lobby == MATCH_LOBBY and player_list ~= nil then player_list:GetFocusableContainer():SetDefaultFocusFlag(false) end
        actions[name_hash(SELECT_FIRST)](page, button)
        actions[name_hash(SELECT_NOW)](button, player, "false")    -- "false" as text, as the game does
        log_line(lobby.log_name .. "back from " .. page_button.text .. ": its button selected")
        return
      end
    end
  end

  ---------------------------------------------------------------------------
  -- The controller
  ---------------------------------------------------------------------------
  -- In the match lobby LEFT from the list of players goes to the box of the match. When that
  -- is not there the game stays on the list: then we go to our first button.
  local function link_player_list(lobby, player_list)
    local routes = player_list.navigation
    if type(routes) ~= "table" or type(routes.left) ~= "function" or routes.cvp_game_left ~= nil then return end
    local game_left = routes.left
    routes.cvp_game_left = game_left
    routes.left = function(...)
      local target = game_left(...)
      if target == player_list then return lobby.first_button end
      return target
    end
  end

  -- Up and down go through the list. Left and right of every button, and up from the first,
  -- go where SELECT MATCH went. The game writes the routes of its own widgets again at times,
  -- in new tables, so the timer looks every time.
  local function link_buttons(lobby)
    local select_match = lobby.page[name_hash(SELECT_MATCH)]
    local chain, has_select_match = {}, false
    for _, button in ipairs(lobby.buttons) do
      if not button.cvp_is_grey then chain[#chain + 1] = button end
      has_select_match = has_select_match or button == select_match
    end
    local routes = select_match.navigation
    if lobby == MATCH_LOBBY then
      local player_list = lobby.page[name_hash(PLAYER_LIST)]
      player_list = player_list ~= nil and player_list:GetFocusableContainer() or nil
      lobby.first_button = chain[1]
      if player_list ~= nil then link_player_list(lobby, player_list) end
      if type(routes) == "table" and select_match:IsVisible() then
        chain[#chain + 1] = select_match    -- below our buttons, where the game has it
      else
        lobby.own_routes = lobby.own_routes or { right = player_list, up = player_list }
        routes = lobby.own_routes
      end
    end
    if type(routes) ~= "table" or routes == lobby.linked_to then return end
    -- Read once for each table of the game: after that its "up" is ours.
    if routes.cvp_game_up == nil then routes.cvp_game_up = routes.up or false end
    for number, button in ipairs(chain) do
      if button ~= select_match then button.navigation = { left = routes.left, right = routes.right } end
      button.navigation.up = chain[number - 1] or routes.cvp_game_up or nil
      button.navigation.down = chain[number + 1]
    end
    lobby.linked_to = routes
    log_line(lobby.log_name .. "controller: " .. #chain .. " buttons linked")
  end

  ---------------------------------------------------------------------------
  -- Start: the hooks and the timer
  ---------------------------------------------------------------------------
  local fixes = rawget(_G, "CursedVanillaPlusMenuFixes")
  if type(fixes) ~= "table" then
    fixes = {}
    rawset(_G, "CursedVanillaPlusMenuFixes", fixes)
  end

  local function belongs_to_this_mode(lobby)
    return not lobby.only_in_zombies or rawget(_G, "GameModesUtils")[name_hash(IS_ZOMBIES)]() == true
  end

  local function add_menu_to_page(lobby, page, player)
    local succeeded, buttons = pcall(build_menu, lobby, page, player)
    lobby.failed = not succeeded
    if not succeeded then
      lobby.page, lobby.buttons = nil, nil
      show_tabs(lobby)
      error(buttons, 0)
    end
    if lobby == LOBBY then move_challenges(page) end
    lobby.page, lobby.buttons, lobby.linked_to, lobby.own_routes = page, buttons, nil, nil
    log_line(lobby.log_name .. "menu built")
    -- With a new screen around it the tabs we know are those of the screen before.
    local tab_part = not lobby.is_being_built and lobby.tab_part or nil
    grey_out_buttons(lobby, tab_part)
    link_buttons(lobby)
    if tab_part ~= nil and SELECT_BUTTON_OF_LAST_PAGE then select_button_of_last_page(lobby, player) end
  end

  local function add_fixes(lobby, page_fix_name, screen_fix_name)
    fixes[page_fix_name] = {
      module_name = "MenuBuilder",
      function_name = "BuildRegisteredType",   -- builds every widget of the game: (type, options) -> the widget
      only_for = lobby.page_type,
      change_answers = function(answers, _, _, options)
        if answers[1] == nil or not belongs_to_this_mode(lobby) then return end
        add_menu_to_page(lobby, answers[1], type(options) == "table" and options.controllerIndex or 0)
      end,
    }
    -- The whole screen. Here the tabs go, and the grey button turns grey, before they are ever drawn.
    fixes[screen_fix_name] = {
      module_name = "MenuBuilder",
      function_name = "BuildRegisteredType",
      only_for = lobby.screen_type,
      before_call = function() lobby.is_being_built = true end,
      change_answers = function(answers)
        lobby.is_being_built = false
        if answers[1] == nil or not belongs_to_this_mode(lobby) then return end
        local runner = rawget(_G, "CursedVanillaPlusMenuFixRunner")
        local will_have_buttons = type(runner) == "table" and runner.hooks[page_fix_name] ~= nil and not lobby.failed
        if HIDE_TABS and will_have_buttons then
          local tab_part = answers[1][name_hash(TAB_PART)]
          hide_tabs(lobby, tab_part)
          grey_out_buttons(lobby, tab_part)
        end
        local tab_functions = rawget(_G, "MAINMENUTABS")
        log_line("back goes to " .. (tab_functions[name_hash(DOES_BACK_GO_ONE_TAB_LEFT)]() and "the tab before" or "the lobby"))
      end,
    }
  end
  add_fixes(LOBBY, "lobby menu: play page", "lobby menu: lobby screen")
  add_fixes(MATCH_LOBBY, "lobby menu: match lobby page", "lobby menu: match lobby screen")

  local function check_lobby(lobby)
    -- Also while another page is open: the game can switch the bumpers on again.
    if HIDE_TABS and lobby.tab_part ~= nil then hide_tabs(lobby, lobby.tab_part) end
    if lobby.page == nil or lobby.page:getParent() == nil then return end
    -- A lobby built before our hook was ready still has its tabs.
    local tab_part = find_tab_part(lobby)
    if HIDE_TABS and tab_part ~= nil then hide_tabs(lobby, tab_part) end
    grey_out_buttons(lobby, tab_part)
    link_buttons(lobby)
  end

  local timer = LUI.UIElement.new()
  LUI.GetRoot():addElement(timer)
  local function check_again()
    if shared.copy ~= this_copy then return end
    for _, lobby in ipairs(shared.lobbies) do
      local succeeded, error_message = pcall(check_lobby, lobby)
      if not succeeded then log_line("ERROR: " .. lobby.log_name .. tostring(error_message)) end
    end
    timer:Wait(CHECK_EVERY_MS).onComplete = check_again
  end
  check_again()
end
