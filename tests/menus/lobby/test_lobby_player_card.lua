-- Offline test for cursed_vanilla_plus_lobby_player_card_post.lua (with the fix runner).
local out = io.open(OUT_FILE, "w"); local function say(t) out:write(t.."\n") out:flush() end
local function check(n, ok) say((ok and "PASS " or "FAIL ")..n) end
local RUNNER = MOD_FILE:gsub("[^\\/]+$", "cursed_vanilla_plus_menu_fixes_loader_post.lua")
local names = {}; local function key(t) t = t:lower(); names[t] = names[t] or setmetatable({}, {__tostring=function() return "xhash: "..t end}); return names[t] end
CLUA = { PushXHash = key }
local lines = {}; CursedVanillaPlusMenuLog = { add_line = function(t) lines[#lines+1] = t; say("   log: "..t) end }
local timers = {}
local function element() local e = {}; function e.Wait(self) local w = {}; timers[#timers+1] = w; return w end; function e.addElement() end; function e.close(self) self.closed = true end; return e end
LUI = { UIElement = { new = element }, GetRoot = function() return element() end }
local function tick(n) for _ = 1, n or 1 do local now = timers; timers = {}; for _, w in ipairs(now) do if w.onComplete then w.onComplete() end end end end
local zombies = true; GameModesUtils = { [key"0x589367a5b3c4aa7f"] = function() return zombies end }
local pages = 4
_DataSources = { [key"0x023986b8399c4f32"] = { [key"0xce56e0959ab8ffd0"] = { [key"0x714989bb0ae42fb9"] = { [key"0xb1e5e28e4479a274"] = { GetValue = function(_, p) return pages end } } } } }
local INFOS, RESTRICTED, SHOW, PROG = key"0xcb92e10599bc6354", key"0x48c0012e4265afd3", key"0xd7f8f87220a5dceb", key"0xdffc2cf2d66f1248"
local BOX = key"0xdf1b346ca03f7d6c"
local HEADER, NO_DETAILS = key"0x3a506cb501761960", key"0x42b5bc3744982c89"
local EMBLEM, CARD, ONLINE = key"0x99ab8a015671d37b", key"0xe5a59957285a94b1", key"0x2e0a485f7ffcf924"
local function widget() local w = { alpha = 1, visible = true, parent = false }
  function w.SetAlpha(self, a, t) self.alpha = a; self.time = t end
  function w.SetVisible(self, v) self.visible = v end
  function w.IsVisible(self) return self.visible end
  function w.getParent(self) return self.parent or nil end
  function w.SetAnchorsAndPosition(self, ...) self.place = { ... } end
  function w.AnimateSequenceBinary(self, file, number) if number == 3 then self.visible = false end end
  return w end
MenuBuilder = { BuildRegisteredType = function(t, o) local p = widget(); p.type = t; p.id = t; if t == INFOS or t == RESTRICTED then p[SHOW] = widget(); p[SHOW]:SetAlpha(0, 0); p[SHOW]:SetVisible(false); p[PROG] = widget(); p[PROG]:SetVisible(false); p[HEADER] = widget(); p[HEADER][NO_DETAILS] = widget(); p[BOX] = widget(); for _, w in ipairs({ EMBLEM, CARD }) do p[HEADER][w] = widget(); p[HEADER][w]:SetAlpha(0, 0) end; p[ONLINE] = widget(); p[ONLINE]:SetAlpha(0, 0) end; return p end }
assert(loadfile(MOD_FILE))(); assert(loadfile(RUNNER))(); tick(3)
local p = MenuBuilder.BuildRegisteredType(INFOS, { controllerIndex = 0 })
check("not placed yet: checks go on", true); p.parent = true; tick(1)
check("showcase solid at once", p[SHOW].alpha == 1)
local function at(w, top, bottom) return w.place ~= nil and w.place[7] == top and w.place[8] == bottom end
check("full height: box, level card, showcase", at(p[BOX], 100, 464) and at(p[PROG], 310, 444) and at(p[SHOW], 480, 820))
local E, C, O = p[HEADER][EMBLEM], p[HEADER][CARD], p[ONLINE]
check("emblem, calling card, online lines solid at once", E.alpha == 1 and C.alpha == 1 and O.alpha == 1 and E.visible and C.visible and O.visible)
for _, w in ipairs({ E, C, O }) do w:SetAlpha(0); w:SetVisible(false) end
check("the no details check hides them: they stay", E.alpha == 1 and C.alpha == 1 and O.alpha == 1 and E.visible and C.visible and O.visible)
O:AnimateSequenceBinary("f", 3, 1); check("animation hides the online lines: shown again at once", O.visible)
E.visible = false; tick(1); check("emblem switched some other way: put right", E.visible)
check("named in the log", (table.concat(lines, "\n")):find("calling card was told to be see-through (0)", 1, true) ~= nil)
p[PROG]:SetAnchorsAndPosition(0.5, 0.5, 0.5, 0.5, -250, 250, -100, 34); p[PROG]:AnimateSequenceBinary("f", 4, 1); check("moved by an animation: back at once", at(p[PROG], 310, 444))
check("showcase and progression switched on at once", p[SHOW].visible and p[PROG].visible)
p[SHOW]:SetAlpha(0, 200); check("the panel hides it again: stays solid, keeps its time", p[SHOW].alpha == 1 and p[SHOW].time == 200)
check("pages in the log", (table.concat(lines, "\n")):find("pages: 4", 1, true) ~= nil)
p[SHOW]:SetVisible(false); p[PROG]:SetVisible(false)
check("told to switch off: stay on", p[SHOW].visible and p[PROG].visible)
check("no details text off", p[HEADER][NO_DETAILS].visible == false)
p[HEADER][NO_DETAILS]:SetVisible(true); check("no details text told on: stays off", p[HEADER][NO_DETAILS].visible == false)
p[SHOW].visible = false; p[HEADER][NO_DETAILS].visible = true; tick(1)
check("switched some other way: put right at the next check", p[SHOW].visible and p[HEADER][NO_DETAILS].visible == false)
for _ = 1, 5 do p[SHOW]:SetVisible(false); tick(1) end
p[SHOW]:AnimateSequenceBinary("f", 3, 1); check("animation hides it: shown again at once", p[SHOW].visible)
p:AnimateSequenceBinary("f", 1, 1); check("panel animation: fine", p[SHOW].visible)
check("animation named in the log", (table.concat(lines, "\n")):find("animation 3 of showcase", 1, true) ~= nil)
local logged = 0; for _, t in ipairs(lines) do if t:find("showcase was told to switch off", 1, true) then logged = logged + 1 end end
check("at most 3 log lines per part", logged == 3)
p.parent = false; tick(1); p[SHOW].visible = false; tick(2)
check("panel gone: checks stop", p[SHOW].visible == false)
local r = MenuBuilder.BuildRegisteredType(RESTRICTED, {}); r.parent = true; tick(1); check("restricted panel: not moved", r[BOX].place == nil); check("restricted panel: emblem, card, online lines left alone", r[HEADER][EMBLEM].alpha == 0 and r[HEADER][CARD].alpha == 0 and r[ONLINE].alpha == 0); check("restricted panel too", r[SHOW].alpha == 1 and r[SHOW].visible)
local other = MenuBuilder.BuildRegisteredType(key"0x1234", {}); check("other widgets untouched", other[SHOW] == nil and other.alpha == 1)
zombies = false; local mp = MenuBuilder.BuildRegisteredType(INFOS, {}); tick(2); check("Multiplayer: card left alone", mp[HEADER][EMBLEM].alpha == 0 and mp[ONLINE].alpha == 0 and mp[BOX].place == nil); check("Multiplayer keeps the game's", mp[SHOW].alpha == 0 and mp[SHOW].visible == false); zombies = true
_DataSources = nil; local q = MenuBuilder.BuildRegisteredType(INFOS, {}); check("no page count: still solid", q[SHOW].alpha == 1)
local errors = 0; for _, t in ipairs(lines) do if t:find("ERROR", 1, true) then errors = errors + 1 end end; check("no errors", errors == 0)
out:close()
