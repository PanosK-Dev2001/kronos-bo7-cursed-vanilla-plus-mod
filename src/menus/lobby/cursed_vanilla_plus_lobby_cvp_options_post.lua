-- Cursed Vanilla Plus: the CVP OPTIONS button in the Zombies lobby and its page (2026-12-18).
--
-- The button stands in the list of the Zombies lobby, for mouse and controller. The list is
-- built in cursed_vanilla_plus_lobby_button_list_post.lua; this file gives it the text and what
-- a press does. It opens the game's own settings screen with one page in it, ours,
-- with an on/off row for each option. To add an option, add a line to OPTION_ROWS.
-- Every option is off until the player turns it on, then remembered.
--
-- The CVP UNLOCKS (2026-12-28) are rows of the same kind, in UNLOCK_ROWS. They stand at the end of
-- the settings' Debug Options, below Kronos's own unlocks: cursed_vanilla_plus_debug_options_page_post.lua
-- puts them there. They are on until the player turns them off.
-- "Unlock Rogue Run Rewards" is a choice of Off, On and Custom, with a switch for each reward under Show More
-- (REWARD_ROWS), as the game's own "HUD Widget Visibility". Change one switch and the choice goes to Custom,
-- or to On or Off when all of them are. Choose Custom and your last mix is back.
--
-- How the page gets there: the settings screen asks the game for its list of pages, and
-- for the data of each row (name, description, kind, how to read and change it). While
-- the screen is being built after a press on our button, we add our page to the first
-- answer; and we answer the second for our rows. The screen is opened at our page and
-- without its list of pages, so the player only sees ours. The game draws the rest, as it does for Kronos's Debug Options.
--
-- Where an option is remembered: in the settings Kronos keeps its BO6 Zombie Builds in
-- (kronos_bo6_zmb, kronos_bo6_zmb1 .. 39), as an entry of our own, "cvpnoarmor=1".
-- Kronos saves them to a file at every change and loads them when the game starts,
-- in the menus already. It keeps entries it does not know, and its match script only
-- reads those of BO6 weapons. (Its other saved setting, kronos_bo6_var, is nearly
-- full, and Kronos throws entries out of it to make room.) The match reads the same
-- entry: the game refuses a new dvar made by a menu file (tested 2026-12-18). A dvar is
-- a named value of the game that both scripts and menu files can read.
-- For a moment after the game starts, and after a match, those settings are still empty:
-- Kronos has not read its file yet. Writing then could replace what the file has. So a
-- change made too early waits in shared.wanted, and the timer writes it once they are there.
--
-- The hooks on the game functions are in cursed_vanilla_plus_menu_fixes_loader_post.lua.
-- Log lines "[cvp] cvp options: ..." in cod25\poi_reg.log.

do
  ---------------------------------------------------------------------------
  -- SETTINGS
  ---------------------------------------------------------------------------
  local BUTTON_TEXT, PAGE_TITLE = "CVP OPTIONS", "CVP OPTIONS"
  local ROWS_HEADING = "Cursed Vanilla Plus Options"   -- above the rows; without one the game writes UNAVAILABLE
  -- id: any number no setting of the game has. entry: the name it is remembered under.
  local OPTION_ROWS = {
    { id = "0x6376700000000001", entry = "cvphud", name = "HUD - CVP rework in Standard",
      description = "Standard, Survival, Rogue Run and Starting Room matches show the mod's HUD: the area name instead of the compass, the self-revive icon on the portrait, the ammo count in the weapon circle, no empty GobbleGum slots, and points beside your player card as in Cursed. Off: the game's own HUD, with kills in the middle of the screen. The Cursed modes always show the mod's HUD. The first three need the Aetherium HUD theme." },
    { id = "0x6376700000000002", entry = "cvpnoarmor", name = "Armor - CVP rework in Standard",
      description = "Standard and Survival matches start without an armor vest, and the armor wall sells level I, II and III, as in the Cursed modes. The Cursed modes always do this." },
    { id = "0x6376700000000003", entry = "cvpwunderfizz", name = "Wunderfizz - CVP rework in Standard",
      description = "In standard and Starting Room matches Der Wunderfizz comes at round 25, however many perks you buy, as in Black Ops 6. Off: at round 20, or as soon as enough perks were bought. Cursed always does this. Survival, Directed and Mister Peeks Mayhem have the machine from the start and keep it." },
    { id = "0x6376700000000004", entry = "cvpdrops", name = "Zombie drops - CVP rework in Standard",
      description = "In standard and Survival matches killed zombies drop no lethals, tacticals and scorestreaks, only salvage, armor plates and ammo, with a little more salvage. Get your equipment at the workbench and from the loot of the map. Picky Eater still drops what you hold. The Cursed modes always do this. Directed, Rogue Run and Starting Room never change." },
  }
  local ROGUE_RUN_ROW = { id = "0x6376700000000012", entry = "cvproguerun", name = "Unlock Rogue Run Rewards", on_at_first = true,
    description = "The eight permanent upgrades of Rogue Run. On: you own them all from the first match, and its rewards show as completed. Off: you start without them, and the rewards show as not completed. Custom: only those you turn on under Show More. Kronos does not count these rewards, so you cannot earn the others. Counts from the next match." }
  local UNLOCK_ROWS = {
    ROGUE_RUN_ROW,
    { id = "0x6376700000000011", entry = "cvpintel", name = "Unlock Zombies Intel", on_at_first = true,
      description = "All Zombies Intel is open in the menus, shows as completed, and none lies on the maps. Off: the Intel you have not found yet is on the maps, and the menus show your own progress. Counts from the next match." },
  }
  -- Under Show More of the Rogue Run row. The order is also the order in the saved mix, which the match reads:
  -- cursed_vanilla_plus_rogue_run_all_upgrades.gsc has the same list. reward: for the rewards box.
  local REWARD_ROWS = {
    { id = "0x6376700000000021", reward = "uncommon starting pistol", name = "Unlock Uncommon Starting Pistol",
      description = "You start Rogue Run with an uncommon pistol. The rare one takes its place when that is on too." },
    { id = "0x6376700000000022", reward = "rare starting pistol", name = "Unlock Rare Starting Pistol",
      description = "You start Rogue Run with a rare pistol." },
    { id = "0x6376700000000023", reward = "armor upgrades", name = "Unlock Armor Upgrades",
      description = "Armor upgrades can be among the rewards after a round." },
    { id = "0x6376700000000024", reward = "pack-a-punch crystals", name = "Unlock Pack-a-Punch Crystals",
      description = "Pack-a-Punch crystals can be among the rewards after a round." },
    { id = "0x6376700000000025", reward = "aether tools", name = "Unlock Aether Tools",
      description = "Aether Tools can be among the rewards after a round." },
    { id = "0x6376700000000026", reward = "wonder weapons", name = "Unlock Wonder Weapons",
      description = "Wonder Weapons can be among the rewards after a round." },
    { id = "0x6376700000000027", reward = "augments", name = "Unlock Augments",
      description = "One more reward portal after a round, and Augments can be among the rewards." },
    { id = "0x6376700000000028", reward = "4th reward", name = "Unlock Permanent 4th Reward",
      description = "One more reward portal after a round." },
  }
  -- The mix of the player has no row of its own: "1,0,1,...", a number for each of REWARD_ROWS.
  local REWARD_MIX = { entry = "cvproguemix", name = "Rogue Run mix" }

  local ALL_ROWS, ALL_SAVED = {}, { REWARD_MIX }   -- what has a row, and what is remembered under an entry
  for _, rows in ipairs({ OPTION_ROWS, UNLOCK_ROWS, REWARD_ROWS }) do
    for _, option in ipairs(rows) do
      ALL_ROWS[#ALL_ROWS + 1] = option
      if option.entry ~= nil then ALL_SAVED[#ALL_SAVED + 1] = option end
    end
  end
  local CHECK_EVERY_MS = 500
  local MAX_CHECKS_TO_OPEN = 10                    -- 5 seconds for the page to open
  local CHECKS_UNTIL_NOTHING_SAVED = 10            -- settings still empty after 5 seconds in the lobby: the player has none
  local MAX_LOG_LINES = 80

  ---------------------------------------------------------------------------
  -- Names of the game and of Kronos
  ---------------------------------------------------------------------------
  local PLAY_TAB_WIDGET = GAME_NAMES.PLAY_TAB_WIDGET -- ZMPlayMenu: the PLAY tab of the Zombies lobby
  local SETTINGS_SCREEN = "0x62fef28ef5004504"     -- OptionsMenuLayout
  -- Functions. The first is in ACTIONS, the others are in OPTIONS.
  local OPEN_SETTINGS = "0x8ae007e284e3fc26"       -- (player, page id, by shortcut, without page list, refresh)
  local GET_PAGE_LIST = "0x8efe237d7efb0f68"       -- (player, pages to add) -> list of pages
  local GET_PAGES_BY_ID = "0x907ea00bf5887c1f"     -- the same pages -> page id to page
  local GET_PAGE = GAME_NAMES.GET_SETTINGS_PAGE    -- (player, page id) -> page; gives the title of the screen
  local GET_ROW = GAME_NAMES.GET_SETTINGS_ROW      -- (row id) -> row data
  local GET_ROW_IF_ALLOWED = "0x9f6c4b08602983fb"  -- (row id, player) -> row data
  -- Fields of a page, of its groups and of a row.
  local FIELD_ID, FIELD_NAME = GAME_NAMES.ID, GAME_NAMES.NAME
  local FIELD_LIST = GAME_NAMES.SETTINGS_LIST
  local FIELD_LIST_FUNCTION = GAME_NAMES.SETTINGS_LIST_FUNCTION -- page: the name of the OPTIONS function that gives its groups
  local FIELD_LOG_ID = "0x488ca93aa60dc466"
  local FIELD_ROW_ID = GAME_NAMES.SETTINGS_ROW_ID
  local FIELD_DESCRIPTION, FIELD_KIND = GAME_NAMES.DESCRIPTION, "0xa79439ef7bfa9c2d"
  local FIELD_CHOICES, FIELD_DEFAULT = "0x4bc513f856980a8a", "0x1230e315819fab00"
  local FIELD_READ, FIELD_CHANGE = "0x7ce4fd9430e80cea", "0x6568640b035a56df"
  local FIELD_SHOW_MORE = "0x80ce7405f2d5f2aa"     -- true: the rows in FIELD_LIST stand under Show More
  local READ_VALUE_AGAIN = "0xb31d4cb9ba875453"    -- event for a row on the screen: show the value it has now
  local OFF_CHOICE, ON_CHOICE, CUSTOM_CHOICE = 1, 2, 3   -- their places in the choices "Off", "On", "Custom"
  local OFF, ON, CUSTOM = "0", "1", "2"            -- how they are remembered
  -- Numbers of our own.
  local OUR_PAGE = "0x63767000000000ff"
  local OUR_LIST_FUNCTION = "0x63767000000000fe"
  -- What the settings screen remembers for the player. We put it back after our page,
  -- or the game's settings would open at the place our page was left.
  local REMEMBERED_BY_SCREEN = { "menuIndex", "selectedOption", "activeTabIndex", "activeSubTabIndexByTabIndex" }
  local STORE_NAME, STORE_COUNT = "kronos_bo6_zmb", 40

  -- One table for every copy of this file: a copy loaded again takes over.
  local shared = rawget(_G, "CursedVanillaPlusOptions") or {}
  rawset(_G, "CursedVanillaPlusOptions", shared)
  shared.copy = (shared.copy or 0) + 1
  shared.wanted = shared.wanted or {}              -- changes not written yet: entry -> its new value
  shared.lobby_checks = 0                          -- how often the timer saw the lobby
  local this_copy = shared.copy

  local log_lines = 0
  local function log_line(message)
    local menu_log = rawget(_G, "CursedVanillaPlusMenuLog")
    if menu_log == nil or log_lines >= MAX_LOG_LINES then return end
    log_lines = log_lines + 1
    menu_log.add_line("cvp options: " .. message)
  end

  -- The game's own hash of a name. Ids of pages and rows are hashes of another kind.
  local function name_hash(name) return rawget(_G, "CLUA").PushXHash(name) end
  local function id_hash(id) return rawget(_G, "CLUA").PushXHashAsset(id) end

  ---------------------------------------------------------------------------
  -- Reading and writing dvars
  ---------------------------------------------------------------------------
  local dvar_hashes = {}
  local function dvar_hash(name)
    if dvar_hashes[name] == nil then
      local make_hash = rawget(_G, "xhashdvar") or rawget(_G, "CLUA").PushXHashDvar
      dvar_hashes[name] = make_hash(name)
    end
    return dvar_hashes[name]
  end

  local function read_dvar(name)
    return tostring(rawget(_G, "Dvar").GetDvarString(dvar_hash(name)) or "")
  end

  -- true when the game really took the value.
  local function write_dvar(name, value)
    rawget(_G, "Dvar").SetDvarString(dvar_hash(name), value)
    return read_dvar(name) == value
  end

  local function store_name(index) return index == 0 and STORE_NAME or STORE_NAME .. index end

  ---------------------------------------------------------------------------
  -- The remembered options
  ---------------------------------------------------------------------------
  -- Where an entry is: the number of the setting, its text split around the entry,
  -- and the value. nil when it was never written.
  local function find_entry(entry)
    for index = 0, STORE_COUNT - 1 do
      local text = ";" .. read_dvar(store_name(index))
      local start, stop, value = text:find(";" .. entry .. "=([^;]*);")
      if start ~= nil then return index, text:sub(2, start), text:sub(stop + 1), value end
    end
    return nil
  end

  -- What the player chose last, also while it still waits to be written.
  local function chosen_value(option)
    local _, _, _, value = find_entry(option.entry)
    return shared.wanted[option.entry] or value or (option.on_at_first and ON or OFF)
  end
  local function is_on(option) return chosen_value(option) == ON end

  -- For each of REWARD_ROWS: does a match get it?
  local function unlocked_rewards()
    local choice, mix, unlocked = chosen_value(ROGUE_RUN_ROW), {}, {}
    for value in chosen_value(REWARD_MIX):gmatch("[^,]+") do mix[#mix + 1] = value end
    if #mix ~= #REWARD_ROWS then mix = {} end      -- never mixed: all of them
    for place in ipairs(REWARD_ROWS) do
      unlocked[place] = choice == ON or (choice == CUSTOM and mix[place] ~= OFF)
    end
    return unlocked
  end

  -- For our other menu files: is this switch on? The Intel screens ask for every piece, so the answer
  -- is kept until the timer looks again or the player changes a switch.
  shared.known_answers = {}
  function shared.is_on(entry)
    if shared.known_answers[entry] == nil then
      for _, option in ipairs(ALL_ROWS) do
        if option.entry == entry then shared.known_answers[entry] = is_on(option) end
      end
    end
    return shared.known_answers[entry] == true
  end

  -- The same for one reward of Rogue Run, by its name in REWARD_ROWS. nil: any other reward of Rogue Run. Those
  -- have no switch, so only Off keeps them locked.
  function shared.is_reward_unlocked(reward)
    local question = "reward: " .. tostring(reward)
    if shared.known_answers[question] == nil then
      local answer = chosen_value(ROGUE_RUN_ROW) ~= OFF
      local unlocked = unlocked_rewards()
      for place, row in ipairs(REWARD_ROWS) do
        if row.reward == reward then answer = unlocked[place] end
      end
      shared.known_answers[question] = answer
    end
    return shared.known_answers[question]
  end

  -- Kronos fills all its settings at once, so one with text in it is enough.
  local function are_settings_loaded()
    if shared.lobby_checks >= CHECKS_UNTIL_NOTHING_SAVED then return true end
    for index = 0, STORE_COUNT - 1 do
      if read_dvar(store_name(index)) ~= "" then return true end
    end
    return false
  end

  -- Changes only our own entry. A new one goes into the last empty setting.
  local function remember(option, value)
    local entry_text = option.entry .. "=" .. value .. ";"
    local index, before, after = find_entry(option.entry)
    if index == nil then
      for empty = STORE_COUNT - 1, 0, -1 do
        if read_dvar(store_name(empty)) == "" then index, before, after = empty, "", "" break end
      end
    end
    if index == nil then return false, "no empty setting" end
    local written = write_dvar(store_name(index), before .. entry_text .. after)
    -- Kronos's menu code remembers the settings for a moment: tell it to read them again.
    local kronos = rawget(_G, "KronosBo6ZombieBuilds")
    if type(kronos) == "table" then kronos.stale = true end
    return written, "setting " .. index
  end

  -- Writes the changes that wait. Called at every change and by the timer.
  local function remember_wanted()
    if next(shared.wanted) == nil or not are_settings_loaded() then return end
    for _, option in ipairs(ALL_SAVED) do
      local value = shared.wanted[option.entry]
      if value ~= nil then
        local written, where = remember(option, value)
        if written then
          shared.wanted[option.entry] = nil
          log_line(option.name .. " remembered as " .. value .. " (" .. where .. ")")
        elseif not shared.refused then
          shared.refused = true
          log_line("ERROR: " .. option.name .. " not remembered yet (" .. where .. "), trying again")
        end
      end
    end
  end

  -- For the log, once: what the options were when the settings had been loaded.
  local function log_loaded_options()
    if shared.logged_options or not are_settings_loaded() then return end
    shared.logged_options = true
    for _, option in ipairs(ALL_SAVED) do
      local index, _, _, value = find_entry(option.entry)
      log_line("settings loaded, " .. option.name .. " was " .. tostring(value)
        .. (index and " (setting " .. index .. ")" or ""))
    end
  end

  ---------------------------------------------------------------------------
  -- Our page and its rows, in the form the settings screen wants
  ---------------------------------------------------------------------------
  -- Turns { [FIELD_...] = value } into a table the game can read: the fields get their
  -- hashes, and a field asked for by its plain name is found too.
  local function game_table(fields)
    local hashed = {}
    for field, value in pairs(fields) do hashed[name_hash(field)] = value end
    local hashes = rawget(_G, "XHash")
    if type(hashes) == "table" and hashes.SetAutoXHashMetatable then
      return hashes.SetAutoXHashMetatable(hashed, 0) or hashed
    end
    return hashed
  end

  -- place: its number in the game's list of pages.
  local function new_page(place)
    local page = {
      [name_hash(FIELD_ID)] = id_hash(OUR_PAGE),
      [name_hash(FIELD_NAME)] = function() return PAGE_TITLE end,
      [name_hash(FIELD_LIST_FUNCTION)] = name_hash(OUR_LIST_FUNCTION),
    }
    page.index = place
    return page
  end

  local function list_of_rows(options)
    local rows = {}
    for number, option in ipairs(options) do rows[number] = game_table({ [FIELD_ROW_ID] = id_hash(option.id) }) end
    return rows
  end
  -- These three are for cursed_vanilla_plus_debug_options_page_post.lua. A group is a heading with its rows.
  function shared.unlock_rows() return list_of_rows(UNLOCK_ROWS) end
  function shared.unlock_rows_with_show_more()
    local rows = list_of_rows(UNLOCK_ROWS)
    for place, option in ipairs(UNLOCK_ROWS) do
      if option == ROGUE_RUN_ROW then
        rows[place] = game_table({ [FIELD_ROW_ID] = id_hash(option.id), [FIELD_SHOW_MORE] = true, [FIELD_LIST] = list_of_rows(REWARD_ROWS) })
      end
    end
    return rows
  end
  function shared.new_group(heading, rows) return game_table({ [FIELD_NAME] = heading, [FIELD_LIST] = rows }) end

  -- The page has one group with all its rows.
  local function page_groups()
    local rows = list_of_rows(OPTION_ROWS)
    return { game_table({
      [FIELD_NAME] = function() return PAGE_TITLE end,
      [FIELD_LOG_ID] = "cvp_options",
      [FIELD_LIST] = { shared.new_group(ROWS_HEADING, rows) },
    }) }
  end

  local function option_with_id(id)
    for _, option in ipairs(ALL_ROWS) do
      if id == id_hash(option.id) then return option end
    end
    return nil
  end

  -- What the row shows: the place of its choice.
  local function shown_choice(option)
    if option == ROGUE_RUN_ROW then
      local value = chosen_value(option)
      return value == CUSTOM and CUSTOM_CHOICE or value == OFF and OFF_CHOICE or ON_CHOICE
    end
    for place, row in ipairs(REWARD_ROWS) do
      if row == option then return unlocked_rewards()[place] and ON_CHOICE or OFF_CHOICE end
    end
    return is_on(option) and ON_CHOICE or OFF_CHOICE
  end

  -- The Rogue Run choice and its switches change each other. The rows on the screen only know their own change,
  -- so we tell the others to read their value again.
  -- shared.settings_window: set by cursed_vanilla_plus_debug_options_page_post.lua when it draws our rows.
  local function update_rows_on_screen(player, changed_option)
    local menu = shared.settings_window ~= nil and shared.settings_window:GetCurrentMenu()
    if not menu then return end
    for _, row in ipairs(rawget(_G, "OPTIONS").Menu.GetOptionWidgets(menu)) do
      local option = row.id ~= nil and option_with_id(row.id)
      if option and option ~= changed_option and row._currentValue ~= shown_choice(option) then
        row:processEvent({ name = name_hash(READ_VALUE_AGAIN), controllerIndex = player })
      end
    end
  end

  -- Remembers what a press on the row means. A reward switch has no entry: it changes the mix and the choice.
  local function want_choice(option, choice)
    if option == ROGUE_RUN_ROW then
      shared.wanted[option.entry] = choice == CUSTOM_CHOICE and CUSTOM or choice == ON_CHOICE and ON or OFF
    elseif option.entry ~= nil then
      shared.wanted[option.entry] = choice == ON_CHOICE and ON or OFF
    else
      local unlocked, mix, count = unlocked_rewards(), {}, 0
      for place, row in ipairs(REWARD_ROWS) do
        if row == option then unlocked[place] = choice == ON_CHOICE end
        mix[place] = unlocked[place] and ON or OFF
        if unlocked[place] then count = count + 1 end
      end
      local all_the_same = count == 0 or count == #REWARD_ROWS
      if not all_the_same then shared.wanted[REWARD_MIX.entry] = table.concat(mix, ",") end
      shared.wanted[ROGUE_RUN_ROW.entry] = count == 0 and OFF or all_the_same and ON or CUSTOM
    end
  end

  local function row_data(option)
    local is_choice = option == ROGUE_RUN_ROW
    local choices = is_choice and { "Off", "On", "Custom" } or { "Off", "On" }
    return game_table({
      [FIELD_ID] = id_hash(option.id),
      [FIELD_ROW_ID] = id_hash(option.id),
      [FIELD_NAME] = option.name,
      [FIELD_DESCRIPTION] = option.description,
      [FIELD_KIND] = is_choice and "Dropdown" or "ToggleButton",
      [FIELD_CHOICES] = choices,
      [FIELD_DEFAULT] = (option.on_at_first or option.reward) and ON_CHOICE or OFF_CHOICE,
      [FIELD_READ] = function() return shown_choice(option) end,
      [FIELD_CHANGE] = function(player, choice)
        if choice == shown_choice(option) then return end   -- nothing new: a row that read its value again
        want_choice(option, choice)
        shared.known_answers = {}
        log_line(option.name .. " set to " .. tostring(choices[choice])
          .. (are_settings_loaded() and "" or ", waiting for the saved settings"))
        remember_wanted()
        if is_choice or option.reward ~= nil then
          local succeeded, error_message = pcall(update_rows_on_screen, player, option)
          if not succeeded then log_line("ERROR updating the rows: " .. tostring(error_message)) end
        end
      end,
    })
  end

  ---------------------------------------------------------------------------
  -- Opening the page, and tidying up after it
  ---------------------------------------------------------------------------
  local function screen_memory(player)
    return LUI.FlowManager.GetPerControllerPersistentData(player)
  end

  local function open_page(player)
    local options = rawget(_G, "OPTIONS")
    local loader = rawget(_G, "CursedVanillaPlusMenuFixesLoader")
    local hooks = type(loader) == "table" and loader.hooks or {}
    if type(options) ~= "table" or not hooks["cvp options: page list"] or not hooks["cvp options: pages by id"]
      or not hooks["cvp options: row"] or not hooks["cvp options: allowed row"] then
      log_line("ERROR: the settings screen is not ready")
      return
    end
    options[name_hash(OUR_LIST_FUNCTION)] = page_groups
    local memory, kept = screen_memory(player), {}
    for _, name in ipairs(REMEMBERED_BY_SCREEN) do
      kept[name] = memory[name]
      memory[name] = nil
    end
    shared.open_page = { player = player, kept = kept, checks = 0, seen = false, built = false }
    log_line("button pressed, opening the page")
    -- "By shortcut" is true: otherwise the screen opens the settings drawer when it closes.
    rawget(_G, "ACTIONS")[name_hash(OPEN_SETTINGS)](player, id_hash(OUR_PAGE), true, true, false)
  end

  local function put_back_memory(page)
    shared.open_page = nil
    local memory = screen_memory(page.player)
    for _, name in ipairs(REMEMBERED_BY_SCREEN) do memory[name] = page.kept[name] end
  end

  -- Called by the timer while our page is open or opening.
  local function check_page()
    local page = shared.open_page
    if page == nil then return end
    page.checks = page.checks + 1
    if LUI.FlowManager.IsInStack(name_hash(SETTINGS_SCREEN)) then
      if not page.seen then log_line("page open") end
      page.seen, page.gone = true, false
    elseif page.seen then
      -- One more round, so the screen has written its memory for the last time.
      if page.gone then put_back_memory(page) log_line("page closed") end
      page.gone = true
    elseif page.checks >= MAX_CHECKS_TO_OPEN then
      put_back_memory(page)
      log_line("ERROR: the page did not open")
    end
  end

  ---------------------------------------------------------------------------
  -- The button, for cursed_vanilla_plus_lobby_button_list_post.lua
  ---------------------------------------------------------------------------
  local lobby_buttons = rawget(_G, "CursedVanillaPlusLobbyButtons")
  if type(lobby_buttons) ~= "table" then
    lobby_buttons = {}
    rawset(_G, "CursedVanillaPlusLobbyButtons", lobby_buttons)
  end
  -- screen: back from the settings screen the lobby selects CVP OPTIONS again.
  lobby_buttons["cvp options"] = { text = BUTTON_TEXT, on_press = open_page, screen = SETTINGS_SCREEN }

  ---------------------------------------------------------------------------
  -- Start: the hooks and the timer
  ---------------------------------------------------------------------------
  local fixes = rawget(_G, "CursedVanillaPlusMenuFixes")
  if type(fixes) ~= "table" then
    fixes = {}
    rawset(_G, "CursedVanillaPlusMenuFixes", fixes)
  end

  fixes["cvp options"] = {
    module_name = "MenuBuilder",
    function_name = "BuildRegisteredType",   -- builds every widget of the game: (type, options) -> the widget
    only_for = PLAY_TAB_WIDGET,
    change_answers = function(answers) shared.screen = answers[1] end,   -- for the timer: is the lobby open?
  }
  -- Our page joins the game's pages only while the screen is being built, so the settings
  -- drawer never lists it. The screen keeps the game's pages too: the gear button still
  -- works while our page is open.
  fixes["cvp options: screen"] = {
    module_name = "MenuBuilder",
    function_name = "BuildRegisteredType",
    only_for = SETTINGS_SCREEN,
    before_call = function() if shared.open_page ~= nil then shared.open_page.built = false end end,
    change_answers = function() if shared.open_page ~= nil then shared.open_page.built = true end end,
  }
  -- With a second value the game prepares something of its own: not for us.
  local function wants_our_page(pages_to_add)
    return shared.open_page ~= nil and not shared.open_page.built and pages_to_add == nil
  end
  fixes["cvp options: page list"] = {
    module_name = "OPTIONS", function_hash = GET_PAGE_LIST,
    change_answers = function(answers, _, player, pages_to_add)
      if not wants_our_page(pages_to_add) then return end
      local pages = {}
      for place, page in ipairs(answers[1]) do pages[place] = page end
      pages[#pages + 1] = new_page(#pages + 1)
      answers[1] = pages
      screen_memory(player).menuIndex = #pages       -- the screen then selects our rows at once
    end,
  }
  fixes["cvp options: pages by id"] = {
    module_name = "OPTIONS", function_hash = GET_PAGES_BY_ID,
    change_answers = function(answers, _, _, pages_to_add)
      if not wants_our_page(pages_to_add) then return end
      local pages, count = {}, 0
      for id, page in pairs(answers[1]) do pages[id], count = page, count + 1 end
      pages[id_hash(OUR_PAGE)] = new_page(count + 1)
      answers[1] = pages
    end,
  }
  fixes["cvp options: page"] = {
    module_name = "OPTIONS", function_hash = GET_PAGE,
    own_answer = function(_, _, page_id)
      if page_id == id_hash(OUR_PAGE) then return new_page(1) end
    end,
  }
  local function answer_row(_, row_id)
    local option = row_id ~= nil and option_with_id(row_id)
    if option then return row_data(option) end
  end
  fixes["cvp options: row"] = { module_name = "OPTIONS", function_hash = GET_ROW, own_answer = answer_row }
  fixes["cvp options: allowed row"] = { module_name = "OPTIONS", function_hash = GET_ROW_IF_ALLOWED, own_answer = answer_row }

  local timer = LUI.UIElement.new()
  LUI.GetRoot():addElement(timer)
  local function check_again()
    if shared.copy ~= this_copy then return end
    shared.known_answers = {}
    local succeeded, error_message = pcall(check_page)
    if not succeeded then log_line("ERROR: " .. tostring(error_message)) end
    if shared.screen ~= nil and shared.screen:getParent() ~= nil then
      shared.lobby_checks = shared.lobby_checks + 1
      for _, work in ipairs({ log_loaded_options, remember_wanted }) do
        succeeded, error_message = pcall(work)
        if not succeeded then log_line("ERROR: " .. tostring(error_message)) end
      end
    end
    timer:Wait(CHECK_EVERY_MS).onComplete = check_again
  end
  check_again()
end
