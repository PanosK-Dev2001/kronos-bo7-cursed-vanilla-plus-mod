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
local function row(id) return { [SB] = id } end
local function reset()
  row_names = { kbd = "Debug Keyboard", attr = "Print Weapon Attributes", uno = "Show Uno ID", cam1 = "Combat Roll Camera", cam2 = "Combat Roll Camera", vol = "Volume", cam3 = "Combat Roll Camera" }
  local group = setmetatable({ [NAME] = "group", [LIST] = { row"kbd", row"attr", row"uno", row"cam1", row"cam2" } }, { mark = true })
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
local inner = OPTIONS[PAGE]
game_lists.debug_list = nil; check("no rows: no error", OPTIONS[ROWS]("debug_list") == nil and games_tab_rows(OPTIONS[PAGE](0, "debug"), 0) == nil)
out:close()
