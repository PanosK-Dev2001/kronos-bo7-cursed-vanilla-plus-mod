local out = io.open(OUT_FILE, "w"); local function say(t) out:write(t.."\n") out:flush() end
local function check(n, ok) say((ok and "PASS " or "FAIL ")..n) end
local hashes = {}
function xhash(t) t = t:lower(); hashes[t] = hashes[t] or setmetatable({}, {__tostring=function() return "xhash: "..t end}); return hashes[t] end
local real_log = { add_line = function(t) say("   log: "..t) end }
local timers = {}
LUI = { UIElement = { new = function() return { Wait = function() local t = {}; timers[#timers+1] = t; return t end } end }, GetRoot = function() return { addElement = function() end } end }
local menu_open, game_calls = false, 0
LUI.GobbleGumLayer = { [xhash("0x2a03d95d9e3a9a1c")] = function(p) return menu_open end, TrapsInput = function(layer, event, act) game_calls = game_calls + 1; if event.down and event.button == "left" then menu_open = true end; return "game" end }
local layer = { _controllerIndex = 0 }
local function press(button, down) return LUI.GobbleGumLayer.TrapsInput(layer, { qualifier = "dpad", button = button, down = down }, true) end
local NONE = 10
GOBBLEGUM = { [xhash("0x145efcb6929e31e1")] = NONE, [xhash("0xc1dbbf2e5176f527")] = function(m, p) return m:GetValue(p) ~= NONE end }
local function rect(w) return w.l, w.t, w.r, w.b end
local function new_widget(l, t, r, b) return { l=l, t=t, r=r, b=b, getCurrentGlobalRect = rect } end
local function link(parent, kids) parent.getFirstChild = function() return kids[1] end
  for i, k in ipairs(kids) do k.getNextSibling = function() return kids[i+1] end; k.getParent = function() return parent end end end
-- HUD: three slots with GobbleGums 29, 5, 93 (the match log)
local values = { 29, 5, 93 }
local slots = {}
for i = 1, 3 do local s = new_widget(1529, 579+(i-1)*64, 1949, 641+(i-1)*64); s.alpha = 0.9; local model = { GetValue = function(_, p) return values[i] end }
  s.GetDataSource = function() return { [xhash("0x83cf8e8f9081468b")] = model } end
  s.SetAlpha = function(self, a, ms) self.alpha = a end; s.GetAlpha = function(self) return self.alpha end; slots[i] = s end
local list = new_widget(1529, 579, 1984, 779); link(list, slots)
local hud = new_widget(23, 8, 2008, 1072); hud[xhash("0x29dc929234996ed2")] = list
local open_prompt, key_prompt = { alpha = 1 }, { alpha = 0, sets = 0 }
for _, p in ipairs({ open_prompt, key_prompt }) do p.SetAlpha = function(self, a) self.alpha = a; self.sets = (self.sets or 0) + 1 end; p.GetAlpha = function(self) return self.alpha end end
hud[xhash("0x5f77d88236631736")], hud[xhash("0xbd508949ec3104f9")] = open_prompt, key_prompt
-- the overview in a match: pack 870 wide at 580, row centred, frame pinned left at 16 (scale 1)
local function new_pack(pack_left, pack_width, item_width, gap, frame_local_left, frame_width, scale, item_top)
  item_top = item_top or 336
  local items, row_width = {}, 5 * item_width + 4 * gap
  local row_left = pack_left + (pack_width - row_width) / 2
  for i = 1, 5 do items[i] = new_widget(row_left + (i-1)*(item_width+gap), item_top, row_left + (i-1)*(item_width+gap) + item_width, item_top + 124) end
  local row = new_widget(row_left, 336, row_left + row_width, 460); link(row, { items[5], items[2], items[1], items[4], items[3] })
  local pack = new_widget(pack_left, 290, pack_left + pack_width, 470); pack[xhash("0xda540426d753409c")] = row
  local frame = { place = { leftAnchor = 0, rightAnchor = 1, topAnchor = 0, bottomAnchor = 1, left = frame_local_left, right = frame_local_left + frame_width, top = 46, bottom = 180 }, moves = 0 }
  frame.getParent = function() return pack end
  frame.getCurrentGlobalRect = function(self) return pack_left + self.place.left * scale, 336 + (self.place.top - 46) * scale, pack_left + self.place.right * scale, 336 + (self.place.bottom - 46) * scale end
  frame.GetAnchorsAndPosition = function(self) local p = self.place; return { leftAnchor = p.leftAnchor, rightAnchor = p.rightAnchor, topAnchor = p.topAnchor, bottomAnchor = p.bottomAnchor, left = p.left, right = p.right, top = p.top, bottom = p.bottom } end
  frame.SetAnchorsAndPosition = function(self, a, b, c, d, l, r, t, bo) assert(a == 0 and b == 1 and c == 0 and d == 1 and math.abs(bo - t - 134) < 0.01); self.place.left, self.place.right, self.place.top, self.place.bottom = l, r, t, bo; self.moves = self.moves + 1 end
  return frame, items
end
local next_build
MenuBuilder = { BuildRegisteredType = function(name) return next_build, "second", 3 end }
local function tick(n) for _ = 1, n or 1 do local now = timers; timers = {}; for _, t in ipairs(now) do t.onComplete() end end end
local function centred(frame, items) local fl, ft, fr, fb = frame:getCurrentGlobalRect(); return math.abs((fl + fr) / 2 - (items[1].l + items[3].r) / 2) < 1.6 and math.abs((ft + fb) / 2 - (items[1].t + items[1].b) / 2) < 1.6 end
dofile(MOD_FILE); tick(2)
CursedVanillaPlusMenuLog = real_log
next_build = hud; local a, b, c = MenuBuilder.BuildRegisteredType(xhash("0x91AC3E89B457D0B1"), { controllerIndex = 0 }); check("builder answers kept", a == hud and b == "second" and c == 3)
tick(3); check("full slots: all shown", slots[1].alpha == 0.9 and slots[2].alpha == 0.9 and slots[3].alpha == 0.9)
check("full slots: D-pad left goes to the game", press("left", true) == "game"); menu_open = false
values[1] = NONE; tick(2); check("first used: hidden, others shown", slots[1].alpha == 0 and slots[2].alpha == 0.9 and slots[3].alpha == 0.9)
check("slots not moved", slots[2].l == 1529 and slots[2].t == 643 and slots[3].t == 707)
values[2] = NONE; tick(2); check("two used: only the last shown", slots[1].alpha == 0 and slots[2].alpha == 0 and slots[3].alpha == 0.9)
check("one left: Open prompt still shown", open_prompt.alpha == 1)
values[3] = NONE; tick(2); check("all used: Open prompt hidden", open_prompt.alpha == 0)
local calls = game_calls; local answer = press("left", true); check("all used: D-pad left skips the menu, goes to the weapon", answer == false and game_calls == calls and not menu_open)
check("all used: its release and other buttons still go to the game", press("left", false) == "game" and press("up", true) == "game" and game_calls == calls + 2)
values[3] = 93; tick(2); check("a GobbleGum back: Open prompt shown with its own alpha", open_prompt.alpha == 1 and slots[3].alpha == 0.9)
check("the up / down hint is never touched, stays see-through", key_prompt.alpha == 0 and key_prompt.sets == 0)
local faded = { alpha = 0, SetAlpha = function(self, a) self.alpha = a end, GetAlpha = function(self) return self.alpha end }
hud[xhash("0x5f77d88236631736")] = faded; values[3] = NONE; tick(2); values[3] = 93; tick(2); check("a prompt the game had see-through gets 0 back, not 1", faded.alpha == 0); hud[xhash("0x5f77d88236631736")] = open_prompt
check("a GobbleGum back: D-pad left opens the menu again", press("left", true) == "game" and menu_open); menu_open = false
slots[1].alpha = 0.9; tick(1); check("game shows it again: hidden again", slots[1].alpha == 0)
values[1] = 29; tick(2); check("GobbleGum back: shown with its own alpha", slots[1].alpha == 0.9)
local game_hud; xhashdvar = function(n) return n end; Dvar = { GetDvarString = function(n) return n == "cvp_game_hud" and game_hud or nil end }
local before = { values[1], values[2], values[3] }; values[1], values[2], values[3] = NONE, NONE, NONE; game_hud = "0"; tick(2); check("option on: empty slots hidden", slots[1].alpha == 0 and slots[3].alpha == 0 and open_prompt.alpha == 0)
game_hud = "1"; tick(2); check("option off in standard: empty slots and prompt shown", slots[1].alpha == 0.9 and slots[3].alpha == 0.9 and open_prompt.alpha == 1)
check("option off in standard: D-pad left goes to the game", press("left", true) == "game"); menu_open = false
game_hud = nil; tick(2); check("no dvar: hidden again", slots[1].alpha == 0); values[1], values[2], values[3] = before[1], before[2], before[3]; tick(1); game_hud = "1"; tick(1)
-- (the frame below is tested with the option off: it must still move)
-- frame in the overview (the match log: frame 596..994, first three 689..1077)
local frame, items = new_pack(580, 870, 124, 8, 16, 398, 1)
next_build = frame; MenuBuilder.BuildRegisteredType(xhash("0x5118C692E83630C8"), {})
local fl = frame:getCurrentGlobalRect(); check("overview frame starts 88 off", math.abs(fl - 596) < 1 and not centred(frame, items))
tick(3); local _, top, _, bottom = frame:getCurrentGlobalRect(); check("overview frame 5 higher: 331 to 465", math.abs(top - 331) < 0.1 and math.abs(bottom - 465) < 0.1)
check("overview frame centred on the first three", centred(frame, items)); local m = frame.moves; tick(20); check("then left alone", frame.moves == m)
-- the menus (pack 695 wide): already right, never touched
local menu_frame, menu_items = new_pack(153, 695, 124, 8, 16, 398, 1, 341); next_build = menu_frame; MenuBuilder.BuildRegisteredType(xhash("0x5118C692E83630C8"), {}); tick(5)
check("menu frame not touched", menu_frame.moves == 0 and centred(menu_frame, menu_items))
-- a scaled screen (0.75): moves in the frame's own units
local scaled, scaled_items = new_pack(400, 652, 93, 6, 16, 398, 0.75, 336); next_build = scaled; MenuBuilder.BuildRegisteredType(xhash("0x5118C692E83630C8"), {}); tick(4)
check("scaled screen: centred in one move", centred(scaled, scaled_items) and scaled.moves == 1)
-- something keeps putting it back: give up after 20
local stubborn, stubborn_items = new_pack(580, 870, 124, 8, 16, 398, 1); local set = stubborn.SetAnchorsAndPosition
stubborn.SetAnchorsAndPosition = function(self, ...) self.moves = self.moves + 1 end
next_build = stubborn; MenuBuilder.BuildRegisteredType(xhash("0x5118C692E83630C8"), {}); tick(60); check("stubborn frame: gives up after 20", stubborn.moves == 20)
check("still one timer", #timers == 1)
game_hud = "0"; values[1] = NONE; tick(1); local hidden_before = slots[1].alpha; dofile(MOD_FILE); check("reload shows hidden slots again", hidden_before == 0 and slots[1].alpha == 0.9)
-- leaving a match (2026-12-20): the pack (290 to 470) goes below "Saving..." (264.5 to 321.5), with its frame and row
local function leaving(with_saving, scale)
  local f = new_pack(580, 870, 124, 8, 16, 398, 1); local pack = f:getParent()
  local place = { leftAnchor = 0.5, rightAnchor = 0.5, topAnchor = 0, bottomAnchor = 1, left = -435, right = 435, top = 290, bottom = 470 }; pack.moves = 0
  pack.getCurrentGlobalRect = function() return 1015 + place.left * scale, place.top * scale, 1015 + place.right * scale, place.bottom * scale end
  pack.GetAnchorsAndPosition = function() return place end
  pack.SetAnchorsAndPosition = function(self, a, b, c, d, l, r, t, bo) place = { leftAnchor = a, rightAnchor = b, topAnchor = c, bottomAnchor = d, left = l, right = r, top = t, bottom = bo }; self.moves = self.moves + 1 end
  local board = {}; pack.getParent = function() return board end
  if with_saving then board[xhash("0x76a642e0e2bbc8f5")] = { [xhash("0xbe5026b5336c8ae0")] = new_widget(719, 264.5 * scale, 1219, 321.5 * scale) } end
  next_build = f; MenuBuilder.BuildRegisteredType(xhash("0x5118C692E83630C8"), {}); tick(30)
  return pack, function() return place end
end
local pack, place = leaving(true, 1); local p = place()
check("leaving: pack 8 below Saving, same size and sides, one move", math.abs(p.top - 329.5) < 0.1 and math.abs(p.bottom - 509.5) < 0.1 and p.left == -435 and p.right == 435 and p.leftAnchor == 0.5 and p.bottomAnchor == 1 and pack.moves == 1)
check("leaving: clear of a four-player table (566)", p.bottom < 566)
pack, place = leaving(true, 0.75); local l, t, r, b = pack:getCurrentGlobalRect(); check("leaving, scaled screen: 8 below Saving in one move", math.abs(t - (321.5 * 0.75 + 8)) < 0.1 and pack.moves == 1)
pack, place = leaving(false, 1); check("Select in a match, no Saving text: pack not moved", pack.moves == 0 and place().top == 290)
