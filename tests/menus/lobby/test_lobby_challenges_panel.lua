-- Offline test for cursed_vanilla_plus_lobby_challenges_panel_post.lua, with the real fix runner beside it
local out = io.open(OUT_FILE, "w"); local function say(t) out:write(t.."\n") out:flush() end
local function check(n, ok) say((ok and "PASS " or "FAIL ")..n) end
local function H(n) return "X:" .. n:lower() end
CLUA = { PushXHash = H }
CursedVanillaPlusMenuLog = { add_line = function(t) say("   log: " .. t) end }
local timers = {}
local function new_timer() return { Wait = function() local t = {}; timers[#timers + 1] = t; return t end } end
LUI = { UIElement = { new = new_timer }, GetRoot = function() return { addElement = function() end } end }
local function tick(n) for _ = 1, n or 1 do local now = timers; timers = {}; for _, t in ipairs(now) do t.onComplete() end end end
local DAILY, WEEKLY, CARDS = H("0x54a9060fff3b97eb"), "weekly", "cards"
local condition = H("0xf6b62727dc4f49ec"); local function weekly_on() return true end
local in_match, zombies = false, true
CONDITIONS = { [condition] = weekly_on, [H("0x3f4ec3ecb1cadeb4")] = function() return in_match end }
GameModesUtils = { [H("0x589367a5b3c4aa7f")] = function() return zombies end }
local later, at_once = {}, false
WEAPON = { [H("0xe63f17cb67ff4bed")] = function(owner, f, ms) if at_once then f(owner) return "run", ms end later[#later + 1] = function() f(owner) end; return "run", ms end }
local function run_later() local now = later; later = {}; for _, f in ipairs(now) do f() end end
-- the panel as the game builds it (stock HUD Lua): pages put in a list later, box bottom = page height
local scale, row_count = 1, 4
local function new_row(i, top) return { getCurrentGlobalRect = function() return 100, (130 + 60 + i * 71) * scale, 500, (130 + 60 + (i + 1) * 71) * scale end } end
local function new_daily()
  local rows = {}; for i = 1, row_count do rows[i] = new_row(i - 1) end
  for i, r in ipairs(rows) do r.getNextSibling = function() return rows[i + 1] end end
  return { id = DAILY, rows = rows, getLocalRect = function() return 0, 0, 424, 430 end, [H("0x7214997f83f34938")] = { getFirstChild = function() return rows[1] end } }
end
local function new_panel()
  local panel = { id = H("0xee20bb189595aaaf"), calls = 0, added = 0 }
  function panel:addElement() self.added = self.added + 1 end
  panel[H("0x3fc85cd08d4bc988")] = { GetAnchorsAndPosition = function() return { left = 5, right = 435, top = 45.8, bottom = panel.bottom or 358.8 } end,
    getCurrentGlobalRect = function() return 89 * scale, (130 + 45.8) * scale, 519 * scale, (130 + (panel.bottom or 358.8)) * scale end }
  function panel:UpdateContainerHeight(page) self.calls = self.calls + 1; local _, t, _, b = page:getLocalRect(); self.bottom = math.abs(b - t) end
  WEAPON[H("0xe63f17cb67ff4bed")](panel, function(self)
    self.pages = { "daily" }
    if CONDITIONS[condition]() then self.pages[#self.pages + 1] = WEEKLY end
    self.pages[#self.pages + 1] = CARDS
    if self.breaks then error("game error") end
    self:UpdateContainerHeight(new_daily())
  end, 100)
  return panel
end
local TAB = H("0x7b4082f076a1aac5")
MenuBuilder = { BuildRegisteredType = function(t) if t == "fails" then error("x") end if t == H("0xee20bb189595aaaf") then return new_panel() end local p = new_panel(); return { [H("0xee20bb189595aaaf")] = p }, "second" end }
dofile(MOD_FILE)
dofile((MOD_FILE:gsub("[^\\/]+$", "cursed_vanilla_plus_menu_fixes_loader_post.lua"))); tick(2); timers = {}
local tab, second = MenuBuilder.BuildRegisteredType(TAB, {}); local panel = tab[H("0xee20bb189595aaaf")]
check("builder answers kept", second == "second" and panel ~= nil)
run_later()
check("weekly page left out, the others stay", #panel.pages == 2 and panel.pages[2] == CARDS)
check("the condition is the game's own again", CONDITIONS[condition] == weekly_on)
check("first time: right height at once, before any measuring", panel.bottom == 358)
tick(1); check("box ends as far under the rows as it starts above them (358)", math.abs(panel.bottom - 358.2) <= 1.5)
local calls = panel.calls; tick(20); check("then left alone", panel.calls == calls)
check("one timer", #timers == 1 and panel.added == 1)
panel:UpdateContainerHeight({ id = "cards", getLocalRect = function() return 0, 0, 424, 300 end }); check("another page: its own height", panel.bottom == 300)
tick(3); check("another page: checks stop", #timers == 0 and panel.bottom == 300)
panel:UpdateContainerHeight(new_daily()); check("daily again: right height at once", math.abs(panel.bottom - 358.2) <= 1.5)
panel:UpdateContainerHeight({ id = "cards", getLocalRect = function() return 0, 0, 424, 300 end }); panel:UpdateContainerHeight(new_daily()); check("quick there and back: still one timer", #timers == 1)
tick(2); row_count = 0; panel:UpdateContainerHeight(new_daily()); tick(5); check("rows not there yet: height kept", math.abs(panel.bottom - 358.2) <= 1.5)
row_count = 8; panel:UpdateContainerHeight(new_daily()); tick(2); check("many rows: never higher than the game's 430", panel.bottom == 430)
row_count, scale, timers = 4, 1.333, {}
local tab2 = MenuBuilder.BuildRegisteredType(TAB, {}); local panel2 = tab2[H("0xee20bb189595aaaf")]; run_later(); tick(2); check("scaled screen: same height", math.abs(panel2.bottom - 358.2) <= 1.5)
scale = 1; local mp = MenuBuilder.BuildRegisteredType("multiplayer tab", {})[H("0xee20bb189595aaaf")]; run_later(); tick(2)
check("Multiplayer: weekly page and height stay", #mp.pages == 3 and mp.bottom == 430)
local broken = MenuBuilder.BuildRegisteredType(TAB, {})[H("0xee20bb189595aaaf")]; broken.breaks = true
check("an error of the game passes on, the condition is put back", not pcall(run_later) and CONDITIONS[condition] == weekly_on)
local r, ms = WEAPON[H("0xe63f17cb67ff4bed")]({ id = "other" }, function() end, 70); check("other callers: passed on as they are", r == "run" and ms == 70)
-- once the weapon data is loaded the game runs the function at once, inside the build
at_once = true; timers = {}
local quick = MenuBuilder.BuildRegisteredType(TAB, {})[H("0xee20bb189595aaaf")]
check("pages put in during the build: right height from the start", math.abs(quick.bottom - 358.2) <= 1.5 and #quick.pages == 2)
tick(2); check("and still after the checks", math.abs(quick.bottom - 358.2) <= 1.5)
quick.bottom = 430; tick(3); check("something sets the box back to 430: corrected", math.abs(quick.bottom - 358.2) < 0.1)
at_once = false
WEAPON[H("0xe63f17cb67ff4bed")](quick, function(self) quick.again = CONDITIONS[condition]() end, 100); run_later()
check("pages put in again later: still no weekly page", quick.again == false)
-- the pause menu: the side menu builds the panel itself, by its type
local PANEL_TYPE = H("0xee20bb189595aaaf")
in_match, later, timers = true, {}, {}
local pause = MenuBuilder.BuildRegisteredType(PANEL_TYPE, {}); run_later()
check("pause menu: no weekly page", #pause.pages == 2 and pause.pages[2] == CARDS)
check("pause menu: right height at once", math.abs(pause.bottom - 358.2) <= 1.5); tick(3); check("pause menu: and after the checks", math.abs(pause.bottom - 358.2) <= 1.5)
check("pause menu: the condition is the game's own again", CONDITIONS[condition] == weekly_on)
zombies = false; local mp_pause = MenuBuilder.BuildRegisteredType(PANEL_TYPE, {}); run_later(); tick(2)
check("match lobby and pause menu of Multiplayer: all stays", #mp_pause.pages == 3 and mp_pause.bottom == 430)
in_match, zombies = false, true; local other = MenuBuilder.BuildRegisteredType(PANEL_TYPE, {}); run_later(); tick(2)
check("match lobby of Zombies: no weekly page, right height", #other.pages == 2 and math.abs(other.bottom - 358.2) <= 1.5)
local nested = MenuBuilder.BuildRegisteredType(TAB, {})[H("0xee20bb189595aaaf")]; run_later(); tick(2)
check("PLAY tab while the mode is Zombies: handled once", #nested.pages == 2 and nested.added == 1)
GameModesUtils = nil; in_match = true; local safe = MenuBuilder.BuildRegisteredType(PANEL_TYPE, {}); run_later()
check("game mode not known: the game's own panel", safe ~= nil and #safe.pages == 3)
out:close()

