local out = io.open(OUT_FILE, "w"); local function say(t) out:write(t.."\n") out:flush() end
local function check(n, ok) say((ok and "PASS " or "FAIL ")..n) end
local hashes = {}
function xhash(t) t = t:lower(); hashes[t] = hashes[t] or setmetatable({}, {__tostring=function() return "xhash: "..t end}); return hashes[t] end
function xhashdvar(t) return t end
local switch = "1"
Dvar = { GetDvarString = function(n) return n == "cvp_bright_weapon_slot_numerals" and switch or "" end }
CursedVanillaPlusMenuLog = { add_line = function(t) say("   log: "..t) end }
local timers = {}
LUI = { UIElement = { new = function() return { Wait = function() local t = {}; timers[#timers+1] = t; return t end } end }, GetRoot = function() return { addElement = function() end } end }
local function part(visible, alpha)
  local p = { visible = visible, alpha = alpha or 1, sets = 0 }
  function p.IsVisible(self) return self.visible end
  function p.SetVisible(self, v) self.visible = v; self.sets = self.sets + 1 end
  function p.GetAlpha(self) return self.alpha end
  return p
end
local widget, n1, p1, n2, p2, p3
local function new_widget()
  n1, p1, n2, p2, p3 = part(true), part(false, 0.4), part(true), part(false, 1), part(true, 0.6)
  widget = { [xhash("0x2404156586a83911")] = n1, [xhash("0x103cc972c3535ea9")] = p1,
    [xhash("0xf771aff3d07c0099")] = n2, [xhash("0x6e181d2f481b0b91")] = p2, [xhash("0xcc78ab6175bb65bb")] = p3 }
end
MenuBuilder = { BuildRegisteredType = function(name) return widget, "second", 3 end }
local function tick(n) for _ = 1, n or 1 do local now = timers; timers = {}; for _, t in ipairs(now) do t.onComplete() end end end
dofile(MOD_FILE); tick(3)
new_widget()
local a, b, c = MenuBuilder.BuildRegisteredType(xhash("0x9CAF71225181FA24"), {}); check("builder answers kept", a == widget and b == "second" and c == 3)
tick(2); check("pieces I and II shown", p1.visible and p2.visible)
local s1, s2 = p1.sets, p2.sets; tick(20); check("then left alone", p1.sets == s1 and p2.sets == s2)
p1.visible = false; tick(1); check("game hides piece I again: shown again", p1.visible)
n2.visible = false; tick(1); check("no weapon in slot II: its piece hides", not p2.visible)
n2.visible = true; tick(1); check("weapon back in slot II: piece shows", p2.visible)
check("box III piece not touched", p3.sets == 0)
switch = "0"; tick(2); check("switched off: our pieces hidden again", not p1.visible and not p2.visible)
new_widget(); MenuBuilder.BuildRegisteredType(xhash("0x9CAF71225181FA24")); tick(20); check("switched off: new widget not touched", p1.sets == 0 and p2.sets == 0)
switch = "1"; tick(2); check("switched on again: shown", p1.visible and p2.visible)
widget = { [xhash("0x2404156586a83911")] = part(true) }; MenuBuilder.BuildRegisteredType(xhash("0x9CAF71225181FA24")); tick(5); check("widget without pieces survived", #timers == 1)
MenuBuilder.BuildRegisteredType(xhash("0x1111111111111111")); tick(2); check("other widgets ignored", #CursedVanillaPlusWeaponSlotNumerals.widgets == 3)
out:close()
