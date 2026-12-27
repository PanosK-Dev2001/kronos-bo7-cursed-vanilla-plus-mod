-- Offline test for lua/cursed_vanilla_plus_boot_into_bo7_post.lua (fake game tables).
local out = io.open(OUT_FILE, "w"); local function say(t) out:write(t.."\n") out:flush() end
local function check(n, ok) say((ok and "PASS " or "FAIL ")..n) end
xhash = function(t) return "hash_" .. t end
CursedVanillaPlusMenuLog = { add_line = function(t) say("   log: "..t) end }
local timers = {}
local W = {}; W.__index = W
function W:addElement() end
function W:Wait() local t = {}; timers[#timers+1] = t; return t end
local root = setmetatable({}, W)
local top, popups, skip_flow, forced_mp, launches, launch_controller
local function reset_game()
  top, popups, skip_flow, forced_mp, launches, launch_controller = "splash_screens", false, false, false, 0, nil
  LUI = { UIElement = { new = function() return setmetatable({}, W) end }, GetRoot = function() return root end,
    FlowManager = { GetTopmostMenu = function() if top == nil then return nil end return { name = top, controller = 2 } end } }
  DataSources = { alwaysLoaded = { mainMenuIntroPopupsFlowComplete = { GetValue = function(self, c) return popups end } } }
  Dvar = { GetDvarBool = function(n) return n == "lui_skip_boot_flow" and skip_flow end }
  CONDITIONS = { forcemproot = function() return forced_mp end, forcewzroot = function() return false end }
  CODHQ = { launchgameaction = function(c) launches = launches + 1; launch_controller = c; top = "gamemainmenu" end }
end
local function tick(n) for _ = 1, n or 1 do local now = timers; timers = {}; for _, t in ipairs(now) do t.onComplete() end end end
local function fresh_start() CursedVanillaPlusBootIntoBo7 = nil; BO7ZMMenuBackground = nil; timers = {}; reset_game(); dofile(MOD_FILE) end

-- 1. normal start
fresh_start(); tick(5); check("splash: no launch, still looking", launches == 0 and #timers == 1)
top = "mainmenu"; tick(5); check("HQ with popups open: waits", launches == 0 and #timers == 1)
popups = true; tick(); check("popups done: launched once, controller 2", launches == 1 and launch_controller == 2)
check("stopped looking after the launch", #timers == 0)
top = "mainmenu"; tick(5); check("back to HQ later: no second launch", launches == 1)
-- 2. reload of the file keeps the done launch
dofile(MOD_FILE); tick(5); check("file loaded again: no second launch", launches == 1)
-- 3. Vega on
fresh_start(); BO7ZMMenuBackground = {}; top = "mainmenu"; popups = true; tick(3)
check("Vega on: left to Vega", launches == 0 and #timers == 0)
-- 4. forced to Multiplayer
fresh_start(); forced_mp = true; top = "mainmenu"; popups = true; tick(3)
check("forced to MP: no launch", launches == 0 and #timers == 0)
-- 5. the game skips its boot screens
fresh_start(); top = "mainmenu"; skip_flow = true; tick()
check("skip boot flow setting: launched", launches == 1)
-- 6. already in the BO7 menu first
fresh_start(); top = "gamemainmenu"; tick(); top = "mainmenu"; popups = true; tick(3)
check("BO7 menu first: HQ later left alone", launches == 0)
-- 7. launch action missing
fresh_start(); CODHQ = {}; top = "mainmenu"; popups = true; tick(3)
check("no launch action: no error, stopped", #timers == 0)
-- 8. launch throws
fresh_start(); CODHQ = { launchgameaction = function() error("boom") end }; top = "mainmenu"; popups = true; tick(3)
check("launch error caught, stopped", #timers == 0)
-- 9. name as hash
fresh_start(); top = "hash_mainmenu"; popups = true; tick()
check("HQ name as a hash: launched", launches == 1)
-- 10. gives up after 10 minutes
fresh_start(); tick(6001); check("gives up after 10 minutes", #timers == 0 and launches == 0)
out:close()
