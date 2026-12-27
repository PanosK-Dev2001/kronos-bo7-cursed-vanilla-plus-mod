local out = io.open(OUT_FILE, "w"); local function say(t) out:write(t.."\n") out:flush() end
local function check(n, ok) say((ok and "PASS " or "FAIL ")..n) end
local hashes = {}
function xhash(t) hashes[t] = (not FRESH and hashes[t]) or setmetatable({}, {__tostring=function() return "xhash: #x"..(t=="" and "40" or t=="shared_hintstrings/armor_vest_lv1_pickup" and "428a00f3964145e2f" or t) end}); return hashes[t] end
CursedVanillaPlusMenuLog = { add_line = function(t) say("   log: "..t) end }
local P, L2, L3 = "Armor Vest: ^)Lv1.", "^BLevel II Armor Vest", "^BLevel III Armor Vest"
local NP, N2, N3 = "shared_hintstrings/armor_vest_lv1_pickup", "shared_hintstrings/wallbuy_armor_hint_level_ii", "l3"
local texts = { [NP]=P, [N2]=L2, [N3]=L3 }
Engine = { Localize = function(k) return texts[k] or k end }
local timers = {}
local W = {}; W.__index = W
local function widget(id, kids) local w = setmetatable({ id = id, kids = kids or {} }, W); for _, k in ipairs(w.kids) do k.parent = w end return w end
function W:getFirstChild() return self.kids[1] end
function W:getNextSibling() for i, k in ipairs(self.parent.kids) do if k == self then return self.parent.kids[i+1] end end end
function W:getParent() return self.parent end
function W:addElement(k) k.parent = self; self.kids[#self.kids+1] = k end
function W:Wait() local t = {}; timers[#timers+1] = t; return t end
local shown, sets, readable = "", 0, true
function W:getText() if readable then return shown end end
function W:setText(v) shown = v; sets = sets + 1 end
local root = widget("root", { widget("a"), widget("hud") })
LUI = { UIElement = { new = function() return widget("timer") end }, GetRoot = function() return root end, UIRoot = { GetRootForControllerIndex = function() return root end } }
local function tick(n) for _ = 1, n or 1 do local now = timers; timers = {}; for _, t in ipairs(now) do t.onComplete() end end end
local title
local W_text = {}; W_text.__index = function(_, k) return k=="getText" and function() if readable then return shown end end or k=="setText" and function(_, v) shown = v; sets = sets + 1 end or W[k] end
W.getText = nil; W.setText = nil
local function text_widget() return setmetatable({ id = "text", kids = {} }, W_text) end
local title
local function look_at(name) title = name and xhash(name) or xhash(""); shown = texts[name] or "" end
_DataSources = { cg = { hud = { hints = { interactiveObject = { title = { GetValue = function() return title end } } } } } }
local nextp
MenuBuilder = { BuildRegisteredType = function(name, ...) return nextp, "second", 3 end }
local GOOD = "^BLevel I Armor Vest"
look_at(nil); dofile(MOD_FILE); tick(30); check("no prompt: no search", sets == 0 and #timers == 1)
-- 1. caught when built
local p = widget("p"); p.text = text_widget(); p.text.parent = p; nextp = p
local a, b, c = MenuBuilder.BuildRegisteredType(xhash("zminteractiveobjectbutton"), {})
check("builder answers kept", a == p and b == "second" and c == 3)
look_at(NP); tick(); check("caught when built: " .. shown, shown == GOOD)
look_at(N2); tick(3); check("level 2 untouched", shown == L2)
look_at(N3); tick(3); check("level 3 untouched", shown == L3)
look_at(NP); tick(); check("again level 1", shown == GOOD)
_DataSources = nil; tick(2); check("no data source survived", #timers == 1)
