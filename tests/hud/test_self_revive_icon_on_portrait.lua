local theme_fits = true; CursedVanillaPlusHudChangesAllowed = { allows_our_hud = function() return theme_fits end }
local out = io.open(OUT_FILE, "w"); local function say(t) out:write(t.."\n") out:flush() end
local function check(n, ok) say((ok and "PASS " or "FAIL ")..n) end
local hashes = {}
function xhash(t) t = t:lower(); hashes[t] = hashes[t] or setmetatable({}, {__tostring=function() return "xhash: "..t end}); return hashes[t] end
function xhashdvar(t) return t end
local switch = "1"
Dvar = { GetDvarString = function(n) return n == "cvp_self_revive_icon_on_portrait" and switch or "" end }
CursedVanillaPlusMenuLog = { add_line = function(t) say("   log: "..t) end }
local timers = {}
LUI = { UIElement = { new = function() return { Wait = function() local t = {}; timers[#timers+1] = t; return t end } end }, GetRoot = function() return { addElement = function() end } end }
-- screen: card at 143,41 scaled 1.58; what getCurrentGlobalRect answers is one tick old
local SCALE, X, Y = 1.58, 143, 41
local function widget(l, r, t, b, own_scale)
  local w = { l=l, r=r, t=t, b=b, s = own_scale or 1, sets = 0 }
  return w
end
local function place_on_screen(w, cx, cy, hw, hh) w.rect = { X+(cx-hw)*SCALE, Y+(cy-hh)*SCALE, X+(cx+hw)*SCALE, Y+(cy+hh)*SCALE } end
local function rect_of(self) if self.rect and not self.hidden then return unpack(self.rect) end end
local function new_picture() local w = widget(-34, 30, 2, 66); w.getCurrentGlobalRect = rect_of
  function w.draw(self) place_on_screen(self, (self.l+self.r)/2, (self.t+self.b)/2, (self.r-self.l)/2, (self.b-self.t)/2) end; return w end
-- the icon is 30 x 60; its cross is a 30 x 30 picture, 15 above the middle
local function new_icon(own_scale) local w = widget(300, 330, 2, 62); w.scale = 1
  w.cross = { s = own_scale or 1, getCurrentGlobalRect = rect_of }
  function w.SetAnchorsAndPosition(self, a1, a2, a3, a4, nl, nr, nt, nb) assert(a1==0 and a2==1 and a3==0 and a4==1 and math.abs(nr-nl-30)<0.01 and math.abs(nb-nt-60)<0.01); self.l, self.r, self.t, self.b = nl, nr, nt, nb; self.sets = self.sets + 1 end
  function w.GetScale(self) return self.scale - 1, self.scale - 1 end
  function w.GetAnchorsAndPosition(self) return { leftAnchor = 0, rightAnchor = 1, topAnchor = 0, bottomAnchor = 1, left = self.l, right = self.r, top = self.t, bottom = self.b } end
  function w.SetScale(self, s, ms) assert(ms == 0); self.scale = 1 + s end
  function w.draw(self) place_on_screen(self.cross, (self.l+self.r)/2, (self.t+self.b)/2 - 15*self.scale, 15*self.scale*self.cross.s, 15*self.scale*self.cross.s) end
  w[xhash("0xdd40200319d54e84")] = w.cross; return w end
local picture, icon, card, parent
local function new_card(own_scale)
  picture = new_picture(); icon = new_icon(own_scale)
  card = { getParent = function() return parent end, [xhash("0xd33144ce9e24a5bb")] = icon,
    [xhash("0x0cd5c9989138a349")] = { [xhash("0x489f6653667638e3")] = { [xhash("0xb5a5cf4077b52cb2")] = picture } } }
end
MenuBuilder = { BuildRegisteredType = function(name) return card, "second", 3 end }
local function tick(n) for _ = 1, n or 1 do local now = timers; timers = {}; for _, t in ipairs(now) do t.onComplete() end; if icon then icon:draw(); picture:draw() end end end
local function fits() local p, i = picture.rect, icon.cross.rect; local w = (p[3]-p[1])*0.36; return math.abs(i[3]-(p[3]+w*0.15)) < 2 and math.abs(i[4]-(p[4]+w*0.15)) < 2 and math.abs((i[3]-i[1])-w) < 2 end
dofile(MOD_FILE); tick(5)
new_card(); parent = {}
local a, b, c = MenuBuilder.BuildRegisteredType(xhash("0xD30BF3E68FB029BB"), {}); check("builder answers kept", a == card and b == "second" and c == 3)
tick(20); check("on the corner", fits()); local sets = icon.sets; tick(50); check("then left alone", icon.sets == sets)
icon.l, icon.r, icon.t, icon.b = 300, 330, 2, 62; tick(1); tick(2); check("put back within 2 checks", fits())
tick(10); X, Y = 400, 200; tick(10); check("follows a moved card", fits())
SCALE = 0.8; tick(20); check("follows a smaller card", fits())
icon.cross.hidden = true; tick(5); icon.cross.hidden = false; tick(5); check("hidden icon survived", fits())
icon.cross.s = 1.3; local n = icon.sets; tick(30); check("game pulses the cross: no fight", icon.sets == n); icon.cross.s = 1
switch = "0"; tick(25); new_card(); MenuBuilder.BuildRegisteredType(xhash("0xD30BF3E68FB029BB")); tick(30); check("switched off: not touched", icon.sets == 0)
switch = "1"; new_card(); parent = nil; MenuBuilder.BuildRegisteredType(xhash("0xD30BF3E68FB029BB")); tick(40); check("closed card: not touched", icon.sets == 0); parent = {}; tick(20); check("new card fits", fits())
card = { getParent = function() return parent end }; MenuBuilder.BuildRegisteredType(xhash("0xD30BF3E68FB029BB")); tick(10); check("card without icon survived", #timers == 1)
local mate_icon, mate_picture = new_icon(0.8), new_picture(); mate_icon:draw(); mate_picture:draw()
card = { getParent = function() return parent end, [xhash("0xd33144ce9e24a5bb")] = mate_icon, [xhash("0x489f6653667638e3")] = { [xhash("0xb5a5cf4077b52cb2")] = mate_picture } }
MenuBuilder.BuildRegisteredType(xhash("0xE54B4026FF46FE99")); tick(90); check("teammate card measured, not moved", mate_icon.sets == 0 and #CursedVanillaPlusSelfReviveIcon.teammates == 0)
theme_fits = false; new_card(); MenuBuilder.BuildRegisteredType(xhash("0xD30BF3E68FB029BB")); tick(60); check("THEME other theme: icon not touched", icon.sets == 0)
theme_fits = true; tick(60); check("THEME switched to Aetherium: icon on the portrait", fits())

local function at_home() return icon.l == 300 and icon.r == 330 and icon.t == 2 and icon.b == 62 and icon.scale == 1 end
theme_fits = false; tick(5); check("BACK icon at the game's place and size, within 250 ms", at_home()); local k = icon.sets; tick(60); check("BACK then left alone", icon.sets == k)
theme_fits = true; tick(40); check("BACK Aetherium again: on the portrait", fits())
theme_fits = false; tick(5); check("BACK a second time", at_home())
for _ = 1, 5 do theme_fits = not theme_fits; tick(7) end; theme_fits = false; tick(6); check("BACK after quick flipping", at_home())
theme_fits = true; tick(40); new_card(); MenuBuilder.BuildRegisteredType(xhash("0xD30BF3E68FB029BB")); tick(40); theme_fits = false; tick(6); check("BACK with a new card", at_home())
