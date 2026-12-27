-- Offline test for cursed_vanilla_plus_lobby_cvp_options_post.lua (with the fix runner), on example builds (tests/test_data/bo6_zombie_builds_example.json).
local out = io.open(OUT_FILE, "w"); local function say(t) out:write(t.."\n") out:flush() end
local function check(n, ok) say((ok and "PASS " or "FAIL ")..n) end
local RUNNER = MOD_FILE:gsub("[^\\/]+$", "cursed_vanilla_plus_menu_fixes_loader_post.lua")
local LOBBY = MOD_FILE:gsub("[^\\/]+$", "cursed_vanilla_plus_lobby_button_list_post.lua")
local names = {}; local function key(t, kind) t = (kind or "x")..t:lower(); names[t] = names[t] or setmetatable({}, {__tostring=function() return "xhash: "..t end}); return names[t] end
local function asset(t) return key(t, "a") end
CLUA = { PushXHash = function(t) return key(t) end, PushXHashAsset = asset }
local lines = {}; CursedVanillaPlusMenuLog = { add_line = function(t) lines[#lines+1] = t; say("   log: "..t) end }
local timers = {}
local function element()
  local e = { kids = {}, handlers = {} }
  function e.Wait(self) local w = {}; timers[#timers+1] = w; return w end
  function e.addElement(self, k) k.parent = self; self.kids[#self.kids+1] = k end
  function e.getParent(self) return self.parent end
  function e.SetDefaultFocusFlag(self, f) self.default_flag = f end
  function e.SetAnchorsAndPosition(self, ...) self.place = { ... } end
  function e.SetRGB(self, c) self.color = c end; function e.SetAlpha(self, a) self.alpha = a end
  function e.setText(self, t) self.text = t end; function e.SetFont() end; function e.SetFontSize() end; function e.SetAlignment() end
  function e.addEventHandler(self, n, f) self.handlers[n] = f end
  return e
end
local root = element()
local stack, memory = {}, { menuIndex = 4, selectedOption = "brightness", activeTabIndex = 2, activeSubTabIndexByTabIndex = { [4] = 2 } }
local old_subtabs = memory.activeSubTabIndexByTabIndex
LUI = { UIElement = { new = element }, UIText = { new = element }, UIImage = { new = element }, GetRoot = function() return root end, Alignment = { Left = 1 },
  FlowManager = { GetPerControllerPersistentData = function() return memory end, IsInStack = function(n) return stack[n] == true end } }
FONT_HANDLE = { PrimaryBold = "bold" }
-- As the game: a field asked for by plain name is found under its hash.
local plain = { id = "0x08b72e07b55c3ac0", name = "0xc4bcadba8e631b86", type = "0xa79439ef7bfa9c2d" }
XHash = { SetAutoXHashMetatable = function(t) return setmetatable(t, { __index = function(s, k) return plain[k] and rawget(s, key(plain[k])) end }) end }
local function tick(n) for _ = 1, n or 1 do local now = timers; timers = {}; for _, w in ipairs(now) do if w.onComplete then w.onComplete() end end end end

local dvars, refuse = {}, nil
xhashdvar = function(n) return n end
Dvar = { GetDvarString = function(n) return dvars[n] end, SetDvarString = function(n, v) if n ~= refuse then dvars[n] = v end end }
local function dname(i) return i == 0 and "kronos_bo6_zmb" or "kronos_bo6_zmb"..i end
local f = io.open((OUT_FILE:gsub("[^/\\]*$", "")).."bo6_zombie_builds_example.json"); local text = f:read("*a"); f:close()
for i = 0, 39 do dvars[dname(i)] = text:match('"builds'..(i == 0 and "" or i)..'": "([^"]*)"') or "" end
for i = 0, 39 do dvars[dname(i)] = dvars[dname(i)]:gsub("cvp%w+=%d;", "") end
local function builds() local t = {}; for i = 0, 39 do for e in dvars[dname(i)]:gmatch("[^;]+") do if not e:find("^cvp") then t[#t+1] = e end end end return table.concat(t, ";") end
local before = builds(); check("test data has builds", #before > 5000)
KronosBo6ZombieBuilds = {}

-- The game's settings screen, as read in the public copy.
local ID, NAME, LIST, LISTFN = key"0x08b72e07b55c3ac0", key"0xc4bcadba8e631b86", key"0xde7843f98867b161", key"0xae7778960a1afa85"
local LISTPAGES, BYID, GETPAGE, ROW, ALLOWED = key"0x8efe237d7efb0f68", key"0x907ea00bf5887c1f", key"0xfec7d49c20195a9e", key"0xe7686f7a9907efd8", key"0x9f6c4b08602983fb"
local unknown_row_asked = 0
OPTIONS = {
  [LISTPAGES] = function() return { { [ID] = asset"0x1" }, { [ID] = asset"0x2" } } end,
  [BYID] = function() return { [asset"0x1"] = { index = 1 }, [asset"0x2"] = { index = 2 } } end,
  [GETPAGE] = function(_, id) return { [ID] = id, game = true } end,
  [ROW] = function(id) if id == asset"0x6376700000000001" then unknown_row_asked = unknown_row_asked + 1 end return { game = id } end,
  [ALLOWED] = function(id) return { game = id } end,
}
local SCREEN = key"0x62fef28ef5004504"
local opened
local focus_first, focus_now
ACTIONS = { [key"0x8ae007e284e3fc26"] = function(player, page, shortcut, hide, refresh) opened = { player, page, shortcut, hide, refresh } end,
  [key"0x64668e5bfbaf4efc"] = function(page, b) focus_first = b end, [key"0xe421f7cd8120e08d"] = function(b) focus_now = b end }
local built_list, built_map
local function screen_opens() stack[SCREEN] = true; MenuBuilder.BuildRegisteredType(SCREEN, {}); return built_list, built_map end

local PLAY, SM = key"0x7b4082f076a1aac5", key"0x7440db132e41f482"
local party_list = element()
MenuBuilder = { BuildRegisteredType = function(t, o) local e = element(); e.type = t; e.options = o
  if t == key"0x5347348e83c176eb" then e[key"0x39f7fcec8fcb623d"] = element() end
  if t == SCREEN then built_list, built_map = OPTIONS[LISTPAGES](0), OPTIONS[BYID](0) end
  if t == PLAY then e[SM] = element(); e[SM].navigation = { up = party_list, right = function() return party_list end, left = function() end } end
  return e end }
FocusType = { Active = 1 }; assert(loadfile(LOBBY))(); assert(loadfile(MOD_FILE))(); assert(loadfile(RUNNER))(); tick(3)
local function open_lobby() local s = MenuBuilder.BuildRegisteredType(PLAY, { controllerIndex = 0 }); root:addElement(s); return s end
local s = open_lobby()
check("four buttons", #s.kids == 4)
local b = s.kids[4]
check("game button", b.type == key"0x5347348e83c176eb" and b.options.controllerIndex == 0)
check("text", b[key"0x39f7fcec8fcb623d"].text == "CVP OPTIONS" and #b.kids == 0); check("below SELECT MATCH and CAREER", b.place[7] > s[SM].place[8] and b.place[7] > s.kids[3].place[8])
local sm = s[SM]
check("controller: down from CAREER", s.kids[3].navigation.down == b); check("last of the list: down stays", b.navigation.down == b)
check("up and right go on", b.navigation.up == s.kids[3] and b.navigation.right == sm.navigation.right)
tick(3); check("still linked, no loop", sm.navigation.down == s.kids[1] and b.navigation.up == s.kids[3])
sm.navigation = { up = party_list, right = function() end }; tick(); check("linked again when the game rewrites it", sm.navigation.up == sm and sm.navigation.down == s.kids[1] and s.kids[1].navigation.up == sm and b.navigation.up == s.kids[3])
check("same size as the list", b.place[6] - b.place[5] == 430 and b.place[8] - b.place[7] == 46); check("selected look left to the game", b.handlers[key"0x51573f49a6333a48"] == nil)
check("nothing written", builds() == before and dvars[dname(39)] == "")
-- normal settings before
check("game's settings untouched", #OPTIONS[LISTPAGES](0) == 2)
-- press
local press = key"0xe7eefe998522ec88"
check("passing over the button opens nothing", b.handlers[key"0xb0a3c7cac3e03af5"] == nil and opened == nil)
b.handlers[press](b, { controller = 0 })
local PAGE = asset"0x63767000000000ff"
check("opens our page", opened and opened[1] == 0 and opened[2] == PAGE and opened[3] == true and opened[4] == true)
tick(2)
local list, map = screen_opens()
check("our page added last", #list == 3 and list[3][ID] == PAGE and map[PAGE].index == 3 and list[3].index == 3 and map[asset"0x1"].index == 1)
check("drawer while open: not listed", #OPTIONS[LISTPAGES](0) == 2 and OPTIONS[BYID](0)[PAGE] == nil)
check("screen built again (back from a popup): still there", #(screen_opens()) == 3)
check("the game's own preparing gets all pages", #OPTIONS[LISTPAGES](0, {}) == 2)
check("screen starts at our page", memory.menuIndex == 3 and memory.selectedOption == nil)
local title = OPTIONS[GETPAGE](0, PAGE); check("title", title[NAME]() == "CVP OPTIONS"); check("other page: the game's", OPTIONS[GETPAGE](0, asset"0x1").game)
local groups = OPTIONS[list[3][LISTFN]](0); local items = groups[1][LIST][1][LIST]
check("heading, not UNAVAILABLE", groups[1][LIST][1].name == "Cursed Vanilla Plus Options")
check("four rows", #items == 4)
local function row_at(place) return OPTIONS[ALLOWED](items[place][key"0x7228576e3216368b"], 0) end
-- 1 = armor, 2 = HUD, 3 = Wunderfizz, 4 = zombie drops, wherever the page shows them.
local NAMES = { "Armor - CVP rework in Standard", "HUD - CVP rework in Standard", "Wunderfizz - CVP rework in Standard", "Zombie drops - CVP rework in Standard" }
local function row(n) for place = 1, #items do local r = row_at(place); if r.name == NAMES[n] then return r end end error("no row "..NAMES[n]) end
check("order: HUD, armor, Wunderfizz, drops", row_at(1).name == NAMES[2] and row_at(2).name == NAMES[1] and row_at(3).name == NAMES[3] and row_at(4).name == NAMES[4])
check("row ids", row(1).id ~= row(2).id and row(2).id ~= row(3).id and row(1).id ~= row(3).id and row(4).id ~= row(1).id and row(4).id ~= row(2).id and row(4).id ~= row(3).id and OPTIONS[ROW](row(2).id).name == NAMES[2])
check("kind", row(1).type == "ToggleButton")
check("other rows: the game's", OPTIONS[ROW](asset"0x5").game == asset"0x5" and unknown_row_asked == 0)
local function value(n) return row(n)[key"0x7ce4fd9430e80cea"](0) end
local function change(n, v) return row(n)[key"0x6568640b035a56df"](0, v) end
check("all Off at first", value(1) == 1 and value(2) == 1 and value(3) == 1)
change(2, 2); check("HUD On alone", value(2) == 2 and value(1) == 1); check("remembered", dvars[dname(39)] == "cvphud=1;")
change(1, 2); check("armor On too", value(1) == 2 and value(2) == 2); change(2, 1); check("HUD Off alone", value(1) == 2 and value(2) == 1)
check("builds untouched", builds() == before); check("Kronos told to read again", KronosBo6ZombieBuilds.stale)
refuse = dname(38); local kept = dvars[dname(38)]
change(1, 1); tick(3); check("refused: nothing changed, the choice waits", dvars[dname(38)] == kept and value(1) == 1)
refuse = nil; tick(); check("written when the game takes it", dvars[dname(38)] == "cvpnoarmor=0;" and dvars[dname(39)] == "cvphud=0;"); change(1, 2)
-- close
memory.menuIndex, memory.selectedOption, memory.activeTabIndex = 1, "ours", 1
tick(3); check("still open", memory.menuIndex == 1)
stack[SCREEN] = nil; tick(3)
check("after: the game's pages again", #OPTIONS[LISTPAGES](0) == 2)
check("after: place in the settings put back", memory.menuIndex == 4 and memory.selectedOption == "brightness" and memory.activeTabIndex == 2 and memory.activeSubTabIndexByTabIndex == old_subtabs)
-- does not open
b.handlers[press](b, {}); tick(12); check("did not open: normal again", #OPTIONS[LISTPAGES](0) == 2 and memory.menuIndex == 4)
-- new lobby
local s2 = open_lobby(); tick(); check("new lobby: its own buttons", #s2.kids == 4 and s2[SM].navigation.down == s2.kids[1]); check("still On", value(1) == 2)
-- our entries between builds and at the end
for i = 38, 39 do dvars[dname(i)] = "" end
local d0 = dvars[dname(0)]; local cut = d0:find(";"); dvars[dname(0)] = d0:sub(1, cut).."cvpnoarmor=1;"..d0:sub(cut+1)
change(1, 1); check("changed between builds", dvars[dname(0)] == d0:sub(1, cut).."cvpnoarmor=0;"..d0:sub(cut+1))
dvars[dname(0)] = d0.."cvpnoarmor=0;"; change(1, 2); check("changed at the end", dvars[dname(0)] == d0.."cvpnoarmor=1;" and builds() == before)
change(3, 2); check("Wunderfizz On alone, armor kept", value(3) == 2 and value(1) == 2 and dvars[dname(39)] == "cvpwunderfizz=1;")
change(3, 1); check("Wunderfizz Off again", value(3) == 1 and dvars[dname(39)] == "cvpwunderfizz=0;" and builds() == before); dvars[dname(39)] = ""
check("zombie drops Off at first", value(4) == 1); change(4, 2); check("zombie drops On alone, the others kept", value(4) == 2 and value(3) == 1 and value(1) == 2 and dvars[dname(39)] == "cvpdrops=1;")
change(4, 1); check("zombie drops Off again", value(4) == 1 and dvars[dname(39)] == "cvpdrops=0;" and builds() == before); dvars[dname(39)] = ""
-- the CVP unlocks: rows for the debug options page, on until turned off
do
  local unlocks = CursedVanillaPlusOptions.unlock_rows(); local ROW_ID, READ, CHANGE = key"0x7228576e3216368b", key"0x7ce4fd9430e80cea", key"0x6568640b035a56df"
  local function unlock(n) return OPTIONS[ALLOWED](unlocks[n][ROW_ID], 0) end
  check("two unlocks", #unlocks == 2 and unlock(1).name == "Unlock Rogue Run Rewards" and unlock(2).name == "Unlock Zombies Intel" and OPTIONS[ROW](unlocks[2][ROW_ID]).name == unlock(2).name)
  check("On at first, and as their default", unlock(1)[READ](0) == 2 and unlock(2)[READ](0) == 2 and unlock(1)[key"0x1230e315819fab00"] == 2 and row(1)[key"0x1230e315819fab00"] == 1)
  local is_on = CursedVanillaPlusOptions.is_on
  check("other files can ask", is_on("cvpintel") and is_on("cvproguerun") and not is_on("cvphud") and not is_on("nothing"))
  unlock(2)[CHANGE](0, 1); check("Intel Off alone, at once for other files", unlock(2)[READ](0) == 1 and not is_on("cvpintel") and is_on("cvproguerun") and dvars[dname(39)] == "cvpintel=0;")
  unlock(1)[CHANGE](0, 1); check("Rogue Run Off", not is_on("cvproguerun")); unlock(2)[CHANGE](0, 2); check("Intel On again", is_on("cvpintel") and dvars[dname(39)] == "cvpintel=1;" and builds() == before)
  unlock(1)[CHANGE](0, 2); dvars[dname(39)] = ""
  local group = CursedVanillaPlusOptions.new_group("HEADING", unlocks); check("a group has a heading and rows", group[NAME] == "HEADING" and group[LIST] == unlocks)
  for i = 38, 0, -1 do dvars[dname(i)] = dvars[dname(i)]:gsub("cvproguerun=%d;", "") end
end
-- Unlock Rogue Run Rewards: Off, On or Custom, with a switch per reward under Show More
do
  local ROW_ID, READ, CHANGE, KIND = key"0x7228576e3216368b", key"0x7ce4fd9430e80cea", key"0x6568640b035a56df", key"0xa79439ef7bfa9c2d"
  local SHOW_MORE, READ_AGAIN = key"0x80ce7405f2d5f2aa", key"0xb31d4cb9ba875453"
  local rows = CursedVanillaPlusOptions.unlock_rows_with_show_more()
  local children = rows[1][LIST]
  check("Show More on the Rogue Run row only, with eight switches", #rows == 2 and rows[1][SHOW_MORE] == true and #children == 8 and rows[2][LIST] == nil and rows[2][SHOW_MORE] == nil)
  local plain_rows = CursedVanillaPlusOptions.unlock_rows(); check("without Show More: the same two rows", plain_rows[1][ROW_ID] == rows[1][ROW_ID] and plain_rows[1][LIST] == nil)
  local function data(row) return OPTIONS[ALLOWED](row[ROW_ID], 0) end
  local main = data(rows[1])
  check("a choice of Off, On, Custom", main[KIND] == "Dropdown" and table.concat(main[key"0x4bc513f856980a8a"], " ") == "Off On Custom" and data(children[1])[KIND] == "ToggleButton")
  -- the rows on the screen: each shows a value, and setting one calls our function, as in the game
  local on_screen, events = {}, 0
  local function screen_row(row)
    local widget = { id = row[ROW_ID], _currentValue = data(row)[READ](0) }
    function widget.set(value) widget._currentValue = value; data(row)[CHANGE](0, value) end
    function widget.processEvent(_, event) events = events + 1; assert(event.name == READ_AGAIN and event.controllerIndex == 0 and events < 100); widget.set(data(row)[READ](0)) end
    on_screen[#on_screen + 1] = widget; return widget
  end
  local choice, switch = screen_row(rows[1]), {}
  for place, row in ipairs(children) do switch[place] = screen_row(row) end
  on_screen[#on_screen + 1] = { id = asset"0x5", processEvent = function() error("not our row") end }
  local menu = {}; OPTIONS.Menu = { GetOptionWidgets = function(m) assert(m == menu); return on_screen end }
  CursedVanillaPlusOptions.settings_window = { GetCurrentMenu = function() return menu end }
  local function shown() local t = {}; for place = 1, 8 do t[place] = switch[place]._currentValue - 1 end return ({ "Off", "On", "Custom" })[choice._currentValue] .. " " .. table.concat(t) end
  local function saved(entry) for i = 0, 39 do local v = (";" .. dvars[dname(i)]):match(";" .. entry .. "=([^;]*);"); if v then return v end end end
  local unlocked = CursedVanillaPlusOptions.is_reward_unlocked
  check("never touched: On, all switches on", shown() == "On 11111111" and unlocked("wonder weapons") and unlocked(nil))
  switch[6].set(1)
  check("one switch off: Custom by itself", shown() == "Custom 11111011" and saved("cvproguerun") == "2" and saved("cvproguemix") == "1,1,1,1,1,0,1,1")
  check("the box can ask per reward", not unlocked("wonder weapons") and unlocked("aether tools") and unlocked(nil))
  choice.set(1); check("Off: all switches off", shown() == "Off 00000000" and saved("cvproguerun") == "0" and not unlocked("aether tools") and not unlocked(nil))
  choice.set(3); check("Custom: the last mix is back", shown() == "Custom 11111011")
  choice.set(2); check("On: all switches on", shown() == "On 11111111" and saved("cvproguerun") == "1" and saved("cvproguemix") == "1,1,1,1,1,0,1,1")
  choice.set(1); switch[2].set(2); check("from Off, one switch on: Custom with only that one", shown() == "Custom 01000000" and saved("cvproguemix") == "0,1,0,0,0,0,0,0")
  switch[2].set(1); check("the last one off: Off by itself", shown() == "Off 00000000" and saved("cvproguerun") == "0")
  for place = 1, 8 do switch[place].set(2) end; check("all switched on: On by itself", shown() == "On 11111111" and saved("cvproguerun") == "1")
  check("the builds are untouched", builds() == before)
  OPTIONS.Menu.GetOptionWidgets = function() return {} end; switch[1].set(1); check("Show More closed: still saved", data(rows[1])[READ](0) == 3)
  CursedVanillaPlusOptions.settings_window = nil; data(children[1])[CHANGE](0, 2); check("no window: still saved", data(rows[1])[READ](0) == 2)
  for i = 0, 39 do dvars[dname(i)] = dvars[dname(i)]:gsub("cvprogue%w+=[%d,]*;", "") end
  tick()
end
-- the game starts again: the settings are empty (or not there) until Kronos has read its file
for _, absent in ipairs({ "", false }) do
  local file = {}; for i = 0, 39 do file[i] = dvars[dname(i)]; dvars[dname(i)] = absent or nil end
  CursedVanillaPlusOptions = nil; CursedVanillaPlusMenuFixes = nil; assert(loadfile(MOD_FILE))()
  tick(30); check("outside the lobby: no counting", CursedVanillaPlusOptions.lobby_checks == 0)
  local fix = CursedVanillaPlusMenuFixes["cvp options"]; local s3 = element(); s3[SM] = element(); s3[SM].navigation = {}; root:addElement(s3)
  fix.change_answers({ s3 }, nil, nil, {}); tick(2)
  local new_row = CursedVanillaPlusMenuFixes["cvp options: row"].own_answer(nil, asset"0x6376700000000001")
  new_row[key"0x6568640b035a56df"](0, 2)
  local empty = true; for i = 0, 39 do if (dvars[dname(i)] or "") ~= "" then empty = false end end
  check("too early: nothing written", empty); check("but the row shows it", new_row[key"0x7ce4fd9430e80cea"](0) == 2)
  for i = 0, 39 do dvars[dname(i)] = file[i] end; tick(2)
  local all = ""; for i = 0, 39 do all = all..dvars[dname(i)]..";" end
  check("written after the file was read, armor kept", all:find("cvphud=1;", 1, true) and not all:find("cvphud=0;", 1, true) and all:find("cvpnoarmor=1;", 1, true) and next(CursedVanillaPlusOptions.wanted) == nil)
  check("builds still untouched", builds() == before)
end
for i = 0, 39 do dvars[dname(i)] = "" end
CursedVanillaPlusOptions = nil; assert(loadfile(MOD_FILE))()
local s4 = element(); s4[SM] = element(); s4[SM].navigation = {}; root:addElement(s4); CursedVanillaPlusMenuFixes["cvp options"].change_answers({ s4 }, nil, nil, {}); tick(2)
CursedVanillaPlusMenuFixes["cvp options: row"].own_answer(nil, asset"0x6376700000000002")[key"0x6568640b035a56df"](0, 2)
check("no builds at all: waits first", dvars[dname(39)] == ""); tick(10); check("no builds at all: written after a while", dvars[dname(39)] == "cvpnoarmor=1;")
local errors = 0; for _, l in ipairs(lines) do if l:find("ERROR", 1, true) then errors = errors + 1 end end; check("only the two expected errors", errors == 2)
out:close()
