-- Offline test for cursed_vanilla_plus_operator_tabs_post.lua (with the fix runner).
local out = io.open(OUT_FILE, "w"); local function say(t) out:write(t.."\n") out:flush() end
local function check(n, ok) say((ok and "PASS " or "FAIL ")..n) end
local RUNNER = MOD_FILE:gsub("[^\\/]+$", "cursed_vanilla_plus_menu_fixes_loader_post.lua")
local names = {}; local function key(t) t = t:lower(); names[t] = names[t] or setmetatable({}, {__tostring=function() return "xhash: "..t end}); return names[t] end
CLUA = { PushXHash = key, PushXHashAsset = function(n) return "asset:" .. n end }
local lines = {}; CursedVanillaPlusMenuLog = { add_line = function(t) lines[#lines+1] = t; say("   log: "..t) end }
local function logged(t) for _, l in ipairs(lines) do if l:find(t, 1, true) then return true end end return false end
local function count_logged(t) local n = 0; for _, l in ipairs(lines) do if l:find(t, 1, true) then n = n + 1 end end return n end

-- widgets
local timers = {}
local function element()
  local e = { kids = {}, visible = true }
  function e.Wait(self) local w = {}; timers[#timers+1] = w; return w end
  function e.addElement(self, k) k.parent = self; self.kids[#self.kids+1] = k end
  function e.getParent(self) return self.parent end
  function e.SetAnchorsAndPosition(self, ...) self.place = { ... } end
  function e.SetVisible(self, v) self.visible = v end
  function e.SetRGB(self, c) self.color = c end
  function e.setText(self, t) self.text = t end
  function e.registerEventHandler(self, name, fn) self.handlers = self.handlers or {}; self.handlers[name] = fn end
  function e.SetFont(self, f) self.font = f end; function e.SetFontSize(self, s) self.size = s end; function e.SetAlignment() end
  function e.SetAlpha(self, a) self.alpha = a end; function e.setImage(self, m) self.image = m end; function e.SetHandleMouse(self, on) self.mouse = on end; function e.RegisterActionable(self) assert(self.parent and self.parent.parent, "not in the menu yet"); self.actionable = true end; function e.SetFixedAspectRatioImageNoTile(self, on) self.keeps_shape = on end
  return e
end
local handled = {}
local root = element()
root.processEvent = function(self, event) handled[#handled+1] = event; return "root answer", 7 end
local top_menu
LUI = { UIElement = { new = element }, UIText = { new = element }, UIImage = { new = element },
  GetRoot = function() return root end, FlowManager = { GetTopmostMenu = function() return top_menu end },
  Alignment = { Center = 1, Left = 2, Right = 3 }, DIRECTION = { vertical = 2 } }
FONT_HANDLE = { PrimaryRegular = "font", PrimaryBold = "bold" }
local on_mouse = false
LUI[key("0x63f8d1201ea0ad95")] = function(c) assert(c == 0); return on_mouse end
local pictures_on = true
RegisterMaterial = function(a) if pictures_on then return "material:" .. a end end
Enum = { [key("0xda31296c0c1b6029")] = { [key("0x51637b16239b65bf")] = "game sat", [key("0x7ac56c146f9c531d")] = "game cer" } }
local LOGOS = { [key("0xb5a3b0a6af9e4216")] = { ["game sat"] = { icon = "logo bo7" }, ["game cer"] = { icon = "logo bo6" } } }
SOCIAL = LOGOS
local function tick(n) for _ = 1, n or 1 do local now = timers; timers = {}; for _, w in ipairs(now) do if w.onComplete then w.onComplete() end end end end

-- the game
local SCREEN, GRID = key("0x6f5877a0229c03a2"), key("0x6f9269969df7d039")
local function new_grid()
  local g = element(); g.calls = {}
  for i = 1, 6 do local t = element(); t._operatorIndex = i; g:addElement(t) end
  function g.getFirstChild(self) return self.kids[1] end
  for i, t in ipairs(g.kids) do function t.getNextSibling() return g.kids[i+1] end end
  function g.GetNumColumns() return 13 end
  -- like the game: on a size change every tile reads its operator at once
  function g.read(self) local s = self.screen; if not s or not s._operators then return end; local extra = CONDITIONS[key("0x46478178a93ec857")]() and 1 or 0; local cells = self.children or 0; if cells < 0 and (self.rows or 0) > 0 then cells = self.rows * 13 end; for i = 1, cells - extra do if s._operators[i] == nil then error("tile " .. i .. " reads nothing") end end end
  function g.SetNumRows(self, n) self.rows = n; self:read() end
  function g.SetNumChildren(self, n) self.children = n; self:read() end
  function g.RefreshContent(self) if self.fail then self.fail = false; error("refresh failed") end; self.refreshed = (self.refreshed or 0) + 1 end
  function g.SetFocusedPosition(self, p) self.focus = p end
  function g.GetVisibleChildInFocus(self) return self.in_focus end
  function g.SetTargetLine() end; function g.UpdateScrolling() end
  function g.GetElementAtPosition(self, x, y) return { _operatorPreviewCallback = function() g.previewed = x .. "," .. y end } end
  return g
end
local game_tabs_on, shuffle_tile, equipped = false, true, nil
LOADOUT = { [key("0xfb636265a05082e6")] = function() return game_tabs_on end }
CONDITIONS = { [key("0x46478178a93ec857")] = function() return shuffle_tile end }
OPERATOR = { [key("0x986cfa242ed0c24a")] = function(c) assert(c == 0); return equipped end,
  [key("0xb0a40fac7a2f4c0f")] = function(grid, list, ref, extra) for i, o in ipairs(list) do if o.ref == ref then return { x = (i - 1 + extra) % 13, y = math.floor((i - 1 + extra) / 13) } end end end }
local function stock_build(name) local s = element(); s._controllerIndex = 0; s[GRID] = new_grid(); s[GRID].screen = s; s:addElement(s[GRID]); return s end
MenuBuilder = { BuildRegisteredType = stock_build }

-- a list like the game's: BO7 with lootIndex, BO6 without
local function list(bo7, bo6)
  local r = {}
  for i = 1, bo7 do r[#r+1] = { ref = key("bo7_"..i), name = "BO7 "..i, lootIndex = i } end
  for i = 1, bo6 do r[#r+1] = { ref = key("bo6_"..i), name = "BO6 "..i } end
  return r
end
local function names_of(l) local p = {}; for _, o in ipairs(l) do p[#p+1] = o.name end; return table.concat(p, ",") end
local function open_screen(operators)
  local menu = element(); top_menu = menu
  local screen = MenuBuilder.BuildRegisteredType(SCREEN, {})
  newest = screen
  menu:addElement(element()); menu.kids[1]:addElement(screen)
  screen._operators = operators
  screen[GRID].children = #operators + (shuffle_tile and 1 or 0)   -- the game drew the whole list
  return screen
end
local function header_of(s) for _, k in ipairs(s.kids) do if k ~= s[GRID] then return k end end end
newest = nil
local function stick(yaw)
  local hd = newest and header_of(newest); local fn = hd and hd.handlers and hd.handlers[key("0xdbc220b2d867b42c")]
  if fn then return fn(hd, { name = key("0xdbc220b2d867b42c"), rightStickYaw = yaw, controller = 0 }) end
end

dofile(MOD_FILE); dofile(RUNNER); tick(3)
check("hooked", logged("operator tabs: ready"))

-- without BO6 operators: nothing changes
local plain = list(5, 0)
local s = open_screen(plain); tick(2)
check("no BO6: list untouched", s._operators == plain and s[GRID].refreshed == nil)
check("no BO6: no header", header_of(s) == nil and logged("no BO6 operators: no tabs"))
stick(0.9); check("no BO6: stick does nothing", s._operators == plain)

-- with BO6 operators: opens on BO7
local full = list(52, 72); equipped = key("bo7_20")
s = open_screen(full); tick(1)
check("opens on BO7", #s._operators == 52 and s._operatorCount == 52 and names_of(s._operators) == names_of(list(52, 0)))
check("grid redrawn with the shuffle tile", s[GRID].rows == 5 and s[GRID].children == 53 and s[GRID].refreshed == 1)
local reset = true; for _, t in ipairs(s[GRID].kids) do if t._operatorIndex ~= nil then reset = false end end
check("tiles read the list again", reset)
check("focus on the equipped operator", s[GRID].focus.x == 7 and s[GRID].focus.y == 1 and s[GRID].previewed == "7,1")
local h = header_of(s)
check("header built, visible", h ~= nil and h.visible and #h.kids == 4 and h.kids[1].text == "[{button_stick_horizontal_r}]" and h.kids[1].visible and h.kids[1].place[5] == 0 and h.kids[1].place[7] == 4 and h.kids[1].place[8] == 22)
check("tabs show the pictures", #h.kids[2].kids == 1 and h.kids[2].kids[1].image == "material:asset:cvp_tab_bo7" and h.kids[3].kids[1].image == "material:asset:cvp_tab_bo6" and h.kids[2].kids[1].place[6] == 68 and h.kids[2].kids[1].place[8] == 34 and h.kids[2].place[5] == 40 and h.kids[3].place[5] == 128 and logged("tab pictures shown"))
check("tabs take the mouse", h.kids[2].mouse == true and h.kids[3].mouse == true and h.kids[2].actionable and h.kids[3].actionable and logged("tabs take clicks"))
check("BO7 shown chosen", h.kids[2].alpha == 1 and h.kids[3].alpha < 1)
check("gamepad: stick icon shown", h.kids[1].visible)
on_mouse = true; tick(1); check("mouse and keyboard: stick icon hidden", h.kids[1].visible == false and logged("mouse and keyboard: stick icon hidden"))
on_mouse = false; tick(1); check("gamepad again: stick icon back", h.kids[1].visible == true)
check("logged", logged("operator tabs: BO7 tab: 52 operators"))

-- the right stick
local a = stick(0.9)
check("stick handler answers nothing", a == nil)
check("stick right: BO6 tab", #s._operators == 72 and s._operators[1].name == "BO6 1" and s[GRID].children == 73)
check("BO6: focus on its first operator", s[GRID].focus.x == 1 and s[GRID].focus.y == 0)
check("BO6 shown chosen", h.kids[3].alpha == 1 and h.kids[2].alpha < 1 and h.kids[4].place[5] == 136)
stick(0.95); stick(-0.9)
check("held stick: one switch only", #s._operators == 72)
stick(0.1); stick(-0.4)
check("small push: no switch", #s._operators == 72)
stick(-0.8)
check("stick left after centering: BO7", #s._operators == 52)
tick(2); check("our own list is not taken for a new one", #s._operators == 52 and count_logged("BO7 tab: 52") == 1)

-- the game gives a new list: the chosen tab stays
stick(0); stick(0.8); check("BO6 again", #s._operators == 72)
tick(3); stick(-0.8); check("no centered event, quiet for a moment: switches again", #s._operators == 52)
stick(0); stick(0.8)
local again = list(52, 72); s._operators = again; tick(1)
check("new list from the game: still BO6", #s._operators == 72 and s._operators ~= again)

-- clicks on BO7 and BO6
local function click(screen, tab, inside) local hd = header_of(screen); local fn = hd.kids[tab + 1].handlers[key("0xe6b5f268c17d0d24")]; return fn(hd.kids[tab + 1], { inside = inside, controller = 0 }) end
click(s, 1, false); check("let go outside BO7: no switch", #s._operators == 72)
click(s, 1, true); check("click on BO7: BO7", #s._operators == 52 and logged("clicked BO7") and logged("click heard on BO7"))
click(s, 1, true); check("click on the chosen tab: stays", #s._operators == 52)
click(s, 2, true); check("click on BO6: BO6", #s._operators == 72)

-- built again: BO7, equipped BO6 operator -> first BO7 operator
equipped = key("bo6_3"); shuffle_tile = false
pictures_on = false   -- no picture: the text instead
local s2 = open_screen(list(52, 72)); tick(1)
check("equipped BO6: opens on BO6", #s2._operators == 72 and s2[GRID].children == 72 and logged("equipped operator is on the BO6 tab"))
check("equipped BO6: focus on that operator", s2[GRID].focus.x == 2 and s2[GRID].focus.y == 0)
stick(0); stick(-0.8); check("equipped BO6: stick to BO7", #s2._operators == 52); tick(3)
local h2 = header_of(s2)
check("tabs: BO + the number in colour", h2.kids[2].kids[1].text == "BO" and h2.kids[2].kids[3].text == "7" and h2.kids[3].kids[3].text == "6" and h2.kids[2].kids[3].color.b == 1 and h2.kids[2].kids[3].color.g < 0.4 and h2.kids[3].kids[3].color.g == 0.5 and h2.kids[2].kids[1].color.g == 1 and h2.kids[2].place[5] == 40 and h2.kids[3].place[5] == 128)
check("each text drawn twice, 1 apart", #h2.kids[2].kids == 4 and h2.kids[2].kids[2].text == "BO" and h2.kids[2].kids[2].place[5] == 1 and h2.kids[2].kids[4].text == "7" and h2.kids[2].kids[4].place[5] == h2.kids[2].kids[3].place[5] + 1)
check("bold font", h2.kids[2].kids[1].font == "bold")
check("no picture: logged", logged("no tab picture, text shown"))
pictures_on = true
stick(0); stick(0.8); check("a header switches its own screen only", #s2._operators == 72 and #s._operators == 72)
check("stick values logged", logged("right stick at 0.8") and logged("right stick at 0.0"))

-- where the game's own tabs are on: left alone
game_tabs_on = true
local s3 = open_screen(list(3, 3)); tick(2)
check("game tabs on: left alone", #s3._operators == 6 and header_of(s3) == nil and logged("the game's own tabs are on: left alone"))
game_tabs_on = false

-- loaded again: the header built before still switches, once
newest = s2; top_menu = s2.parent.parent; dofile(MOD_FILE); tick(2); stick(0); stick(0.8)
check("loaded again: one switch", #s2._operators == 52)
check("no errors", not logged("ERROR"))
check("header line never the whole header", h.kids[4].place and h.kids[4].place[8] == 34)
-- back from the skin screen (ItemDetails): the tab it was opened from, once
equipped = key("bo7_2")
local s5 = open_screen(list(52, 72)); tick(1); click(s5, 2, true)
s5[GRID].in_focus = { _operatorInfo = s5._operators[10] }
local wanted = s5._operators[10].ref
MenuBuilder.BuildRegisteredType(key("0x2bf79e19a8b0091c"), {})
check("skin screen opened from BO6: noted", logged("skin screen opened from the BO6 tab"))
local s6 = open_screen(list(52, 72)); tick(1)
check("back from the skin screen: BO6 tab", #s6._operators == 72 and header_of(s6).kids[3].alpha == 1)
local want_place; for i, o in ipairs(s6._operators) do if o.ref == wanted then local e = shuffle_tile and 1 or 0; want_place = { x = (i - 1 + e) % 13, y = math.floor((i - 1 + e) / 13) } end end
check("back from the skin screen: focus on that operator", want_place ~= nil and s6[GRID].focus.x == want_place.x and s6[GRID].focus.y == want_place.y)
check("noted with its operator", logged("skin screen opened from the BO6 tab, on an operator"))
local s7 = open_screen(list(52, 72)); tick(1)
check("operator screen opened again: BO7", #s7._operators == 52)
local s8 = open_screen(list(52, 72)); tick(1); s8[GRID].in_focus = nil; MenuBuilder.BuildRegisteredType(key("0x2bf79e19a8b0091c"), {})
local s9 = open_screen(list(52, 72)); tick(1)
check("skin screen from BO7: back on BO7", #s9._operators == 52)
check("no operator in focus: the usual focus", s9[GRID].focus ~= nil)
-- a redraw that fails: the whole list back, no tabs on that screen
local s4 = open_screen(list(4, 4)); s4[GRID].fail = true; tick(1)
check("failed redraw: whole list back", #s4._operators == 8 and s4[GRID].children == 8 and logged("ERROR while redrawing, tabs off for this screen"))
check("failed redraw: header hidden", header_of(s4).visible == false)
stick(0); stick(0.8); tick(2)
check("failed redraw: stick and timer leave it alone", #s4._operators == 8)
equipped = nil; local s10 = open_screen(list(52, 72)); tick(1); check("no equipped operator: BO7", #s10._operators == 52)
equipped = key("somebody"); s10 = open_screen(list(52, 72)); tick(1); check("equipped operator not in the list: BO7", #s10._operators == 52)
equipped = key("bo6_3"); s10 = open_screen(list(5, 0)); tick(1); check("BO6 Operators off: list untouched", #s10._operators == 5 and header_of(s10) == nil)
out:close()
