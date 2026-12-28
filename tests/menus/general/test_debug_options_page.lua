-- Offline test for cursed_vanilla_plus_debug_options_page_post.lua, with the real fix runner, the CVP OPTIONS
-- page function's kind of hook, and a stand-in for Kronos's wrapper around the page's rows.
local FOLDER = MOD_FILE:gsub("[^\\/]*$", "")
local out = io.open(OUT_FILE, "w"); local function say(t) out:write(t.."\n") out:flush() end
local function check(n, ok) say((ok and "PASS " or "FAIL ")..n) end
local function K(t) return "X:" .. t:lower() end
local logged = {}
CLUA = { PushXHash = K }
CursedVanillaPlusMenuLog = { add_line = function(t) logged[#logged + 1] = t; say("   log: "..t) end }
local pending
LUI = { UIElement = { new = function() return { Wait = function() local w = {}; pending = w; return w end } end }, GetRoot = function() return { addElement = function() end } end }
local PAGE, ROWS, ROW, TAB_ROWS = K"0xfec7d49c20195a9e", K"0x4a4b7403f983e744", K"0xe7686f7a9907efd8", K"0x7bf7f57679e8d050"
local ICON, LIST, LIST_FN, SB, NAME = K"0xdbff4cc56c2092f0", K"0xde7843f98867b161", K"0xae7778960a1afa85", K"0x7228576e3216368b", K"0xc4bcadba8e631b86"
local row_names, game_lists
-- As in the game (log of 2026-12-28): going through a table with the game's behaviour works for the game's own ones, not for a copy.
local games_own, normal_pairs = {}, pairs
function pairs(t)
  local behaviour = getmetatable(t)
  if type(behaviour) == "table" and behaviour.mark and not games_own[t] then error("not a table of the game") end
  return normal_pairs(t)
end
local function row(id) return { [SB] = id } end
local function reset()
  row_names = { kbd = "Debug Keyboard", attr = "Print Weapon Attributes", uno = "Show Uno ID", cam1 = "Combat Roll Camera", cam2 = "Combat Roll Camera", vol = "Volume", cam3 = "Combat Roll Camera" }
  local group = setmetatable({ [NAME] = "group", [LIST] = { row"kbd", row"attr", row"uno", row"cam1", row"cam2" } }, { mark = true })
  games_own[group] = true
  game_lists = { debug_list = { { [NAME] = "section", [LIST] = { group } } }, audio_list = { { [NAME] = "audio", [LIST] = { { [NAME] = "g", [LIST] = { row"vol", row"cam3", row"cam1" } } } } } }
end
reset()
OPTIONS = { TabIds = { DEBUG = "debug", AUDIO = "audio" },
  [PAGE] = function(_, id) if id == "none" then return nil end return { id = id, [ICON] = id == "audio" and "audio_icon" or nil, [LIST] = id .. "_list" } end,
  [ROWS] = function(list, i) local l = game_lists[list]; if i and l[i] then l = l[i][LIST] end return l end,
  [ROW] = function(id) return row_names[id] and { [NAME] = row_names[id] } or nil end,
  GetOptionName = function(r) return r[NAME] end }
OPTIONS[TAB_ROWS] = function(page, c, i)
  if page[LIST_FN] and OPTIONS[page[LIST_FN]] then local r = OPTIONS[page[LIST_FN]](c); if i and r and r[i] then r = r[i][LIST] end return r end
  return OPTIONS[ROWS](page[LIST], i)
end
-- Kronos: its own rows first, then the first group of the game's page
local games_tab_rows = OPTIONS[TAB_ROWS]
OPTIONS[TAB_ROWS] = function(page, c, i, ...)
  if page.id ~= "debug" then return games_tab_rows(page, c, i, ...) end
  local items = { row"kronos1", row"kronos2" }
  for _, r in ipairs(games_tab_rows(page, c)[1][LIST][1][LIST]) do items[#items + 1] = row(r[SB]) end
  local all = { { [LIST] = { { [LIST] = items } } } }
  return i and all[i][LIST] or all
end
local function shown(page, i) local t = {}; local groups = i and OPTIONS[TAB_ROWS](page, 0, i) or OPTIONS[TAB_ROWS](page, 0)[1][LIST]; for _, g in ipairs(groups) do for _, r in ipairs(g[LIST]) do t[#t + 1] = r[SB] end end return table.concat(t, " ") end
check("before our fix: both camera rows there", shown(OPTIONS[PAGE](0, "debug")) == "kronos1 kronos2 kbd attr uno cam1 cam2")
-- the window that draws the settings
local WINDOW, drawn = K"0x2ccf0c2ee9a439c8", nil
MenuBuilder = { BuildRegisteredType = function(kind) return { kind = kind, UpdateOptions = function(_, player, groups, focus, accessibility) drawn = { player = player, groups = groups, focus = focus, accessibility = accessibility }; return "done" end } end }
local function draw(page) local w = MenuBuilder.BuildRegisteredType(WINDOW); local groups = OPTIONS[TAB_ROWS](page, 0)[1][LIST]; w:UpdateOptions(7, groups, "focus", true); w.groups = groups; return w end
local function drawn_text() local t = {}; for _, g in ipairs(drawn.groups) do local r = {}; for _, x in ipairs(g[LIST]) do r[#r + 1] = x[SB] end; t[#t + 1] = tostring(g[NAME]) .. ": " .. table.concat(r, " ") end return table.concat(t, " | ") end
dofile(MOD_FILE); dofile(FOLDER .. "cursed_vanilla_plus_menu_fixes_loader_post.lua"); if pending then local w = pending; pending = nil; w.onComplete() end
local page = OPTIONS[PAGE](0, "debug")
check("the PATCH NOTES icon", page[ICON] == "icon_section_patch_notes")
check("camera rows gone, Kronos's and the game's other rows kept", shown(page) == "kronos1 kronos2 kbd attr uno")
check("also when asked for one section", shown(page, 1) == "kronos1 kronos2 kbd attr uno")
check("without Kronos on top: groups and their behaviour kept", (function() local s = games_tab_rows(page, 0); return s[1][NAME] == "section" and s[1][LIST][1][NAME] == "group" and getmetatable(s[1][LIST][1]).mark and #s[1][LIST][1][LIST] == 3 end)())
check("the game's own table is unchanged", #game_lists.debug_list[1][LIST][1][LIST] == 5)
check("asked again: the same", shown(OPTIONS[PAGE](0, "debug")) == "kronos1 kronos2 kbd attr uno")
local audio = OPTIONS[PAGE](0, "audio")
check("another page: own icon, all its rows, the camera setting too", audio[ICON] == "audio_icon" and audio[LIST_FN] == nil and shown(audio) == "vol cam3 cam1")
check("a page that does not exist", OPTIONS[PAGE](0, "none") == nil)
row_names.cam1, row_names.cam2 = "Unavailable", "Unavailable"
check("names not known: nothing hidden", shown(OPTIONS[PAGE](0, "debug")) == "kronos1 kronos2 kbd attr uno cam1 cam2")
reset(); row_names.cam1, row_names.cam2 = "Kamera", "Kamera"
check("another language", shown(OPTIONS[PAGE](0, "debug")) == "kronos1 kronos2 kbd attr uno")
reset(); local name_of = OPTIONS.GetOptionName; OPTIONS.GetOptionName = function() error("broken") end
check("an error: the game's own rows", shown(OPTIONS[PAGE](0, "debug")) == "kronos1 kronos2 kbd attr uno cam1 cam2")
OPTIONS.GetOptionName = name_of
-- the CVP unlocks
CursedVanillaPlusOptions = { unlock_rows = function() return { row"cvp1", row"cvp2" } end, new_group = function(heading, rows) return { [NAME] = heading, [LIST] = rows } end,
  unlock_rows_with_show_more = function() return { { [SB] = "cvp1", [LIST] = { row"reward1", row"reward2" } }, row"cvp2" } end }
check("CVP unlocks at the end, below Kronos's rows", shown(OPTIONS[PAGE](0, "debug")) == "kronos1 kronos2 kbd attr uno cvp1 cvp2")
check("asked again: still once", shown(OPTIONS[PAGE](0, "debug")) == "kronos1 kronos2 kbd attr uno cvp1 cvp2")
check("the game's own table has none of them", #game_lists.debug_list[1][LIST][1][LIST] == 5)
check("not on another page", shown(OPTIONS[PAGE](0, "audio")) == "vol cam3 cam1")
do
  local w = draw(OPTIONS[PAGE](0, "debug")); local wanted = "nil: kronos1 kronos2 kbd attr uno | CVP UNLOCKS: cvp1 cvp2"
  check("drawn: our rows under a heading of their own, below the others", drawn_text() == wanted)
  check("the other values reach the window", drawn.player == 7 and drawn.focus == "focus" and drawn.accessibility == true)
  local ours = drawn.groups[2][LIST]; check("the rewards under Show More, which Kronos had dropped", #ours[1][LIST] == 2 and ours[2][LIST] == nil)
  check("the window is kept for the rows to find each other", CursedVanillaPlusOptions.settings_window == w)
  w:UpdateOptions(7, w.groups); check("the same groups drawn again: the same", drawn_text() == wanted)
  draw(OPTIONS[PAGE](0, "audio")); check("another page drawn: untouched", drawn_text() == "g: vol cam3 cam1" and drawn.groups == game_lists.audio_list[1][LIST])
  CursedVanillaPlusOptions.new_group = function() error("broken") end
  draw(OPTIONS[PAGE](0, "debug")); check("an error there: our rows at the end of the list", drawn_text() == "nil: kronos1 kronos2 kbd attr uno cvp1 cvp2")
end
CursedVanillaPlusOptions.unlock_rows = function() error("broken") end
check("an error there: the page without them", shown(OPTIONS[PAGE](0, "debug")) == "kronos1 kronos2 kbd attr uno")
CursedVanillaPlusOptions = nil
local inner = OPTIONS[PAGE]
game_lists.debug_list = nil; check("no rows: no error", OPTIONS[ROWS]("debug_list") == nil and games_tab_rows(OPTIONS[PAGE](0, "debug"), 0) == nil)
out:close()
