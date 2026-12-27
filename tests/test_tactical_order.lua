-- Offline test for cursed_vanilla_plus_tactical_order_post.lua, with the real fix runner and the Smoke Grenade file
local FOLDER = MOD_FILE:gsub("[^\\/]*$", "")
local out = io.open(OUT_FILE, "w"); local function say(t) out:write(t.."\n") out:flush() end
local function check(n, ok) say((ok and "PASS " or "FAIL ")..n) end
local function K(t) return "X:" .. t:lower() end
CLUA = { PushXHash = K }
CursedVanillaPlusMenuLog = { add_line = function(t) say("   log: "..t) end }
local pending
LUI = { UIElement = { new = function() return { Wait = function() local w = {}; pending = w; return w end } end }, GetRoot = function() return { addElement = function() end } end }
LOOT = {}; local LIST = K"0xAA07C09D38FA4E9E"; local answer
EQUIPMENT = { [LIST] = function() return answer, "second" end, [K"0xCE030565AF62A482"] = function() return false end,
  [K"0x15B97D8CF426B333"] = function(ref) return { [K"0xC4BCADBA8E631B86"]="Smoke", [K"0x84553CAAC3243E18"]="sat_smoke_grenade_mp", [K"0xDB2AD75398F1BCBD"]=5 } end }
local function e(ref, order) return { ref = ref, order = order, useWeapon = ref == "equip_concussion" and "sat_concussion_grenade_zm" or ref, isUnlocked = true, isRestricted = false } end
-- the order on the user's screenshot of 2026-12-20, without the Smoke Grenade
local function tacticals() return { e("equip_concussion", 1), e("equip_adrenaline", 2), e("equip_gas", 3), e("equip_smart_seeker", 6), e("equip_decoy", 7), e("equip_blackhole_bomb", 8), e("equip_shockstick", 9), e("equip_monkey_bomb", 10) } end
local function text(list) local t = {}; for i, x in ipairs(list) do t[i] = x.ref:gsub("equip_", "") end; return table.concat(t, " ") end
local runner, smoke = FOLDER .. "cursed_vanilla_plus_menu_fixes_loader_post.lua", FOLDER .. "cursed_vanilla_plus_smoke_grenade_loadout_post.lua"
dofile(MOD_FILE); dofile(runner); if pending then local w = pending; pending = nil; w.onComplete() end
answer = tacticals(); local kazimir = answer[6]
local list, second = EQUIPMENT[LIST](0)
check("Kazimir last, the rest in order", text(list) == "concussion adrenaline gas smart_seeker decoy shockstick monkey_bomb blackhole_bomb")
check("same entry, other answers kept", list[8] == kazimir and #list == 8 and second == "second")
check("asked again: the same", text((EQUIPMENT[LIST](0))) == text(list) and #list == 8)
answer = { e("equip_frag", 1), e("equip_semtex", 2) }; check("lethal list unchanged", text((EQUIPMENT[LIST](0))) == "frag semtex")
answer = {}; check("empty list", #EQUIPMENT[LIST](0) == 0)
answer = nil; check("no list", EQUIPMENT[LIST](0) == nil)
dofile(smoke); dofile(runner); if pending then local w = pending; pending = nil; w.onComplete() end
answer = tacticals(); check("with the Smoke Grenade: both in place", text((EQUIPMENT[LIST](0))) == "concussion adrenaline gas smoke smart_seeker decoy shockstick monkey_bomb blackhole_bomb")
out:close()
