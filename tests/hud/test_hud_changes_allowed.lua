local out = io.open(OUT_FILE, "w"); local function say(t) out:write(t.."\n") out:flush() end
local function check(n, ok) say((ok and "PASS " or "FAIL ")..n) end
local hashes = {}; function xhash(t) t = t:lower(); hashes[t] = hashes[t] or setmetatable({}, {__tostring=function() return "xhash: "..t end}); return hashes[t] end
local strict = { __index = function(_, k) error("no field "..tostring(k)) end }
local lines = {}; CursedVanillaPlusMenuLog = { add_line = function(t) lines[#lines+1] = t; say("   log: "..t) end }
local match = "1"; xhashdvar = function(n) return n end; Dvar = setmetatable({ [xhash("GetDvarString")] = function(n) return n == "cvp_our_hud" and match or nil end }, strict)
local function load_mod() dofile(MOD_FILE); return CursedVanillaPlusHudChangesAllowed.allows_our_hud end
local allows = load_mod(); check("no game data: normal HUD", allows() == false)
Engine = setmetatable({ [xhash("GetFirstActiveController")] = function() return 2 end }, strict)
local bundle = setmetatable({ [xhash("lootid")] = 123282 }, strict); local asked
local source = setmetatable({ GetValue = function(_, c) asked = c; return bundle end }, strict)
_DataSources = setmetatable({ [xhash("hud_editor")] = setmetatable({ [xhash("current_theme_bundle")] = source }, strict) }, strict)
check("Aetherium: our HUD", allows() == true); check("asked for your player number", asked == 2)
local count = #lines; for _ = 1, 50 do allows() end; check("logs only changes", #lines == count)
match = "0"; check("standard, option off: normal HUD", allows() == false); check("option off: still our theme", CursedVanillaPlusHudChangesAllowed.is_our_theme() == true); match = nil; check("no dvar: normal HUD", allows() == false); match = "1"; check("on again", allows() == true)
bundle = setmetatable({ [xhash("lootid")] = 123572 }, strict); check("another theme: normal HUD", allows() == false)
bundle = nil; check("no theme: normal HUD", allows() == false)
rawset(source, xhash("lootid"), { GetValue = function() return 123282 end }); check("second way of reading works", allows() == true)
rawset(source, "GetValue", function() error("boom") end); rawset(source, xhash("lootid"), nil); check("error while reading: normal HUD", allows() == false)
out:close()
