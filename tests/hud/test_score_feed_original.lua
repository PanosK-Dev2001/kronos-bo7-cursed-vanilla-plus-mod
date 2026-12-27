-- Offline test for cursed_vanilla_plus_score_feed_original_post.lua.
local out = io.open(OUT_FILE, "w"); local function say(t) out:write(t.."\n") out:flush() end
local function check(n, ok) say((ok and "PASS " or "FAIL ")..n) end
local lines = {}; CursedVanillaPlusMenuLog = { add_line = function(t) lines[#lines+1] = t; say("   log: "..t) end }
local timers = {}; local function element() return { Wait = function() local w = {}; timers[#timers+1] = w; return w end, addElement = function() end } end
local root = element(); LUI = { UIElement = { new = element }, GetRoot = function() return root end }
local function tick(n) for _ = 1, n or 1 do local now = timers; timers = {}; for _, w in ipairs(now) do w.onComplete() end end end
local value; xhashdvar = function(n) return n end; Dvar = { GetDvarString = function(n) return n == "cvp_game_hud" and value or nil end }
assert(loadfile(MOD_FILE))(); tick(3); check("Kronos's file not there: nothing happens", #lines == 0)
local stopped = 0; LumenCursedPointsP2 = { enabled = true }; LumenCursedPointsP2.Disable = function() LumenCursedPointsP2.enabled = false; stopped = stopped + 1 end
tick(3); check("no dvar: numbers stay", LumenCursedPointsP2.enabled)
value = "0"; tick(3); check("0: numbers stay", LumenCursedPointsP2.enabled)
value = "1"; tick(3); check("1: numbers off, once", not LumenCursedPointsP2.enabled and stopped == 1 and #lines == 1)
assert(loadfile(MOD_FILE))(); tick(2); check("loaded again: one timer", #timers == 1)
value = "0"; tick(2); check("next match: on again", LumenCursedPointsP2.enabled and #lines == 2)
LumenCursedPointsP2.enabled = false; tick(2); check("switched off by someone else: left alone", not LumenCursedPointsP2.enabled)
out:close()
