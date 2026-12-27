-- Ultra gun names (Commando / Predator): name beside the ammo, prompt title, prompt colour entry.
local out = io.open(OUT_FILE, "w"); local function say(t) out:write(t.."\n") out:flush() end
local function check(n, ok) say((ok and "PASS " or "FAIL ")..n) end
local hashes = {}
function xhash(t) t = t:lower(); hashes[t] = hashes[t] or setmetatable({}, {__tostring=function() return "xhash: "..t end}); return hashes[t] end
function xhashdvar(t) return t end
local switch, carried = "", ""
Dvar = { GetDvarString = function(n) return n == "cvp_ultra_gun_names" and switch or n == "cvp_ultra_gun_carried" and carried or "" end }
CursedVanillaPlusMenuLog = { add_line = function(t) say("   log: "..t) end }
Engine = { GetFirstActiveController = function() return 0 end }
local timers = {}
LUI = { UIElement = { new = function() return { Wait = function() local t = {}; timers[#timers+1] = t; return t end } end }, GetRoot = function() return { addElement = function() end } end }
local function tick(n) for _ = 1, n or 1 do local now = timers; timers = {}; for _, t in ipairs(now) do t.onComplete() end end end
local held = { name = "", rarity = 0, pap = 0 }
local function source(k) return { GetValue = function() return held[k] end } end
DataSources = { alwaysLoaded = { player = { currentWeapon = { name = source("name") } } } }
local looked_at
Game = { [xhash("0x9196F372D8C10CA1")] = function() return looked_at end }
local RARITY = xhash("0x63A56EF37819B0CA")
local xm4_entry = { [RARITY] = 4, title = "xm4" }
COMMON_ITEM = { [xhash("0xA0065FCADF0733A5")] = function(gun, rarity) if gun == "nothing" then return nil end return xm4_entry end }
local Text = {}; Text.__index = Text; function Text.setText(self, t) self.shown = t; self.sets = (self.sets or 0) + 1 end
local function new_text() return setmetatable({}, Text) end
local corner_source = "XM4"
_DataSources = { [xhash("0x08a25107b54a1a2f")] = { [xhash("0x4580fab03b7eb9c0")] = { [xhash("0xa55a4e6de0bb623a")] = { [xhash("0x455f116bf695c8f6")] = { GetValue = function() return corner_source end } } } } }
MenuBuilder = { BuildRegisteredType = function(name)
  local w = {}
  if name == xhash("0x05671CB57EB82497") then local t = new_text(); t:setText(corner_source); w[xhash("0x2989878A1C3A5CD1")] = t end
  if name == xhash("0xC602170082C1A2BA") then w[name] = new_text() elseif name == xhash("0xE9B31C304386DA44") then w[xhash("0x3A506CB501761960")] = new_text() end
  return w, "second" end }
dofile(MOD_FILE); tick(2)
local w, second = MenuBuilder.BuildRegisteredType(xhash("0xC602170082C1A2BA")); local hud = w[xhash("0xC602170082C1A2BA")]
check("builder answers kept", second == "second")
local card = MenuBuilder.BuildRegisteredType(xhash("0xE9B31C304386DA44"))[xhash("0x3A506CB501761960")]
MenuBuilder.BuildRegisteredType(xhash("0x1111111111111111"))
local OURS = "t10_ar_p01_coslo723_mp"
carried = "Commando"; held = { name = OURS .. "+t10_zm_coslo723" }; hud:setText("XM4", 0); tick(2)
check("switched off: the game's name", hud.shown == "XM4")
switch = OURS .. ";Commando;Predator"; tick(1); check("switched on: Commando", hud.shown == "Commando")
local sets = hud.sets; tick(20); check("then left alone", hud.sets == sets)
hud:setText("XM4", 0); check("game writes again: Commando at once", hud.shown == "Commando")
carried = "Predator"; tick(1); check("Pack-a-Punched: Predator", hud.shown == "Predator")
held.name = "sat_me_knife_mp"; hud:setText("Knife", 0); check("melee in hand while carried: Knife", hud.shown == "Knife"); held.name = OURS .. "+x"; hud:setText("XM4", 0); check("back in hand: Predator at once", hud.shown == "Predator")
carried = ""; hud:setText("XM4", 0); check("picked up, script not there yet: XM4", hud.shown == "XM4"); carried = "Commando"; for _ = 1, 30 do MenuBuilder.BuildRegisteredType(xhash("0xE9B31C304386DA44")) end; tick(1); check("script tells later, after 30 prompts: Commando", hud.shown == "Commando")
carried = ""; held = { name = OURS .. "+x" }; tick(1); check("own legendary XM4: XM4", hud.shown == "XM4")
hud:setText("XM4", 0); check("own XM4 written: XM4", hud.shown == "XM4")
held = { name = "sat_sm_orca_mp+x", rarity = 5, pap = 0 }; hud:setText("Ryden 45K", 0); tick(1); check("another ultra gun keeps its name", hud.shown == "Ryden 45K")
looked_at = { customWeaponName = OURS .. "+x", commonItemMetaData = { rarity = 5, papLevel = 0 } }; card:setText("XM4"); check("prompt: Commando", card.shown == "Commando")
looked_at = { customWeaponName = OURS .. "+x", commonItemMetaData = { rarity = 5, papLevel = 2 } }; card:setText("Clamp"); check("prompt packed: Predator", card.shown == "Predator")
looked_at = { customWeaponName = OURS .. "+x", commonItemMetaData = { rarity = 3, papLevel = 0 } }; card:setText("XM4"); check("prompt of an own XM4: XM4", card.shown == "XM4")
looked_at = nil; card:setText("Salvage"); check("prompt of another item", card.shown == "Salvage")
looked_at = { customWeaponName = OURS, commonItemMetaData = { rarity = 5 } }; card:setText("XM4"); looked_at = nil; tick(1); card:setText("Self-Revive"); check("prompt after ours", card.shown == "Self-Revive")
local lookup = COMMON_ITEM[xhash("0xA0065FCADF0733A5")]
local e = lookup("t10_ar_p01_coslo723", 5); check("entry at ultra: rarity 5, the rest the game's", e[RARITY] == 5 and e.title == "xm4")
check("the game's own entry untouched", xm4_entry[RARITY] == 4)
check("entry at legendary: the game's", lookup("t10_ar_p01_coslo723", 4) == xm4_entry)
check("entry of another gun: the game's", lookup("sat_sm_orca", 5) == xm4_entry)
check("no entry stays no entry", lookup("nothing", 5) == nil)
carried = "Commando"; held = { name = OURS }; hud:setText("XM4", 0); check("ours again", hud.shown == "Commando")
local corner = MenuBuilder.BuildRegisteredType(xhash("0x05671CB57EB82497"))[xhash("0x2989878A1C3A5CD1")]
check("corner built with ours in hand: the game's name first", corner.shown == "XM4"); tick(1); check("then Commando without a gun switch", corner.shown == "Commando")
carried = "Predator"; corner:setText("XYSTER MEISTER"); check("corner packed: Predator", corner.shown == "Predator")
held = { name = "sat_sh_corso_mp" }; corner:setText("X10-SI-T FRACTURE"); tick(2); check("corner, another gun: its name", corner.shown == "X10-SI-T FRACTURE")
held = { name = OURS }; carried = ""; corner:setText("XYSTER MEISTER"); tick(1); check("corner, own packed XM4: its name", corner.shown == "XYSTER MEISTER")
carried = "Predator"; tick(1); check("corner: ours again", corner.shown == "Predator")
switch = ""; tick(1); check("next match without the gun: the game's name", hud.shown == "XM4" and corner.shown == "XYSTER MEISTER")
switch = OURS .. ";Commando;Predator"; tick(1); dofile(MOD_FILE)
check("file loaded again: one hook, name put back", hud.shown == "XM4" and COMMON_ITEM[xhash("0xA0065FCADF0733A5")]("t10_ar_p01_coslo723", 4) == xm4_entry)
out:close()
