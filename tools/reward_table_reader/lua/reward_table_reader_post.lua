-- Reward Table Reader: a test tool, not part of Cursed Vanilla Plus. It only writes to the log.
--
-- THE QUESTION: the box at the bottom right of the map selection shows the rewards of a map. It is missing in
-- Rogue Run, Starting Room, Cursed Survival and on five Survival maps. Which rewards does the game have for those,
-- with which goals, and to which playlist numbers do they belong?
--
-- How to use it:
--   1. Deploy with .\deploy.ps1 -RewardTable, and turn the tool on in the Kronos launcher.
--   2. In the Zombies menu, open each mode and select its maps one by one. No match needed.
--   3. Read the log: cod25\poi_reg.log, the lines that start with "[rewards]". The game writes this file anew at every start.
--
-- What it writes:
--   columns   the names (hashes) of the table's columns, with their place in a row
--   row       every row of the table, as the game has it: "place=value", without the empty ones. Then the name of the
--             reward in your language, when the game knows it.
--   card      once for every card you can select in a mode: playlist number, name, map, is it Survival, does the game
--             have Intel for it
--   selected  how many rewards the game finds for the card you select. 0: no box.
--
-- How: the game asks PlaylistUtils[COUNT_REWARDS] how many rewards a card has, each time you select one. We let the
-- game answer, pass its answer on as it is, and write down what it was about.

do
  ---------------------------------------------------------------------------
  -- Settings
  ---------------------------------------------------------------------------
  local MAX_ROWS = 1500                  -- of the table, against an endless log
  local RETRY_MS = 1000                  -- pause between two looks for the game's functions and the table
  local MAX_TRIES = 300                  -- then give up (5 minutes)
  local LINE_START = "[rewards] "

  ---------------------------------------------------------------------------
  -- Names in the game (hashes). In front: the game's module it is in.
  ---------------------------------------------------------------------------
  local REWARD_TABLE = "0x1122c352f5918515"          -- CSV: the table with the rewards of each playlist
  local COUNT_TABLE_ROWS = "0x1fd4e49a34dd43ae"      -- StringTable: (file name) -> how many rows
  local GET_TABLE_ROW = "0x46e34eac0192fa9f"         -- StringTable: (file name, row from 0) -> its values, from 1
  local COLUMN_REWARD_ITEM = "0xcdece8ad70d584b7"    -- column: the item you get
  local COUNT_REWARDS = "0xfd6d763bea2f5597"         -- PlaylistUtils: (player, card) -> how many rewards
  local GET_CARDS = "0x837a1ca9e92f5696"             -- Lobby: (player) -> the cards of the chosen mode
  local HAS_INTEL = "0xc47392c0e0267048"             -- ZMIntelUtils: (card name) -> does this map have Intel?
  local ITEM_NUMBER = "0x4ff8d6573f9e5f89"           -- LOOT: (value of the column) -> number of the item
  local ITEM_KIND = "0x09f358aa3e42b7f7"             -- LOOT: (number) -> kind of the item
  local ITEM_REF = "0x3d5d69ba555e016d"              -- LOOT: (number) -> the game's own name of it
  local ITEM_NAME = "0x46b7ac889104ded3"             -- LOOT: (kind, own name, number, nil, true) -> its name on the screen

  local function name_hash(name) return rawget(_G, "CLUA").PushXHash(name) end
  local function write_line(message) pcall(function() rawget(_G, "KRONOS").log(LINE_START .. tostring(message)) end) end

  -- What a function gives, or nil when it fails: one bad row must not stop the rest.
  local function try(ask, ...)
    local succeeded, answer = pcall(ask, ...)
    if succeeded then return answer end
    return nil
  end

  ---------------------------------------------------------------------------
  -- The table
  ---------------------------------------------------------------------------
  local function reward_name(value)
    local loot = rawget(_G, "LOOT")
    local number = tonumber(loot[name_hash(ITEM_NUMBER)](value))
    if number == nil then return nil end
    return loot[name_hash(ITEM_NAME)](loot[name_hash(ITEM_KIND)](number), loot[name_hash(ITEM_REF)](number), number, nil, true)
  end

  -- Returns true when the table was there.
  local function write_table()
    local reward_table = rawget(_G, "CSV")[name_hash(REWARD_TABLE)]
    local string_table = rawget(_G, "StringTable")
    local file_name = rawget(_G, "CSV").GetFileName(reward_table)
    local row_count = string_table[name_hash(COUNT_TABLE_ROWS)](file_name)
    if type(row_count) ~= "number" or row_count < 1 then return false end

    local columns, last_column = {}, 0
    for column_name, place in pairs(reward_table.cols) do
      columns[#columns + 1] = tostring(place) .. "=" .. tostring(column_name)
      last_column = math.max(last_column, tonumber(place) or 0)
    end
    table.sort(columns)
    write_line("table " .. tostring(file_name) .. ": " .. row_count .. " rows")
    write_line("columns " .. table.concat(columns, ", "))

    for row = 0, math.min(row_count, MAX_ROWS) - 1 do
      local values = try(string_table[name_hash(GET_TABLE_ROW)], file_name, row)
      if type(values) == "table" then
        local shown = {}
        for place = 0, last_column do
          local value = values[place + 1]        -- the columns count from 0, the values of a row from 1
          if value ~= nil and tostring(value) ~= "" then shown[#shown + 1] = place .. "=" .. tostring(value) end
        end
        local item = values[(reward_table.cols[name_hash(COLUMN_REWARD_ITEM)] or last_column) + 1]
        write_line("row " .. row .. ": " .. table.concat(shown, " ; ") .. " ; reward: " .. tostring(try(reward_name, item)))
      else
        write_line("row " .. row .. ": could not be read")
      end
    end
    write_line("end of the table")
    return true
  end

  ---------------------------------------------------------------------------
  -- The cards
  ---------------------------------------------------------------------------
  local seen = rawget(_G, "RewardTableReaderSeen") or { cards = {}, selected = {} }
  rawset(_G, "RewardTableReaderSeen", seen)      -- the menus load this file again after a match: write nothing twice

  local function describe(card, player)
    local function value(field)
      local source = card.playlistDataSource and card.playlistDataSource[field]
      return source and tostring(try(source.GetValue, source, player)) or "?"
    end
    local has_intel = try(rawget(_G, "ZMIntelUtils")[name_hash(HAS_INTEL)], card.playlistRef)
    return "playlist " .. tostring(card.playlistID) .. ", name " .. tostring(card.playlistRef) .. ", map " .. value("mapName")
      .. ", survival " .. value("isZMSurvivalPlaylist") .. ", intel " .. tostring(has_intel)
  end

  local function write_cards(player, selected_place, reward_count)
    local cards = rawget(_G, "Lobby")[name_hash(GET_CARDS)](player)
    for _, card in ipairs(cards) do
      local card_id = tostring(card.playlistID)
      if not seen.cards[card_id] then
        seen.cards[card_id] = true
        write_line("card: " .. describe(card, player))
      end
    end
    local selected = cards[selected_place]
    if selected == nil then return end
    local line = "selected: playlist " .. tostring(selected.playlistID) .. ", " .. tostring(reward_count) .. " rewards"
    if not seen.selected[line] then
      seen.selected[line] = true
      write_line(line)
    end
  end

  -- Wraps the game's function once. Its answer always goes on as it is.
  local function listen_to_the_box()
    local playlist_utils = rawget(_G, "PlaylistUtils")
    if type(playlist_utils) ~= "table" then return false end
    local key = name_hash(COUNT_REWARDS)
    local count_rewards = rawget(playlist_utils, key)
    if type(count_rewards) ~= "function" then return false end
    if count_rewards == seen.wrapper then return true end
    seen.wrapper = function(player, selected_place, ...)
      local reward_count = count_rewards(player, selected_place, ...)
      local succeeded, problem = pcall(write_cards, player, selected_place, reward_count)
      if not succeeded then write_line("ERROR in the cards: " .. tostring(problem)) end
      return reward_count
    end
    playlist_utils[key] = seen.wrapper
    write_line("listening: select the maps of each mode one by one")
    return true
  end

  ---------------------------------------------------------------------------
  -- The game's modules may not exist yet when this file loads: try again for a while.
  -- The timer is an empty widget of our own.
  ---------------------------------------------------------------------------
  local tries, timer, is_listening = 0, nil, false
  local function keep_trying()
    tries = tries + 1
    is_listening = is_listening or try(listen_to_the_box) == true
    if not seen.table_written then
      local succeeded, answer = pcall(write_table)
      seen.table_written = succeeded and answer == true
      if tries == MAX_TRIES and not seen.table_written then write_line("gave up on the table: " .. tostring(answer)) end
    end
    if tries == MAX_TRIES and not is_listening then write_line("gave up: the game's function for the box is not there") end
    if tries >= MAX_TRIES or (is_listening and seen.table_written) then return end
    if timer == nil then
      timer = LUI.UIElement.new()
      LUI.GetRoot():addElement(timer)
    end
    timer:Wait(RETRY_MS).onComplete = function() pcall(keep_trying) end
  end
  pcall(keep_trying)
end
