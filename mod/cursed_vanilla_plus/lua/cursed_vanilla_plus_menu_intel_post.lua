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
-- functions give the box its lock, its bar and its percentage; for this screen only we answer
-- "complete". The challenge itself does not change, and no card or XP is given.
--
-- The hook on the game function is in cursed_vanilla_plus_menu_fix_runner_post.lua.

do
  local UNLOCK_ALL_INTEL = true
  local SHOW_REWARDS_AS_UNLOCKED = true
  -- All in ZMIntelUtils:
  local IS_ALL_INTEL_UNLOCKED = "0x22db6014e3035dfc"   -- () -> false
  -- The reward box. Each takes the source of the map's challenge name and gives back a
  -- function( controller ), which the box calls for its value.
  local REWARD_IS_COMPLETE = "0x01b1778e0bc04138"      -- true or false: no lock, or the lock
  local REWARD_BAR = "0x6057d90710e09899"              -- 0 to 1
  local REWARD_PERCENTAGE = "0x840057fcf1394a0f"       -- text, such as "8%"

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

  -- "full_value( game_value )" gives what a complete reward shows.
  local function show_as_complete(fix_name, function_hash, full_value)
    local reward_fix = { module_name = "ZMIntelUtils", function_hash = function_hash }
    function reward_fix.change_answers(answers, log_line, challenge_name_source)
      local game_value_for = answers[1]
      if not SHOW_REWARDS_AS_UNLOCKED or type(game_value_for) ~= "function" then return end
      answers[1] = function(controller, ...)
        local game_value = game_value_for(controller, ...)
        local challenge_name = challenge_name_source:GetValue(controller)
        if challenge_name == nil or challenge_name == "" then return game_value end    -- no map chosen yet
        log_line("shown as complete")
        return full_value(game_value)
      end
    end
    fixes[fix_name] = reward_fix
  end
  show_as_complete("intel reward: lock", REWARD_IS_COMPLETE, function() return true end)
  show_as_complete("intel reward: bar", REWARD_BAR, function() return 1 end)
  show_as_complete("intel reward: percentage", REWARD_PERCENTAGE, function(text) return (tostring(text):gsub("%d+", "100", 1)) end)
end
