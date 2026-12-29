-- Offline test for cursed_vanilla_plus_map_rewards_box_post.lua, with the real fix runner beside it and a
-- stand-in for the game's box: rewards by playlist number, and the kind of reward by "is this a Survival card?".
local out = io.open(OUT_FILE, "w"); local function say(t) out:write(t.."\n") out:flush() end
local function check(n, ok) say((ok and "PASS " or "FAIL ")..n) end
local function H(n) return "X:" .. n:lower() end
CLUA = { PushXHash = H, PushXHashAsset = function(n) return "A:" .. n:lower() end }
local errors = 0
CursedVanillaPlusMenuLog = { add_line = function(t) if t:find("ERROR", 1, true) then errors = errors + 1 end say("   log: " .. t) end }
local timers = {}
LUI = { UIElement = { new = function() return { Wait = function() local t = {}; timers[#timers + 1] = t; return t end } end }, GetRoot = function() return { addElement = function() end } end }
local function tick() local now = timers; timers = {}; for _, t in ipairs(now) do t.onComplete() end end

-- the game: cards, and rewards per official playlist
local CARDS, COUNT, VISIBLE = H"0x837a1ca9e92f5696", H"0xfd6d763bea2f5597", H"0x1472570feabfa322"
local PAGES = H"0x699a8e44f88833d0"
local COMPLETE, BAR, TEXT, KIND, NAME = H"0x2e14f2a942bbbe52", H"0x9a265b103329b52d", H"0xb7b3ba969fa8b7bf", H"0xdc95b67d76025a42", H"0xe1a6e78321bdcca3"
local function source(v) return { GetValue = function() return v end } end
local function card(name, number, survival) return { playlistRef = name, playlistID = number, other = "of " .. name, playlistDataSource = { isZMSurvivalPlaylist = source(survival == true), mapName = source("map of " .. name) } } end
local cards = {
  card("sat_zm_mantis", 1000000001),                              -- 1 Paradox Junction, Standard
  card("lumen_zm_rogue_card_09f6261fd8a91a5e", 1000000002),       -- 2 Rogue Run, Endurance
  card("sat_zm_mantis_starting_room", 1000000003),                -- 3 Starting Room, Paradox Junction
  card("sat_zm_farm", 515, true),                                 -- 4 Survival with an official number
  card("lumen_zm_rogue_card_unknown", 1000000005),                -- 5 a new card of Kronos
  card("sat_zm_ruby", 72),                                        -- 6 Astra Malorum, Standard: in the table of quests
}
local rewards = { [675] = "Uncommon Starting Pistol", [527] = "Armor Gettin'", [515] = "Farm reward" }
local lists_given = 0
Lobby = { [CARDS] = function() lists_given = lists_given + 1; return cards end }
local place, broken = 1, false
local place_source = { GetValue = function() return place end }
local function selected() return Lobby[CARDS](0)[place] end
local function count(c) if c.playlistDataSource.isZMSurvivalPlaylist:GetValue(0) then return rewards[c.playlistID] and 3 or 0 end return c.playlistRef == "sat_zm_mantis" and 2 or c.playlistRef == "sat_zm_ruby" and (c.playlistID == 72 and 3 or 2) or 0 end
PlaylistUtils = {
  [COUNT] = function(player, which) return count(Lobby[CARDS](player)[which]) end,
  [VISIBLE] = function(_, where) return function(player) return count(Lobby[CARDS](player)[where:GetValue(player)]) > 0 end end,
  [PAGES] = function(where) return function(player) return count(Lobby[CARDS](player)[where:GetValue(player)]) end end,
  [KIND] = function() return function() return selected().playlistDataSource.isZMSurvivalPlaylist:GetValue(0) and 1 or 3 end end,
  [NAME] = function() return function() if broken then error("broken") end return rewards[selected().playlistID] or "" end end,
  [COMPLETE] = function() return function() return false end end,
  [BAR] = function() return function() return 0 end end,
  [TEXT] = function() return function() return "0/5" end end,
}
for _, hash in ipairs({ "0x8012b465d0fda4af", "0x73941886fdfd936b", "0xa45be3b374c77c48", "0x7372d5c43559c73c", "0x8163a33869cd5674", "0xc8e8d86e174c1923" }) do
  PlaylistUtils[H(hash)] = function() return function() return selected().playlistID end end
end
Engine = { [H"0xaed84c33ec5f01ea"] = function(text, done, needed) return text == "A:0x4589b9d3130dd7a5" and done .. "/" .. needed or "?" end }
local locked, choice_off = {}, false
CursedVanillaPlusOptions = { is_reward_unlocked = function(reward) return not choice_off and not locked[reward or "other"] end }
local page = 1

local function at(which)
  place = which
  local box = { count = PlaylistUtils[COUNT](0, which) }
  for name, hash in pairs({ visible = VISIBLE, complete = COMPLETE, bar = BAR, text = TEXT, kind = KIND, name = NAME }) do box[name] = PlaylistUtils[hash]({ GetValue = function() return page end }, place_source)(0) end
  return box
end
check("before: a third page on Astra Malorum", at(6).count == 3 and PlaylistUtils[PAGES](place_source)(0) == 3)
check("before: no box in Rogue Run and Starting Room", at(2).count == 0 and at(3).count == 0 and not at(2).visible)
dofile(MOD_FILE); dofile((MOD_FILE:gsub("[^\\/]+$", "cursed_vanilla_plus_menu_fixes_loader_post.lua"))); tick(); tick()

local standard = at(1)
check("Standard as before", standard.count == 2 and standard.visible and standard.kind == 3 and standard.complete == false and standard.bar == 0 and standard.text == "0/5")
local rogue = at(2)
check("Rogue Run: the box shows, with the rewards of the official playlist", rogue.count == 3 and rogue.visible and rogue.kind == 1 and rogue.name == "Uncommon Starting Pistol")
check("Rogue Run switch on: completed", rogue.complete == true and rogue.bar == 1 and rogue.text == "5/5")
choice_off = true; rogue = at(2)
check("Rogue Run switch off: shows, not completed", rogue.count == 3 and rogue.visible and rogue.complete == false and rogue.bar == 0 and rogue.text == "0/5")
local room = at(3)
check("Starting Room: no box, as in Kronos", room.count == 0 and not room.visible)
choice_off = false; check("also with the switch on", at(3).count == 0 and not at(3).visible)
locked["armor upgrades"] = true
page = 1; local first = at(2); page = 2; local second = at(2); page = 3; local third = at(2); page = 1
check("Custom: each page follows its own switch", first.complete == true and first.text == "5/5" and second.complete == false and second.bar == 0 and second.text == "0/5" and third.complete == true)
locked = {}; choice_off = true
local survival = at(4)
check("Survival: hidden", survival.count == 0 and survival.visible == false)
local unknown = at(5)
check("a card we do not know: as before", unknown.count == 0 and not unknown.visible and unknown.kind == 3)
choice_off = false    -- the switches on: a reward of ours would show as completed
local astra = at(6)
check("Astra Malorum: the page CHALLENGES is gone, the box stays", astra.count == 2 and astra.visible)
check("both ways to count the pages agree, so the last one is Intel", PlaylistUtils[PAGES](place_source)(0) == 2)
check("its rewards are not marked as completed by us", astra.complete == false and astra.bar == 0 and astra.text == "0/5")
check("outside the box Astra Malorum keeps its number", Lobby[CARDS](0)[6].playlistID == 72)
place = 2
check("the other values follow too", PlaylistUtils[H"0x8163a33869cd5674"](source(1), place_source)(0) == 675)
check("outside the box: Kronos's own card and number", Lobby[CARDS](0) == cards and Lobby[CARDS](0)[2].playlistID == 1000000002)
broken = true
check("an error of the game stays an error", pcall(PlaylistUtils[NAME](source(1), place_source), 0) == false)
broken = false
check("and the cards are normal after it", Lobby[CARDS](0) == cards)
place = 99
check("no card selected: the game's own answer", PlaylistUtils[COMPLETE](source(1), place_source)(0) == false)
CursedVanillaPlusOptions = nil; place = 2
check("the switches not there yet: completed", PlaylistUtils[COMPLETE](source(1), place_source)(0) == true)
check("no errors in the log", errors == 0)
CursedVanillaPlusMenuFixesLoader.stop()
check("after a reload undoes it: no box", at(2).count == 0 and at(3).count == 0 and at(6).count == 3)
out:close()
