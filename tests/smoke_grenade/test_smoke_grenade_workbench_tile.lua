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
local ITEMS, REF, NAME, COST, NUMBER, INTAB, UNLOCK, OMN, MAX, IMG, NOTIFY = K"0x3E7884BF4F412C6F", K"0x5D3BF36CD0208187", K"0x455F116BF695C8F6", K"0x0BEF0691197C9F78", K"0x30BA635B40657D07", K"0xB7F04639FD95BC39", K"0xC7679B40127480C8", K"0xBAD3F6F2A679497D", K"0x8B4FB25579C73F53", K"0x2AB612888528489A", K"0x8FF238F7DFF1082F"
local function item(ref, n, i) return { [REF]=ref, [NAME]="name "..ref, [COST]=250, [NUMBER]=n, [INTAB]=i, [UNLOCK]="locked", [OMN]="omn", [MAX]=4, [NOTIFY]="craft_purchase" } end
local answer
local HASH = K"0x249DAA49174B1BEC"
PurchaseMenuUtils = { [HASH] = function(menu) return answer end }
EQUIPMENT = { [K"0x15B97D8CF426B333"] = function(ref) return ref=="equip_smoke" and { [K"0xC4BCADBA8E631B86"]="Smoke", [K"0x0CC44970C8397929"]="desc" } or nil end }
load_all(); if pending then tick() end
local tac = { [ITEMS] = { item("equip_concussion",8,1), item("equip_decoy",9,2) } }
local sup = { [ITEMS] = { item("equip_self_revive",10,1) } }
local leth = { [ITEMS] = { item("equip_frag",0,1) } }
answer = { leth, tac, sup }
local r = PurchaseMenuUtils[HASH]("crafting_table")
check("same list back", r == answer and #r == 3)
local s = tac[ITEMS][3]
check("one added, in the tactical tab", #tac[ITEMS]==3 and s[REF]=="equip_smoke" and #sup[ITEMS]==1 and #leth[ITEMS]==1)
check("price of the stun, our number, last in tab", s[COST]==250 and s[NUMBER]==941 and s[INTAB]==3 and s[NOTIFY]=="craft_purchase")
check("name, limit, not locked, always shown", s[NAME]=="Smoke" and s[MAX]==2 and s[UNLOCK]==nil and s[OMN]==nil)
check("our own description", s[K"0x0CC44970C8397929"]:find("Zombies lose track") ~= nil)
check("stun untouched", tac[ITEMS][1][NUMBER]==8 and tac[ITEMS][1][UNLOCK]=="locked" and tac[ITEMS][1][MAX]==4)
PurchaseMenuUtils[HASH]("crafting_table"); check("asked twice with the same table: once only", #tac[ITEMS]==3)
answer = { [ITEMS] = { item("equip_concussion",3,1) } }; PurchaseMenuUtils[HASH]("x"); check("menu with one tab", #answer[ITEMS]==2)
answer = { leth, sup }; PurchaseMenuUtils[HASH]("perk"); check("menu without stuns: unchanged", #leth[ITEMS]==1 and #sup[ITEMS]==1)
answer = nil; check("no answer: passes", PurchaseMenuUtils[HASH]("x")==nil)
EQUIPMENT = nil; answer = { { [ITEMS] = { item("equip_concussion",3,1) } } }; PurchaseMenuUtils[HASH]("x"); check("no equipment data: our own name", answer[1][ITEMS][2][NAME]=="Smoke Grenade")
out:close()
