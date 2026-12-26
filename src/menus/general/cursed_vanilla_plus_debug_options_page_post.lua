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
-- The hook itself is in cursed_vanilla_plus_menu_fixes_loader_post.lua.
-- Log lines "[cvp] debug options: ..." in cod25\poi_reg.log.

do
  ---------------------------------------------------------------------------
  -- SETTINGS
  ---------------------------------------------------------------------------
  local PAGE_ICON = "icon_section_patch_notes"     -- the picture of the PATCH NOTES button; nil: leave the white square
  local HIDE_DOUBLE_ROWS = true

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

  local function without_double_rows(sections, player, log_line)
    local doubles = find_double_rows(sections, player)
    if next(doubles) == nil then
      log_line("no double rows found")
      return sections
    end
    for row_id, name in pairs(doubles) do log_line("row hidden: " .. name .. " (" .. tostring(row_id) .. ")") end
    return copy_without(sections, doubles)
  end

  -- The function the page gets: the game's sections, without the double rows.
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
      local succeeded, answer = pcall(without_double_rows, sections, player, log_line)
      if succeeded then return answer end
      log_line("ERROR hiding the double rows: " .. tostring(answer))
      return sections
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
    if HIDE_DOUBLE_ROWS then
      options[key(OUR_LIST_FUNCTION)] = new_list_function(page[key(FIELD_LIST)], page[key(FIELD_LIST_FUNCTION)], log_line)
      page[key(FIELD_LIST_FUNCTION)] = key(OUR_LIST_FUNCTION)
    end
  end

  local fixes = rawget(_G, "CursedVanillaPlusMenuFixes")
  if type(fixes) ~= "table" then
    fixes = {}
    rawset(_G, "CursedVanillaPlusMenuFixes", fixes)
  end
  fixes["debug options"] = fix
end
