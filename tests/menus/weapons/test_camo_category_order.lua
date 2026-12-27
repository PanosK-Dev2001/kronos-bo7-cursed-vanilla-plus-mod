-- Offline test for cursed_vanilla_plus_camo_category_order_post.lua: the BO7 Cut tile's name.
local out = io.open(OUT_FILE, "w"); local function say(t) out:write(t.."\n") out:flush() end
local function check(n, ok) say((ok and "PASS " or "FAIL ")..n) end
local names = {}; local function key(t) t = t:lower(); names[t] = names[t] or setmetatable({}, {__tostring=function() return "xhash: "..t end}); return names[t] end
CLUA = { PushXHash = key }
dofile(MOD_FILE)
local fix = CursedVanillaPlusMenuFixes["camo order"]
fix.game_hash = function(_, h) return key(h) end
local LOOT_ID = key("0x8028887f70bf5eba")
local function camo(n) return { [LOOT_ID] = n } end
local kronos_camos = { camo("sat_camo_exotic_01"), camo("sat_camo_exotic_02"), camo("sat_camo_pap_zm1_01"), camo("sat_camo_relic_zm1_01") }
local weapon = "sat_pi_alcor"
local function pass_on(...) return ... end
WEAPON_CAMO_CATEGORY = { [key("0x2931b7f8ff93f2af")] = nil,
  [key("0xa5b4e3922e70bfe6")] = function() return kronos_camos end,
  [key("0x9a9d38f26b83d305")] = pass_on, [key("0xe3f525aa32807849")] = pass_on, [key("0x3b7ace65b86ba5d5")] = pass_on,
  [key("0x6c9c8cfe88a4825e")] = function() return 1 end }
WEAPON_CAMO = { [key("0xcc8ead9ead6e2a32")] = pass_on }
LOOT = { [key("0x3d5d69ba555e016d")] = function(id) return id end, [key("0x33568d3533d63f69")] = function() return true end }
LOADOUT = { [key("0x77d09d94b38f7ab0")] = function() return 0 end, [key("0x5332ce251602c7a1")] = function() return weapon end }
local function open_tab()
  local tiles = { { name = "Unlocked" }, { name = "MWIII", bundle = "mw3" }, { name = "MWII", bundle = "mw2" }, { name = "BO7 Cut Content", bundle = "kronos cut", countDescription = "^1" .. "4^7/4" }, { name = "BO6", bundle = "bo6" }, { name = "PROMOTIONAL", ref = "incentive", bundle = "promo" } }
  WEAPON_CAMO_CATEGORY[key("0x2931b7f8ff93f2af")] = tiles
  fix.before_call(function(t) say("   log: " .. t) end, nil, { controllerIndex = 0 })
  local shown = {}; for _, t in ipairs(tiles) do shown[#shown + 1] = t.name end
  return table.concat(shown, ","), tiles
end
local list = open_tab()
check("BO7 weapon: BO7 Cut and BO7 PAP", list:find("BO7 Cut", 1, true) and list:find("BO7 PAP", 1, true) and not list:find("BO7,", 1, true))
weapon = "t10_pi_p14_mable"
local list2, tiles2 = open_tab()
check("BO6 weapon: BO7 and BO7 PAP", list2:find("BO7,", 1, true) or list2:sub(-4) == ",BO7")
check("BO6 weapon: no BO7 Cut", not list2:find("BO7 Cut", 1, true))
local placed_last; for _, t in ipairs(tiles2) do if t.name == "BO7" then placed_last = t end end
check("BO6 weapon: the BO7 tile keeps BO7 Cut's place in the order", placed_last and placed_last.cvp_name == "BO7 Cut" and placed_last.totalCount == 2)
-- BO6 weapon: across the top row Promotional, BO7, BO7 PAP; across the bottom BO6, MWIII, MWII.
-- The list fills column by column: Promotional, BO6, BO7, MWIII, BO7 PAP, MWII.
check("BO6 weapon: no Unlocked, the user's order", list2 == "PROMOTIONAL,BO6,BO7,MWIII,BO7 PAP,MWII")
local at = WEAPON_CAMO_CATEGORY[key("0x9a9d38f26b83d305")]
check("BO6 weapon: first tile opens Promotional", at(0, 1 - 1) == "promo" and at(0, 6 - 1) == "mw2")
local after = WEAPON_CAMO_CATEGORY[key("0x3b7ace65b86ba5d5")]
local n1, b1 = after(0, 1 - 1)
local n2, b2 = after(0, 6 - 1)
check("BO6 weapon: arrows in reading order", b1 == "kronos cut" and n1 == 3 - 1 and b2 == "promo" and n2 == 0)
-- Opening a tile closes the tiles and the game empties the list. Equipping a camo looks the category up again.
local LIST, BEFORE = key("0x2931b7f8ff93f2af"), key("0xe3f525aa32807849")
for _, name in ipairs({ "t10_pi_p14_mable", "sat_pi_alcor" }) do
  weapon = name
  local _, tiles = open_tab()
  local opened = {}; for place, t in ipairs(tiles) do if t.bundle then opened[place - 1] = t.bundle end end
  WEAPON_CAMO_CATEGORY[LIST] = {}
  local all_same = true; for number, bundle in pairs(opened) do if at(0, number) ~= bundle then all_same = false end end
  check(name .. ": after equipping, every category stays open", all_same and next(opened) ~= nil)
  local number, bundle = after(0, 2); local back, back_bundle = WEAPON_CAMO_CATEGORY[BEFORE](0, number)
  check(name .. ": arrows still in our order in a category", back == 2 and back_bundle == opened[2] and bundle == opened[number])
  fix.before_call(function() end, nil, { controllerIndex = 0 })
  check(name .. ": the empty list is never taken as ours", at(0, 2) == opened[2])
  WEAPON_CAMO_CATEGORY[LIST] = { { name = "another screen's tile" } }
  check(name .. ": another screen's list: the game's own answer", at(0, 2) ~= opened[2])
end
weapon = "t10_pi_p14_mable"
check("BO7 weapon: Unlocked still first", list:sub(1, 9) == "Unlocked,")
say("   tiles BO7: " .. list .. " | BO6: " .. list2)
say("PASS no errors")
out:close()
