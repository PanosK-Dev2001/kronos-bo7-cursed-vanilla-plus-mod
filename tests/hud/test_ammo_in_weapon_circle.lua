subscribers = {}
-- Offline test for cursed_vanilla_plus_ammo_in_weapon_circle_post.lua
local out = io.open(OUT_FILE, "w"); local function say(t) out:write(t.."\n") out:flush() end
local function check(n, ok) say((ok and "PASS " or "FAIL ")..n) end
function xhash(name) return "H:" .. tostring(name):lower() end
local timers = {}
local function element()
  local e = { visible = true, alpha = 1 }
  function e:IsVisible() return self.visible end
  function e:SetVisible(v) self.visible = v end
  function e:GetAlpha() return self.alpha end
  function e:SetAlpha(alpha, fade_ms) self.alpha, self.fade_ms = alpha, fade_ms end
  function e:SetAnchorsAndPosition(...) self.place = { ... } end
  function e:getText() return self.text end
  function e:setText(text) self.text = text; return "set" end
  function e:addElement() end
  function e:SubscribeToModel(model, callback) subscribers[#subscribers + 1] = callback end
  function e:Wait(ms) local t = {}; timers[#timers + 1] = t; return t end
  return e
end
-- In the game a part of the screen is no plain table: rawget and rawset fail on it.
local function as_in_the_game(plain)
  local part = newproxy(true)
  local meta = getmetatable(part)
  meta.__index, meta.__newindex = plain, plain
  return part
end
LUI = { UIElement = { new = element }, GetRoot = function() return element() end }
local lines = {}
CursedVanillaPlusMenuLog = { add_line = function(t) lines[#lines + 1] = t end }
local aetherium = true
local corner, our_match = nil, true
CursedVanillaPlusHudChangesAllowed = { allows_our_hud = function() return aetherium and our_match end, is_our_theme = function() return aetherium end }
local function tier_place() return corner.panel[xhash("0xe0b3b9f107fab685")].place end
local weapon = "sat_pi_orion_mp+sat_ammo_5x28"
DataSources = { alwaysLoaded = { player = { currentWeapon = { name = { GetValue = function() return weapon end, GetModel = function() return "weapon name model" end } } } } }
Engine = { GetFirstActiveController = function() return 0 end }
local function build_corner()
  local w = element()
  local panel, counter = element(), element()
  local clip, left_clip, reserve = as_in_the_game(element()), as_in_the_game(element()), as_in_the_game(element())
  clip.text, reserve.text = "30", "120"
  left_clip.visible = false
  counter[xhash("0xe42aadd653fd89a8")] = clip
  counter[xhash("0xe42a9bd653fd6b12")] = left_clip
  counter[xhash("0x22f67d3205d411a4")] = reserve
  local inner = element(); inner[xhash("0xbcc54b148b646f21")] = counter; panel[xhash("0xcc883c4f7bf18671")] = inner
  w[xhash("0xaba06547da296214")] = element()
  w[xhash("0x979c695fd683d45c")] = panel
  panel[xhash("0x18b65747a92461e5")] = element()   -- ItemHeldInfo, not the scorestreak: must stay untouched
  panel[xhash("0x4126cc0e7b8196fd")] = element()
  panel[xhash("0xe0b3b9f107fab685")] = element()
  w[xhash("0x1636f88bf5d83896")] = element()
  w[xhash("0x69cee846c0c6d4aa")] = element()
  w.panel, w.clip, w.left_clip, w.reserve, w.counter = panel, clip, left_clip, reserve, counter
  return w
end
MenuBuilder = { BuildRegisteredType = function(name) if name == xhash("0x05671cb57eb82497") then return build_corner() end return element() end }
local function same(place, ...) if place == nil then return false end for i, v in ipairs({ ... }) do if place[i] ~= v then return false end end return true end
dofile(MOD_FILE)
local function tick() local t = timers[#timers]; if t and t.onComplete then t.onComplete() end end
local streaks = MenuBuilder.BuildRegisteredType(xhash("0xf668b9e5a785ca3b"), {})
corner = MenuBuilder.BuildRegisteredType(xhash("0x05671cb57eb82497"), {})
tick()
local main, faint = corner[xhash("0x1636f88bf5d83896")], corner[xhash("0x69cee846c0c6d4aa")]
check("gun: pictures hidden", main.visible == false and faint.visible == false)
-- "30": numbers from 204.5-56=148.5 to 204.5, middle 176.5 -> panel left 222-176.5 = 45.5 -> 46; top 107-50 = 57
local p = corner.panel.place
check("gun: ammo panel moved so the numbers are in the circle", p and p[5] == 46 and p[6] == 46 + 282 and p[7] == 57 and p[8] == 57 + 80)
check("gun: scorestreak box moved 34 right, 20 down in its holder", same(streaks.place, 0, 0, 0, 0, 34, 34, 20, 20))
check("the carried item icon is left alone", corner.panel[xhash("0x18b65747a92461e5")].place == nil)
streaks.place = { 0, 0, 0, 0, 0, 0, 0, 0 }; tick()
check("the game sets the box back after building: moved again", same(streaks.place, 0, 0, 0, 0, 34, 34, 20, 20))
-- panel right edge 46+282 = 328, middle 57+40 = 97
local mod = corner.panel[xhash("0x4126cc0e7b8196fd")].place
check("gun: ammo mod on the circle's edge", mod and mod[1] == 1 and mod[2] == 0 and mod[5] == -149 and mod[6] == -117 and mod[7] == 66 and mod[8] == 98)
local tier = corner.panel[xhash("0xe0b3b9f107fab685")].place
check("gun: Pack-a-Punch tier on the circle's edge", tier and tier[5] == -69 and tier[6] == -49 and tier[7] == 72 and tier[8] == 92)
local fm = corner[xhash("0xaba06547da296214")].place
check("gun: fire mode icons under the circle", fm and fm[5] == 183 and fm[6] == 283 and fm[7] == 198 and fm[8] == 225)
corner.clip.text = "9"; tick()
check("fewer digits: moved again", corner.panel.place[5] ~= 46)
check("ammo mod stays put while the numbers move", corner.panel[xhash("0x4126cc0e7b8196fd")].place[5] + corner.panel.place[5] + 282 == 179)
check("scorestreak box stays put while the numbers move", same(streaks.place, 0, 0, 0, 0, 34, 34, 20, 20))
corner.left_clip.visible, corner.left_clip.text, corner.clip.text = true, "24", "24"; tick()
-- akimbo: from 131-56=75 to 204.5, middle 139.75 -> 82.25 -> 82
check("akimbo: both clip numbers centred", corner.panel.place[5] == 82)
corner.clip.text = nil; corner.left_clip.visible = false; tick()
check("number without text: counted as 2 digits", corner.panel.place[5] == 46)
corner.clip.text = "24"
weapon = "sat_me_ballisticknife_mp+sat_zm_me_ballisticknife"; tick()
check("Ballistic Knife: like a gun", main.visible == false and corner.panel.place[5] == 46)
weapon = "sat_me_knife_mp+sat_zm_me_knife"; tick()
check("melee: game's look back", main.visible and faint.visible and corner.panel.place[5] == -125 and corner.panel.place[7] == 40 and corner[xhash("0xaba06547da296214")].place[5] == 0 and corner[xhash("0xaba06547da296214")].place[7] == 136.5)
check("melee: scorestreak box stays at the lightning", same(streaks.place, 0, 0, 0, 0, 34, 34, 20, 20))
local mod2, tier2 = corner.panel[xhash("0x4126cc0e7b8196fd")].place, corner.panel[xhash("0xe0b3b9f107fab685")].place
check("melee: ammo mod back, tier opposite it", mod2[5] == 25 and mod2[8] == 132 and tier2[5] == 99 and tier2[6] == 119 and tier2[7] == 105 and tier2[8] == 125)
weapon = "t10_me_bat_mp"; tick()
check("BO6 melee too", main.visible)
check("follows weapon switches", #subscribers == 1)
weapon = "sat_pi_orion_mp"; corner.clip.visible = false; subscribers[1]()
check("switch from melee: moved at once, hidden clip counted as 2 digits", main.visible == false and corner.panel.place[5] == 46)
corner.clip.visible = true
weapon = "t10_me_bat_mp"; tick()
weapon = "t10_ar_one_mp"; tick()
check("BO6 gun: changed", main.visible == false)
aetherium = false; tick()
check("other theme: game's look", main.visible and corner.panel.place[5] == -125 and tier_place()[5] == 91 and tier_place()[8] == 120)
aetherium, our_match = true, false; tick()
check("standard, option off: only the tier is moved", main.visible and corner.panel.place[5] == -125 and tier_place()[5] == 99 and corner.panel[xhash("0x4126cc0e7b8196fd")].place[5] == 25)
check("standard, option off: scorestreak box in the game's place", same(streaks.place, 0, 0, 0, 0, 0, 0, 0, 0))
streaks.place = nil; tick(); check("option off: not touched any more", streaks.place == nil)
our_match = true; tick(); check("option on: tier on the circle's edge", tier_place()[5] == -69)
weapon = "t10_me_bat_mp"; tick()
aetherium = true; weapon = nil; tick()
check("no weapon read: game's look", main.visible)
weapon = "sat_ar_x_mp"; tick()

-- Weapon switch: the ammo numbers (corner.counter) disappear and come back in their new place.
-- One tick is 100 ms; hidden for 0.5 s is 5 ticks, the last one starts the fade.
local TICKS_HIDDEN = 5
local TICKS_HIDDEN_AT_SELECT_FIRE = 3      -- 0.25 s: between 0.2 and 0.3, by where in a check the button falls
local function ticks(count) for _ = 1, count do tick() end end
local function switch_to(name) weapon = name; subscribers[1]() end
local numbers = corner.counter
local OWN_ALPHA = 0.8          -- not 1, to see that the game's own value comes back
ticks(10); numbers.alpha = OWN_ALPHA
local function settle() ticks(10); numbers.fade_ms = nil end

corner.clip.text = "30"; tick()
switch_to("sat_sh_y_mp")
check("switch: numbers hidden at once", numbers.alpha == 0 and numbers.fade_ms == 0)
check("switch: ammo mod icon and tier stay", corner.panel.alpha == 1 and corner.panel[xhash("0x4126cc0e7b8196fd")].alpha == 1 and corner.panel[xhash("0xe0b3b9f107fab685")].alpha == 1)
corner.clip.text = "8"; tick()   -- the reserve, 3 x 12 wide, is wider than one digit: 222 - 186.5 = 35.5 -> 36
check("switch: placed for the new digits while hidden", numbers.alpha == 0 and corner.panel.place[5] == 36)
ticks(TICKS_HIDDEN - 2)
check("switch: still hidden just before the time is over", numbers.alpha == 0)
local place_before = corner.panel.place[5]; tick()
check("switch: own alpha back after the time, with a soft fade", numbers.alpha == OWN_ALPHA and numbers.fade_ms == 150)
check("switch: the numbers do not move when they come back", corner.panel.place[5] == place_before)
settle()
check("after a switch: left alone", numbers.alpha == OWN_ALPHA and numbers.fade_ms == nil)

corner.clip.text = "7"; tick(); corner.clip.text = "30"; subscribers[1](); corner.reserve.text = "9"; tick()
check("firing, reloading, picking up ammo: not hidden", numbers.alpha == OWN_ALPHA and numbers.fade_ms == nil)
switch_to("sat_sh_y_mp+some_attachment"); tick()
check("same gun with other attachments: not hidden", numbers.fade_ms == nil)

switch_to("sat_ar_x_mp"); ticks(TICKS_HIDDEN - 1); switch_to("sat_sh_y_mp"); ticks(TICKS_HIDDEN - 1)
check("second switch: the wait starts again", numbers.alpha == 0)
tick()
check("second switch: own alpha back", numbers.alpha == OWN_ALPHA)
numbers.alpha = 0.3; switch_to("sat_ar_x_mp"); ticks(TICKS_HIDDEN)
check("switch during the fade: own alpha back, not the half-faded one", numbers.alpha == OWN_ALPHA)
settle()
for _ = 1, 30 do switch_to("sat_sh_y_mp"); switch_to("sat_ar_x_mp"); tick() end
ticks(TICKS_HIDDEN)
check("30 quick switches: own alpha back", numbers.alpha == OWN_ALPHA)
settle()

switch_to("sat_sh_y_mp"); numbers.alpha = 1; tick()
check("the game shows them while hidden: hidden again", numbers.alpha == 0)
ticks(TICKS_HIDDEN)
check("... and the game's new alpha comes back", numbers.alpha == 1)
numbers.alpha = OWN_ALPHA; settle()

switch_to("sat_ar_x_mp"); tick(); switch_to("sat_me_knife_mp")
check("melee while hidden: numbers back at once, game's look", numbers.alpha == OWN_ALPHA and numbers.fade_ms == 0 and main.visible)
settle(); switch_to("t10_me_bat_mp"); tick()
check("melee to melee: not touched", numbers.alpha == OWN_ALPHA and numbers.fade_ms == nil)
switch_to("sat_ar_x_mp")
check("melee to gun: hidden", numbers.alpha == 0)
aetherium = false; tick()
check("theme left while hidden: numbers back", numbers.alpha == OWN_ALPHA)
settle(); switch_to("sat_sh_y_mp"); tick()
check("game's look, option off or other theme: not touched", numbers.fade_ms == nil)
aetherium = true; tick()
check("theme on again without a switch: not hidden", numbers.fade_ms == nil)

switch_to("sat_ar_x_mp"); weapon = nil; tick()
check("no weapon while hidden (down, respawn): numbers back", numbers.alpha == OWN_ALPHA)
weapon = "sat_ar_x_mp"; settle()

-- Firing: centred in the same moment the game writes the number, without waiting for a check
weapon = "sat_ar_x_mp"; settle()
corner.clip:setText("10"); corner.reserve:setText("120"); tick()
check("two digits: centred", corner.panel.place[5] == 46)
check("setText still gives back what the game's gives", corner.clip:setText("9") == "set" and corner.clip.text == "9")
check("10 to 9: centred at once, no check in between", corner.panel.place[5] == 36)
check("10 to 9: never hidden", numbers.alpha == OWN_ALPHA and numbers.fade_ms == nil)
check("10 to 9: ammo mod icon stays put", corner.panel[xhash("0x4126cc0e7b8196fd")].place[5] + corner.panel.place[5] + 282 == 179)
corner.panel.place = nil; corner.clip:setText("8")
check("9 to 8: nothing to move", corner.panel.place == nil)
corner.clip:setText("30"); check("reload: centred at once", corner.panel.place[5] == 46)
corner.clip:setText("9"); corner.reserve:setText("99")      -- one digit of 28 is wider than two of 12
check("reserve number changes: centred at once", corner.panel.place[5] == 32)
corner.reserve:setText("120"); corner.clip:setText("30"); tick()
weapon = "sat_me_knife_mp"; tick(); corner.clip:setText("7")
check("melee: a new number moves nothing", corner.panel.place[5] == -125)
corner.clip:setText("30"); weapon = "sat_ar_x_mp"; settle()

-- Akimbo, with any weapon: firing never moves the pair, select fire hides the numbers like a switch
corner.clip:setText("30"); corner.reserve:setText("120"); weapon = "sat_ar_x_mp"; settle()
for _, gun in ipairs({ "sat_pi_alcor_mp", "t10_sm_akimbo_test_mp", "sat_sh_akimbo_test_mp+some_attachment" }) do
  weapon = gun; tick(); corner.left_clip:setText("12"); corner.clip:setText("12"); corner.left_clip:SetVisible(true); settle()
  check(gun .. ": the pair is centred", corner.panel.place[5] == 82 and numbers.alpha == OWN_ALPHA)
  corner.clip:setText("9"); check(gun .. ": right gun under 10, nothing moves", corner.panel.place[5] == 82)
  corner.left_clip:setText("9"); check(gun .. ": left gun under 10, nothing moves", corner.panel.place[5] == 82)
  tick(); check(gun .. ": ... also not at the next check, and never hidden", corner.panel.place[5] == 82 and numbers.alpha == OWN_ALPHA and numbers.fade_ms == nil)
  corner.clip:setText("12"); corner.left_clip:setText("12"); tick()
  check(gun .. ": reload, nothing moves", corner.panel.place[5] == 82 and numbers.fade_ms == nil)
  corner.left_clip:SetVisible(false)
  check(gun .. ": select fire to one gun: hidden at once, new place", numbers.alpha == 0 and corner.panel.place[5] == 46)
  ticks(TICKS_HIDDEN_AT_SELECT_FIRE - 1); check(gun .. ": still hidden just before 0.25 s", numbers.alpha == 0)
  tick(); check(gun .. ": the number is back, same place", numbers.alpha == OWN_ALPHA and corner.panel.place[5] == 46); settle()
  corner.clip:setText("9"); check(gun .. ": one gun under 10: centred at once, not hidden", corner.panel.place[5] == 36 and numbers.alpha == OWN_ALPHA)
  corner.clip:setText("12"); corner.left_clip:setText("9"); numbers.fade_ms = nil
  corner.left_clip:SetVisible(true)
  check(gun .. ": back to two guns: hidden, the pair's own place", numbers.alpha == 0 and corner.panel.place[5] == 82)
  settle(); corner.left_clip:SetVisible(false); settle()
end
-- Akimbo with three digits: the place of two digits, from the first shot to the last
weapon = "sat_sm_bear_mp"; tick(); corner.left_clip:setText("101"); corner.clip:setText("101"); corner.left_clip:SetVisible(true); settle()
check("akimbo 101 and 101: the place of two digits", corner.panel.place[5] == 82)
for _, count in ipairs({ "100", "99", "10", "9", "0", "101" }) do
  corner.clip:setText(count); corner.left_clip:setText(count); tick()
  check("akimbo 101 down to " .. count .. ": nothing moves", corner.panel.place[5] == 82)
end
corner.left_clip:SetVisible(false); settle()
check("one gun with 101: its own place, as before", corner.panel.place[5] == 60)
corner.clip:setText("12"); settle()
-- The game shows the left number without its SetVisible: the check every 0.1 second sees it too
corner.left_clip.visible = true; tick()
check("select fire seen by the check only: hidden", numbers.alpha == 0)
settle(); corner.left_clip.visible = false; tick(); settle()
-- A weapon switch keeps its half second, also when the left number comes or goes in it
weapon = "sat_pi_alcor_mp"; subscribers[1](); corner.left_clip:SetVisible(true); ticks(TICKS_HIDDEN - 1)
check("switch to an akimbo gun: hidden for the full half second", numbers.alpha == 0)
tick(); check("... and back after it", numbers.alpha == OWN_ALPHA)
settle(); corner.left_clip:SetVisible(false); settle()
-- A small akimbo gun after a big one: the old gun's two digits do not count for it
weapon = "sat_pi_alcor_mp"; tick(); corner.left_clip:setText("12"); corner.left_clip:SetVisible(true); settle()
weapon = "sat_sh_small_akimbo_mp"; subscribers[1](); tick(); corner.left_clip:setText("2"); corner.clip:setText("2"); settle()
check("akimbo with one digit each: centred for one digit", corner.panel.place[5] == 68)
corner.left_clip:SetVisible(false); corner.clip:setText("30"); weapon = "sat_ar_x_mp"; settle()

local real_theme_check = CursedVanillaPlusHudChangesAllowed.allows_our_hud
switch_to("sat_sh_y_mp")
CursedVanillaPlusHudChangesAllowed.allows_our_hud = function() error("test") end
local lines_before = #lines; ticks(TICKS_HIDDEN)
check("errors while hidden: numbers back all the same", numbers.alpha == OWN_ALPHA)
CursedVanillaPlusHudChangesAllowed.allows_our_hud = real_theme_check
for i = #lines, lines_before + 1, -1 do table.remove(lines, i) end      -- the errors made on purpose
settle()

numbers.GetAlpha = function() return nil end; switch_to("sat_ar_x_mp")
check("alpha cannot be read: not hidden", numbers.alpha == OWN_ALPHA and numbers.fade_ms == nil)
numbers.GetAlpha = function(self) return self.alpha end

switch_to("sat_sh_y_mp")
local new_corner = MenuBuilder.BuildRegisteredType(xhash("0x05671cb57eb82497"), {}); tick()
check("corner built again: the new one is not hidden", new_corner.counter.alpha == 1 and new_corner.counter.fade_ms == nil)
ticks(TICKS_HIDDEN)
check("corner built again: the old one comes back too", numbers.alpha == OWN_ALPHA)
settle(); switch_to("sat_ar_x_mp")
check("corner built again: hidden at the next switch", new_corner.counter.alpha == 0)

CursedVanillaPlusAmmoInCircle.stop()
corner.clip:setText("9")
check("stop: the numbers are not followed any more", corner.panel.place[5] == -125 and corner.clip.text == "9")
check("stop while hidden: numbers back", numbers.alpha == OWN_ALPHA and new_corner.counter.alpha == 1)
check("stop: scorestreak box put back", same(streaks.place, 0, 0, 0, 0, 0, 0, 0, 0))
check("stop: put back", main.visible and corner.panel.place[5] == -125 and tier_place()[5] == 91)
local followed_all = false; for _, l in ipairs(lines) do if l:find("following 3 of 3 numbers, left one shown or not: true", 1, true) then followed_all = true end end
check("all three numbers are followed", followed_all)
local errors = 0; for _, l in ipairs(lines) do if l:find("ERROR") then errors = errors + 1; say("   " .. l) end end
check("no errors in the log", errors == 0)
for i = 1, math.min(#lines, 8) do say("   log: " .. lines[i]) end
out:close()
