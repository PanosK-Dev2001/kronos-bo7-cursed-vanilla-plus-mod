-- Cursed Vanilla Plus: the Debug Options page of the settings.
--
-- The page is a hidden one of the game itself. Kronos opens it and puts its own settings in
-- front of the game's few. Two things were left over from the game's own page:
--   - it has no icon, so its button shows a white square. We give it the icon of PATCH NOTES,
--   - its last two rows are both "Combat Roll Camera", a setting that has its place on another
--     page. We take them out here; the setting itself stays as it is.
--
-- How: the game asks OPTIONS[0xfec7d49c20195a9e] for a page, for the list of buttons and for
-- the page itself. In the answer for this page we fill in the icon, and the name of a function
-- of our own that gives the rows. Kronos still adds its settings to what that function gives.
--
-- The two rows are found by their name: no other rows of the game's own page have the same name
-- twice. So this works in every language, and Kronos's settings are never touched.
--
-- At the end of the page stands a category of our own, CVP UNLOCKS (2026-12-28): what our mod unlocks, as
-- switches. What they are, and how they are saved: cursed_vanilla_plus_lobby_cvp_options_post.lua.
-- This takes two steps, because Kronos makes one group of the whole page and drops every other one:
--   1. our rows go to the end of the game's first group, which Kronos keeps,
--   2. the window that draws the settings gets the finished groups. There we take our rows out again
--      and give them a group with a heading. Should step 2 fail, they still show at the end of the list.
-- The switches under Show More come in step 2 too: Kronos keeps only the number of a row, not what is in it.
--
-- The hook itself is in cursed_vanilla_plus_menu_fixes_loader_post.lua.
-- Log lines "[cvp] debug options: ..." in cod25\poi_reg.log.

do
  ---------------------------------------------------------------------------
  -- SETTINGS
  ---------------------------------------------------------------------------
  local PAGE_ICON = "icon_section_patch_notes"     -- the picture of the PATCH NOTES button; nil: leave the white square
  local HIDE_DOUBLE_ROWS = true
  local ADD_CVP_UNLOCKS = true
  local CVP_UNLOCKS_HEADING = "CVP UNLOCKS"

  ---------------------------------------------------------------------------
  -- Names of the game, all in the table OPTIONS
  ---------------------------------------------------------------------------
  local GET_PAGE = GAME_NAMES.GET_SETTINGS_PAGE    -- (player, page id) -> a new table with the page
  local GET_ROWS = "0x4a4b7403f983e744"            -- (name of a list of rows) -> its sections
  local GET_ROW = GAME_NAMES.GET_SETTINGS_ROW      -- (row id) -> what the row is: its name, kind...
  local FIELD_ICON = "0xdbff4cc56c2092f0"
  local FIELD_LIST = GAME_NAMES.SETTINGS_LIST      -- page: the name of its list. Section, group: what is in it
  local FIELD_LIST_FUNCTION = GAME_NAMES.SETTINGS_LIST_FUNCTION -- page: the name of the OPTIONS function that gives its sections
  local FIELD_ROW_ID = GAME_NAMES.SETTINGS_ROW_ID
  local FIELD_NAME = GAME_NAMES.NAME                -- of a group: its heading
  local SETTINGS_WINDOW = "0x2ccf0c2ee9a439c8"     -- the widget that draws the rows; its UpdateOptions( player, groups, ... ) gets them
  local OUR_LIST_FUNCTION = "0x63767000000000fd"   -- a number of our own
  local NAME_NOT_KNOWN = "Unavailable"             -- what the game calls a row without a name

  local fix = { module_name = "OPTIONS", function_hash = GET_PAGE }

  local function key(hash) return fix.game_hash("PushXHash", hash) end

  -- Calls use_row( row ) for every row in the sections and their groups.
  local function for_each_row(list, use_row)
    for _, entry in ipairs(list) do
      if type(entry) == "table" then
        local inside = entry[key(FIELD_LIST)]
        if type(inside) == "table" then
          for_each_row(inside, use_row)
        elseif entry[key(FIELD_ROW_ID)] ~= nil then
          use_row(entry)
        end
      end
    end
  end

  -- The name on the screen, or nil when the game does not know it (yet).
  local function row_name(row_id, player)
    local options = rawget(_G, "OPTIONS")
    local row = options[key(GET_ROW)](row_id)
    local name = row ~= nil and options.GetOptionName(row, player) or nil
    if type(name) ~= "string" or name == "" or name == NAME_NOT_KNOWN then return nil end
    return name
  end

  -- row id -> its name, for every row that shares its name with another one.
  local function find_double_rows(sections, player)
    local ids_by_name = {}
    for_each_row(sections, function(row)
      local row_id = row[key(FIELD_ROW_ID)]
      local name = row_name(row_id, player)
      if name ~= nil then
        ids_by_name[name] = ids_by_name[name] or {}
        table.insert(ids_by_name[name], row_id)
      end
    end)
    local doubles = {}
    for name, ids in pairs(ids_by_name) do
      if #ids > 1 then
        for _, row_id in ipairs(ids) do doubles[row_id] = name end
      end
    end
    return doubles
  end

  -- A copy without those rows. The game's own tables stay as they are: it uses them again.
  -- Only for the game's own tables: copying a copy stops with an error of the game (2026-12-28).
  local function copy_without(list, unwanted_rows)
    local copy = {}
    for _, entry in ipairs(list) do
      local inside = type(entry) == "table" and entry[key(FIELD_LIST)] or nil
      if type(inside) == "table" then
        local entry_copy = {}
        for field, value in pairs(entry) do entry_copy[field] = value end
        entry_copy[key(FIELD_LIST)] = copy_without(inside, unwanted_rows)
        local behaviour = getmetatable(entry)
        if type(behaviour) == "table" then setmetatable(entry_copy, behaviour) end
        copy[#copy + 1] = entry_copy
      elseif type(entry) ~= "table" or unwanted_rows[entry[key(FIELD_ROW_ID)]] == nil then
        copy[#copy + 1] = entry
      end
    end
    return copy
  end

  -- Row id -> name of the rows to leave out. After an error none: the page keeps all its rows.
  local function rows_to_hide(sections, player, log_line)
    if not HIDE_DOUBLE_ROWS then return {} end
    local succeeded, doubles = pcall(find_double_rows, sections, player)
    if not succeeded then
      log_line("ERROR hiding the double rows: " .. tostring(doubles))
      return {}
    end
    if next(doubles) == nil then log_line("no double rows found") end
    for row_id, name in pairs(doubles) do log_line("row hidden: " .. name .. " (" .. tostring(row_id) .. ")") end
    return doubles
  end

  -- Our switches behind the last row of the first group, the only one Kronos keeps.
  -- our_copy: the copy from copy_without, never the game's own sections.
  local function add_cvp_unlocks(our_copy, log_line)
    local shared_options = rawget(_G, "CursedVanillaPlusOptions")
    local first_group = our_copy[1] and our_copy[1][key(FIELD_LIST)] and our_copy[1][key(FIELD_LIST)][1]
    local rows = first_group and first_group[key(FIELD_LIST)]
    if type(shared_options) ~= "table" or shared_options.unlock_rows == nil or rows == nil then
      log_line("no place for the CVP unlocks")
      return
    end
    for _, row in ipairs(shared_options.unlock_rows()) do rows[#rows + 1] = row end
    log_line("CVP unlocks added")
  end

  -- The function the page gets: the game's sections, without the double rows and with our switches.
  local function new_list_function(list_name, games_function, log_line)
    return function(player)
      local options = rawget(_G, "OPTIONS")
      local sections
      if games_function ~= nil and options[games_function] ~= nil then
        sections = options[games_function](player)
      else
        sections = options[key(GET_ROWS)](list_name)
      end
      if type(sections) ~= "table" then return sections end
      local copied, our_copy = pcall(copy_without, sections, rows_to_hide(sections, player, log_line))
      if not copied then
        log_line("ERROR copying the page: " .. tostring(our_copy))
        return sections
      end
      if ADD_CVP_UNLOCKS then
        local succeeded, error_message = pcall(add_cvp_unlocks, our_copy, log_line)
        if not succeeded then log_line("ERROR adding the CVP unlocks: " .. tostring(error_message)) end
      end
      return our_copy
    end
  end

  function fix.change_answers(answers, log_line, _, page_id)
    local page = answers[1]
    local options = rawget(_G, "OPTIONS")
    if type(page) ~= "table" or page_id == nil or page_id ~= options.TabIds.DEBUG then return end
    if PAGE_ICON ~= nil then
      log_line("icon was " .. tostring(page[key(FIELD_ICON)]) .. ", now " .. PAGE_ICON)
      page[key(FIELD_ICON)] = PAGE_ICON
    end
    if HIDE_DOUBLE_ROWS or ADD_CVP_UNLOCKS then
      options[key(OUR_LIST_FUNCTION)] = new_list_function(page[key(FIELD_LIST)], page[key(FIELD_LIST_FUNCTION)], log_line)
      page[key(FIELD_LIST_FUNCTION)] = key(OUR_LIST_FUNCTION)
    end
  end

  ---------------------------------------------------------------------------
  -- Step 2: the category
  ---------------------------------------------------------------------------
  -- The same groups, with our rows in a group of their own behind them. nil when our rows are not on this page.
  -- New tables only: the screen draws the same groups again when the player comes back to the page.
  local function with_cvp_category(groups)
    local shared_options = rawget(_G, "CursedVanillaPlusOptions")
    if type(groups) ~= "table" or type(shared_options) ~= "table" or shared_options.unlock_rows_with_show_more == nil then return nil end
    local is_ours = {}
    for _, row in ipairs(shared_options.unlock_rows()) do is_ours[row[key(FIELD_ROW_ID)]] = true end
    local new_groups, found_ours = {}, false
    for place, group in ipairs(groups) do
      local rows = type(group) == "table" and group[key(FIELD_LIST)] or nil
      local other_rows, ours_here = {}, 0
      for _, row in ipairs(type(rows) == "table" and rows or {}) do
        local row_id = row[key(FIELD_ROW_ID)]
        if row_id ~= nil and is_ours[row_id] then
          ours_here = ours_here + 1
          found_ours = true
        else
          other_rows[#other_rows + 1] = row
        end
      end
      new_groups[place] = ours_here > 0 and shared_options.new_group(group[key(FIELD_NAME)], other_rows) or group
    end
    if not found_ours then return nil end
    new_groups[#new_groups + 1] = shared_options.new_group(CVP_UNLOCKS_HEADING, shared_options.unlock_rows_with_show_more())
    return new_groups
  end

  -- Each settings window gets our step in front of its own UpdateOptions.
  local window_fix = { module_name = "MenuBuilder", function_name = "BuildRegisteredType", only_for = SETTINGS_WINDOW }
  function window_fix.change_answers(answers, log_line)
    local window = answers[1]
    local games_update = window ~= nil and window.UpdateOptions
    if not ADD_CVP_UNLOCKS or type(games_update) ~= "function" then return end
    window.UpdateOptions = function(this_window, player, groups, ...)
      local succeeded, new_groups = pcall(with_cvp_category, groups)
      if not succeeded then
        log_line("ERROR making the category: " .. tostring(new_groups))
        new_groups = nil
      end
      if new_groups ~= nil then
        rawget(_G, "CursedVanillaPlusOptions").settings_window = this_window   -- there it finds our rows again
        log_line("category shown")
      end
      return games_update(this_window, player, new_groups or groups, ...)
    end
  end

  local fixes = rawget(_G, "CursedVanillaPlusMenuFixes")
  if type(fixes) ~= "table" then
    fixes = {}
    rawset(_G, "CursedVanillaPlusMenuFixes", fixes)
  end
  fixes["debug options"] = fix
  fixes["debug options: window"] = window_fix
end
