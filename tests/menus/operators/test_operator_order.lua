local out = io.open(OUT_FILE, "w"); local function say(t) out:write(t.."\n") out:flush() end
local function check(n, ok) say((ok and "PASS " or "FAIL ")..n) end
local RUNNER = MOD_FILE:gsub("[^\\/]+$", "cursed_vanilla_plus_menu_fixes_loader_post.lua")
local names = {}; local function key(t) names[t] = names[t] or setmetatable({}, {__tostring=function() return "xhash: #x0"..t:gsub("^0x0*", "") end}); return names[t] end
CLUA = { PushXHash = key, PushXHashAsset = key }
local lines = {}; CursedVanillaPlusMenuLog = { add_line = function(t) lines[#lines+1] = t end }
local pending
LUI = { UIElement = { new = function() return { Wait = function() local w = {}; pending = w; return w end } end }, GetRoot = function() return { addElement = function() end } end }
local function tick() if pending then local w = pending; pending = nil; w.onComplete() end end
local UNLOCKED = key("0x7a55e1714aecc27c")
local LIST, COUNT = key("0xf984b15da88608ac"), key("0xf70941b615b56058")
local broken = false
local function stock(c, options)
  if broken then return nil, 0 end
  local r, n = {}, 0
  for i = 1, 60 do r[i] = { ref = key("op"..i), lootID = 1000 + i, name = "OP "..i, bundle = {} }; if i == 1 then r[i].bundle[key("0xd55de59fd0461c20")] = { key("bo7"), key("bo6") } end; if i ~= 14 then r[i][UNLOCKED] = true; n = n + 1 end end
  return r, n
end
local function load_with(hidden)
  local f = io.open(MOD_FILE, "rb"); local src = f:read("*a"); f:close()
  local n; src, n = src:gsub("local HIDDEN_OPERATORS = {.-\r?\n  }", "local HIDDEN_OPERATORS = {" .. hidden .. "}"); assert(n == 1)
  src, n = src:gsub("LOG_OPERATOR_LIST = %a+", "LOG_OPERATOR_LIST = true"); assert(n == 1)
  src, n = src:gsub("LOG_CALLS = %a+", "LOG_CALLS = false"); assert(n == 1)
  src, n = src:gsub("SORT_OTHER_OPERATORS = true", "SORT_OTHER_OPERATORS = false"); assert(n == 1)
  assert(loadstring(src))()
end
local function get() return OPERATOR[LIST](0, {}) end
-- the fix first, the runner later, the game module last
load_with(""); dofile(RUNNER); check("waits for the game", pending ~= nil)
OPERATOR = { [LIST] = stock, [COUNT] = function(ref, c, a, b, bundle) assert(c == 0 and a and b and bundle); return 3, 2 end }
tick(); tick(); check("hooked, timer stops", OPERATOR[LIST] ~= stock and pending == nil)
local l, n = get(); check("nothing hidden: all 60, count unchanged", #l == 60 and n == 59)
check("whole list in the log", #lines == 66); say("   "..lines[3]); say("   "..lines[4]); say("   "..lines[5]); say("   "..lines[6]); say("   "..lines[65])
check("place line: ref, games and the game's place", lines[7]:find("ref xhash: #x0op1, games {1=xhash: #x0bo7 2=xhash: #x0bo6}, lootIndex nil, status nil, game's place 1", 1, true) ~= nil and lines[66]:find("games nil nil, lootIndex nil, status nil, game's place 60", 1, true) ~= nil)
check("field names logged", lines[5]:find("fields of the first operator: ", 1, true) ~= nil and lines[5]:find("lootID:number", 1, true) ~= nil)
get(); get(); check("logged once", #lines == 66)
-- loaded again, with a hide list; the runner first this time
dofile(RUNNER); load_with("[1014]=true,[1017]=true,[1019]=true,[1035]=true,[1043]=true,[1045]=true,[1046]=true,[1058]=true"); tick(); tick()
l, n = get(); check("8 hidden: 52 left", #l == 52)
check("count: only unlocked ones taken off", n == 52)
local found = false; for _, o in ipairs(l) do if o.lootID == 1014 or o.lootID == 1058 then found = true end end
check("the hidden ones are gone", not found); check("order kept", l[13].lootID == 1013 and l[14].lootID == 1015 and l[52].lootID == 1060)
local everything = {}; for i = 1, 60 do everything[i] = "["..(1000+i).."]=true" end
load_with(table.concat(everything, ",")); dofile(RUNNER); tick(); tick(); l = get(); check("everything hidden: shows all instead", #l == 60)
broken = true; l, n = get(); check("no list: passed on", l == nil and n == 0); broken = false
CursedVanillaPlusMenuFixesLoader.stop(); check("stopped: the game's own function", OPERATOR[LIST] == stock)
-- the file as it is, with the real list from the game log
local SEASON, IS_BC = key("0x28dfd5e2759ba3f8"), key("0x8c28fc94b77fed2a")
local ids = { 92067,122002,92240,92068,92069,122294,122018,122292,124934,123508,123107,124262,122570,85076,122561,125089,121342,122557,126298,130292,117513,143692,140503,144423,149898,149897,130129,139833,135574,132198,135693,134403,134466,117516,102506,117515,92061,92016,93423,94415,94508,91986,91805,91966,120829,81637,117514,95280,97029,99163,98980,149896,117220,96946,98769,98182,98347,97857,98140,148781 }
local BC = { [130292] = true, [144423] = true, [149897] = true }
local BO6 = {}
local same_name = { [98140] = true, [92016] = true }
local function name_of(id) return same_name[id] and "same" or (id % 2 == 0 and "n" or "N") .. string.format("%03d", (id * 7) % 1000) end
Engine = { Localize = function(hash) return hash.text end }
OPERATOR[IS_BC] = function(ref, season) return season > 0 and BC[ref.id] == true end
OPERATOR[LIST] = function() local r = {}; for i, id in ipairs(ids) do r[i] = { ref = { id = id }, name = { text = name_of(id) }, lootID = id, lootIndex = (not BO6[id]) and i or nil, bundle = { [SEASON] = BC[id] and 3 or nil }, [UNLOCKED] = true, place = i } end; return r, #r end
lines = {}; dofile(RUNNER); dofile(MOD_FILE); tick(); tick(); l, n = get()
local function list_ids(list, a, b) local p = {}; for i = a, b do p[#p+1] = list[i] and list[i].lootID or "-" end; return table.concat(p, " ") end
local seen, double = {}, false; for _, o in ipairs(l) do if seen[o.place] then double = true end; seen[o.place] = true end
local gone = {}; for i = 1, 60 do if not seen[i] then gone[#gone+1] = i end end
check("real list: 52/52, nobody twice", #ids == 60 and #l == 52 and n == 52 and not double)
check("real list: exactly your eight gone", table.concat(gone, " ") == "14 17 19 35 43 45 46 58")
local ORDER = (function() local f = io.open(MOD_FILE, "rb"); local src = f:read("*a"); f:close(); local block = src:match("local OPERATOR_ORDER = {(.-)\n  }"):gsub("%-%-[^\n]*", ""); local ids = {}; for id in block:gmatch("%d+") do ids[#ids + 1] = id end; return table.concat(ids, " ") end)() -- read from the mod file, so it follows docs/OPERATOR_ORDER.md
check("real list: your order, all 52", list_ids(l, 1, 52) == ORDER)
local function in_order(list, a, b) for i = a + 1, b do if string.upper(list[i-1].name.text) > string.upper(list[i].name.text) then return false end end return true end
local first = list_ids(l, 1, 52); l, n = get(); check("asked again: same answer", list_ids(l, 1, 52) == first and n == 52)
say("   log: "..table.concat(lines, " | "):sub(1, 300))
local all = ids
-- new operators the game adds later: after your order, by name, BlackCell last
ids = {}; for _, id in ipairs(all) do ids[#ids+1] = id end
for _, id in ipairs({ 200007, 200004, 200006, 200003, 200001 }) do table.insert(ids, 5, id) end
BC[200007] = true; same_name[200004] = true; same_name[200006] = true
l, n = get()
check("new ones: after your order", list_ids(l, 1, 52) == ORDER and #l == 57 and n == 57)
check("new ones: by name", in_order(l, 53, 56))
check("new ones: BlackCell last", l[57].lootID == 200007)
local q1, q2; for i, o in ipairs(l) do if o.lootID == 200006 then q1 = i elseif o.lootID == 200004 then q2 = i end end
check("same name: the game's order", q1 and q2 and q1 < q2)
-- BO6 operators (no lootIndex, 2026-12-17): after every BO7 one, by name, BlackCell last
for _, id in ipairs({ 300001, 300002, 300003, 300004 }) do BO6[id] = true end; BC[300004] = true
ids = {}; for _, id in ipairs(all) do ids[#ids+1] = id end
for _, id in ipairs({ 300003, 200001, 300004, 300001, 200007, 300002 }) do table.insert(ids, 3, id) end
l, n = get(); check("BO7 order, new BO7, then BO6", list_ids(l, 1, 52) == ORDER and list_ids(l, 53, 58) == "200001 200007 300001 300002 300003 300004" and #l == 58)
check("call log off as shipped", table.concat(lines, "|"):find("asked with controller", 1, true) == nil)
ids = {}; for _, id in ipairs(all) do if id ~= 122292 then ids[#ids+1] = id end end
l, n = get(); check("one of yours missing: the rest closes up", #l == 51 and n == 51 and l[7].lootID == 122002)
ids = all; OPERATOR[IS_BC] = nil
l, n = get(); check("no BlackCell check: your order still", #l == 52 and list_ids(l, 1, 52) == ORDER)
Engine.Localize = function() error("no") end
l, n = get(); check("no names: your order still", #l == 52 and list_ids(l, 1, 52) == ORDER)
-- BO6 tab (2026-12-17): the user's order by place on the screen, the four cut ones hidden.
-- The names as the game gave them, in the order the user numbered (place = position + 1).
Engine.Localize = function(hash) return hash.text end
local BO6_NOW = { "ADLER", "ALL DOLLED UP", "ALVAREZ", "BAILEY", "BAYAN", "BEAVIS", "BRUTUS", "BUTT-HEAD", "CAINE", "CARVER", "CHOPPER", "COACH BUZZCUT", "COMPETITOR", "DEK", "DOMINO", "DONATELLO", "DREAD", "EVE MACARRO ", "FERAL PREDATOR", "FRONT MAN", "GOLIATH", "GREY", "HUDSON", "JACK", "JASON", "JAY", "JILL", "JOHN BLACK OPS", "KLAUS", "LEONARDO", "LION MASK VIP", "MACE", "MARSHALL", "MASKED MANAGER", "MASKED SOLDIER", "MASKED WORKER", "MAYA", "MICHELANGELO", "MIL-SIM USEF", "MY TIFFANY", "NAZIR", "NIRAN", "NOCTURNE", "OMEN", "PANTHER MASK VIP", "PARK", "PAYNE", "PREDATOR", "R0-Z3", "RAPHAEL", "REZNOV", "ROGER", "ROSSI", "SETH ROGEN", "SEV", "SILENT BOB", "SIMS", "SOLACE", "SPLINTER", "STAN SMITH", "STITCH", "STONE", "T-800", "THE FISHERMAN", "THE REPLACER", "TODD", "TORO", "VORTEX", "WEAVER", "WESTPOINT", "WOODS", "YOUNG-HEE" }
local USER_PLACES = "11,70,23,38,30,8,29,66,72,52,2,47,4,5,6,10,24,34,42,43,48,54,56,58,62,63,68,71,16,40,33,22,44,69,50,45,59,64,19,31,17,39,51,60,21,32,46,35,36,37,73,27,55,57,7,9,13,67,61,53,18,15,49,20,26,65,3,41"
OPERATOR[IS_BC] = function() return false end
OPERATOR[LIST] = function()
  local r = {}
  for i, id in ipairs(all) do r[#r+1] = { ref = { id = id }, name = { text = name_of(id) }, lootID = id, lootIndex = i, bundle = {}, [UNLOCKED] = true, place = #r + 1 } end
  -- the BO6 ones in a shuffled order, as the game gives them
  for k = 1, #BO6_NOW do local i = (k * 29) % #BO6_NOW + 1; r[#r+1] = { ref = { id = 500000 + i }, name = { text = "\31" .. BO6_NOW[i] }, bundle = {}, [UNLOCKED] = (i ~= 24), place = #r + 1, screen_place = i + 1 } end
  return r, #r - 1
end
CursedVanillaPlusMenuFixesLoader.stop(); lines = {}; dofile(RUNNER); dofile(MOD_FILE); tick(); tick()
l, n = get()
local bo6_places = {}; for i = 53, #l do bo6_places[#bo6_places+1] = l[i].screen_place end
check("BO6: 52 BO7, then 68 BO6, the cut four hidden", #l == 52 + 68 and list_ids(l, 1, 52) == ORDER)
check("BO6: the user's order, place by place", table.concat(bo6_places, ",") == USER_PLACES)
check("BO6: count without the unlocked hidden ones", n == 52 + 68)
check("BO6: logged, nothing missing", table.concat(lines, "|"):find("BO6: 68, in the BO6 order: 68, others: 0, not found: |", 1, true) ~= nil)
out:close()
