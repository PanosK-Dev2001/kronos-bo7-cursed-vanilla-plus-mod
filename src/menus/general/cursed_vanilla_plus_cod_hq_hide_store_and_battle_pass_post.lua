-- Cursed Vanilla Plus: no STORE and no BATTLE PASS in Call of Duty HQ (2026-12-27).
--
-- Call of Duty HQ has four tabs at the top: HOME, ALL GAMES, STORE and BATTLE PASS. The last two do
-- nothing useful offline. For each of them the game asks a function of its own if it is hidden, both
-- for the tabs and for the list in the side panel (the button at the top right). We answer yes, so the
-- game leaves them out, and the bumpers go between HOME and ALL GAMES.
--
-- Only Call of Duty HQ: the tabs of the Black Ops 7 menus ask other functions.
--
-- The hook on the game functions is in cursed_vanilla_plus_menu_fixes_loader_post.lua.

do
  -- Functions of the game's module MAINMENUTABS (hashes): (player) -> is it hidden?
  -- Take one out of the list to show it again.
  local HIDDEN = {
    { is_hidden_function = "0x5965b6f6318ecf9b", name = "store" },
    { is_hidden_function = "0x4277af4ed895e153", name = "battle pass" },
  }

  local fixes = rawget(_G, "CursedVanillaPlusMenuFixes")
  if type(fixes) ~= "table" then
    fixes = {}
    rawset(_G, "CursedVanillaPlusMenuFixes", fixes)
  end

  for _, entry in ipairs(HIDDEN) do
    fixes["hq " .. entry.name] = {
      module_name = "MAINMENUTABS",
      function_hash = entry.is_hidden_function,
      own_answer = function(log_line)
        log_line("hidden")
        return true
      end,
    }
  end

  -- Call of Duty HQ is the first screen of the game: hook now, not at the loader's next try.
  local loader = rawget(_G, "CursedVanillaPlusMenuFixesLoader")
  if type(loader) == "table" and type(loader.hook_now) == "function" then loader.hook_now() end
end
