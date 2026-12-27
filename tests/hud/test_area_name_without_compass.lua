local theme_fits = true; CursedVanillaPlusHudChangesAllowed = { allows_our_hud = function() return theme_fits end }
local out = io.open(OUT_FILE, "w"); local function say(t) out:write(t.."\n") out:flush() end
local function check(n, ok) say((ok and "PASS " or "FAIL ")..n) end
local hashes = {}
function xhash(t) t = t:lower(); hashes[t] = hashes[t] or setmetatable({}, {__tostring=function() return "xhash: "..t end}); return hashes[t] end
function xhashdvar(t) return t end
local switch = "1"
Dvar = { GetDvarString = function(n) return n == "cvp_show_only_area_name" and switch or "" end }
CursedVanillaPlusMenuLog = { add_line = function(t) say("   log: "..t) end }
local now, waits, root = 0, {}, { addElement = function() end, getCurrentGlobalRect = function() return 0, 0, 2026, 1080 end }
LUI = { UIElement = { new = function() return { Wait = function(self, ms) local t = { at = now + ms }; waits[#waits+1] = t; return t end } end }, GetRoot = function() return root end }
local draw = function() end
local function tick(n) for _ = 1, n or 1 do now = now + 50; local all = waits; waits = {}; for _, t in ipairs(all) do if t.at <= now then t.onComplete() else waits[#waits+1] = t end end; draw() end end
-- reading an unknown field of a game object throws
local strict = { __index = function(_, k) error("no field "..tostring(k)) end }
local function part(name, alpha) local p = { alpha = alpha, sets = 0, [xhash("0x08b72e07b55c3ac0")] = xhash(name) }
  function p.SetAlpha(self, a, ms) assert(ms == 0); self.alpha = a; self.sets = self.sets + 1 end
  function p.GetAlpha(self) return self.alpha end
  function p.getNextSibling(self) return self.next end; p.next = false; return p end
local function fill(w, parts) for i, p in ipairs(parts) do p.next = parts[i+1]; w[xhash(p.n)] = p end
  function w.getFirstChild() return parts[1] end; w.parts = parts end
local function named(n, a) local p = part(n, a); p.n = n; return p end
local parent, wrap_objects
local with_theme, SHAKE = true, 0
-- a theme picture: 912 x 128, its middle 36 below the compass top (22), like the game's
local function theme_pictures() if not with_theme then return {} end; local list = {}
  for _, n in ipairs({ "0xCA703C78CC727608", "0x0865D1A8DDA4CC63" }) do local p = named(n, 1); p.half, p.top, p.bottom, p.HUD, p.log = 456, -48, 80, 1.25, {}
    function p.SetAnchorsAndPosition(self, a1, a2, a3, a4, l, r, t, b) assert(a1==0.5 and a2==0.5 and a3==0.5 and a4==0.5 and l==-r); self.half, self.top, self.bottom = r, t, b end
    function p.SetAlpha(self, a, ms) if not (a == self.alpha and ms == 0) then self.log[#self.log+1] = { now, a, ms } end; self.alpha = a; self.sets = self.sets + 1 end
    function p.draw(self) local y = 42 + SHAKE; self.rect = { 1010-self.half*self.HUD, y+self.top*self.HUD, 1010+self.half*self.HUD, y+self.bottom*self.HUD } end
    function p.getCurrentGlobalRect(self) if self.rect and not self.unseen then return unpack(self.rect) end end
    list[#list+1] = p end; return list end
local function new_compass()
  local degree = named("0xDD1A75B992B1FD93", 1)
  local area = named("0x02BB694A8A1C1C5E", 0.9); area.text = "Cul-de-sac"
  area.HUD = 1.25; area.shake = 0
  function area.getText(self) return self.text end
  function area.SetAlpha(self, a, ms) self.log = self.log or {}; if not (a == self.alpha and ms == 0) then self.log[#self.log+1] = { now, a, ms } end; self.alpha = a end
  function area.SetAnchorsAndPosition(self, a1, a2, a3, a4, l, r, t, b) assert(a1==0.5 and a2==0.5 and a3==1 and a4==0 and r-l==196 and math.abs(b-t-26)<0.01); self.top = t end
  function area.draw(self) local y = 60 + (self.top or 10)*self.HUD + self.shake; self.rect = { 900, y, 1100, y + 26*self.HUD } end
  function area.getCurrentGlobalRect(self) if self.rect then return unpack(self.rect) end end
  fill(degree, { named("0xA4A1027212BB6FBC", 0.3), named("0x44577C32585CA330", 1), area, named("0x0996E7B69336EEDA", 1) })
  local c = { getParent = function() return parent end }
  fill(c, { named("0x517BF19C1777AD90", 1), named("0xA8BB5A04F88C9E5C", 0.7), degree, named("0x48EADE0F687544F8", 1), unpack(theme_pictures()) })
  return c, degree, area end
local current
MenuBuilder = { BuildRegisteredType = function() return current end }
dofile(MOD_FILE); local c, d, a = new_compass(); draw = function() if parent then a:draw(); for i = 5, 6 do if c.parts[i] then c.parts[i]:draw() end end end end
current = c; MenuBuilder.BuildRegisteredType(xhash("0x56CD14A086232B2F")); tick(5); parent = {}
local function middle() return (a.rect[2] + a.rect[4]) / 2 end
local function near(x, y, by) return math.abs(x - y) <= by end
tick(1); check("nearly invisible while it is placed", a.alpha == 0.01)
tick(20); check("middle of the name at 33", near(middle(), 33, 1.5)); check("shown once in place", a.alpha == 0.9); local p1, p2 = c.parts[5], c.parts[6]
local function line(p) return (p.rect[2]+p.rect[4])/2 - (p.rect[4]-p.rect[2])*0.03 end
check("both theme pictures show with the name", p1.alpha == 1 and p2.alpha == 1 and p1.log[#p1.log][3] == 200)
check("size 0.75", near(p1.rect[3]-p1.rect[1], 912*0.75*1.25, 1)); check("their line runs through the name", near(line(p1), 34, 1.5) and near(line(p2), 34, 1.5))
check("compass hidden", c.parts[1].alpha == 0 and d.parts[1].alpha == 0)
local shown = a.log[#a.log][1]; tick(90); check("still visible after 4.5 s", a.alpha == 0.9)
tick(25); check("theme pictures fade with it", p1.alpha == 0 and p1.log[#p1.log][3] == 600 and p1.log[#p1.log][1] == a.log[#a.log][1]); check("faded out softly after 5 s", a.alpha == 0 and near(a.log[#a.log][1] - shown, 5200, 60) and a.log[#a.log][3] == 600)
tick(20); a.alpha = 0.9; tick(1); check("game shows it again: hidden", a.alpha == 0)
a.text = ""; tick(5); a.text = "Cul-de-sac"; tick(5); check("same area again: stays hidden", a.alpha == 0)
a.text = "Backyard"; tick(1); check("new area: shown", a.alpha == 0.9); tick(60)
a.text = "Garage"; tick(1); shown = now; tick(50); check("changed during the 5 s: not faded early", a.alpha == 0.9)
tick(60); check("the 5 s started again", a.alpha == 0 and near(a.log[#a.log][1] - shown, 5200, 60))
a.text = "Attic"; tick(1); check("changed during the fade: shown", a.alpha == 0.9 and p1.alpha == 1 and p2.alpha == 1); tick(20); check("not hidden by the older fade", a.alpha == 0.9)
a.shake = 8; SHAKE = 8; tick(3); a.shake = 0; SHAKE = 0; tick(3); check("HUD shake: place kept", near(middle(), 33, 1.5))
a.top = 2; tick(1); check("game moves it back: moved up again", near(middle(), 33, 1.5))
with_theme = false; local c2, d2, a2 = new_compass(); a2.HUD = 0.7; a2.getCurrentGlobalRect = a.getCurrentGlobalRect; local old = a; draw = function() old:draw(); a2:draw() end; current = c2; MenuBuilder.BuildRegisteredType(xhash("0x56CD14A086232B2F")); tick(30); a = a2; check("smaller HUD scale fits too", near(middle(), 33, 1.5))
switch = "0"; CursedVanillaPlusAreaName.ms_until_switch_check = 0; local c3, d3, a3 = new_compass(); CursedVanillaPlusAreaName.compasses = {}; current = c3; MenuBuilder.BuildRegisteredType(xhash("0x56CD14A086232B2F")); tick(60); check("switched off: not touched", a3.log == nil and a3.top == nil and c3.parts[1].sets == 0)
switch = "1"; CursedVanillaPlusAreaName.ms_until_switch_check = 0; CursedVanillaPlusAreaName.compasses = {}; with_theme = true
c, d, a = new_compass(); c.parts[5].unseen = true; draw = function() a:draw(); c.parts[5]:draw(); c.parts[6]:draw() end; current = c; MenuBuilder.BuildRegisteredType(xhash("0x56CD14A086232B2F")); tick(40)
check("a picture without a place does not stop the name", a.alpha == 0.9 and c.parts[6].alpha == 1 and c.parts[5].alpha == 0.01)
c.parts[5].unseen = false; tick(20); check("it joins when it gets one", c.parts[5].alpha == 1)

theme_fits = false; switch = "1"; CursedVanillaPlusAreaName.ms_until_switch_check = 0; CursedVanillaPlusAreaName.compasses = {}; with_theme = true
c, d, a = new_compass(); draw = function() a:draw(); c.parts[5]:draw(); c.parts[6]:draw() end; current = c; MenuBuilder.BuildRegisteredType(xhash("0x56CD14A086232B2F")); tick(60)
local touched = 0; for _, p in ipairs(c.parts) do touched = touched + p.sets end; for _, p in ipairs(d.parts) do touched = touched + (p.sets or 0) end
check("THEME other theme: compass not touched", touched == 0 and a.top == nil)
theme_fits = true; tick(60); check("THEME switched to Aetherium: name and lightning show", a.alpha == 0.9 and c.parts[5].alpha == 1 and c.parts[1].alpha == 0)

local function as_the_game_had_it() local x, y = c.parts[5], c.parts[6]; return c.parts[1].alpha == 1 and c.parts[2].alpha == 0.7 and c.parts[3].alpha == 1 and c.parts[4].alpha == 1 and d.parts[1].alpha == 0.3 and d.parts[2].alpha == 1 and d.parts[4].alpha == 1
  and a.alpha == 0.9 and a.top == 2 and x.alpha == 1 and x.half == 456 and x.top == -48 and x.bottom == 80 and y.half == 456 and y.top == -48 end
local function in_our_place() return near(middle(), 33, 1.5) and near(line(c.parts[6]), 34, 1.5) and c.parts[1].alpha == 0 and c.parts[2].alpha == 0 and d.parts[2].alpha == 0 end
theme_fits = false; tick(5); check("BACK all parts as the game had them, within 250 ms", as_the_game_had_it())
local before = c.parts[1].sets; tick(200); check("BACK then left alone", c.parts[1].sets == before and as_the_game_had_it())
theme_fits = true; tick(40); check("BACK Aetherium again: our look, name shows", in_our_place() and a.alpha == 0.9)
tick(106); check("BACK the fade started", a.log[#a.log][3] == 600); theme_fits = false; tick(5); check("BACK switched away during the fade", as_the_game_had_it()); tick(40); check("BACK the old fade does not come back", as_the_game_had_it())
theme_fits = true; tick(200); check("BACK name faded out", a.alpha == 0); c.parts[2].alpha = 0.4; tick(1); c.parts[2].alpha = 0.7; tick(1); theme_fits = false; tick(5); check("BACK also after the game's own fades and our fade-out", as_the_game_had_it())
for _ = 1, 5 do theme_fits = not theme_fits; tick(7) end; theme_fits = false; tick(6); check("BACK after quick flipping", as_the_game_had_it())
theme_fits = true; tick(60); switch = "0"; tick(6); check("BACK when our script switches off", as_the_game_had_it()); switch = "1"; tick(60); check("BACK and on again", in_our_place()); theme_fits = false; tick(6)
CursedVanillaPlusHudChangesAllowed = nil; CursedVanillaPlusAreaName.compasses = {}; c, d, a = new_compass(); current = c; MenuBuilder.BuildRegisteredType(xhash("0x56CD14A086232B2F")); tick(60); check("THEME file missing: normal compass", c.parts[1].sets == 0)
out:close()
