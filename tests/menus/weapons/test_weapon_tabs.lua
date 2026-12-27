-- Offline test for cursed_vanilla_plus_weapon_tabs_post.lua (with the fix runner).
local out = io.open(OUT_FILE, "w"); local function say(t) out:write(t.."\n") out:flush() end
local function check(n, ok) say((ok and "PASS " or "FAIL ")..n) end
local RUNNER = MOD_FILE:gsub("[^\\/]+$", "cursed_vanilla_plus_menu_fixes_loader_post.lua")
local names = {}; local function key(t) t = t:lower(); names[t] = names[t] or setmetatable({}, {__tostring=function() return "xhash: "..t end}); return names[t] end
CLUA = { PushXHash = key, PushXHashAsset = function(n) return "asset:" .. n end }
local lines = {}; CursedVanillaPlusMenuLog = { add_line = function(t) lines[#lines+1] = t; say("   log: "..t) end }
local function logged(t) for _, l in ipairs(lines) do if l:find(t, 1, true) then return true end end return false end

local timers = {}
local function element()
  local e = { kids = {}, visible = true }
  function e.Wait(self) local w = {}; timers[#timers+1] = w; return w end
  function e.getFirstChild(self) return self.kids[1] end
  function e.getNextSibling(self) local p = self.parent; if not p then return nil end; for i, k in ipairs(p.kids) do if k == self then return p.kids[i + 1] end end end
  function e.getText(self) return self.text end
  function e.addElement(self, k) k.parent = self; self.kids[#self.kids+1] = k end
  function e.SetAnchorsAndPosition(self, ...) self.place = { ... } end
  function e.SetVisible(self, v) self.visible = v end
  function e.SetRGB(self, c) self.color = c end
  function e.setText(self, t) self.text = t end
  function e.registerEventHandler(self, name, fn) self.handlers = self.handlers or {}; self.handlers[name] = fn end
  function e.SetFont() end; function e.SetFontSize() end; function e.SetAlignment() end
  function e.SetAlpha(self, a) self.alpha = a end; function e.setImage(self, m) self.image = m end; function e.SetHandleMouse(self, on) self.mouse = on end
  function e.RegisterActionable(self) assert(self.parent and self.parent.parent, "not in the menu yet"); self.actionable = true end
  return e
end
local scoped_by = {}
LUI = { UIElement = { new = element }, UIText = { new = element }, UIImage = { new = element },
  GetRoot = function() return element() end, Alignment = { Center = 1, Left = 2, Right = 3 },
  FlowManager = { GetScopedData = function(p) scoped_by[p] = scoped_by[p] or {}; return scoped_by[p] end } }
FONT_HANDLE = { PrimaryRegular = "font", PrimaryBold = "bold" }
local on_mouse = false
LUI[key("0x63f8d1201ea0ad95")] = function(c) return on_mouse end
RegisterMaterial = function(a) return "material:" .. a end
local function tick(n) for _ = 1, n or 1 do local now = timers; timers = {}; for _, w in ipairs(now) do if w.onComplete then w.onComplete() end end end end

-- the game
local HEAD, NAME = key("0xe960b8e9adb741b0"), key("0x89e9c01960f4c582")
local function heading(t) return { [HEAD] = true, text = t } end
local function weapon(n) return { bundleData = { [NAME] = n } } end
local CLASSES = {
  pistols = { heading("Seasonal"), weapon("t10_pi_mable"), weapon("sat_pi_alcor"), weapon("t10_pi_stiger"), heading("Progression"), weapon("sat_pi_timir"), weapon("t10_pi_late"), weapon("sat_pi_orion") },
  seasonal_only = { heading("Seasonal"), weapon("sat_sm_one"), weapon("t10_sm_two"), weapon("t10_sm_three") },
  launchers = { heading("Progression"), weapon("sat_la_one"), weapon("sat_la_two") },
  shotguns = { heading("Seasonal"), weapon("sat_sh_shepherd"), heading("Progression"), weapon("t10_sh_moslo"), weapon("sat_sh_corso") },
}
local game_tabs_on, class, shown = false, "pistols", nil
local fills, fail_next = 0, false
LOADOUT = { [key("0xfb636265a05082e6")] = function() return game_tabs_on end,
  [key("0x2a4a8b69a4073ac3")] = function(c, list, bp) shown = {}; for i, r in ipairs(list) do shown[i] = r[HEAD] and ("#" .. r.text) or r.bundleData[NAME] end end }
WEAPON = { [key("0x651a6c4adce94d00")] = function(picker, c)
  fills = fills + 1
  if fail_next then fail_next = false; error("broken") end
  local list = {}; for i, r in ipairs(CLASSES[class]) do list[i] = r end   -- a new list each time, as the game
  local scoped = LUI.FlowManager.GetScopedData(picker); scoped.filteredWeaponDataList = list; picker._currentWeapons = list
  LOADOUT[key("0x2a4a8b69a4073ac3")](c, list, {})
end }
local function fill(picker) WEAPON[key("0x651a6c4adce94d00")](picker, 0) end
-- STATS / MASTERY: the game's values, its stick checks, its own handler
local function value() local v = {}; function v.GetValue(self) return self.on end; return v end
local picker_panel, mastery_panel = value(), value()
local open_view = value(); open_view.on = 1
WeaponBuildUtils = { [key("0xa8779724e5380640")] = { [key("0xbd76100bd58c9c0d")] = 1, [key("0x3a6129602c615ff1")] = 2 } }
_DataSources = { [key("0x08a94a07b5502cf8")] = { [key("0x41cbd901b87fabb6")] = { [key("0xf5e2f4190ce482de")] = { [key("0x8c58f68f1b37dd22")] = { [key("0xc5afc092f2bf14c9")] = picker_panel, [key("0xad24d66cac2db1e8")] = open_view } } } },
  [key("0x65bd4931568b0af6")] = { [key("0x294fa1b3f0f5f070")] = { [key("0x5da8a0d5db28bc7e")] = { [key("0xc5afc092f2bf14c9")] = mastery_panel } } } }
DatasourceUtils = { [key("0x45c26814372f380e")] = function(c, v, on) v.on = on end }
MASTERY = { [key("0x73faf8416d26772b")] = function() return true end }
CONDITIONS = { [key("0xa8fd4d43f1b91b42")] = function(p, e) return e.button == "rs_left" end, [key("0x52f6ced43ad4074f")] = function(p, e) return e.button == "rs_right" end }
local other_buttons = 0
local function game_button_handler(w, e)
  if e.button == "rs_left" then picker_panel.on = false; mastery_panel.on = false
  elseif e.button == "rs_right" then picker_panel.on = true; mastery_panel.on = true
  else other_buttons = other_buttons + 1 end
end
local builds_focus = false
local function new_picker() local menu = element(); local p = element(); menu:addElement(p)
  p.m_eventHandlers = { [key("0x13db0863509199a1")] = game_button_handler }
  function p.replaceEventHandler(self, name, fn) self.m_eventHandlers[name] = fn end
  function p.getParent(self) return self.parent end
  function p.IsVisible(self) return self.visible end
  local prompt = element(); p[key("0x354c9534d2cdc8b2")] = { [key("0x356cf8ff6e7ead5b")] = prompt }; p.prompt = prompt; prompt.text = "game prompt"
  local deep = element(); local holder = element(); p:addElement(holder); holder:addElement(deep); deep.text = "[{button_stick_horizontal_r}]"; p.deep_prompt = deep; p.holder = holder
  p[key("0x5021d169df7de2f8")] = { isInFocus = function() return false end, getAllFocusedChildren = function() return builds_focus and { 1 } or {} end }
  return p end
local function header_of(p) for _, k in ipairs(p.kids) do if k ~= p.holder then return k end end end
local function txt(t) return table.concat(t or {}, ",") end

dofile(RUNNER); dofile(MOD_FILE); tick(3)
check("hooked both", logged("weapon tabs: ready") and logged("weapon tabs: list shown: ready"))

local p = new_picker(); fill(p)
check("opens on BO7: BO7 weapons, headings kept only above them", txt(shown) == "#Seasonal,sat_pi_alcor,#Progression,sat_pi_timir,sat_pi_orion")
check("picker and scoped data hold the cut list", #p._currentWeapons == 5 and LUI.FlowManager.GetScopedData(p).filteredWeaponDataList == p._currentWeapons)
local h = header_of(p)
check("header built and shown", h ~= nil and h.visible and h.kids[1].text == "[{button_stick_horizontal_r}]" and h.kids[1].place[7] == 4 and h.kids[1].place[8] == 22 and h.place[5] == 50 and h.place[7] == 88 and h.place[8] == 122 and h.place[5] + h.kids[2].place[5] == 90)
check("tabs: pictures, clicks", h.kids[2].kids[1].image == "material:asset:cvp_tab_bo7" and h.kids[3].actionable and h.kids[2].alpha == 1 and h.kids[3].alpha == 0.45)

-- the right stick
local function stick(yaw) return h.handlers[key("0xdbc220b2d867b42c")](h, { rightStickYaw = yaw }) end
local a = stick(0.9)
check("stick: BO6 tab, the game filled the list again", a == nil and txt(shown) == "#Seasonal,t10_pi_mable,t10_pi_stiger,t10_pi_late" and h.kids[3].alpha == 1)
stick(-0.9); check("held stick: one switch only", shown[2] == "t10_pi_mable")
stick(0.1); stick(-0.8); check("stick left after centering: BO7", shown[2] == "sat_pi_alcor")

-- STATS / MASTERY
local function button(b) return p.m_eventHandlers[key("0x13db0863509199a1")](p, { button = b }) end
picker_panel.on = false; mastery_panel.on = false
local answer = button("rs_right")
check("tabs shown: the stick does not switch STATS / MASTERY", answer == true and picker_panel.on == false and logged("the right stick now switches only the tabs"))
button("a"); check("other buttons reach the game", other_buttons == 1)
check("tabs shown: RS prompt beside STATS / MASTERY hidden", p.prompt.visible == false and p.deep_prompt.visible == false and h.kids[1].visible ~= false)
p.deep_prompt.visible = true; tick(1); check("shown again by the game: hidden again on the next check", p.deep_prompt.visible == false)
tick(65); check("before 10 s: no switch", picker_panel.on == false)
tick(1); check("after 10 s: MASTERY, both values", picker_panel.on == true and mastery_panel.on == true and logged("STATS / MASTERY by itself: MASTERY"))
tick(67); check("10 s later: STATS", picker_panel.on == false and mastery_panel.on == false)
builds_focus = true; button("rs_right"); check("builds view: the stick switches it as in the game", picker_panel.on == true)
tick(1); check("builds view: RS prompt back", p.prompt.visible == true and p.deep_prompt.visible == true)
tick(100); check("builds view: no switch by itself", picker_panel.on == true)
builds_focus = false; picker_panel.on = false; mastery_panel.on = false

-- the game fades the prompt in again at a tab switch: there must be no text to show (2026-12-18)
check("tabs shown: the prompts have no text", (tick(1) or true) and p.prompt.text == "" and p.deep_prompt.text == "")
p.prompt.visible = true; p.deep_prompt.visible = true
check("faded in by the game, before our check: nothing to see", p.prompt.text == "" and p.deep_prompt.text == "")
tick(10); check("emptied prompts are still found and hidden", p.prompt.visible == false and p.deep_prompt.visible == false)

-- the builds view by the game's own value, without focus on the builds list (2026-12-18)
open_view.on = 2
local before_view = txt(shown)
stick(0.1); stick(0.9); h.kids[3].handlers[key("0xe6b5f268c17d0d24")](h.kids[3], { inside = true })
check("builds view without focus: stick and clicks do nothing", txt(shown) == before_view and logged("open view: 2, the builds view is 2"))
button("rs_right"); check("builds view without focus: the stick switches STATS / MASTERY", picker_panel.on == true)
tick(1); check("builds view: the prompts have their text back", p.prompt.visible and p.prompt.text == "game prompt" and p.deep_prompt.text == "[{button_stick_horizontal_r}]")
open_view.on = 1; picker_panel.on = false; mastery_panel.on = false
stick(0.1); stick(0.9); check("back on the weapon list: the stick switches", shown[2] == "t10_pi_mable")
check("switched: the prompts are empty at once", p.prompt.text == "" and p.deep_prompt.text == "")
stick(0.1); stick(-0.9)

-- clicks
local function click(tab, inside) h.kids[tab + 1].handlers[key("0xe6b5f268c17d0d24")](h.kids[tab + 1], { inside = inside }) end
click(2, false); check("click outside: nothing", shown[2] == "sat_pi_alcor")
click(2, true); check("click BO6", shown[1] == "#Seasonal" and shown[2] == "t10_pi_mable" and logged("clicked BO6"))
local before = fills; click(2, true); check("click on the open tab: no refill", fills == before)

-- the builds view: the builds list has the focus
builds_focus = true
local before_builds = txt(shown)
stick(0.1); stick(-0.9); click(1, true)
check("builds view: stick and clicks do nothing", txt(shown) == before_builds and logged("builds view: the tabs wait"))
builds_focus = false
stick(0.1); stick(-0.9); check("back on the weapon list: stick works", shown[2] == "sat_pi_alcor")
click(2, true)
-- other classes (bumpers): the tab stays
class = "shotguns"; fill(p)
check("next class keeps BO6", txt(shown) == "#Seasonal,t10_sh_moslo" and h.visible)
class = "seasonal_only"; fill(p)
check("BO6 in a class with SEASONAL only: under it", txt(shown) == "#Seasonal,t10_sm_two,t10_sm_three")
class = "launchers"; fill(p)
check("class without BO6: whole list, no header", txt(shown) == "#Progression,sat_la_one,sat_la_two" and h.visible == false and logged("a class without BO6 weapons: no tabs"))
stick(0.1); stick(0.9); check("no tabs: stick does nothing", txt(shown) == "#Progression,sat_la_one,sat_la_two")
button("rs_right"); check("no tabs: the stick switches STATS / MASTERY as in the game", picker_panel.on == true)
local before_no_tabs = picker_panel.on; tick(70); check("no tabs: no switch by itself", picker_panel.on == before_no_tabs)
check("no tabs: RS prompt shown", p.prompt.visible == true)
class = "pistols"; fill(p)
check("back to pistols: header back, still BO6", h.visible and shown[2] == "t10_pi_mable")

-- mouse and keyboard
on_mouse = true; tick(1); check("mouse: stick icon hidden", h.kids[1].visible == false)
on_mouse = false; tick(1); check("gamepad: stick icon shown", h.kids[1].visible == true)

-- a new picker opens on BO7
local p2 = new_picker(); fill(p2)
check("new weapon list: BO7", shown[2] == "sat_pi_alcor")

-- other lists this function shows are left alone
LOADOUT[key("0x2a4a8b69a4073ac3")](0, { weapon("t10_x"), weapon("sat_y") }, {})
check("a list shown by someone else: untouched", txt(shown) == "t10_x,sat_y")

-- back from the Gunsmith: a new picker with the same screen data (2026-12-18)
local function back_on(old) local n = new_picker(); scoped_by[n] = scoped_by[old]; fill(n); return n end
local function click_tab(picker, tab) local b = header_of(picker).kids[tab + 1]; b.handlers[key("0xe6b5f268c17d0d24")](b, { inside = true }) end
local g = new_picker(); fill(g); click_tab(g, 2)
local g2 = back_on(g)
check("back from the Gunsmith: still BO6", shown[2] == "t10_pi_mable" and logged("opens on BO6, the remembered tab"))
check("back from the Gunsmith: the BO6 tab is marked", header_of(g2).kids[3].alpha ~= header_of(g2).kids[2].alpha)
click_tab(g2, 1); back_on(g2); check("back from the Gunsmith after choosing BO7: BO7", shown[2] == "sat_pi_alcor")
class = "launchers"; click_tab(g2, 2); local whole = #shown
back_on(g2); check("no BO6 weapons (Carry Forward off): the whole list, as in the game", #shown == 3 and whole == 3)
class = "pistols"; fill(new_picker()); check("a list opened anew: BO7", shown[2] == "sat_pi_alcor")

-- the tab of the equipped weapon (2026-12-18)
local function open_with(name, own) local n = new_picker(); n._weaponSlot = 0
  if own then n._equippedWeapon = { weapon = name } else LOADOUT[key("0x5332ce251602c7a1")] = function(c, slot) assert(c == 0 and slot == 0); return name end end
  fill(n); return n end
local e = open_with("t10_ar_p56_milan", true); check("BO6 weapon equipped: opens on BO6", shown[2] == "t10_pi_mable" and header_of(e).kids[3].alpha == 1 and logged("opens on BO6, equipped: t10_ar_p56_milan"))
open_with("sat_ar_kiwi", true); check("BO7 weapon equipped: opens on BO7", shown[2] == "sat_pi_alcor")
open_with("t10_sm_p04_chuck9", false); check("asked from the loadout: BO6", shown[2] == "t10_pi_mable")
open_with("none", false); check("nothing equipped: BO7", shown[2] == "sat_pi_alcor")
-- the class it opens on has no BO6 weapons, the next one has
class = "launchers"; e = open_with("t10_x", true); class = "pistols"; fill(e); check("tabs only in the next class: still the equipped tab", shown[2] == "t10_pi_mable")
-- back from the Gunsmith with new screen data: the tab you left, whatever is equipped
e = open_with("sat_ar_kiwi", true); click_tab(e, 2); open_view.on = 2
open_with("sat_ar_kiwi", true); check("back in the builds, new screen data: still BO6", shown[2] == "t10_pi_mable" and logged("opens on BO6, back from view 2"))
open_view.on = 1; LOADOUT[key("0x5332ce251602c7a1")] = nil

-- the game's own tabs on: left alone
game_tabs_on = true; local p3 = new_picker(); fill(p3)
check("game tabs on: whole list, no header", #shown == 8 and #p3.kids == 1)  -- only the fake prompt holder
game_tabs_on = false

-- a refill that fails: tabs off, whole list back
local p4 = new_picker(); fill(p4); local h4 = header_of(p4)
fail_next = true
local ok = pcall(function() h4.kids[3].handlers[key("0xe6b5f268c17d0d24")](h4.kids[3], { inside = true }) end)
check("failed switch: no crash, tabs off", ok and h4.visible == false and logged("ERROR while switching"))
check("failed switch: the whole list back", #shown == 8)
say("PASS no errors")
out:close()
