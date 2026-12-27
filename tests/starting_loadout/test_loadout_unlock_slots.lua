-- The loadout screens in Cursed: which cards are locked, with and without Mister Peeks Mayhem.
local out = io.open(OUT_FILE, "w"); local function say(t) out:write(t.."\n") out:flush() end
local function check(n, ok) say((ok and "PASS " or "FAIL ")..n) end
local names = {}; local function H(hex) names[hex] = names[hex] or setmetatable({}, {__tostring=function() return "xhash: #x0"..hex end}); return names[hex] end
xhash = function(t) return t end
CursedVanillaPlusMenuLog = { add_line = function(t) say("   log: "..t) end }
local timers = {}
LUI = { UIElement = { new = function() return { Wait = function() local w = {}; timers[#timers+1] = w; return w end } end }, GetRoot = function() return { addElement = function() end } end }
local function tick() local list = timers; timers = {}; for _, w in ipairs(list) do if w.onComplete then w.onComplete() end end end
local mayhem, locked, asked = false, true, nil
ZMRELIC = { [H"d2720f9b536bb057"] = function(c) asked = c; return mayhem end }
CONDITIONS = { [H"fa74a555af5ae806"] = function() return locked end }
Restrictions = { [H"d90a19e867ee86ba"] = function() return false end, [H"1a8455c98823a980"] = function() return false end }
LOADOUT, WEAPON = {}, {}
local function ask(c) local answer = CONDITIONS[H"fa74a555af5ae806"](c); return answer end
-- A card of the game's equipment file: the mod reads the file name from the call chain.
local equipment_card = loadstring("local ask, c = ... ; local answer = ask(c); return answer", "=#x43864af90e0c92084:1108")
local function widget(id, kids) local w = { id = id, kids = kids or {}, SetVisible = function(s, v) s.visible = v end, addElement = function() end }
  for i, k in ipairs(w.kids) do k.getNextSibling = function() return w.kids[i+1] end end
  w.getFirstChild = function() return w.kids[1] end; return w end
local icons, weapon_locked, equipment_locked
MenuBuilder = { buildMenu = function(name, data)
  weapon_locked, equipment_locked = ask(2), equipment_card(ask, 2)
  icons = { widget("xhash: #x01ffecc209dece68f"), widget("xhash: #x01ffecc209dece68f") }
  return widget("root", { widget("xhash: #x055b8e2d341f05380", { icons[1] }), widget("xhash: #x0ad48027e9fe8a6e9", { icons[2] }) })
end }
dofile(MOD_FILE); tick()
for _, screen in ipairs({ "ZMLoadoutConfirmation", "ZMLoadoutOverview" }) do
  mayhem, locked = false, true; MenuBuilder.buildMenu(screen, { controllerIndex = 2 })
  check(screen..", Cursed: weapons open, equipment locked", weapon_locked == false and equipment_locked == true)
  check(screen..", Cursed: both padlocks", icons[1].visible and icons[2].visible)
  mayhem = true; MenuBuilder.buildMenu(screen, { controllerIndex = 2 })
  check(screen..", Mayhem: everything open, right player asked", weapon_locked == false and equipment_locked == false and asked == 2)
  check(screen..", Mayhem: no padlock", not icons[1].visible and not icons[2].visible)
  locked = false; MenuBuilder.buildMenu(screen, { controllerIndex = 2 })
  check(screen..", standard with Mayhem left on: untouched", weapon_locked == false and equipment_locked == false and not icons[1].visible)
end
mayhem, locked = true, true; MenuBuilder.buildMenu("ZMMatchSelection", {})
check("outside the loadout screens: the game's answer", weapon_locked == true and equipment_locked == true)
ZMRELIC = nil; MenuBuilder.buildMenu("ZMLoadoutOverview", { controllerIndex = 0 })
check("question missing from the game: stays locked", equipment_locked == true and icons[1].visible)
-- The weapon picker and the screens opened from it. "stack": the game's open screens, as LUI.FlowManager keeps them.
do
  local PICKER, stack = H"44300646996dd154", {}
  LUI.FlowManager = { GetFirstNonPopUpMenu = function() for i = #stack, 1, -1 do if not stack[i].isPopup then return stack[i] end end end }
  local function open(name, is_popup)
    if not is_popup then stack = {} end
    stack[#stack + 1] = { name = name, isPopup = is_popup }; MenuBuilder.buildMenu(name, { controllerIndex = 0, weaponSlot = 0 })
  end
  local function close_popup() stack[#stack] = nil end
  local function hidden(class) return Restrictions[H"d90a19e867ee86ba"](class) end
  local function pistols_only() return hidden("weapon_assault") and hidden("weapon_dmr") and not hidden("weapon_pistol") and not hidden("weapon_melee")
    and Restrictions[H"1a8455c98823a980"]("sat_ar_finch") and not Restrictions[H"1a8455c98823a980"]("sat_pi_alcor") end
  local function every_class() return not hidden("weapon_assault") and not hidden("weapon_pistol") and not Restrictions[H"1a8455c98823a980"]("sat_ar_finch") end
  mayhem, locked = false, true
  open("ZMLoadoutOverview"); check("loadout screen: every class", every_class())
  open(PICKER); check("weapon picker: pistols only", pistols_only())
  open(H"5de686daa6eaed8c", true); check("menu of a build open on it: pistols only", pistols_only())
  open(H"42f25530ea1d2190", true); close_popup(); close_popup(); check("after renaming a build: pistols only", pistols_only())
  open(H"98656c93d636232b"); check("another full screen: every class", every_class())
  open(PICKER); open("ZMLoadoutOverview"); check("back on the loadout screen: every class", every_class())
  open(H"5de686daa6eaed8c", true); check("a popup on the loadout screen: every class", every_class())
  locked = false; open("ZMLoadoutOverview"); open(PICKER); open(H"5de686daa6eaed8c", true); check("standard: every class, also with a popup", every_class())
  locked = true; open("ZMLoadoutOverview"); open(PICKER); LUI.FlowManager = nil
  MenuBuilder.buildMenu(H"5de686daa6eaed8c", {}); check("question missing from the game: no error", every_class())
end
out:close()
