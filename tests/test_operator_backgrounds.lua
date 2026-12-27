local out = io.open(OUT_FILE, "w"); local function say(t) out:write(t.."\n") out:flush() end
local function check(n, ok) say((ok and "PASS " or "FAIL ")..n) end
local RUNNER = MOD_FILE:gsub("[^\\/]+$", "cursed_vanilla_plus_menu_fixes_loader_post.lua")
local names = {}; local function key(t) names[t] = names[t] or {}; return names[t] end
CLUA = { PushXHash = key, PushXHashAsset = key }
local lines = {}; CursedVanillaPlusMenuLog = { add_line = function(t) lines[#lines+1] = t end }
local pending
local function element() return { visible = true, SetVisible = function(s, v) s.visible = v end } end
LUI = {
  UIElement = { new = function() return { Wait = function() local w = {}; pending = w; return w end } end },
  GetRoot = function() return { addElement = function() end } end,
  UIImage = { new = function()
    local i = element()
    function i:SetRGB(c) self.color = c end
    function i:SetAnchorsAndPosition(...) self.place = { ... } end
    function i:addElementBefore(sibling) self.before = sibling; sibling.parent.children[#sibling.parent.children + 1] = self end
    return i
  end },
}
local function tick() if pending then local w = pending; pending = nil; w.onComplete() end end
local TILE, CREW, PICTURE, SHOW = key("0x830b559187400e41"), key("0x3281713f79b37c0c"), key("0x2ab612888528489a"), key("0x5bd0e218f082370c")
-- the game: the crew image shows for crew operators only
local function build(ref)
  if ref ~= TILE then return { other = true }, "second" end
  local t = { children = {} }
  t[CREW] = element(); t[CREW].visible = false
  t[PICTURE] = element(); t[PICTURE].parent = t
  t[SHOW] = function(self, details) if self[CREW] then self[CREW]:SetVisible(details.crew == true) end end
  return t
end
-- the game gives a tile an operator: loot id first, then the crew image
local function show(t, loot_id, crew, name) t._operatorLootID = loot_id; t._operatorInfo = { lootID = loot_id, lootIndex = 1, name = { text = name or "BO7 OPERATOR" } }; t[SHOW](t, { crew = crew }) end
-- a BO6 operator: no loot id, no lootIndex
local function show_bo6(t, name, crew) t._operatorLootID = nil; t._operatorInfo = { name = { text = name } }; t[SHOW](t, { crew = crew }) end
Engine = { Localize = function(n) return n.text end }
local function plain(t) return t.cvp_plain_background ~= nil and t.cvp_plain_background.visible end

dofile(RUNNER); dofile(MOD_FILE); tick()
MenuBuilder = { BuildRegisteredType = build }
tick(); tick(); check("hooked", MenuBuilder.BuildRegisteredType ~= build and pending == nil)
local a, b = MenuBuilder.BuildRegisteredType(key("other"), {}); check("other widgets untouched", a.other and b == "second")
local t = MenuBuilder.BuildRegisteredType(TILE, { controllerIndex = 0 })
show(t, 92067, true); check("crew operator: the game's crew image", t[CREW].visible and not plain(t))
show(t, 124934, false); check("normal operator: nothing", not t[CREW].visible and not plain(t))
show(t, 149896, false); check("THE WARDEN: crew image", t[CREW].visible and not plain(t))
show(t, 98182, false); check("T.E.D.D.: crew image", t[CREW].visible and not plain(t))
check("no plain background made", t.cvp_plain_background == nil)

show(t, 124934, false); check("reused for a normal one: crew image hidden again", not t[CREW].visible)

local t2 = MenuBuilder.BuildRegisteredType(TILE, {}); t2[CREW] = nil
local ok = pcall(show, t2, 149896, false); check("no crew image part: no crash", ok)
show(t, 92067, true); check("crew tile after ours: crew image back, ours hidden", t[CREW].visible and not plain(t))
local count = #lines; for i = 1, 20 do show(t, 98182, false); show(t, 149896, false) end; check("no log spam", #lines == count)
-- BO6 operators, by name (2026-12-17)
show_bo6(t, "\31Klaus", false); check("BO6 KLAUS (with the game's hidden byte): crew image", t[CREW].visible)
show_bo6(t, "ADLER", false); check("BO6 ADLER: nothing", not t[CREW].visible)
show_bo6(t, "\31Brutus ", false); check("BO6 BRUTUS (any case, space at the end): crew image", t[CREW].visible)
show(t, 124934, false, "KLAUS"); check("a BO7 operator named KLAUS: nothing", not t[CREW].visible)
Engine.Localize = function() error("no") end; show_bo6(t, "KLAUS", false); check("no names: nothing, no crash", not t[CREW].visible)
CursedVanillaPlusMenuFixesLoader.stop(); check("stopped: the game's own function", MenuBuilder.BuildRegisteredType == build)
for _, l in ipairs(lines) do say("   log: "..l) end
out:close()
