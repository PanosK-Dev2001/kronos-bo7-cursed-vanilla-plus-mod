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
  function e:SetAnchorsAndPosition(...) self.place = { ... } end
  function e:getText() return self.text end
  function e:addElement() end
  function e:SubscribeToModel(model, callback) subscribers[#subscribers + 1] = callback end
  function e:Wait(ms) local t = {}; timers[#timers + 1] = t; return t end
  return e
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
  local clip, left_clip, reserve = element(), element(), element()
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
  w.panel, w.clip, w.left_clip, w.reserve = panel, clip, left_clip, reserve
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
CursedVanillaPlusAmmoInCircle.stop()
check("stop: scorestreak box put back", same(streaks.place, 0, 0, 0, 0, 0, 0, 0, 0))
check("stop: put back", main.visible and corner.panel.place[5] == -125 and tier_place()[5] == 91)
local errors = 0; for _, l in ipairs(lines) do if l:find("ERROR") then errors = errors + 1; say("   " .. l) end end
check("no errors in the log", errors == 0)
for i = 1, math.min(#lines, 8) do say("   log: " .. lines[i]) end
out:close()
