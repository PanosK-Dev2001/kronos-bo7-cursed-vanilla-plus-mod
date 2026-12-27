local RUNNER = MOD_FILE:gsub("[^\\/]*$", "") .. "cursed_vanilla_plus_menu_fixes_loader_post.lua"
local function load_all() dofile(MOD_FILE); dofile(RUNNER) end
local out = io.open(OUT_FILE, "w"); local function say(t) out:write(t.."\n") out:flush() end
local function check(n, ok) say((ok and "PASS " or "FAIL ")..n) end
local names = {}; CLUA = { PushXHash = function(t) t = t:lower(); names[t] = names[t] or setmetatable({}, {__tostring=function() return "xhash: #x0"..t:gsub("^0x0*","") end}); return names[t] end }
local K = CLUA.PushXHash
local lines = {}; CursedVanillaPlusMenuLog = { add_line = function(t) lines[#lines+1] = t; say("   log: "..t) end }
local pending
LUI = { UIElement = { new = function() return { Wait = function() local w = {}; pending = w; return w end } end }, GetRoot = function() return { addElement = function() end } end }
local function tick() local w = pending; pending = nil; w.onComplete() end
local HASH = K"0xAA07C09D38FA4E9E"
local answer; local asked; stun_weapon = "sat_concussion_grenade_zm"
LOOT = { [K"0x5417E90E7479211A"] = function(kind, ref, number, mode) return "mp text" end, [K"0x8AED306887947EA1"] = function(c, data) return data[K"0x0CC44970C8397929"] or "" end }
EQUIPMENT = { [HASH] = function(c) return answer end, [K"0xCE030565AF62A482"] = function(c, ref) asked = c; return false end,
  [K"0x2792B7F52AD7CC62"] = function(ref) return "mp text" end,
  [K"0x15B97D8CF426B333"] = function(ref) if ref=="equip_concussion" then return { [K"0x84553CAAC3243E18"]=stun_weapon } end return { [K"0xC4BCADBA8E631B86"]="Smoke", [K"0x84553CAAC3243E18"]="sat_smoke_grenade_mp", [K"0xDB2AD75398F1BCBD"]=9, [K"0x8028887F70BF5EBA"]=70815, [K"0x2AB612888528489A"]="pic" } end }
load_all(); if pending then tick() end
local function e(ref, o, w, locked) return { ref=ref, order=o, uiOrder=o, useWeapon=w or ref, isUnlocked=not locked, isRestricted=false, lootID=1, isEquipped=ref=="equip_concussion", equipSlot=1 } end
answer = { e("equip_concussion",2,"sat_concussion_grenade_zm"), e("equip_decoy",8), e("equip_shockstick",12), e("equip_adrenaline",1,nil,true) }
local r = EQUIPMENT[HASH](3); local s = r[3]
check("by order number", #r==4+1 and s.ref=="equip_smoke" and r[2].ref=="equip_decoy" and r[4].ref=="equip_shockstick")
check("its own data", s.nameRef=="Smoke" and s.useWeapon=="sat_smoke_grenade_mp" and s.lootID==70815 and s.image=="pic" and s.equipSlot==1)
check("free to pick, equipped asked for the right player", s.isUnlocked and not s.isEquipped and asked==3)
check("our own description", s.desc:find("Zombies lose track") ~= nil)
check("stun unchanged", r[1].isEquipped and r[1].useWeapon=="sat_concussion_grenade_zm")
EQUIPMENT[HASH](3); check("asked twice: once only", #answer==5)
answer = { e("equip_concussion",2,"sat_concussion_grenade_zm"), e("equip_decoy",30,nil,true) }; check("locked ones stay last", EQUIPMENT[HASH](0)[2].ref=="equip_smoke")
answer = { e("equip_concussion",2,"sat_concussion_grenade_mp") }; check("Multiplayer list: unchanged", #EQUIPMENT[HASH](0)==1)
answer = { e("equip_frag",2) }; check("lethal list: unchanged", #EQUIPMENT[HASH](0)==1)
answer = {}; check("empty list", #EQUIPMENT[HASH](0)==0)
local E, I = EQUIPMENT[K"0x2792B7F52AD7CC62"], LOOT[K"0x5417E90E7479211A"]
check("details panel: our text, both ways", E("equip_smoke"):find("Zombies lose") ~= nil and I(11, "equip_smoke", 70815):find("Zombies lose") ~= nil)
check("details panel: other items unchanged", E("equip_decoy") == "mp text" and I(11, "equip_decoy", 5) == "mp text" and I(3, nil, 5) == "mp text")
local P = LOOT[K"0x8AED306887947EA1"]; local W, D = K"0x84553CAAC3243E18", K"0x0CC44970C8397929"
local smoke_item = { [W]="sat_smoke_grenade_mp", [D]="mp text" }
check("picker panel: our text", P(0, smoke_item):find("Zombies lose") ~= nil)
check("picker panel: other items unchanged", P(0, { [W]="sat_decoy_mp", [D]="decoy text" }) == "decoy text" and P(0, { [D]="perk text" }) == "perk text" and P(0, {}) == "")
check("picker panel: the game's data not written to", smoke_item[D] == "mp text")
stun_weapon = "sat_concussion_grenade_mp"; check("picker panel: Multiplayer unchanged", P(0, smoke_item) == "mp text")
check("details panel: Multiplayer unchanged", E("equip_smoke") == "mp text" and I(11, "equip_smoke", 70815) == "mp text")
out:close()
