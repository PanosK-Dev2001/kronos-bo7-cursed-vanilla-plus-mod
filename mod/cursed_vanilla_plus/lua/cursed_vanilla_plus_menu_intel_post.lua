-- Cursed Vanilla Plus: all Zombies Intel open in the menus (2026-12-20).
--
-- The Intel screens (audio logs, documents, artifacts) ask the game for each piece: did
-- the player find it? That function first asks another one, "is all intel unlocked?",
-- which always says no. We answer yes, so every piece counts as found: it can be opened,
-- read and played, and the counts are full.
--
-- Nothing is saved, and matches do not see this: they read the player's own save (zombieIntel
-- in the game's zombie_intel script). Keeping the pieces off the maps is a part of its own:
-- scripts/cursed_vanilla_plus_no_intel.gsc.
--
-- The reward box of a map (calling card and XP) follows a challenge of its own. Three small
-- functions give the box its lock, its bar and its percentage; for this box only we answer
-- "complete". The challenge itself does not change, and no card or XP is given.
-- The box is in two places, each with three functions of its own: the Intel screen, and the
-- panel at the bottom right while you choose a map and in the lobby. That panel also shows other
-- challenges, with the same functions; those keep the game's values.
--
-- The hook on the game function is in cursed_vanilla_plus_menu_fix_runner_post.lua.

do
  local UNLOCK_ALL_INTEL = true
  local SHOW_REWARDS_AS_UNLOCKED = true
  local IS_ALL_INTEL_UNLOCKED = "0x22db6014e3035dfc"   -- ZMIntelUtils: () -> false
  -- The reward box. Each function gives back a function( controller ), which the box calls for its value:
  -- complete: true or false (no lock, or the lock), bar: 0 to 1, percentage: text, such as "8%".
  -- In the Intel screen it is given the source of the map's challenge name.
  local INTEL_SCREEN = { module_name = "ZMIntelUtils",
    complete = "0x01b1778e0bc04138", bar = "0x6057d90710e09899", percentage = "0x840057fcf1394a0f" }
  -- In the panel: the sources of the page of the panel, of the map and of the kind of challenge.
  local CHALLENGES_PANEL = { module_name = "PlaylistUtils",
    complete = "0x2e14f2a942bbbe52", bar = "0x9a265b103329b52d", percentage = "0xb7b3ba969fa8b7bf" }
  local CHALLENGE_KINDS, KIND_INTEL = "0x63b40d39f4a57bec", "0xfaeaf28f43731257"   -- PlaylistUtils: kind -> its number
  local GET_TEXT, PERCENT_TEXT = "0xaed84c33ec5f01ea", "0x0a7bcecec1a831b4"        -- Engine's texts; "<number>%"

  local fixes = rawget(_G, "CursedVanillaPlusMenuFixes")
  if type(fixes) ~= "table" then
    fixes = {}
    rawset(_G, "CursedVanillaPlusMenuFixes", fixes)
  end

  local fix = { module_name = "ZMIntelUtils", function_hash = IS_ALL_INTEL_UNLOCKED }
  function fix.own_answer(log_line)
    if not UNLOCK_ALL_INTEL then return nil end    -- nil: the game's own answer
    log_line("all intel shown as found")
    return true
  end
  fixes["intel"] = fix

  -- What a complete reward shows. The panel has no percentage at all for an untouched challenge.
  local function full_percentage(text)
    local full_text, changed = tostring(text):gsub("%d+", "100", 1)
    if changed > 0 then return full_text end
    return rawget(_G, "Engine")[fix.game_hash("PushXHash", GET_TEXT)](fix.game_hash("PushXHashAsset", PERCENT_TEXT), "100")
  end
  local FULL_VALUES = {
    complete = function() return true end,
    bar = function() return 1 end,
    percentage = full_percentage,
  }

  -- "is_map_reward( controller, ... )": does the box show a map's reward now? "..." are the sources.
  local function show_rewards_as_complete(place_name, place, is_map_reward)
    for value_name, full_value in pairs(FULL_VALUES) do
      local reward_fix = { module_name = place.module_name, function_hash = place[value_name] }
      function reward_fix.change_answers(answers, log_line, ...)
        local game_value_for = answers[1]
        if not SHOW_REWARDS_AS_UNLOCKED or type(game_value_for) ~= "function" then return end
        fix.game_hash = reward_fix.game_hash
        local sources = { count = select("#", ...), ... }
        answers[1] = function(controller, ...)
          local game_value = game_value_for(controller, ...)
          local succeeded, answer = pcall(function()
            if not is_map_reward(controller, unpack(sources, 1, sources.count)) then return game_value end
            log_line("shown as complete")
            return full_value(game_value)
          end)
          if succeeded then return answer end
          log_line("ERROR: " .. tostring(answer))
          return game_value
        end
      end
      fixes["intel reward (" .. place_name .. "): " .. value_name] = reward_fix
    end
  end

  show_rewards_as_complete("intel screen", INTEL_SCREEN, function(controller, challenge_name_source)
    local challenge_name = challenge_name_source:GetValue(controller)
    return challenge_name ~= nil and challenge_name ~= ""    -- nothing: no map chosen yet
  end)
  show_rewards_as_complete("map selection", CHALLENGES_PANEL, function(controller, _, _, kind_source)
    local kinds = rawget(_G, "PlaylistUtils")[fix.game_hash("PushXHash", CHALLENGE_KINDS)]
    return kind_source:GetValue(controller) == kinds[fix.game_hash("PushXHash", KIND_INTEL)]
  end)
end
