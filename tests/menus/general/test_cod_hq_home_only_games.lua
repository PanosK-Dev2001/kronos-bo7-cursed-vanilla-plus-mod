-- Offline test for cursed_vanilla_plus_cod_hq_home_only_games_post.lua (with the fix loader). The stand-in for
-- the home page works in the game's order: featured data, list of games, last played, layout.
local out = io.open(OUT_FILE, "w"); local function say(t) out:write(t.."\n") out:flush() end
local function check(n, ok) say((ok and "PASS " or "FAIL ")..n) end
local LOADER = MOD_FILE:gsub("[^\\/]+$", "cursed_vanilla_plus_menu_fixes_loader_post.lua")
local names = {}; local function key(t) t = t:lower(); names[t] = names[t] or setmetatable({}, {__tostring=function() return "xhash: "..t end}); return names[t] end
CLUA = { PushXHash = key }
local lines = {}; CursedVanillaPlusMenuLog = { add_line = function(t) lines[#lines+1] = t; say("   log: "..t) end }
local function logged(t) return table.concat(lines, "\n"):find(t, 1, true) ~= nil end
local timers = {}
LUI = { UIElement = { new = function() return { Wait = function() local w = {}; timers[#timers+1] = w; return w end } end }, GetRoot = function() return { addElement = function() end } end }
local function tick(n) for _ = 1, n do local now = timers; timers = {}; for _, w in ipairs(now) do if w.onComplete then w.onComplete() end end end end

local function value(v) return { v = v, GetValue = function(self) return self.v end, SetValue = function(self, _, new) self.v = new end } end
local COLUMNS, COUNT, HOME = key"0x6911f8de1f27bf19", key"0xb1e5e28e4479a274", key"0x4ee904189cbd65f9"
local FILL, LAST = key"0xb8c14ceb029e2a6f", key"0x465529480b70e020"
local GAMES, FEATURED, LASTTILE, ARROW = key"0xe5455e63f6681c93", key"0x49a21015e5623056", key"0x43b4a431990d654e", key"0x9c3e3bdecc4d2acf"
local featured = { [COLUMNS] = value(0) }
_DataSources = { [key"0xc464c94184cfc50d"] = { [key"0x925d4aabdb3d77da"] = { [key"0xca30f9448d48152a"] = featured } } }
local GAME_OF_TILE = key"0x41c171b52673603c"
PLAY_MENU = { [key"0x8cc5027069723fd2"] = { [key"0x3d9794c2cbefd496"] = "SAT" } }   -- the game's short texts: SAT is Black Ops 7, WZ2 is Warzone
local eligible = { "SAT", "WZ2", "THIRD" }
local list = { [COUNT] = value(0) }
CODHQ = {
  [LAST] = function() return true end,
  [FILL] = function(_, l) for i = #l, 1, -1 do l[i] = nil end
    local first = featured[COLUMNS]:GetValue() ~= 0 and 2 or 1
    for slot = first, #eligible do l[#l+1] = { [GAME_OF_TILE] = value(eligible[slot - first + 1]), [COLUMNS] = value(slot == 1 and 2 or 1) } end
    l[COUNT]:SetValue(0, #l) end,
}
local function widget(la, ra, ta, ba, l, r, t, b) local w = { visible = true }
  function w.SetAnchorsAndPosition(s, la, ra, ta, ba, l, r, t, b) s.p = { leftAnchor=la, rightAnchor=ra, topAnchor=ta, bottomAnchor=ba, left=l, right=r, top=t, bottom=b } end
  function w.GetAnchorsAndPosition(s) local c = {}; for k, v in pairs(s.p) do c[k] = v end; return c end
  function w.SetTop(s, v) s.p.top = v end; function w.SetBottom(s, v) s.p.bottom = v end
  function w.SetVisible(s, v) s.visible = v end; function w.IsVisible(s) return s.visible end
  w:SetAnchorsAndPosition(la, ra, ta, ba, l, r, t, b); return w end
-- The tiles the page builds: none for a width of 0 columns.
local function tiles() local t = {}; for _, g in ipairs(list) do if g[COLUMNS]:GetValue() > 0 then t[#t+1] = g[GAME_OF_TILE]:GetValue() end end; return t end
-- The game's way to set a width: a part tied to the left keeps its left side, one tied to the middle its middle.
local function set_width(w, width) local p = w.p
  if p.leftAnchor == 0.5 then local m = (p.left + p.right) / 2; p.left, p.right = m - width / 2, m + width / 2 else p.right = p.left + width end end
local function layout(page)
  featured[COLUMNS]:SetValue(0, 2); CODHQ[FILL](0, list)
  page[LASTTILE]:SetVisible(CODHQ[LAST](0, "zm"))
  local width = -48; for _, g in ipairs(list) do width = width + g[COLUMNS]:GetValue() * 448 end
  set_width(page[GAMES], width)
  local columns = featured[COLUMNS]:GetValue()
  if columns > 0 then page.first = "FEATURED"; page[GAMES].p.left = 88 + 448 * columns; set_width(page[GAMES], width) else page[FEATURED]:SetVisible(false); page.first = tiles()[1] end
end
local with_arrow = true
MenuBuilder = { BuildRegisteredType = function(t) if t ~= HOME then return { other = true } end
  local page = { [GAMES] = widget(0, 1, 0, 1, 88, 1389, 190, 756), [FEATURED] = widget(0, 1, 0, 1, 1434, 1834, 226, 754), [LASTTILE] = widget(0, 1, 0, 1, 88, 488, 800, 992) }
  if with_arrow then page[ARROW] = widget(1, 0, 0.5, 0.5, -70, -18, -83, -19) end
  layout(page); return page end }

local before = MenuBuilder.BuildRegisteredType(HOME)
check("stand-in as in the user's screenshot: FEATURED first, GAMES at 984", before.first == "FEATURED" and before[GAMES].p.left == 984 and before[LASTTILE].visible)
assert(loadfile(LOADER))(); assert(loadfile(MOD_FILE))()
local page = MenuBuilder.BuildRegisteredType(HOME)          -- no tick: hooked at once
check("hooked at once, all four", logged("hq home only black ops 7: ready") and logged("hq home last played: ready") and logged("hq home featured: ready") and logged("hq home games: ready"))
check("FEATURED gone", page[FEATURED].visible == false)
check("LAST PLAYED gone", page[LASTTILE].visible == false)
check("only Black Ops 7 has a tile", #list == 2 and #tiles() == 1 and tiles()[1] == "SAT")
check("log says Warzone is left out", logged("hq home only black ops 7: left out: WZ2"))
check("Black Ops 7 is selected first", page.first == "SAT")
local p = page[GAMES].p
check("GAMES in the middle", p.leftAnchor == 0.5 and p.rightAnchor == 0.5 and p.left == -200 and p.right == 200)
check("GAMES lower, same height", p.top == 290 and p.bottom == 856)
local a = page[ARROW].p
check("arrow left to the hide parts file", a.top == -83 and a.bottom == -19)
check("log says all gone or not", logged("GAMES in the middle, 400 wide; featured gone, last played gone"))
eligible = { "SAT", "WZ2", "THIRD", "FOURTH" }; layout(page)
check("page fills itself again with a third game: still only Black Ops 7, FEATURED still gone", #list == 3 and #tiles() == 1 and p.left == -200 and p.right == 200 and page[FEATURED].visible == false)
eligible = { "WZ2", "SAT", "THIRD" }; layout(page)
check("Black Ops 7 second in the list: still the only tile, and selected", #tiles() == 1 and tiles()[1] == "SAT" and page.first == "SAT")
eligible = { "WZ2", "THIRD", "FOURTH" }; layout(page)
check("no Black Ops 7 in the list: the other games stay", #tiles() == 2 and logged("no Black Ops 7 in the list, all games stay: WZ2, THIRD"))
with_arrow = false; eligible = { "SAT", "WZ2", "THIRD" }; page = MenuBuilder.BuildRegisteredType(HOME)
check("no arrow: fine", page[GAMES].p.left == -200)
eligible = { "SAT" }; page = MenuBuilder.BuildRegisteredType(HOME)
check("no games: FEATURED stays, nothing moved", page[FEATURED].visible and page.first == "FEATURED" and page[GAMES].p.top == 190)
check("other widgets untouched", MenuBuilder.BuildRegisteredType(key"0x1234").other == true)
eligible = { "SAT", "WZ2", "THIRD" }; assert(loadfile(LOADER))(); assert(loadfile(MOD_FILE))(); tick(3)
page = MenuBuilder.BuildRegisteredType(HOME); check("files loaded again: same result", #tiles() == 1 and page[GAMES].p.left == -200 and page[GAMES].p.top == 290)
check("no errors", not logged("ERROR"))
out:close()
