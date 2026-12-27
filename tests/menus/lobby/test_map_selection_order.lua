local RUNNER = MOD_FILE:gsub("[^\\/]+$", "cursed_vanilla_plus_menu_fixes_loader_post.lua")
local function load_all() dofile(RUNNER); dofile(MOD_FILE) end
local out = io.open(OUT_FILE, "w"); local function say(t) out:write(t.."\n") out:flush() end
local function check(n, ok) say((ok and "PASS " or "FAIL ")..n) end
local function key(text) return setmetatable({}, {__tostring=function() return "xhash: "..text end}) end
local assets = {}; CLUA = { PushXHashAsset = function(t) assets[t] = assets[t] or key("asset "..t); return assets[t] end }; local xhashasset = CLUA.PushXHashAsset
-- like the game: one object per hash, and its text drops a zero at the start
local names = {}; function CLUA.PushXHash(t) names[t] = names[t] or key("#x0"..t:gsub("^0x0*", "")); return names[t] end
local lines = {}; CursedVanillaPlusMenuLog = { add_line = function(t) lines[#lines+1] = t; say("   log: "..t) end }
local strict = { __index = function(_, k) error("no field "..tostring(k)) end }
local pending
LUI = { UIElement = { new = function() return { Wait = function() local w = {}; pending = w; return w end } end }, GetRoot = function() return { addElement = function() end } end }
local function tick() local w = pending; pending = nil; w.onComplete() end
local id = 0
local function row(map, card, hashed)
  id = id + 1; local function src(v) return setmetatable({ GetValue = function(_, c) assert(c == 0); return v end }, strict) end
  if hashed then map, card = xhashasset(map), xhashasset(card) end
  return { playlistID = id, label = card, playlistDataSource = setmetatable({ mapName = src(map), playMenuRef = src(card) }, strict) }
end
local KEY = CLUA.PushXHash("0x0abec982187838da"); local current, calls = nil, 0
local function stock(c, party) calls = calls + 1; local r = {}; for i, v in ipairs(current) do r[i] = v end; return r end
local function ids(t) local r = {}; for i, v in ipairs(t) do r[i] = v.playlistID end; return table.concat(r, " ") end
local function get() return Lobby[KEY](0, 1) end

load_all(); check("no Lobby yet: waits", pending ~= nil)
tick(); check("still waits", pending ~= nil)
check("the game drops the zero", tostring(KEY) == "xhash: #x0abec982187838da")
Lobby = { [key("#x0aaaaaaaaaaaaaaaa")] = function() end, [KEY] = stock }
tick(); check("hooked", Lobby[KEY] ~= stock and pending == nil)

for _, hashed in ipairs({ false, true }) do
  local n = hashed and " (hashes)" or " (text)"
  id = 0; current = { row("zm_sat_ruby","sat_zm_ruby",hashed), row("zm_sat_firefly","sat_zm_firefly",hashed), row("zm_sat_mantis","sat_zm_mantis",hashed), row("zm_sat_locust","sat_zm_locust",hashed), row("zm_sat_hornet","sat_zm_hornet",hashed), row("zm_sat_scarab","sat_zm_scarab",hashed) }
  check("standard: Ashes first, rest unchanged"..n, ids(get()) == "2 1 3 4 5 6")
  check("asked twice: same answer"..n, ids(get()) == "2 1 3 4 5 6")
  id = 0; current = { row("zm_sat_firefly","sat_zm_firefly_launchpad",hashed), row("zm_sat_firefly","sat_zm_firefly_exit115",hashed), row("zm_sat_firefly","sat_zm_firefly_farm",hashed), row("zm_sat_firefly","sat_zm_firefly_ashwood",hashed), row("zm_sat_ruby","sat_zm_ruby_mars",hashed), row("zm_sat_mantis","sat_zm_mantis_future",hashed), row("zm_sat_locust","sat_zm_locust_lighthouse",hashed), row("zm_sat_hornet","sat_zm_hornet_castle",hashed) }
  check("survival: Farm, Exit 115, Zarya"..n, ids(get()) == "3 2 1 4 5 6 7 8")
  id = 0; current = { row("zm_sat_firefly","sat_zm_firefly_farm",hashed), row("zm_sat_firefly","sat_zm_firefly_launchpad",hashed), row("zm_sat_firefly","sat_zm_firefly_exit115",hashed), row("zm_sat_firefly","sat_zm_firefly_ashwood",hashed) }
  check("cursed survival: Farm, Exit 115, Zarya"..n, ids(get()) == "1 3 2 4")
end
id = 0; current = { row("zm_sat_firefly","sat_zm_firefly_starting_room"), row("zm_sat_ruby","sat_zm_ruby_starting_room"), row("zm_sat_mantis","sat_zm_mantis_starting_room") }
check("starting room: unchanged", ids(get()) == "1 2 3")
id = 0; current = { row("zm_sat_ruby","rogue_a"), row("zm_sat_ruby","rogue_b"), row("zm_sat_firefly","rogue_c") }
check("unknown cards, a map twice: unchanged", ids(get()) == "1 2 3")
local rogue = { {"mantis","345872dd354a7fe3"},{"hornet","175e7e687baf35ff"},{"firefly","09f6261fd8a91a5e"},{"ruby","45f7e2545aa1b65b"},{"hornet","14721d593df86cf3"},{"mantis","68d2d4ee6946f777"},{"ruby","6d30db53dfc85895"},{"ruby","50be99eafb07791f"},{"firefly","209eb6266574682b"},{"firefly","5e4dcf2688b0e8a5"},{"firefly","474c0333fc6ce76f"},{"firefly","294a6f26226a80d8"} }
id = 0; current = {}; for i, r in ipairs(rogue) do current[i] = row("zm_sat_"..r[1], "lumen_zm_rogue_card_"..r[2]) end
check("rogue run, the real list: your order", ids(get()) == "3 5 2 6 1 8 7 4 9 10 11 12")
id = 0; current = { row("zm_new","new"), row("zm_sat_ruby","x"), row("zm_other","other"), row("zm_sat_firefly","y") }
check("unknown maps keep their place", ids(get()) == "1 4 3 2")
current = {}; check("empty list", #get() == 0)
id = 0; current = { row("zm_sat_ruby","x") }; check("one map", ids(get()) == "1")
id = 0; current = { { playlistID = 1 }, { playlistID = 2 } }; check("rows without data: the game's list", ids(get()) == "1 2")
-- Kronos wraps on top, then our file is loaded again
local ours = Lobby[KEY]; Lobby[KEY] = function(...) return ours(...) end
id = 0; current = { row("zm_sat_ruby","x"), row("zm_sat_firefly","y") }
check("works under another wrapper", ids(get()) == "2 1")
dofile(MOD_FILE); dofile(RUNNER); if pending then tick() end; calls = 0
check("loaded again: right order", ids(get()) == "2 1"); check("loaded again: game asked once", calls == 1)
CursedVanillaPlusMenuFixesLoader.stop(); check("stopped: the game's order", ids(get()) == "1 2")
local count = #lines; for _ = 1, 50 do get() end; check("no log spam", #lines == count)
out:close()
