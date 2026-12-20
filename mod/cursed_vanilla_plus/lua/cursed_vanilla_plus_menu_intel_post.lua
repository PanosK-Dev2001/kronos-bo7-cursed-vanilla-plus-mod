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
-- The reward bar of a map follows a challenge of its own, so it still shows your real progress.
--
-- The hook on the game function is in cursed_vanilla_plus_menu_fix_runner_post.lua.

do
  local UNLOCK_ALL_INTEL = true
  local IS_ALL_INTEL_UNLOCKED = "0x22db6014e3035dfc"   -- in ZMIntelUtils: () -> false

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
end
