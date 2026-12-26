-- Cursed Vanilla Plus: the LT53 Kazimir at the end of the tactical list (the user, 2026-12-20).
--
-- One game function builds the list the tactical and lethal pickers show, sorted by the
-- order number each item has in the game's data. There the Kazimir comes before the Shock
-- Charge. We take it out of the finished list and put it back at the end, below the Cymbal Monkey.
-- The screen shows the list as it comes, so nothing else changes: not what is equipped,
-- unlocked or restricted. Only Zombies has the Kazimir, so other lists stay as they are.
--
-- The Smoke Grenade goes into the same list (cursed_vanilla_plus_smoke_grenade_loadout_post.lua),
-- by its order number; which of the two runs first makes no difference.
-- The hook on the game function is in cursed_vanilla_plus_menu_fixes_loader_post.lua.

do
  local LAST_IN_THE_LIST = "equip_blackhole_bomb"   -- the LT53 Kazimir

  local fix = {
    module_name = "EQUIPMENT",
    function_hash = GAME_NAMES.GET_EQUIPMENT_LIST, -- (controller) -> the list of the slot being edited
  }

  function fix.change_answers(answers, log_line)
    local list = answers[1]
    if type(list) ~= "table" then return end
    for position, entry in ipairs(list) do
      if entry.ref == LAST_IN_THE_LIST then
        if position == #list then return end
        table.insert(list, table.remove(list, position))
        log_line("Kazimir moved from place " .. position .. " to " .. #list)
        return
      end
    end
  end

  local fixes = rawget(_G, "CursedVanillaPlusMenuFixes")
  if type(fixes) ~= "table" then
    fixes = {}
    rawset(_G, "CursedVanillaPlusMenuFixes", fixes)
  end
  fixes["tactical order"] = fix
end
