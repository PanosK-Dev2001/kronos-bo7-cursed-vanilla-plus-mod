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
local assets = {}; CLUA.PushXHashAsset = function(t) assets[t] = assets[t] or {name=t}; return assets[t] end
local FN, KINDS, MP, ZM, COUNT, GEAR, REF = K"0x4B22EE7EECF174C6", K"0xF7033FCE312DEABF", K"0xBF6A03A9D0A1840B", K"0xA895E7245FA207A4", K"0xB3C2D5B50B5094EF", K"0x674DEE71EFCD566E", K"0xC908C64CE8FB0DC0"
local SMOKED = K"0xF823C7ED33CBAF9E"
local list = { K"0x6F7FFB9733FC7E1E", K"0x1" }; local count_works, loaded = true, true
local function fresh()
  CursedVanillaPlusMenuFixesLoader, CursedVanillaPlusMenuFixes = nil, nil
  MEDALS = { [KINDS] = { [MP]=0, [ZM]=1 }, [FN] = function(kind, tab, cb) for _, r in ipairs(list) do cb({ [REF]=r }) end end,
    [COUNT] = function(c, r) if r==SMOKED and not count_works then error("no such field") end return 3 end }
  Engine = { [K"0xF06093D047200548"] = function(a) return loaded and a.name=="splash:scoreevent_splash_zm_smoke_smokedout" and { [K"0x58BB7ACFF8694AEB"] = { [K"0x6DB3201FD1EB3847"]=4 } } or nil end }
  pending = nil; load_all(); if pending then tick() end
end
local function get(kind, tab) local r = {}; MEDALS[FN](kind, tab, function(m) r[#r+1]=m end); return r end
fresh(); local r = get(1, GEAR); local s = r[3]
check("added once, last", #r==3 and s[REF]==SMOKED)
check("looks, xp, rank", s[K"0x3B586AC9A2B862E6"].name:find("smokedout")~=nil and s[K"0x08F14807B58DDF35"]==25 and s[K"0x6DB3201FD1EB3847"]==4 and s[K"0x1B24350362000CE1"]==nil)
check("again: still once", #get(1, GEAR)==3)
check("Multiplayer: unchanged", #get(0, GEAR)==2)
check("other tab: unchanged", #get(1, K"0x33E164CE08D58747")==2)
count_works=false; fresh(); check("no count: unchanged", #get(1, GEAR)==2)
count_works=true; loaded=false; fresh(); check("no looks: unchanged", #get(1, GEAR)==2)
loaded=true; list[3]=SMOKED; fresh(); check("the game has it: not twice", #get(1, GEAR)==3)
out:close()
