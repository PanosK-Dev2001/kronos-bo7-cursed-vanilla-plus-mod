-- Offline test for cursed_vanilla_plus_cod_hq_hide_store_and_battle_pass_post.lua (with the fix loader).
-- The stand-in makes the tabs as the game does: the list of the menu, without the hidden ones.
local out = io.open(OUT_FILE, "w"); local function say(t) out:write(t.."\n") out:flush() end
local function check(n, ok) say((ok and "PASS " or "FAIL ")..n) end
local LOADER = MOD_FILE:gsub("[^\\/]+$", "cursed_vanilla_plus_menu_fixes_loader_post.lua")
local function key(t) return "X:" .. t:lower() end
CLUA = { PushXHash = function(n) return key(n) end }
local lines = {}; CursedVanillaPlusMenuLog = { add_line = function(t) lines[#lines+1] = t; say("   log: "..t) end }
LUI = { UIElement = { new = function() return { Wait = function() return {} end } end }, GetRoot = function() return { addElement = function() end } end }
local STORE, PASS, OTHER = key"0x5965b6f6318ecf9b", key"0x4277af4ed895e153", key"0x1111"
MAINMENUTABS = { [STORE] = function() return false end, [PASS] = function() return false end, [OTHER] = function() return false end }
local tabs = { { "HOME", function() return false end }, { "ALL GAMES", function() return false end },
  { "STORE", function(p) return MAINMENUTABS[STORE](p) end }, { "BATTLE PASS", function(p) return MAINMENUTABS[PASS](p) end } }
local function shown() local t = {}; for _, tab in ipairs(tabs) do if not tab[2](0) then t[#t+1] = tab[1] end end; return table.concat(t, ", ") end
check("before: four tabs", shown() == "HOME, ALL GAMES, STORE, BATTLE PASS")
assert(loadfile(LOADER))(); assert(loadfile(MOD_FILE))()
check("at once: only HOME and ALL GAMES", shown() == "HOME, ALL GAMES")
check("other menus' answers untouched", MAINMENUTABS[OTHER](0) == false)
check("in the log", table.concat(lines, "|"):find("hq store: hidden", 1, true) ~= nil and table.concat(lines, "|"):find("hq battle pass: hidden", 1, true) ~= nil)
assert(loadfile(LOADER))(); assert(loadfile(MOD_FILE))(); check("files loaded again: same result", shown() == "HOME, ALL GAMES")
check("no errors", not table.concat(lines, "|"):find("ERROR", 1, true))
out:close()
