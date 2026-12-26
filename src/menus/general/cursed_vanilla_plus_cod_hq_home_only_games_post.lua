-- Cursed Vanilla Plus: only GAMES on the home page of Call of Duty HQ (2026-12-26).
--
-- THE PAGE you see with the back arrow of the Black Ops 7 menu has three parts: FEATURED (a wide
-- tile, Black Ops 7 again), GAMES (Black Ops 7 and Warzone) and LAST PLAYED. Only GAMES stays,
-- in the middle of the screen.
--
-- HOW (public copy of the menu scripts, 2026-12-26): the page can do without the other two by itself.
-- We only give it the answers for that, so it closes the gaps, and sets the first selected tile and
-- the controller's way through the tiles, with its own code:
--   LAST PLAYED   the page asks CODHQ[HAS_LAST_PLAYED] if there is one: no.
--   FEATURED      its tile has a width in columns. With 0 the page leaves it out.
--                 We write the 0 right after the page filled its list of games, not sooner: that list
--                 starts with the second place of the page when FEATURED has a width, else with the first.
--   GAMES         then stands at the left. After the page is built we put it in the middle. It is
--                 tied to the middle, so it stays there when the page changes its width later.
--
-- Nothing is saved, and nothing of this is Zombies only: the page belongs to the whole game.
-- The log says what was done ("[cvp] hq home ...: ..." in cod25\poi_reg.log).
--
-- The hooks on the game functions are in cursed_vanilla_plus_menu_fixes_loader_post.lua.

do
  ---------------------------------------------------------------------------
  -- Settings. The page is 1920 wide and 1080 high.
  ---------------------------------------------------------------------------
  local GAMES_TOP = 290                  -- top of the title GAMES; the game's own place is 190

  ---------------------------------------------------------------------------
  -- Names in the game (hashes)
  ---------------------------------------------------------------------------
  local HOME_PAGE = "0x4ee904189cbd65f9"             -- CODHQHome
  local HAS_LAST_PLAYED = "0x465529480b70e020"       -- CODHQ: (player, last game) -> is there a LAST PLAYED tile?
  local FILL_LIST_OF_GAMES = "0xb8c14ceb029e2a6f"    -- CODHQ: (player, list): fills the list of GAMES
  -- _DataSources[...][...][...]: what the FEATURED tile shows; its field COLUMNS is its width.
  local FEATURED_DATA = { "0xc464c94184cfc50d", "0x925d4aabdb3d77da", "0xca30f9448d48152a" }
  local COLUMNS = "0x6911f8de1f27bf19"
  -- Parts of the page
  local GAMES = "0xe5455e63f6681c93"                 -- GamesContainer: the title GAMES and the tiles
  local NEXT_TAB_ARROW = "0x9c3e3bdecc4d2acf"        -- at the right edge, beside the middle of the tiles; not always there
  local OTHER_PARTS = {                              -- for the log only
    { name = "featured", field = "0x49a21015e5623056" },
    { name = "last played", field = "0x43b4a431990d654e" },
    { name = "playlists", field = "0xf260245172deb0ea" },   -- a row below GAMES, online only
  }

  local function name_hash(name) return rawget(_G, "CLUA").PushXHash(name) end

  -- Moves a part up or down; its height and its left and right side stay.
  local function move_down(widget, distance)
    local place = widget:GetAnchorsAndPosition()
    widget:SetTop(place.top + distance)
    widget:SetBottom(place.bottom + distance)
  end

  local function put_games_in_the_middle(page, log_line)
    local games = page[name_hash(GAMES)]
    local place = games:GetAnchorsAndPosition()
    local width, height = place.right - place.left, place.bottom - place.top
    if width <= 0 then
      log_line("no games on the page: left alone")
      return
    end
    -- Four anchors, then left, right, top, bottom. 0.5: measured from the middle of the page.
    games:SetAnchorsAndPosition(0.5, 0.5, 0, 1, -width / 2, width / 2, GAMES_TOP, GAMES_TOP + height)
    local arrow = page[name_hash(NEXT_TAB_ARROW)]
    if arrow ~= nil then move_down(arrow, GAMES_TOP - place.top) end

    local seen = {}
    for _, part in ipairs(OTHER_PARTS) do
      local widget = page[name_hash(part.field)]
      seen[#seen + 1] = part.name .. " " .. ((widget ~= nil and widget:IsVisible()) and "still there" or "gone")
    end
    log_line("GAMES in the middle, " .. tostring(width) .. " wide; " .. table.concat(seen, ", "))
  end

  ---------------------------------------------------------------------------
  -- The three fixes
  ---------------------------------------------------------------------------
  local fixes = rawget(_G, "CursedVanillaPlusMenuFixes")
  if type(fixes) ~= "table" then
    fixes = {}
    rawset(_G, "CursedVanillaPlusMenuFixes", fixes)
  end

  fixes["hq home last played"] = {
    module_name = "CODHQ",
    function_hash = HAS_LAST_PLAYED,
    own_answer = function() return false end,
  }

  fixes["hq home featured"] = {
    module_name = "CODHQ",
    function_hash = FILL_LIST_OF_GAMES,
    change_answers = function(_, log_line, player, list)
      -- Without a single game, FEATURED is the only way into Black Ops 7: then it stays.
      if (list[name_hash(GAME_NAMES.COUNT)]:GetValue(player) or 0) < 1 then
        log_line("the list of games is empty: FEATURED stays")
        return
      end
      local featured = rawget(_G, "_DataSources")
      for _, name in ipairs(FEATURED_DATA) do featured = featured[name_hash(name)] end
      featured[name_hash(COLUMNS)]:SetValue(player, 0)
      log_line("left out")
    end,
  }

  fixes["hq home games"] = {
    module_name = "MenuBuilder",
    function_name = "BuildRegisteredType",
    only_for = HOME_PAGE,
    change_answers = function(answers, log_line)
      if answers[1] ~= nil then put_games_in_the_middle(answers[1], log_line) end
    end,
  }

  -- Call of Duty HQ is the first screen of the game: hook now, not at the loader's next try.
  local loader = rawget(_G, "CursedVanillaPlusMenuFixesLoader")
  if type(loader) == "table" and type(loader.hook_now) == "function" then loader.hook_now() end
end
