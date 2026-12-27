-- Offline test for cursed_vanilla_plus_mission_tracker_hide_when_off_post.lua (quest tracker kept hidden after the HUD intro).
local out = io.open(OUT_FILE, "w"); local function say(t) out:write(t.."\n") out:flush() end
local function check(n, ok) say((ok and "PASS " or "FAIL ")..n) end
local lines = {}
local function count(pattern) local n = 0; for _, l in ipairs(lines) do if l:find(pattern, 1, true) then n = n + 1 end end; return n end
local timers = {}; local function element() return { Wait = function() local w = {}; timers[#timers+1] = w; return w end, addElement = function() end } end
local root = element(); LUI = { UIElement = { new = element }, GetRoot = function() return root end }
local function tick(n) for _ = 1, n or 1 do local now = timers; timers = {}; for _, w in ipairs(now) do w.onComplete() end end end
CLUA = { PushXHash = function(h) return "k:"..h end }
local allowed = { [0] = false }
local directed = false
CONDITIONS = { ["k:0x6522dee3cc14ee84"] = function() return directed end }
local reads = 0
local source = { GetValue = function(_, player) reads = reads + 1; return allowed[player] end }
_DataSources = { ["k:0x08f73707b5922e00"] = { ["k:0x95ee2f82995715a1"] = { ["k:0x1b4410b3fe3102ca"] = { ["k:0x9c41304e1a49a6bf"] = { ["k:0xef49e4376f2fa46c"] = source } } } } }
local function widget(id, alpha) local w = { id = id, alpha = alpha, sets = 0 }
  function w:GetAlpha() return self.alpha end
  function w:SetAlpha(a, t) self.alpha = a; self.sets = self.sets + 1 end
  return w end
local built = {}
local game_build = function(name, options) local w = widget(name, 0.8); built[#built+1] = w; return w, "second result" end
MenuBuilder = { BuildRegisteredType = game_build }

assert(loadfile(MOD_FILE))(); tick(2)
check("hooked, nothing logged without a log file", MenuBuilder.BuildRegisteredType ~= game_build and #lines == 0)
CursedVanillaPlusMenuLog = { add_line = function(t) lines[#lines+1] = t; say("   log: "..t) end }
tick(1); check("waiting 'ready' line comes out", count("ready") == 1)
local other, second = MenuBuilder.BuildRegisteredType("k:0xsomethingelse", { controllerIndex = 0 })
check("other widgets pass through, all results kept", other ~= nil and second == "second result")
local tracker = MenuBuilder.BuildRegisteredType("k:0x5985ec6e703283a7", { controllerIndex = 0 })
local splash = MenuBuilder.BuildRegisteredType("k:0x50d71334f6777714", { controllerIndex = 0 })
tick(1); check("setting Off: tracker and splash see-through", tracker.alpha == 0 and splash.alpha == 0 and count("hidden") == 2)
check("other widget untouched", other.alpha == 0.8)
tracker.alpha = 1; tick(1); check("the intro shows it again: hidden again, no new log line", tracker.alpha == 0 and count("hidden") == 2)
local sets = tracker.sets; tick(5); check("stays hidden without setting it again and again", tracker.sets == sets)
allowed[0] = true; tick(1); check("setting On: own alpha back", tracker.alpha == 0.8 and splash.alpha == 0.8 and count("given back") == 2)
tick(3); check("On: left alone", tracker.alpha == 0.8)
allowed[0] = nil; tick(2); check("value unreadable: left alone", tracker.alpha == 0.8)
allowed[0] = false; tick(1); check("Off again: hidden again", tracker.alpha == 0 and splash.alpha == 0)
local next_tracker = MenuBuilder.BuildRegisteredType("k:0x5985ec6e703283a7", { controllerIndex = 0 })
tick(1); check("next match: new tracker hidden, the old one dropped", next_tracker.alpha == 0)
tracker.alpha = 1; tick(1); check("old tracker no longer touched", tracker.alpha == 1)
local broken = MenuBuilder.BuildRegisteredType("k:0x50d71334f6777714", { controllerIndex = 1 })
broken.GetAlpha = function() error("widget gone") end; allowed[1] = false
tick(3); check("a broken widget: one error line", count("ERROR") == 1 and next_tracker.alpha == 0)
assert(loadfile(MOD_FILE))(); tick(2)
check("loaded again: the old hook is undone, one timer", #timers == 1 and MenuBuilder.BuildRegisteredType ~= game_build)
local after = MenuBuilder.BuildRegisteredType("k:0x5985ec6e703283a7", { controllerIndex = 0 })
check("the new copy builds through the game's own function", after ~= nil and built[#built] == after)

-- Directed: the tracker is never hidden by us.
local d_tracker = MenuBuilder.BuildRegisteredType("k:0x5985ec6e703283a7", { controllerIndex = 0 })
allowed[0] = false; directed = false; tick(1); check("standard, Off: hidden", d_tracker.alpha == 0)
directed = true; tick(1); check("Directed, even with 'allowed' false: alpha given back", d_tracker.alpha == 0.8 and count("Directed: true") == 1)
d_tracker.alpha = 1; tick(3); check("Directed: left alone after the intro", d_tracker.alpha == 1)
CONDITIONS = {}; Game = { ["k:0x0c37e66052207fed"] = function() return "zm_guided" end }
tick(2); check("no condition, game type zm_guided: still left alone", d_tracker.alpha == 1)
Game = { ["k:0x0c37e66052207fed"] = function() return "xhash: #x016d85a674413b1f5" end }
tick(2); check("game type only as its hash: still Directed", d_tracker.alpha == 1)
Game = nil; tick(2); check("mode unreadable: left alone", d_tracker.alpha == 1 and count("Directed: nil") == 1)
Game = { ["k:0x0c37e66052207fed"] = function() return "zm_rb" end }
tick(1); check("game type zm_rb, Off: hidden again", d_tracker.alpha == 0)
out:close()
