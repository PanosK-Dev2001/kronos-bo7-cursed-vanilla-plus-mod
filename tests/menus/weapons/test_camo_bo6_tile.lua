local out = io.open(OUT_FILE, "w"); local function say(t) out:write(t.."\n") out:flush() end
local function check(n, ok) say((ok and "PASS " or "FAIL ")..n) end
local RUNNER = MOD_FILE:gsub("[^\\/]+$", "cursed_vanilla_plus_menu_fixes_loader_post.lua")
local names = {}; local function key(t) names[t] = names[t] or {}; return names[t] end
CLUA = { PushXHash = key, PushXHashAsset = key }
local lines = {}; CursedVanillaPlusMenuLog = { add_line = function(t) lines[#lines+1] = t end }
local pending
LUI = { UIElement = { new = function() return { Wait = function() local w = {}; pending = w; return w end } end }, GetRoot = function() return { addElement = function() end } end }
local function tick() if pending then local w = pending; pending = nil; w.onComplete() end end
local TILE, NAME, LOGO, FRAME = key("0x20ed8920b4bf0da1"), key("0x5bd2e7ffb1224e91"), key("0x1c828eac77b06b7f"), key("0x65366faf6a291813")
local TEXT_DATA, NAME_DATA, LOOK_DATA, PREMIUM = key("0x4171ce3b7cadb207"), key("0x2d21d7cd66bd5a5d"), key("0x31adc8e93100b78e"), key("0x5941536f0f84a627")
local looks_set = 0
SWATCHES = { [key("0xd0fc60310d4a2ef9")] = { [key("0x0871f5414ac580f9")] = "white" } }
ACTIONS = { [key("0x52ba1b6fe5fa3c7b")] = function(frame, controller, look) assert(controller == 0 and look == key("0x7ad14c6e7156b923")); looks_set = looks_set + 1; frame.look = "normal" end }
local function value(v) return { GetValue = function(_, c) assert(c == 0); return v end } end
local function data(name, premium) return { [TEXT_DATA] = { [NAME_DATA] = value(name) }, [LOOK_DATA] = { [PREMIUM] = value(premium) } } end
local function part() return { visible = true, alpha = 1, SetVisible = function(s, v) s.visible = v end, SetAlpha = function(s, a, t) assert(t == 0); s.alpha = a end, color = "white", SetRGB = function(s, c, t) assert(t == 0 and c ~= nil); s.color = c end } end
-- the game: a premium tile changes its look, a normal one never undoes it
local built = 0
local function build(ref, options)
  built = built + 1
  if ref ~= TILE then return { other = true }, "second" end
  local w = { watchers = {}, [NAME] = part(), [LOGO] = part(), [FRAME] = { look = "normal" } }; w[LOGO].visible = false
  function w:GetDataSource() return self.ds end
  function w:AddDataSourceSubscriber(target, select, fn) local s = function() fn(select(self.ds):GetValue(0), target) end; self.watchers[#self.watchers+1] = s; if self.ds then s() end end
  function w:SetDataSource(ds) self.ds = ds; for _, s in ipairs(self.watchers) do s() end end
  w:AddDataSourceSubscriber(w, function(ds) return ds[LOOK_DATA][PREMIUM] end, function(p) if p == true then w[NAME].visible = false; w[NAME].alpha = 0; w[NAME].color = "yellow"; w[LOGO].visible = true; w[FRAME].look = "premium" end end)
  if options.dataContext then w:SetDataSource(options.dataContext) end
  return w
end
local function look(w) return (w[NAME].visible and w[NAME].alpha == 1 and w[NAME].color == "white") and not w[LOGO].visible and w[FRAME].look == "normal" and "normal" or (not w[NAME].visible and w[LOGO].visible and w[FRAME].look == "premium") and "premium" or "mixed" end
local BLACKCELL, BO6, MWII = data("BLACKCELL", true), data("BO6", false), data("MWII", false)
local function new(ds) return MenuBuilder.BuildRegisteredType(TILE, { controllerIndex = 0, dataContext = ds }) end

MenuBuilder = { BuildRegisteredType = build }
local w = new(BLACKCELL); w:SetDataSource(BO6); check("without the fix: the same bug as in the game", look(w) == "premium")
MenuBuilder = nil
dofile(RUNNER); dofile(MOD_FILE); tick(); check("waits for the game", pending ~= nil)
MenuBuilder = { BuildRegisteredType = build }
tick(); tick(); check("hooked, timer stops", MenuBuilder.BuildRegisteredType ~= build and pending == nil)
local a, b = MenuBuilder.BuildRegisteredType(key("other widget"), {}); check("other widgets: untouched, all answers", a.other and b == "second")
w = new(BLACKCELL); check("BlackCell keeps its look", look(w) == "premium")
w:SetDataSource(BO6); check("scroll right: BO6 is normal", look(w) == "normal")
w:SetDataSource(BLACKCELL); check("scroll back: BlackCell again", look(w) == "premium")
w:SetDataSource(BLACKCELL); check("BlackCell twice: still BlackCell", look(w) == "premium")
w:SetDataSource(MWII); check("any other tile too", look(w) == "normal")
looks_set = 0; for i = 1, 20 do w:SetDataSource(i % 2 == 0 and BO6 or MWII) end; check("normal after normal: nothing to do", looks_set == 0)
w = new(nil); w:SetDataSource(BLACKCELL); w:SetDataSource(BO6); check("tile built without data first", look(w) == "normal")
built = 0; new(BO6); check("the game builds each tile once", built == 1)
local saved = ACTIONS; ACTIONS = nil; w = new(BLACKCELL); local ok = pcall(w.SetDataSource, w, BO6); check("something missing: no crash", ok); ACTIONS = saved
local count = #lines; for i = 1, 30 do local t = new(BLACKCELL); t:SetDataSource(BO6) end; check("no log spam", #lines == count)
dofile(RUNNER); dofile(MOD_FILE); tick(); tick(); w = new(BLACKCELL); w:SetDataSource(BO6); check("loaded again: works", look(w) == "normal")
CursedVanillaPlusMenuFixesLoader.stop(); check("stopped: the game's own function", MenuBuilder.BuildRegisteredType == build)
for _, l in ipairs(lines) do say("   log: "..l) end
out:close()
