-- Cursed Vanilla Plus: the "Smoked Out" medal on the Medal Collection screen.
--
-- The screen (Stats, Medal Collection, Gear, Zombies) goes through the mode's list of
-- medals and shows each one that list describes. The game left "Smoked Out" out of
-- the Zombies list, so it has no place there. Our script gives the medal in a match
-- (cursed_vanilla_plus_smoke_grenade_drops_and_workbench.gsc); this file gives it its place.
--
-- The game's function calls a function of the screen once for every medal. When it is
-- done, we call that function once more, with our medal. How often you earned it is
-- the game's own count. If the game has no count or no picture for it, we add nothing.
--
-- The hook on the game function is in cursed_vanilla_plus_menu_fixes_loader_post.lua.

do
  local MEDAL = "0xf823c7ed33cbaf9e"                      -- medal_smokedout
  local MEDAL_LOOKS = "splash:scoreevent_splash_zm_smoke_smokedout"   -- its name, text and picture
  local MEDAL_XP = 25                                      -- the same as the other medals of its kind

  -- The game's names, as hashes.
  local GEAR = "0x674dee71efcd566e"                        -- the tab "Gear"
  local GAME_KINDS = "0xf7033fce312deabf"                  -- MEDALS: Multiplayer and Zombies, each with its number
  local ZOMBIES = "0xa895e7245fa207a4"
  local TIMES_EARNED = "0xb3c2d5b50b5094ef"                -- MEDALS: (controller, medal) -> how often you earned it
  local READ_DATA = "0xf06093d047200548"                   -- Engine: (name) -> a piece of the game's data
  local SCREEN_DATA = "0x58bb7acff8694aeb"                 -- in the looks: what the screen needs to know
  -- What the screen gets for each medal:
  local FIELD = {
    looks = "0x3b586ac9a2b862e6",
    medal = "0xc908c64ce8fb0dc0",
    xp = "0x08f14807b58ddf35",
    distinguished = "0x1b24350362000ce1",                  -- on the top row of the screen
    rank = "0x6db3201fd1eb3847",                           -- its place among medals earned as often
  }
  local DATA_DISTINGUISHED = "0x338dfe4465e8711e"

  local fix = {
    module_name = "MEDALS",
    function_hash = "0x4b22ee7eecf174c6",   -- (Multiplayer or Zombies, tab, show one medal) -> nothing
  }
  local already_listed                      -- does the game's own list have it? Asked once
  local asking = false

  local function key(hash) return fix.game_hash("PushXHash", hash) end

  -- A later version of the game or of Kronos may list the medal itself.
  local function game_lists_it(medals, game_kind, tab)
    if already_listed == nil then
      local found = false
      asking = true
      pcall(medals[key(fix.function_hash)], game_kind, tab, function(entry)
        if entry[key(FIELD.medal)] == key(MEDAL) then found = true end
      end)
      asking = false
      already_listed = found
    end
    return already_listed
  end

  function fix.change_answers(_, log_line, game_kind, tab, show_medal)
    if asking or tab ~= key(GEAR) or type(show_medal) ~= "function" then return end
    local medals = rawget(_G, "MEDALS")
    if game_kind ~= medals[key(GAME_KINDS)][key(ZOMBIES)] then return end
    if game_lists_it(medals, game_kind, tab) then
      log_line("the game lists Smoked Out itself")
      return
    end

    local looks = fix.game_hash("PushXHashAsset", MEDAL_LOOKS)
    local data = rawget(_G, "Engine")[key(READ_DATA)](looks)
    if data == nil then
      log_line("no picture and name for Smoked Out in this menu, not added")
      return
    end
    -- The screen sorts by this count, so a medal without one would break it.
    local has_count, times_earned = pcall(medals[key(TIMES_EARNED)], 0, key(MEDAL))
    if not has_count then
      log_line("no count for Smoked Out, not added: " .. tostring(times_earned))
      return
    end

    local for_screen = data[key(SCREEN_DATA)] or {}
    show_medal({
      [key(FIELD.looks)] = looks,
      [key(FIELD.medal)] = key(MEDAL),
      [key(FIELD.xp)] = MEDAL_XP,
      [key(FIELD.distinguished)] = for_screen[key(DATA_DISTINGUISHED)],
      [key(FIELD.rank)] = for_screen[key(FIELD.rank)] or 0,
    })
    log_line("Smoked Out added, earned " .. tostring(times_earned) .. " times")
  end

  local fixes = rawget(_G, "CursedVanillaPlusMenuFixes")
  if type(fixes) ~= "table" then
    fixes = {}
    rawset(_G, "CursedVanillaPlusMenuFixes", fixes)
  end
  fixes["smoke medal"] = fix
end
