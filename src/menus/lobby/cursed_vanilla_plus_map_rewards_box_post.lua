-- Cursed Vanilla Plus: the rewards box of a map in every mode that has rewards of ours to unlock (2026-12-28).
--
-- THE BOX at the bottom right of the map selection shows what a map has to earn. In Kronos it was missing
-- in Rogue Run. There it shows the game's own rewards now. In Survival and Cursed Survival it is hidden,
-- because Kronos does not count those rewards and we have nothing to unlock there. Starting Room is the
-- same case: Kronos has no box there, and we leave it so. Standard, Directed and Cursed keep theirs, but
-- Astra Malorum loses its page CHALLENGES there (2026-12-29): no other map has one.
--
-- WHY IT WAS MISSING: the game looks a card's rewards up by its playlist number, and hides the box when it
-- finds none. Kronos makes the cards of Rogue Run itself, with numbers of its own.
--
-- HOW: the box asks some functions of PlaylistUtils for its values. While one of them runs, and only then,
-- the game's list of cards says for Kronos's card: "I am playlist <the official number>, with challenges of
-- my own". So the game fills the box with its own code, texts and pictures. Everything else, such as
-- starting the match, still sees Kronos's card.
--
-- COMPLETED OR NOT: with "Unlock Rogue Run Rewards" on (debug options of the settings) the rewards show as
-- completed. Off: the game's own answer, which stays empty, since Kronos does not count them. Custom: each
-- permanent upgrade follows its own switch. The other rewards, such as GobbleGums, have no switch and show as
-- completed. Nothing is saved, and no reward is given.
--
-- THE PAGE CHALLENGES comes from the game's table of quests, also by playlist number, and only Astra Malorum is
-- in it. So while the box asks, its card has a number that is in no table. Intel goes by the card's name and stays.
--
-- The official numbers come from the game's reward table: docs/NOTES.md, "The rewards box at map selection".
-- The hooks on the game functions are in cursed_vanilla_plus_menu_fixes_loader_post.lua.
-- Log lines "[cvp] rewards box ...: ..." in cod25\poi_reg.log.

do
  ---------------------------------------------------------------------------
  -- Settings
  ---------------------------------------------------------------------------
  local HIDE_IN_SURVIVAL = true                    -- Survival and Cursed Survival
  local HIDE_CHALLENGES_PAGE = true                -- Astra Malorum in Standard, Directed and Cursed

  local ASTRA_MALORUM_CARD = "sat_zm_ruby"         -- the same name in these three modes
  local NO_PLAYLIST = -1                           -- a playlist number that is in no table of the game

  -- Name of Kronos's card -> one official playlist of the same map and mode.
  local ROGUE_RUN_PLAYLISTS = {
    lumen_zm_rogue_card_09f6261fd8a91a5e = 675,    -- Endurance
    lumen_zm_rogue_card_14721d593df86cf3 = 841,    -- Kowakujo Hardcore
    lumen_zm_rogue_card_175e7e687baf35ff = 838,    -- Kowakujo Casual
    lumen_zm_rogue_card_68d2d4ee6946f777 = 830,    -- Paradox Junction Hardcore
    lumen_zm_rogue_card_345872dd354a7fe3 = 824,    -- Paradox Junction Casual
    lumen_zm_rogue_card_50be99eafb07791f = 798,    -- Astra Malorum Hardcore
    lumen_zm_rogue_card_6d30db53dfc85895 = 801,    -- Astra Malorum Normal
    lumen_zm_rogue_card_45f7e2545aa1b65b = 788,    -- Astra Malorum Casual
    lumen_zm_rogue_card_209eb6266574682b = 663,    -- Target: Luci
    lumen_zm_rogue_card_5e4dcf2688b0e8a5 = 666,    -- Target: Mal
    lumen_zm_rogue_card_474c0333fc6ce76f = 669,    -- Target: Mo
    lumen_zm_rogue_card_294a6f26226a80d8 = 672,    -- All Targets
  }

  -- Official playlist -> page of the box -> the permanent upgrade it shows. All on Ashes of the Damned. The names are
  -- those of REWARD_ROWS in cursed_vanilla_plus_lobby_cvp_options_post.lua.
  local UPGRADES_IN_BOX = {
    [663] = { [2] = "wonder weapons", [3] = "aether tools" },
    [666] = { [2] = "4th reward" },
    [669] = { [2] = "pack-a-punch crystals", [3] = "augments" },
    [675] = { [1] = "uncommon starting pistol", [2] = "armor upgrades", [3] = "rare starting pistol" },
  }

  ---------------------------------------------------------------------------
  -- Names in the game (hashes)
  ---------------------------------------------------------------------------
  local GET_CARDS = "0x837a1ca9e92f5696"           -- Lobby: (player) -> the cards of the chosen mode
  local COUNT_REWARDS = "0xfd6d763bea2f5597"       -- PlaylistUtils: (player, place of the card) -> how many rewards
  -- PlaylistUtils: each makes the function the box calls for one of its values. Given to all of them but
  -- COUNT_PAGES, second in the list: the source of the selected card's place. The first is the source of the box's page (1, 2, 3),
  -- for the lock, the bar and the count.
  local IS_BOX_VISIBLE = "0x1472570feabfa322"
  local COUNT_PAGES = "0x699a8e44f88833d0"         -- gets only that source. The box takes the last page for Intel
  local IS_COMPLETE = "0x2e14f2a942bbbe52"         -- the lock
  local BAR = "0x9a265b103329b52d"                 -- 0 to 1
  local COUNT_TEXT = "0xb7b3ba969fa8b7bf"          -- "0/1"
  local OTHER_VALUES = {
    ["kind of reward"] = "0xdc95b67d76025a42",
    ["title"] = "0x8012b465d0fda4af",
    ["goal"] = "0x73941886fdfd936b",
    ["reward name"] = "0xe1a6e78321bdcca3",
    ["reward type"] = "0xa45be3b374c77c48",
    ["reward picture"] = "0x7372d5c43559c73c",
    ["reward number"] = "0x8163a33869cd5674",
    ["xp"] = "0xc8e8d86e174c1923",
  }
  local GET_TEXT = "0xaed84c33ec5f01ea"            -- Engine: (text, values...) -> the text in your language
  local DONE_OF_NEEDED = "0x4589b9d3130dd7a5"      -- the text "<done>/<needed>"

  local fixes = rawget(_G, "CursedVanillaPlusMenuFixes")
  if type(fixes) ~= "table" then
    fixes = {}
    rawset(_G, "CursedVanillaPlusMenuFixes", fixes)
  end

  ---------------------------------------------------------------------------
  -- The cards
  ---------------------------------------------------------------------------
  -- nil for every card that is not one of Rogue Run.
  local function official_playlist(card)
    return ROGUE_RUN_PLAYLISTS[tostring(card.playlistRef)]
  end

  local function is_survival(card, player)
    local source = card.playlistDataSource and card.playlistDataSource.isZMSurvivalPlaylist
    return source ~= nil and source:GetValue(player) == true
  end

  local function is_reward_unlocked(card, page)
    local options = rawget(_G, "CursedVanillaPlusOptions")
    if type(options) ~= "table" or options.is_reward_unlocked == nil then return true end
    local upgrades = UPGRADES_IN_BOX[official_playlist(card)] or {}
    return options.is_reward_unlocked(upgrades[page])
  end

  -- Kronos's card with the official number. The game takes the challenges of a playlist from the right table
  -- only for a Survival card, so this one says it is one. Everything else comes from the real card.
  local ALWAYS_TRUE = { GetValue = function() return true end }
  local function with_official_playlist(card, playlist)
    local data = setmetatable({ isZMSurvivalPlaylist = ALWAYS_TRUE }, { __index = function(_, field) return card.playlistDataSource[field] end })
    return setmetatable({ playlistID = playlist, playlistDataSource = data }, { __index = card })
  end

  local function with_no_playlist(card)
    return setmetatable({ playlistID = NO_PLAYLIST }, { __index = card })
  end

  -- The stand-in for a card while the box asks. nil: the card needs none.
  local function stand_in_card(card)
    if not card.playlistDataSource then return nil end
    local playlist = official_playlist(card)
    if playlist then return with_official_playlist(card, playlist) end
    if HIDE_CHALLENGES_PAGE and tostring(card.playlistRef) == ASTRA_MALORUM_CARD then return with_no_playlist(card) end
    return nil
  end

  -- More than 0 only while a function of the box runs.
  local box_functions_running = 0
  fixes["rewards box: cards"] = {
    module_name = "Lobby", function_hash = GET_CARDS,
    change_answers = function(answers)
      if box_functions_running == 0 or type(answers[1]) ~= "table" then return end
      local cards = {}
      for place, card in ipairs(answers[1]) do
        cards[place] = stand_in_card(card) or card
      end
      answers[1] = cards
    end,
  }

  local function selected_card(name_hash, player, place)
    return rawget(_G, "Lobby")[name_hash(GET_CARDS)](player)[place]
  end

  ---------------------------------------------------------------------------
  -- The values of the box
  ---------------------------------------------------------------------------
  -- Runs the game's function while the stand-in cards are in the list. The real cards are back after an error too.
  local function ask_with_stand_in_cards(games_function, player, ...)
    box_functions_running = box_functions_running + 1
    local succeeded, answer = pcall(games_function, player, ...)
    box_functions_running = box_functions_running - 1
    if not succeeded then error(answer, 0) end
    return answer
  end

  -- change_value( value, card, player, game_hash, first_source ): optional, what the box shows instead of the game's value.
  local function add_box_value(value_name, function_hash, change_value)
    local fix = { module_name = "PlaylistUtils", function_hash = function_hash }
    function fix.change_answers(answers, log_line, first_source, place_source)
      local games_function = answers[1]
      if type(games_function) ~= "function" then return end
      local function name_hash(name) return fix.game_hash("PushXHash", name) end
      answers[1] = function(player, ...)
        local value = ask_with_stand_in_cards(games_function, player, ...)
        if change_value == nil then return value end
        local succeeded, changed = pcall(function()
          local card = selected_card(name_hash, player, place_source:GetValue(player))
          if card == nil then return value end
          return change_value(value, card, player, fix.game_hash, first_source)
        end)
        if succeeded then return changed end
        log_line("ERROR: " .. tostring(changed))
        return value
      end
    end
    fixes["rewards box: " .. value_name] = fix
  end

  for value_name, function_hash in pairs(OTHER_VALUES) do add_box_value(value_name, function_hash) end
  add_box_value("number of pages", COUNT_PAGES)

  add_box_value("visible", IS_BOX_VISIBLE, function(value, card, player)
    if HIDE_IN_SURVIVAL and is_survival(card, player) then return false end
    return value
  end)

  -- For the rewards of our cards: complete when the choice in the debug options says so.
  local function add_completed_value(value_name, function_hash, completed_value)
    add_box_value(value_name, function_hash, function(value, card, player, game_hash, page_source)
      if official_playlist(card) == nil or not is_reward_unlocked(card, page_source:GetValue(player)) then return value end
      return completed_value(value, game_hash)
    end)
  end
  add_completed_value("complete", IS_COMPLETE, function() return true end)
  add_completed_value("bar", BAR, function() return 1 end)
  -- "0/5" becomes "5/5".
  add_completed_value("count", COUNT_TEXT, function(text, game_hash)
    local needed = tonumber(tostring(text):match("/%s*(%d+)%s*$"))
    if needed == nil then return text end
    return rawget(_G, "Engine")[game_hash("PushXHash", GET_TEXT)](game_hash("PushXHashAsset", DONE_OF_NEEDED), needed, needed)
  end)

  -- How many rewards the card has. The box takes its number of pages from COUNT_PAGES. Asked directly, not
  -- through a source: for the cards with a stand-in we ask the game a second time, now with the stand-in.
  local count_fix = { module_name = "PlaylistUtils", function_hash = COUNT_REWARDS }
  function count_fix.change_answers(answers, log_line, player, place)
    if box_functions_running > 0 then return end    -- this is that second time
    local function name_hash(name) return count_fix.game_hash("PushXHash", name) end
    local card = selected_card(name_hash, player, place)
    if card == nil then return end
    if HIDE_IN_SURVIVAL and is_survival(card, player) then
      answers[1] = 0
      log_line("hidden: " .. tostring(card.playlistRef))
    elseif stand_in_card(card) ~= nil then
      answers[1] = ask_with_stand_in_cards(rawget(_G, "PlaylistUtils")[name_hash(COUNT_REWARDS)], player, place)
      if official_playlist(card) == nil then
        log_line(tostring(card.playlistRef) .. " without the page CHALLENGES, rewards: " .. tostring(answers[1]))
        return
      end
      local completed = {}
      for page = 1, tonumber(answers[1]) or 0 do completed[page] = is_reward_unlocked(card, page) and "yes" or "no" end
      log_line(tostring(card.playlistRef) .. " shows playlist " .. official_playlist(card) .. ", rewards: " .. tostring(answers[1])
        .. ", completed: " .. table.concat(completed, " "))
    end
  end
  fixes["rewards box: number of rewards"] = count_fix
end
