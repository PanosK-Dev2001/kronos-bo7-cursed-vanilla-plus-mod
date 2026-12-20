-- Cursed Vanilla Plus: the player card showcase in the player panel of the Zombies lobbies (2026-12-20).
--
-- THE PANEL on the right of the lobby, when your name in the party list is selected, shows
-- "YOU", your name, your Steam name and a box. Below that box the game has the showcase:
-- your calling cards, mastery badges, operator and weapon, one after the other. Offline it
-- writes "*No details on this player" and leaves the showcase out.
--
-- WHY (public copy of the menu scripts): the panel (SocialPlayerInfos) makes its showcase
-- see-through when SOCIAL[0xc3d5eb1c731442cb] says yes. That answers yes for a player with a
-- platform name (Steam) but no Activision id: the id is "0" in Kronos. Online that is a
-- player whose details the game can't fetch.
--
-- HOW: only the showcase of this panel stays solid. The same SOCIAL function also decides
-- the name lines of the panel's header and the store's gift button, so it stays as it is.
-- The panel sets the showcase's alpha again whenever its player changes, so the showcase
-- itself is told to keep alpha 1 whatever it is given.
--
-- Zombies only: Multiplayer has the same panel. Test of 2026-12-20: the log says how many
-- pages the showcase has ("[cvp] player showcase: ..." in cod25\poi_reg.log).
--
-- The hook on the game function is in cursed_vanilla_plus_menu_fix_runner_post.lua.

do
  ---------------------------------------------------------------------------
  -- Names in the game (hashes)
  ---------------------------------------------------------------------------
  local PANELS = {
    { type = "0xcb92e10599bc6354", name = "player panel" },            -- SocialPlayerInfos
    { type = "0x48c0012e4265afd3", name = "restricted player panel" }, -- SocialPlayerRestrictedInfos
  }
  local SHOWCASE = "0xd7f8f87220a5dceb"      -- SocialShowcase: the field of both panels
  local IS_ZOMBIES = "0x589367a5b3c4aa7f"    -- in GameModesUtils: is the chosen mode a Zombies one?
  -- _DataSources[...][...][...]: the list of showcase pages; its field COUNT is how many.
  local SHOWCASE_PAGES = { "0x023986b8399c4f32", "0xce56e0959ab8ffd0", "0x714989bb0ae42fb9" }
  local COUNT = "0xb1e5e28e4479a274"

  local function name_hash(name) return rawget(_G, "CLUA").PushXHash(name) end

  local function is_zombies()
    return rawget(_G, "GameModesUtils")[name_hash(IS_ZOMBIES)]() == true
  end

  -- How many pages the showcase has for this player; for the log only.
  local function page_count(player)
    local list = rawget(_G, "_DataSources")
    for _, name in ipairs(SHOWCASE_PAGES) do list = list[name_hash(name)] end
    return list[name_hash(COUNT)]:GetValue(player)
  end

  local function keep_showcase_solid(panel, player, log_line)
    local showcase = panel[name_hash(SHOWCASE)]
    if showcase == nil then log_line("no showcase in the panel") return end
    local game_set_alpha = showcase.SetAlpha
    showcase.SetAlpha = function(self, _, ...) return game_set_alpha(self, 1, ...) end
    game_set_alpha(showcase, 1, 0)
    local succeeded, count = pcall(page_count, player)
    log_line("showcase kept solid, pages: " .. (succeeded and tostring(count) or ("? " .. tostring(count))))
  end

  local fixes = rawget(_G, "CursedVanillaPlusMenuFixes")
  if type(fixes) ~= "table" then
    fixes = {}
    rawset(_G, "CursedVanillaPlusMenuFixes", fixes)
  end

  for _, panel in ipairs(PANELS) do
    fixes["player showcase: " .. panel.name] = {
      module_name = "MenuBuilder",
      function_name = "BuildRegisteredType",   -- builds every widget of the game: (type, options) -> the widget
      only_for = panel.type,
      change_answers = function(answers, log_line, _, options)
        if answers[1] == nil or not is_zombies() then return end
        keep_showcase_solid(answers[1], type(options) == "table" and options.controllerIndex or 0, log_line)
      end,
    }
  end
end
