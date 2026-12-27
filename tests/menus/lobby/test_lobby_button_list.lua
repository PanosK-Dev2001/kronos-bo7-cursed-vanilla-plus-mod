-- Offline test for cursed_vanilla_plus_lobby_button_list_post.lua (with the fix runner).
local out = io.open(OUT_FILE, "w"); local function say(t) out:write(t.."\n") out:flush() end
local function check(n, ok) say((ok and "PASS " or "FAIL ")..n) end
local RUNNER = MOD_FILE:gsub("[^\\/]+$", "cursed_vanilla_plus_menu_fixes_loader_post.lua")
local names = {}; local function key(t) t = t:lower(); names[t] = names[t] or setmetatable({}, {__tostring=function() return "xhash: "..t end}); return names[t] end
CLUA = { PushXHash = key }
local lines = {}; CursedVanillaPlusMenuLog = { add_line = function(t) lines[#lines+1] = t; say("   log: "..t) end }
local timers = {}
local function element()
  local e = { kids = {}, handlers = {} }
  function e.Wait(self) local w = {}; timers[#timers+1] = w; return w end
  function e.addElement(self, k) k.parent = self; self.kids[#self.kids+1] = k end
  function e.getParent(self) return self.parent end
  function e.SetAnchorsAndPosition(self, ...) self.place = { ... } end
  function e.setText(self, t) self.text = t end; function e.SetFontSize(self, s) self.size = s end
  function e.SetDefaultFocusFlag(self, f) self.default_flag = f end
  function e.DisableAll(self) self._isAllDisabled = true; self.offs = (self.offs or 0) + 1 end; function e.EnableAll(self) self._isAllDisabled = false end
  function e.SetButtonDisabled(self, d) self.disabled = d end; function e.SetHandleMouse(self, m) self.mouse = m end; function e.SetAlpha(self, a) self.alpha = a end
  function e.IsVisible(self) return not self.invisible end
  function e.getFirstChild(self) return self.kids[1] end
  function e.getAllFocusedChildren(self, l) l = l or {}; for _, k in ipairs(self.kids) do if k.focused then l[#l+1] = k else k:getAllFocusedChildren(l) end end; return l end
  function e.addEventHandler(self, n, f) self.handlers[n] = f end
  return e
end
local root = element()
local open_screens = {}
LUI = { UIElement = { new = element }, GetRoot = function() return root end, FlowManager = { IsInStack = function(s) return open_screens[s] == true end } }
local selected, first
ACTIONS = { [key"0x64668e5bfbaf4efc"] = function(page, b) first = { page, b } end, [key"0xe421f7cd8120e08d"] = function(b, player) selected = { b, player }; if b.is_list then for _, r in ipairs(b.kids) do if r.is_you and not b.stuck then r.focused = true end end end end }
FocusType = { Active = "active" }
local clock = 1000; Engine = { [key"0x06991337ae950f99"] = function() clock = clock + 7; return clock end }
MAINMENUTABS = { [key"0x5ece094f00432c2d"] = function() return false end }
local function tick(n) for _ = 1, n or 1 do local now = timers; timers = {}; for _, w in ipairs(now) do if w.onComplete then w.onComplete() end end end end
local LOBBY, PART, TABS, PLAY, SM = key"0x89e9918304f5ed42", key"0xa4b3acf19c88894f", key"0xd92753ef0779b5cd", key"0x7b4082f076a1aac5", key"0x7440db132e41f482"
local PANEL, BUTTON, LABEL, PRESS = key"0xee20bb189595aaaf", key"0x5347348e83c176eb", key"0x39f7fcec8fcb623d", key"0xe7eefe998522ec88"
local MP = key"0x5bf324ba3f71422a"
local MATCH, MPAGE, PLAYERS = key"0x5581b8d8a3324627", key"0xfa33f32901703730", key"0x48c322a0c381e5de"
local zombies, weapons_off = true, true; GameModesUtils = { [key"0x589367a5b3c4aa7f"] = function() return zombies end }
local break_button = false
local party, opened = element(), nil
local function routes() return { up = party, right = function() end, left = function() end } end
MenuBuilder = { BuildRegisteredType = function(t, o)
  if t == BUTTON and break_button then error("broken") end
  local e = element(); e.type = t
  if t == BUTTON then e[LABEL] = element() end
  if t == PLAY then e[SM] = element(); e[SM].place = "game"; e[SM].navigation = routes(); e[PANEL] = element(); e[PANEL].place = "game" end
  if t == MPAGE then e[SM] = element(); e[SM].place = "game"; e[SM].invisible = true; local list = element(); list.list = element(); list.list.is_list = true; e[PLAYERS] = list; e:addElement(list); list:addElement(list.list)
    list.GetFocusableContainer = function(self) return self.list end; list.list.navigation = { left = function(_, from) return list.goes_to or list.list end } end
  if t == LOBBY or t == MP or t == MATCH then e[PART] = element(); e[PART][TABS] = element(); e[PART][TABS].place = "game"; e:addElement(e[PART])
    e[PART]._tabsData = { { id = key"0xplay" }, { id = key"0x422b75235c38fd23" }, { id = key"0x6f5877a0229c03a2" }, { id = key"0x3744606a3e0acbbc" } }
    local off = t == MATCH and weapons_off
    e[PART][TABS].GetTabElementById = function(self, id) return { IsEnabled = function() return not (id == key"0x422b75235c38fd23" and off and not self.all_on) end } end
    if t == MATCH then e.page = MenuBuilder.BuildRegisteredType(MPAGE, o); e[PART]:addElement(e.page); e[PART].activeTabWidget = e.page end
    e[PART].FocusTabByID = function(self, id, focus) opened = { self, id, focus }; return id ~= key"0x3744606a3e0acbbc" or not self.no_career end
    if t == LOBBY then e.page = MenuBuilder.BuildRegisteredType(PLAY, o); e[PART]:addElement(e.page); e[PART].activeTabWidget = e.page end end
  return e end }
-- A lobby built before the hook: the game's own.
local early = MenuBuilder.BuildRegisteredType(LOBBY, { controllerIndex = 0 }); root:addElement(early)
assert(loadfile(MOD_FILE))(); local pressed_by
CursedVanillaPlusLobbyButtons["cvp options"] = { text = "CVP OPTIONS", on_press = function(p) pressed_by = p end }
assert(loadfile(RUNNER))(); tick(4)
check("early lobby left alone", early[PART][TABS].place == "game" and early.page[SM].place == "game")
local function open_lobby() local l = MenuBuilder.BuildRegisteredType(LOBBY, { controllerIndex = 0 }); root:addElement(l); return l end
local l = open_lobby(); local p = l.page
local function top(w) return w.place[7] end; local function bottom(w) return w.place[8] end
check("tabs gone at once", bottom(l[PART][TABS]) < 0 and bottom(l[PART][TABS]) - top(l[PART][TABS]) == 80)
check("four buttons", #p.kids == 4)
local order = {}; for i, b in ipairs(p.kids) do order[i] = b[LABEL].text end
check("bumpers off at once, nothing else selected", l[PART][TABS]._isAllDisabled == true and selected == nil)
check("order", table.concat(order, ",") == "WEAPONS,OPERATORS,CAREER,CVP OPTIONS")
local all = { p[SM], p.kids[1], p.kids[2], p.kids[3], p.kids[4] }
local ok = top(all[1]) == 140; for i = 2, 4 do ok = ok and top(all[i]) - bottom(all[i-1]) == (i == 2 and 30 or 22) end; check("one below the other", ok)
local same = true; for _, b in ipairs(all) do same = same and b.place[5] == 90 and b.place[6] == 520 end; check("same left edge and width", same)
check("room for the decorations of SELECT MATCH", top(p[SM]) - 37 >= 88 and bottom(p[SM]) - top(p[SM]) == 89)
check("challenges below CAREER, same size", top(p[PANEL]) + 21 >= bottom(all[4]) + 40 and p[PANEL].place[6] - p[PANEL].place[5] == 424 and bottom(p[PANEL]) - top(p[PANEL]) == 360)
check("CVP OPTIONS between NEXT and VOICE, same size as the others", top(all[5]) >= top(p[PANEL]) + 411 + 25 and bottom(all[5]) + 9 + 25 <= 1020 and bottom(all[5]) - top(all[5]) == 46 and all[5][LABEL].size == 33 and all[4][LABEL].size == 33)
local nav = true; for i = 1, 5 do nav = nav and all[i].navigation.up == (all[i-1] or all[i]) and all[i].navigation.down == (all[i+1] or all[i]) end
check("controller goes through the list, past the challenges; up from the top and down from the bottom stay", nav)
tick(3); check("stays so", all[5].navigation.up == all[4] and all[1].navigation.up == all[1])
p[SM].navigation = routes(); tick()
check("linked again when the game rewrites it", p[SM].navigation.up == p[SM] and p[SM].navigation.down == all[2] and all[2].navigation.up == p[SM])
for i, id in ipairs({ "0x422b75235c38fd23", "0x6f5877a0229c03a2", "0x3744606a3e0acbbc" }) do
  opened = nil; all[i+1].handlers[PRESS](all[i+1], { controller = 0 })
  check("opens page "..i, opened and opened[1] == l[PART] and opened[2] == key(id) and opened[3] == "active") end
all[5].handlers[PRESS](all[5], { controller = 2 }); check("CVP OPTIONS gets the player", pressed_by == 2)
all[5].handlers[PRESS](all[5], {}); check("no player in the event: the lobby's", pressed_by == 0)
-- CAREER: its row selected once its animation is done
local ROW = key"0x9bb14b296de16337"
local career = element(); career.id = key"0x3744606a3e0acbbc"; career[ROW] = element(); l[PART]:addElement(career); l[PART].activeTabWidget = career
selected = nil; all[4].handlers[PRESS](all[4], { controller = 1 }); check("CAREER: nothing selected at once", selected == nil)
tick(); check("CAREER: its row selected after the wait", selected and selected[1] == career[ROW] and selected[2] == 1)
career.parent = nil; selected = nil; all[4].handlers[PRESS](all[4], {}); tick(); check("CAREER closed before the wait: nothing", selected == nil)
l[PART].activeTabWidget = p; selected = nil; all[3].handlers[PRESS](all[3], {}); tick(); check("OPERATORS: no row selected by us", selected == nil)
-- CVP OPTIONS opens a screen of its own: back from it, its button is selected
local SETTINGS = key"0x62fef28ef5004504"
CursedVanillaPlusLobbyButtons["cvp options"].screen = "0x62fef28ef5004504"
selected, first = nil, nil; p[SM].default_flag = nil
all[5].handlers[PRESS](all[5], { controller = 0 }); check("CVP OPTIONS: its button will be selected first", first and first[1] == p and first[2] == all[5] and p[SM].default_flag == false and selected == nil)
open_screens[SETTINGS] = true; tick(2); check("CVP OPTIONS: nothing while its screen is open", selected == nil)
open_screens[SETTINGS] = nil; tick(); check("CVP OPTIONS: back on the same page, its button selected", selected and selected[1] == all[5] and selected[2] == 0)
selected = nil; tick(2); check("CVP OPTIONS: only once", selected == nil)
all[5].handlers[PRESS](all[5], { controller = 0 }); open_screens[SETTINGS] = true; tick()
open_screens[SETTINGS] = nil; local pb = MenuBuilder.BuildRegisteredType(PLAY, { controllerIndex = 0 }); l[PART]:addElement(pb)
check("CVP OPTIONS: page built again, its new button selected", selected and selected[1] == pb.kids[4] and pb[SM].default_flag == false)
selected = nil; tick(2); check("CVP OPTIONS: built again, only once", selected == nil)
all[5].handlers[PRESS](all[5], {}); tick(12); selected = nil
local pc = MenuBuilder.BuildRegisteredType(PLAY, { controllerIndex = 0 }); l[PART]:addElement(pc); check("CVP OPTIONS: screen never opened, forgotten", selected == nil)
l.page = pc
l[PART].no_career = true; all[4].handlers[PRESS](all[4], {}); check("a page the game switched off: in the log", lines[#lines]:find("ERROR: CAREER did not open", 1, true))
local mp = MenuBuilder.BuildRegisteredType(MP, {}); check("Multiplayer keeps its tabs", mp[PART][TABS].place == "game")
-- another page is open: no bumpers there either
check("bumpers off in the lobby", l[PART][TABS]._isAllDisabled == true)
p.parent = nil; tick(2); check("bumpers off on WEAPONS too", l[PART][TABS]._isAllDisabled == true)
l[PART][TABS]:EnableAll(); tick(); check("switched on by the game: off again", l[PART][TABS]._isAllDisabled == true)
-- back from another page: the game builds the PLAY page again in the same lobby
l[PART][TABS].previousTabIndex = 2
local p2 = MenuBuilder.BuildRegisteredType(PLAY, { controllerIndex = 0 }); l[PART]:addElement(p2)
check("back from OPERATORS: its button selected", selected[1] == p2.kids[2] and selected[2] == 0 and first[1] == p2 and first[2] == p2.kids[2] and p2[SM].default_flag == false)
check("bumpers off with the page", l[PART][TABS]._isAllDisabled == true)
l[PART].activeTabWidget = p2; tick(2)
selected = nil; l[PART][TABS].previousTabIndex = 0; MenuBuilder.BuildRegisteredType(PLAY, { controllerIndex = 0 }); check("from the lobby itself: SELECT MATCH", selected == nil)
l[PART][TABS].previousTabIndex = 1; local fresh = open_lobby(); check("a new lobby: SELECT MATCH", selected == nil and fresh[PART][TABS]._isAllDisabled == true)
check("PLAY page built again", #p2.kids == 4 and p2.kids[1].navigation.up == p2[SM] and bottom(l[PART][TABS]) < 0)
-- the early lobby gets its PLAY page again after the hook
local p3 = MenuBuilder.BuildRegisteredType(PLAY, {}); early[PART]:addElement(p3); tick()
check("lobby built before the hook: tabs go with the buttons", bottom(early[PART][TABS]) < 0 and #p3.kids == 4)
-- the lobby of a match about to begin
local function open_match() local m = MenuBuilder.BuildRegisteredType(MATCH, { controllerIndex = 0 }); root:addElement(m); return m end
local m = open_match(); local mp = m.page; local w, o, c = mp.kids[2], mp.kids[3], mp.kids[4]; local list = mp[PLAYERS].list
check("match lobby: three buttons, no tabs, no bumpers", #mp.kids == 4 and w[LABEL].text == "WEAPONS" and o[LABEL].text == "OPERATORS" and c[LABEL].text == "CAREER" and bottom(m[PART][TABS]) < 0 and m[PART][TABS]._isAllDisabled)
check("match lobby: same places", top(w) == 140 and top(o) == 208 and top(c) == 276 and mp[SM].place == "game")
check("match lobby: WEAPONS grey at once, the others not", w.alpha == 0.35 and w.disabled == true and w.mouse == false and o.alpha == nil and c.disabled == nil)
opened = nil; w.handlers[PRESS](w, {}); check("grey WEAPONS does nothing", opened == nil)
o.handlers[PRESS](o, {}); check("match lobby: OPERATORS opens", opened[1] == m[PART] and opened[2] == key"0x6f5877a0229c03a2")
tick(2); check("controller: grey one skipped, top and bottom stay, right to the players, left to us", o.navigation.up == o and o.navigation.down == c and c.navigation.down == c and o.navigation.right == list and list.navigation.left(list, list) == o)
local elsewhere = element(); mp[PLAYERS].goes_to = elsewhere; check("left goes where the game wants when it has a place", list.navigation.left(list, list) == elsewhere)
mp[SM].invisible = false; mp[SM].navigation = { up = list, right = function() end }; tick()
check("box of the match shown: below our buttons", c.navigation.down == mp[SM] and mp[SM].navigation.up == c and mp[SM].navigation.down == mp[SM] and o.navigation.up == o and o.navigation.right == mp[SM].navigation.right)
tick(2); m[PART][TABS].all_on = true; tick(); check("the game switches WEAPONS on: usable and linked", w.alpha == 1 and w.disabled == false and w.mouse == true and o.navigation.up == w and w.navigation.up == w and c.navigation.down == mp[SM])
m[PART][TABS].all_on = nil; m[PART][TABS].previousTabIndex = 2; selected = nil
local mp2 = MenuBuilder.BuildRegisteredType(MPAGE, { controllerIndex = 0 }); m[PART]:addElement(mp2)
check("match lobby: back from OPERATORS selects it", selected and selected[1] == mp2.kids[3] and mp2.kids[2].disabled == true)
check("the first lobby keeps its own", #p2.kids == 4 and p2.kids[1].disabled == nil)
weapons_off = false; local free = open_match(); tick(); check("WEAPONS tab on: not grey", free.page.kids[2].disabled == nil and free.page.kids[3].navigation.up == free.page.kids[2]); weapons_off = true
zombies = false; local mpl = open_match(); check("Multiplayer keeps its match lobby", mpl[PART][TABS].place == "game" and #mpl.page.kids == 1); zombies = true
break_button = true; local bm = open_match(); tick(2); check("match lobby broken: the tabs stay", bm[PART][TABS].place == "game" and not bm[PART][TABS]._isAllDisabled and #bm.page.kids == 1); break_button = false
-- our buttons can't be built: everything as the game has it
break_button = true; local l4 = open_lobby(); tick(2)
check("broken: the game's page and tabs", l4[PART][TABS].place == "game" and l4.page[SM].place == "game" and l4.page[PANEL].place == "game" and #l4.page.kids == 0)
check("broken: the tabs taken last are back", top(early[PART][TABS]) == 8 and early[PART][TABS]._isAllDisabled == false)
break_button = false; local l5 = open_lobby(); tick()
check("works again", bottom(l5[PART][TABS]) < 0 and #l5.page.kids == 4)
local errors = 0; for _, t in ipairs(lines) do if t:find("ERROR", 1, true) then errors = errors + 1 end end; check("only the three expected errors", errors == 3)
out:close()
