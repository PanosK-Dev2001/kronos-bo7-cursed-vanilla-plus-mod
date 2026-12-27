-- Offline test for cursed_vanilla_plus_menu_hide_parts_post.lua
local out = io.open(OUT_FILE, "w"); local function say(t) out:write(t.."\n") out:flush() end
local function check(n, ok) say((ok and "PASS " or "FAIL ")..n) end
function xhash(n) return "H:" .. n end
local function node(id) local n = { id = id and xhash(id), kids = {} } function n:getFirstChild() return self.kids[1] end function n:getNextSibling() return self.next end function n:SetVisible(v) self.visible = v end function n:SetAlpha(a) self.alpha = a end function n:addElement() end function n:Wait() return {} end return n end
local function add(parent, child) local last = parent.kids[#parent.kids]; if last then last.next = child end; parent.kids[#parent.kids + 1] = child; return child end
local root = node()
local bar = add(add(root, node("0xaaaa")), node("0x2e79be206b9120b3"))
local early_level = add(bar, node("0xdffc2cf2d66f1248"))
local other_row = add(add(root, node("0xbbbb")), node("0xdffc2cf2d66f1248"))
LUI = { UIElement = { new = function() return node() end }, GetRoot = function() return root end }
local menu_lines = {}
CursedVanillaPlusMenuLog = { add_line = function(t) menu_lines[#menu_lines + 1] = t end }
local hooked_now = 0; CursedVanillaPlusMenuFixesLoader = { hook_now = function() hooked_now = hooked_now + 1 end }
dofile(MOD_FILE)
check("fixes hooked at once through the hook code", hooked_now == 1)
check("built before the hook: hidden by the look through the screen", early_level.visible == false and early_level.alpha == 0 and menu_lines[1] == "hidden level in the top bar: hidden (built before the hook, found after 0 ms)")
check("same name under another parent: left alone", other_row.visible == nil)
local fixes = CursedVanillaPlusMenuFixes
local level, box = fixes["hidden level in the top bar"], fixes["hidden mode box of the main menu"]
check("two fixes on the widget builder", level and box and level.function_name == "BuildRegisteredType" and level.module_name == "MenuBuilder")
check("by widget type", level.only_for == "0xddc1f7838e9f0e4e" and box.only_for == "0x3a8b7ba4b90a9302")
local widget = { calls = {} }
function widget:SetVisible(v) self.visible = v end
function widget:SetAlpha(a, t) self.alpha, self.time = a, t end
function widget:SetHandleMouse(v) self.mouse = v end
local lines = {}
level.change_answers({ widget }, function(t) lines[#lines + 1] = t end, "type", {})
check("hidden at once, no clicks", widget.visible == false and widget.alpha == 0 and widget.time == 0 and widget.mouse == false and lines[1] == "hidden")
box.change_answers({}, function() end)
check("no widget: nothing", true)
local bare = {}
box.change_answers({ bare }, function() end)
check("widget without the methods: no error", true)
CLUA = { PushXHash = function(n) return "X:" .. n:lower() end }
local tokens_fix = fixes["hidden tokens of the Zombies lobby"]
check("tokens: only on the PLAY tab of Zombies", tokens_fix.only_for == "0x7b4082f076a1aac5")
local tokens = { SetVisible = function(self, v) self.visible = v end, SetAlpha = function(self, a) self.alpha = a end }
local tab = { SetVisible = function(self, v) self.visible = v end, ["X:0x3f5ce2c88a2f6a6d"] = tokens }
tokens_fix.change_answers({ tab }, function() end)
check("tokens hidden, the tab stays", tokens.visible == false and tokens.alpha == 0 and tab.visible == nil)
tokens_fix.change_answers({ {} }, function() end)
-- the lobby of a match about to begin: shared with Multiplayer, plays sequences on its parts
local zombies = true; GameModesUtils = { ["X:0x589367a5b3c4aa7f"] = function() return zombies end }
local function new_lobby()
  local part = { alpha = 1, visible = true, SetVisible = function(self, v) self.visible = v end, SetAlpha = function(self, a) self.alpha = a end }
  local lobby = { ["X:0x3f5ce2c88a2f6a6d"] = part }
  function lobby:countdown() local t = self["X:0x3f5ce2c88a2f6a6d"]; if t then t.alpha, t.visible = 1, true end end
  return lobby, part
end
for _, kind in ipairs({ { "tokens of the match lobby", "0xfa33f32901703730" }, { "tokens of the second match lobby", "0xe068147fcd4509ae" } }) do
  local lobby_fix = fixes["hidden " .. kind[1]]
  check(kind[1] .. ": the right tab", lobby_fix.only_for == kind[2])
  local lobby, part = new_lobby(); zombies = true; local said = 0
  lobby_fix.change_answers({ lobby }, function() said = said + 1 end); lobby:countdown()
  check(kind[1] .. ": hidden, also after the countdown", part.visible == false and part.alpha == 0 and said == 1)
  lobby, part = new_lobby(); zombies = false; lobby_fix.change_answers({ lobby }, function() said = said + 1 end)
  check(kind[1] .. ": Multiplayer keeps them", part.visible == true and lobby["X:0x3f5ce2c88a2f6a6d"] == part and said == 1)
end
for _, kind in ipairs({ { "challenges of the match lobby", "0xfa33f32901703730" }, { "challenges of the second match lobby", "0xe068147fcd4509ae" } }) do
  local f = fixes["hidden " .. kind[1]]
  for _, z in ipairs({ true, false }) do
    zombies = z; local closed = 0; local panel = { SetVisible = function() end, closeTree = function() closed = closed + 1 end }
    local lobby = { ["X:0xee20bb189595aaaf"] = panel }; f.change_answers({ lobby }, function() end)
    check(kind[1] .. (z and ": closed" or ": Multiplayer keeps it"), f.only_for == kind[2] and closed == (z and 1 or 0) and (lobby["X:0xee20bb189595aaaf"] == nil) == z)
  end
end
zombies = true; local closed = 0; local lobby_fix = fixes["hidden tokens of the match lobby"]
lobby_fix.change_answers({ { ["X:0x3f5ce2c88a2f6a6d"] = { closeTree = function() closed = closed + 1 end } } }, function() end)
check("tokens: hidden, not closed", closed == 0)
-- 2026-12-21: the loading screen (field forgotten) and the pause menu panel (field kept, locked hidden)
local load_fix = fixes["hidden tokens of the loading screen"]
local function new_screen()
  local part = { alpha = 1, visible = true, SetVisible = function(self, v) self.visible = v end, SetAlpha = function(self, a) self.alpha = a end,
    SetHandleMouse = function(self, v) self.mouse = v end, AnimateSequenceBinary = function(self) self.alpha, self.visible = 1, true; return "anim" end }
  return { ["X:0x3f5ce2c88a2f6a6d"] = part }, part
end
zombies = true; local screen, part = new_screen(); load_fix.change_answers({ screen }, function() end)
check("loading screen: the right type, hidden and forgotten", load_fix.only_for == "0x1cd72da255210708" and part.visible == false and part.alpha == 0 and screen["X:0x3f5ce2c88a2f6a6d"] == nil)
zombies = false; screen, part = new_screen(); load_fix.change_answers({ screen }, function() end)
check("loading screen: Multiplayer keeps them", part.visible == true and screen["X:0x3f5ce2c88a2f6a6d"] == part)
local pause_fix = fixes["hidden tokens of the pause menu"]
zombies = true; local panel; panel, part = new_screen(); local said = 0; pause_fix.change_answers({ panel }, function() said = said + 1 end)
check("pause menu: the right type, hidden but kept", pause_fix.only_for == "0x9b5f10de5ca4516e" and part.visible == false and part.alpha == 0 and part.mouse == false and panel["X:0x3f5ce2c88a2f6a6d"] == part and said == 1)
part:SetVisible(true); part:SetAlpha(1, 200)
check("pause menu: SetVisible and SetAlpha keep it hidden", part.visible == false and part.alpha == 0)
local answer = part:AnimateSequenceBinary("file", 10, 2)
check("pause menu: hidden again right after an animation", part.visible == false and part.alpha == 0 and answer == "anim")
pause_fix.change_answers({ panel }, function() end); part:SetVisible(true)
check("pause menu: locked once only", part.visible == false)
zombies = false; panel, part = new_screen(); pause_fix.change_answers({ panel }, function() end); part:SetVisible(true)
check("pause menu: Multiplayer keeps them", part.visible == true and part.alpha == 1)
-- 2026-12-27: Call of Duty HQ, in every mode: the season (closed) and the arrow to ALL GAMES (kept, locked hidden)
local season_fix = fixes["hidden season in Call of Duty HQ"]
closed = 0; local season = { SetVisible = function(self, v) self.visible = v end, closeTree = function() closed = closed + 1 end }
local title = { ["X:0xc8e0a77a33b16f2e"] = season }; season_fix.change_answers({ title }, function() end)
check("season: the right part, closed and forgotten", season_fix.only_for == "0x7d6b7c790fca0085" and closed == 1 and season.visible == false and title["X:0xc8e0a77a33b16f2e"] == nil)
season_fix.change_answers({ {} }, function() end); check("title without a season: no error", true)
local arrow_fix = fixes["hidden arrow to ALL GAMES"]
local arrow = { visible = true, SetVisible = function(self, v) self.visible = v end, SetAlpha = function(self, a) self.alpha = a end, IsVisible = function(self) return self.visible end }
local page = { ["X:0x9c3e3bdecc4d2acf"] = arrow }; arrow_fix.change_answers({ page }, function() end)
page["X:0x9c3e3bdecc4d2acf"]:SetVisible(true)   -- the page does this each time a game is selected
check("arrow: the right page, stays hidden when a game is selected, the page keeps it", arrow_fix.only_for == "0x4ee904189cbd65f9" and arrow.visible == false and page["X:0x9c3e3bdecc4d2acf"] == arrow)
-- the controller, as the game does it: an invisible neighbour is asked for its own neighbour instead
local function next_part(part) local n = part.navigation and part.navigation.right; if n == nil then return nil end; if not n:IsVisible() then return next_part(n) end; return n end
check("right on the last game: goes nowhere", next_part({ navigation = { right = arrow } }) == nil)
say("PASS no errors")
out:close()
