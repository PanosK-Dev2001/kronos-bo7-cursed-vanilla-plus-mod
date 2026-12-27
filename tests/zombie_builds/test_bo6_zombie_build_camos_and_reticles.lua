-- Offline test for cursed_vanilla_plus_bo6_zombie_build_camos_and_reticles_post.lua. It reads tests/test_data/bo6_zombie_builds_example.json, in the form of Kronos's bo6zmb\builds.json.
local out = io.open(OUT_FILE, "w"); local function say(t) out:write(t.."\n") out:flush() end
local function check(n, ok) say((ok and "PASS " or "FAIL ")..n) end
local names = {}; local function hash(t) t = t:lower(); names[t] = names[t] or {}; return names[t] end
local dvars, writes, refuse = {}, 0, nil; local saved_texts = {}
CLUA = { PushXHash = hash }; xhashdvar = function(n) return n end
Dvar = { GetDvarString = function(n) return dvars[n] end, SetDvarString = function(n, v) writes = writes + 1; if n ~= refuse or v == saved_texts[n] then dvars[n] = v end end }
local lines = {}; CursedVanillaPlusMenuLog = { add_line = function(t) lines[#lines+1] = t end }
local function logged(t) for _, l in ipairs(lines) do if l:find(t, 1, true) then return true end end return false end
local timers = {}; local root = { addElement = function() end }
LUI = { UIElement = { new = function() return { Wait = function() local w = {}; timers[#timers+1] = w; return w end } end }, GetRoot = function() return root end }
local function tick() local now = timers; timers = {}; for _, w in ipairs(now) do if w.onComplete then w.onComplete() end end end
local in_menus = true; Engine = { [hash("0x112586a3f4fb490e")] = function() return in_menus end }
KronosBo6ZombieBuilds = { stale = false }
reticles = {}; local camos, refs = {}, {}
WeaponBuildUtils = { [hash("0x63f4d0aba52160b4")] = function(i) return "index " .. i end }
WeaponBuildEntry = { new = function(c, i) local r = refs[i]; return {
  [hash("0x296e1ad6c0c05ba1")] = function() return r ~= nil end, [hash("0xe8d8971e4e50aed8")] = function() return r end,
  [hash("0x8ba57ffc3d100343")] = function() return camos[r] or "camo_none" end, [hash("0x484d8b7ead300d6d")] = function() return reticles[r] or "" end } end }
-- the real saved builds
local f = io.open((OUT_FILE:gsub("[^\\/]*$", "")) .. "bo6_zombie_builds_example.json"); local json = f:read("*a"); f:close()
for n = 0, 39 do dvars["kronos_bo6_zmb" .. (n == 0 and "" or n)] = json:match('"builds' .. (n == 0 and "" or n) .. '": "(.-)"') or "" end
local function name(n) return "kronos_bo6_zmb" .. (n == 0 and "" or n) end
local function parse() local v, count, longest = {}, 0, 0; for n = 0, 39 do longest = math.max(longest, #dvars[name(n)]); for k, x in dvars[name(n)]:gmatch("([^;=]+)=([^;]*);") do assert(v[k] == nil, "twice: " .. k); v[k] = x; count = count + 1 end end return v, count, longest end
local before, count_before = parse()
local guns = 0
for k, place in pairs(before) do if k:sub(-2) == "@i" then guns = guns + 1; local ref = k:sub(1, -3); refs["index " .. place] = ref; if ref ~= "t10_me_p31_drill" then camos[ref] = "cer_camo_comp_02_zm" end end end
say("guns " .. guns .. ", entries " .. count_before)
dofile(MOD_FILE)
in_menus = false; tick(); check("in a match: nothing written", writes == 0); in_menus = true
tick(); local after, count_after, longest = parse()
local same = true; for k, v in pairs(before) do if after[k] ~= v then same = false end end
check("every old entry kept", same)
check("a camo for every build but the one without", count_after == count_before + guns - 1 and after["t10_me_p31_drill@c"] == nil and after["t10_sm_p21_pparis90@c"] == "cer_camo_comp_02_zm")
check("no setting over 900", longest <= 900); check("Kronos told to read again", KronosBo6ZombieBuilds.stale == true)
check("status line still first", dvars[name(0)]:sub(1, 2) == "#=")
local n = writes; tick(); check("all right: nothing written again", writes == n)
camos["t10_sm_p21_pparis90"] = "cer_camo_comp_04_zm"; tick(); check("camo changed later: followed", parse()["t10_sm_p21_pparis90@c"] == "cer_camo_comp_04_zm")
reticles["t10_sm_p21_pparis90"] = "reticle_test_01"; tick(); check("reticle: written, camo kept", parse()["t10_sm_p21_pparis90@r"] == "reticle_test_01" and parse()["t10_sm_p21_pparis90@c"] == "cer_camo_comp_04_zm")
n = writes; tick(); check("reticle: not written again", writes == n)
reticles["t10_sm_p21_pparis90"] = "reticle_none"; tick(); check("reticle taken off: removed", parse()["t10_sm_p21_pparis90@r"] == nil)
reticles["t10_sm_p21_pparis90"] = "a;b"; tick(); check("a reticle that would break the text: left out", parse()["t10_sm_p21_pparis90@r"] == nil); reticles["t10_sm_p21_pparis90"] = nil
camos["t10_sm_p21_pparis90"] = nil; tick(); check("camo taken off: removed", parse()["t10_sm_p21_pparis90@c"] == nil)
local at = "index " .. before["t10_sm_p21_pparis90@i"]; refs[at] = "t10_other"; camos["t10_other"] = "x"; tick(); check("another weapon in that place: left alone", parse()["t10_sm_p21_pparis90@c"] == nil and logged("not found, left alone"))
check("no errors so far", not logged("ERROR"))
local saved = saved_texts; for k, v in pairs(dvars) do saved[k] = v end
for n = 0, 39 do if dvars[name(n)]:find("mpug40", 1, true) then refuse = name(n) end end; camos["t10_me_p31_drill"] = "cer_camo_comp_02_zm"; camos["t10_sm_p57_mpug40"] = "a_much_longer_camo_name_01"; tick()
local back = true; for k, v in pairs(saved) do if dvars[k] ~= v then back = false end end
check("refused: the old text is back, stopped", back and logged("ERROR: the game refused") and #timers == 0)
refuse = nil; for k in pairs(dvars) do dvars[k] = "" end; dofile(MOD_FILE); n = writes; tick(); check("no builds: nothing written", writes == n)
dvars = {}; tick(); check("without Kronos's settings: nothing written", writes == n)
for _, l in ipairs(lines) do if not l:find(": camo cer", 1, true) then say("  log: " .. l) end end
out:close()
