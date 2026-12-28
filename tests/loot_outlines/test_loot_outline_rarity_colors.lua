-- Offline test for lua/cursed_vanilla_plus_loot_outline_rarity_colors_post.lua (fake game tables).
local out = io.open(OUT_FILE, "w"); local function say(t) out:write(t.."\n") out:flush() end
local function check(n, ok) say((ok and "PASS " or "FAIL ")..n) end

local SETTING = "0xf7c13201f7e94b73"
local logged, commands, values, timers
CursedVanillaPlusMenuLog = { add_line = function(t) logged[#logged+1] = t; say("   log: "..t) end }
-- As in the game: these functions are only there under their hash.
CLUA = { PushXHash = function(n) return "hash_"..n end, PushXHashDvar = function(n) return "dvar_"..n end }
local function run_command(command, controller)
  commands[#commands+1] = { command, controller }
  local key, value = command:match("^set #x3(%x+) (.+)$"); values["dvar_0x"..key] = value
end
local function tick(n) for _ = 1, n or 1 do local now = timers; timers = {}; for _, t in ipairs(now) do t.onComplete() end end end
local function fresh_start()
  if CursedVanillaPlusLootOutlines then CursedVanillaPlusLootOutlines.stop() end
  CursedVanillaPlusLootOutlines, LUMEN_ZM_LOCAL_START = nil, nil
  logged, commands, values, timers = {}, {}, { ["dvar_"..SETTING] = "0" }, {}
  Engine = { hash_ExecNow = run_command }
  Dvar = { hash_0xe1fab6d9a30481f8 = function(n) return values[n] ~= nil end, hash_0x254084d7ca2317bb = function(n) return values[n] end }
  LUI = { UIElement = { new = function() return { Wait = function() local t = {}; timers[#timers+1] = t; return t end } end },
    GetRoot = function() return { addElement = function() end } end }
  MenuBuilder = { buildMenu = function(name) return "menu "..name end }
  dofile(MOD_FILE)
end
-- A match Kronos is about to start. As in Kronos: "written" comes with its settings.
local function match(mode, written) return { controller = 1, written = written and {} or nil, record = { source_gametype = mode } } end
local function value() return values["dvar_"..SETTING] end

-- 1. The three modes Kronos starts itself
for _, mode in ipairs({ "local_zm_rb_r_mod_survival", "local_zm_rb_echo", "local_zm_rb_startroom" }) do
  fresh_start(); tick(3)
  check(mode..": nothing to do in the lobby", #commands == 0)
  local request = match(mode, false); LUMEN_ZM_LOCAL_START = { request = request }; tick(3)
  check(mode..": waits for Kronos's settings", #commands == 0)
  request.written = {}; tick(5)
  check(mode..": turned on once, for the right controller", #commands == 1 and value() == "1" and commands[1][2] == 1)
end
check("the log says before and after", logged[#logged] == "loot outlines: Starting Room: rarity colors were 0, now 1")

-- 2. The next match, with Kronos turning it off again first
values["dvar_"..SETTING] = "0"; LUMEN_ZM_LOCAL_START.request = match("local_zm_rb_echo", true); tick(2)
check("the next match: turned on again", #commands == 2 and value() == "1")

-- 3. Another mode: left alone
fresh_start(); LUMEN_ZM_LOCAL_START = { request = match("p_gametype_sat_rb", true) }; tick(3)
check("another mode: left alone", #commands == 0 and value() == "0")

-- 4. The menus are rebuilt after a match: our timer is gone
fresh_start(); tick(2); MenuBuilder.buildMenu("lobby"); timers = {}
check("a menu is still built", MenuBuilder.buildMenu("lobby") == "menu lobby")
LUMEN_ZM_LOCAL_START = { request = match("local_zm_rb_echo", true) }; tick(2)
check("a new timer after the rebuild", value() == "1" and #timers == 1)

-- 5. The file is loaded again
local first_copy = CursedVanillaPlusLootOutlines
dofile(MOD_FILE); tick(3)
check("loaded again: only the new copy runs", first_copy.active == false and #timers == 1)
check("still builds menus", MenuBuilder.buildMenu("pause") == "menu pause")

-- 6. Something of the game is missing
fresh_start(); Engine = {}; LUMEN_ZM_LOCAL_START = { request = match("local_zm_rb_echo", true) }; tick(3)
check("no ExecNow: the log says so, once", #logged == 1 and logged[1]:find("ERROR", 1, true) ~= nil)
fresh_start(); Dvar = nil; LUMEN_ZM_LOCAL_START = { request = match("local_zm_rb_echo", true) }; tick(3)
check("setting cannot be read: still turned on", value() == "1")
fresh_start(); LUMEN_ZM_LOCAL_START = { request = "odd" }; tick(3)
check("odd match start: no error", #logged == 0 and #timers == 1)
out:close()
