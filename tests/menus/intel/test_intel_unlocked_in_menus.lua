-- Offline test for cursed_vanilla_plus_intel_unlocked_in_menus_post.lua, with the real fix runner beside it
local out = io.open(OUT_FILE, "w"); local function say(t) out:write(t.."\n") out:flush() end
local function check(n, ok) say((ok and "PASS " or "FAIL ")..n) end
local function H(n) return "X:" .. n:lower() end
CLUA = { PushXHash = H, PushXHashAsset = function(n) return "A:" .. n:lower() end }
CursedVanillaPlusMenuLog = { add_line = function(t) say("   log: " .. t) end }
local timers = {}
LUI = { UIElement = { new = function() return { Wait = function() local t = {}; timers[#timers + 1] = t; return t end } end }, GetRoot = function() return { addElement = function() end } end }
local function tick() local now = timers; timers = {}; for _, t in ipairs(now) do t.onComplete() end end
dofile(MOD_FILE); dofile((MOD_FILE:gsub("[^\\/]+$", "cursed_vanilla_plus_menu_fixes_loader_post.lua"))); tick()
-- the game's module comes later than the mod, as in stock HUD Lua
local ALL, FOUND = H("0x22db6014e3035dfc"), H("0xfca24e6bb4f19e9e")
ZMIntelUtils = { [ALL] = function() return false end }
-- the reward box: makers of value functions, as in the game's intel script
local LOCK, BAR, PERCENT = H("0x01b1778e0bc04138"), H("0x6057d90710e09899"), H("0x840057fcf1394a0f")
local challenges = { ashes = { progressPercent = 8, isComplete = false } }
ZMIntelUtils[LOCK] = function(source) return function(c) local x = challenges[source:GetValue(c)]; return x and x.isComplete or false end end
ZMIntelUtils[BAR] = function(source) return function(c) local x = challenges[source:GetValue(c)]; return x and x.progressPercent * 0.01 or 0 end end
ZMIntelUtils[PERCENT] = function(source) return function(c) local x = challenges[source:GetValue(c)]; return string.format("%.0f %%", x and x.progressPercent or 0) end end
local chosen = { [0] = "ashes", [1] = "" }; local source = { GetValue = function(_, c) return chosen[c] end }
local function box(c) return ZMIntelUtils[LOCK](source)(c), ZMIntelUtils[BAR](source)(c), ZMIntelUtils[PERCENT](source)(c) end
-- the challenges panel: the same three values, for every kind of challenge (3 = intel)
Engine = { [H("0xaed84c33ec5f01ea")] = function(text, n, of) return text == "A:0x0a7bcecec1a831b4" and n .. " %" or text == "A:0x4589b9d3130dd7a5" and "^5" .. n .. "^7/" .. of or "?" end }
local P_LOCK, P_BAR, P_PERCENT = H("0x2e14f2a942bbbe52"), H("0x9a265b103329b52d"), H("0xb7b3ba969fa8b7bf")
PlaylistUtils = { [H("0x63b40d39f4a57bec")] = { [H("0xfaeaf28f43731257")] = 3, [H("0xad525fbbec8e2a64")] = 1, [H("0x5eaa799418505791")] = 2 },
  [P_LOCK] = function() return function() return false end end, [P_BAR] = function() return function() return 0.2 end end,
  [P_PERCENT] = function(_, _, kind) return function(c) return kind:GetValue(c) == 3 and "" or "^51^7/5" end end }
local kind = 3; local kind_source, other = { GetValue = function() return kind end }, { GetValue = function() return 1 end }
local panel = {}
local function make_panel() for i, f in ipairs({ P_LOCK, P_BAR, P_PERCENT }) do panel[i] = PlaylistUtils[f](other, other, kind_source) end end
local function panel_shows() return panel[1](0), panel[2](0), panel[3](0) end
ZMIntelUtils[FOUND] = function(saved, name) if not name then return false end return ZMIntelUtils[ALL]() or saved[name]:get() ~= 0 or false end
local writes, saved = 0, {}
for i = 1, 11 do saved["piece_" .. i] = { get = function() return i == 1 and 1 or 0 end, set = function() writes = writes + 1 end } end
local function count() local n = 0; for name in pairs(saved) do if ZMIntelUtils[FOUND](saved, name) then n = n + 1 end end; return n end
check("without the hook: 1 of 11", count() == 1)
tick(); check("with it: 11 of 11", count() == 11)
check("a piece without a name stays not found", ZMIntelUtils[FOUND](saved, nil) == false)
check("nothing written to the save", writes == 0 and saved.piece_2:get() == 0)
do
  local lock, bar, text = box(0); check("reward: complete, full bar, 100", lock == true and bar == 1 and text == "100 %")
  lock, bar, text = box(1); check("reward: no map chosen, the game's own values", lock == false and bar == 0 and text == "0 %")
  check("reward: the challenge itself unchanged", challenges.ashes.progressPercent == 8 and challenges.ashes.isComplete == false)
end
do
  make_panel(); local lock, bar, text = panel_shows(); check("map selection: complete, full bar, 100 also without a percentage", lock == true and bar == 1 and text == "100 %")
  kind = 1; lock, bar, text = panel_shows(); check("map selection: a reward of a playlist keeps its own values", lock == false and bar == 0.2 and text == "^51^7/5")
  kind = 2; lock, bar, text = panel_shows(); check("map selection: another challenge keeps its own values", lock == false and bar == 0.2 and text == "^51^7/5")
  kind = 3; local intel_on = false; CursedVanillaPlusOptions = { is_on = function(entry) return entry ~= "cvpintel" or intel_on end }
  lock, bar, text = panel_shows(); check("switch off: the player's own progress at map selection", lock == false and bar == 0.2 and text == "")
  lock, bar, text = box(0); check("switch off: and on the Intel screen", lock == false and bar == 0.08 and text == "8 %")
  check("switch off: only the piece that was found", count() == 1)
  intel_on = true; check("switch on again: all of it", count() == 11 and panel_shows() == true); CursedVanillaPlusOptions = nil
  Engine = nil; check("map selection: after an error the game's own value", panel[3](0) == "")
end
CursedVanillaPlusMenuFixesLoader.stop(); check("after a reload undoes it: the game's answer", count() == 1)
do local lock, bar, text = box(0); check("after a reload undoes it: the reward's own values", lock == false and bar == 0.08 and text == "8 %") end
out:close()
