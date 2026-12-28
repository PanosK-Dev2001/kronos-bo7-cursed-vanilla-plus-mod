-- Cursed Vanilla Plus: the ammo count in the circle of the weapon corner (the user, 2026-12-18).
--
-- Bottom right of the match HUD, the Aetherium theme draws a circle with a picture of
-- the weapon in your hands, and the ammo count left of it. With a gun we hide the
-- picture and put the ammo count in the middle of the circle, and the fire mode icons
-- go under the circle. With a melee weapon (game name "<game>_me_...", such as
-- sat_me_knife) nothing changes: its icon stays in the circle. The Ballistic Knife
-- has ammo, so it is treated as a gun (the user, 2026-12-18).
--
-- How the corner is made (public dump of the game's screen files, and the UI
-- inspector in a match, 2026-12-18): the widget ZMHUDLoadoutWidget holds
--   - the weapon picture twice (type WeaponImage): a faint copy behind, and the main one,
--   - the ammo count (type ZMAmmoCounterPanel, with an AmmoCounterPanel in it): the clip
--     number, under it the reserve, and with an akimbo gun a second clip number on the
--     left.
--   - the fire mode icons (type WeaponAltInstruction), at the bottom left.
-- With the Aetherium theme the game does not move these parts itself, so we can.
--
-- Centring: the game has no way to measure a text, and its number boxes keep their
-- width. So the width comes from the number of digits (DIGIT_WIDTH, read from a
-- screenshot), and the panel is moved so that the numbers' middle is the circle's middle.
--
-- Firing: from 10 to 9 the numbers need another place. The game writes every number with
-- setText, so we step in right after it: the 9 is in the middle from its first moment. With
-- the check alone it first stood where the last digit of the 10 was (the user, 2026-12-28).
--
-- Akimbo keeps one place for the pair instead: moving it for the left gun moved the right number too.
--
-- Weapon switch: guns with another number of digits get another place, and the game changes
-- the numbers a moment after the weapon's name. So at a switch the numbers disappear at
-- once, get their new place while hidden, and fade in again (the user, 2026-12-28). The same when
-- select fire changes akimbo pistols to one pistol or back.
--
-- The Pack-a-Punch tier (I, II, III): the game puts it closer to the circle's middle than
-- the ammo mod icon on the other side. While the corner has the game's look we move only
-- the tier, opposite the ammo mod (the user, 2026-12-18).
--
-- The scorestreak box (the framed icon with its button under it) is not in the corner: it
-- is a widget of its own, StreakList, left of it. The lightning of the circle ends just
-- right of it, so we move the box to the lightning's end (the user, 2026-12-25).
--
-- Only with the Aetherium theme. The ammo in the circle only where our HUD shows
-- (cursed_vanilla_plus_hud_changes_allowed_post.lua), the tier in every Zombies mode. Log lines "[cvp] ammo in circle: ..."
-- in cod25\poi_reg.log.

do
  ---------------------------------------------------------------------------
  -- SETTINGS (places in the widget's own units: the screen is 1080 high)
  ---------------------------------------------------------------------------
  -- Where the middle of the numbers goes: the circle's middle, measured on screenshots
  -- (2026-12-18, second look: at 259, 122 a gun's numbers were about 25 too far right
  -- and 15 too low; third look: 12 more to the left).
  local CIRCLE_MIDDLE = { x = 222, y = 107 }
  local DIGIT_WIDTH = 28             -- one digit of the clip number
  -- Akimbo: a left number with three digits gets the place of one with two. It starts with a
  -- 1, which is narrow: counted as a full digit, "101 101" stood 12 too far right (screenshot, 2026-12-28).
  local MOST_DIGITS_COUNTED_IN_AKIMBO = 2
  local RESERVE_DIGIT_WIDTH = 12     -- one digit of the reserve number under it
  -- From the top of the panel to the middle of the numbers (clip number and reserve)
  local NUMBERS_MIDDLE_Y = 50
  local DIGITS_WHEN_UNREAD = 2     -- when the game does not give the text of a number
  -- How long the ammo numbers stay away after a weapon switch, so nobody sees them jump to
  -- their new place. Exact to about 0.1 second (CHECK_EVERY_MS). 0 = never hide them.
  local SECONDS_HIDDEN_AT_SWITCH = 0.5
  -- The same for akimbo guns changed to one gun or back with select fire. Shorter: it is still
  -- the same weapon (the user, 2026-12-28).
  local SECONDS_HIDDEN_AT_SELECT_FIRE = 0.25
  local FADE_IN_MS = 150           -- then they come back this softly; 0 = at once
  -- The fire mode icons, under the circle: their widget is 100 wide (the icons sit in its
  -- right part) and 27 high; the screen ends at 229.
  -- Its left end: the icons look centred under the circle there (2026-12-18, 12 left of
  -- the first try).
  local FIRE_MODE_LEFT = 183
  local FIRE_MODE_TOP = 198
  -- The scorestreak box: how far it moves from the game's place, with every weapon.
  -- Measured on a screenshot (2560 x 1440, 2026-12-25): the box ended 97 pixels left of
  -- the lightning's end, now half of that, and its middle was 29 pixels above it.
  local SCORESTREAK_MOVE = { right = 34, down = 20 }
  -- The ammo mod icon (the lightning...) and the Pack-a-Punch tier (I, II, III) are in
  -- the ammo panel too, right of the numbers. They stay on the circle's edge instead,
  -- the ammo mod under the left number and the tier under the right one (the user,
  -- 2026-12-18): their middles, in the corner. The circle's edge is about 81 from its
  -- middle (222, 107), measured on a screenshot; 37 left and right of it is under the
  -- akimbo numbers. Then 10 more to the right, both (the user, 2026-12-18).
  local AMMO_MOD_MIDDLE = { x = 195, y = 179 }
  local PAP_TIER_MIDDLE = { x = 269, y = 179 }
  -- The tier's middle while the corner has the game's look. The game has the ammo mod at
  -- 198, 196 and the tier at 258, 190. The circle looks centred at x 232 (also the middle
  -- of the two places above), so opposite the ammo mod is 266. Not the place above:
  -- there the tier would touch the weapon picture.
  local PAP_TIER_MIDDLE_GAME_LOOK = { x = 266, y = 195 }
  -- Melee weapons treated as guns: they have ammo (Lua patterns, the game name).
  local MELEE_WITH_AMMO = { "ballisticknife" }

  ---------------------------------------------------------------------------
  -- Names of the game (hashes)
  ---------------------------------------------------------------------------
  local WEAPON_CORNER_WIDGET = GAME_NAMES.WEAPON_CORNER_WIDGET -- ZMHUDLoadoutWidget: the weapon corner
  local PICTURES = { "0x1636f88bf5d83896", "0x69cee846c0c6d4aa" }   -- the main picture and the faint one
  local AMMO_PANEL = "0x979c695fd683d45c"         -- AmmoCounterPanel
  local AMMO_PANEL_PLACE = { left = -125, right = 157, top = 40, bottom = 120 }   -- where the game puts it
  local AMMO_COUNTER_PANEL = "0xcc883c4f7bf18671" -- inside it: AmmoCounterPanel, as wide as it
  local AMMO_COUNTER = "0xbcc54b148b646f21"       -- inside that: the numbers
  local FIRE_MODE = "0xaba06547da296214"          -- WeaponAltInstruction: the fire mode icons
  local FIRE_MODE_PLACE = { left = 0, right = 100, top = 136.5, bottom = 163.5 }   -- where the game puts it
  local CLIP = "0xe42aadd653fd89a8"               -- clip number; right end at RIGHT_CLIP_END in the panel
  local LEFT_CLIP = "0xe42a9bd653fd6b12"          -- akimbo: the left gun's clip number
  local RESERVE = "0x22f67d3205d411a4"            -- reserve number, under the clip number
  -- Right ends of the numbers in the panel (UI inspector, akimbo pistol, 2026-12-18)
  local RIGHT_CLIP_END, LEFT_CLIP_END = 204.5, 131
  local SCORESTREAK_WIDGET = "0xf668b9e5a785ca3b"  -- StreakList: the scorestreak box, beside the corner
  -- In the ammo panel, placed from its right edge and its middle (UI inspector, 2026-12-18)
  local AMMO_MOD_ICON = { part = "0x4126cc0e7b8196fd", size = 32, game_place = { 25, 57, 100, 132 } }
  local PAP_TIER_ICON = { part = "0xe0b3b9f107fab685", size = 20, game_place = { 91, 111, 100, 120 } }

  local CHECK_EVERY_MS = 100
  local MAX_KEPT_WIDGETS = 4
  local MAX_LOG_LINES = 60

  ---------------------------------------------------------------------------
  -- State. If this file runs again (UI reload), the old copy is undone first.
  ---------------------------------------------------------------------------
  local previous_copy = rawget(_G, "CursedVanillaPlusAmmoInCircle")
  if type(previous_copy) == "table" and type(previous_copy.stop) == "function" then
    pcall(previous_copy.stop)
  end

  local state = {
    active = true,
    widgets = {},          -- { widget, changed, digits, tier_moved, last_weapon, hidden_ammo, followed_numbers, left_is_shown }
    scorestreaks = {},     -- { widget, moved }
    most_left_digits = {},   -- akimbo: weapon -> the most digits its left number had
    log_lines = 0,
  }
  rawset(_G, "CursedVanillaPlusAmmoInCircle", state)

  ---------------------------------------------------------------------------
  -- Helpers
  ---------------------------------------------------------------------------
  local waiting_lines = {}
  local function log_line(message)
    if state.log_lines >= MAX_LOG_LINES then return end
    state.log_lines = state.log_lines + 1
    local menu_log = rawget(_G, "CursedVanillaPlusMenuLog")
    if menu_log == nil then
      waiting_lines[#waiting_lines + 1] = message
      return
    end
    for _, waiting in ipairs(waiting_lines) do menu_log.add_line("ammo in circle: " .. waiting) end
    waiting_lines = {}
    menu_log.add_line("ammo in circle: " .. message)
  end

  local function to_hash(name)
    local xhash = rawget(_G, "xhash")
    if type(xhash) ~= "function" then return nil end
    local succeeded, hash = pcall(xhash, name)
    if succeeded then return hash end
    return nil
  end

  local function get_field(object, name)
    if object == nil then return nil end
    local succeeded, value = pcall(function() return object[name] end)
    if succeeded and value ~= nil then return value end
    local hash = to_hash(name)
    if hash == nil then return nil end
    succeeded, value = pcall(function() return object[hash] end)
    if succeeded then return value end
    return nil
  end

  -- The most values a method of the game gives back: a rectangle has four.
  local MAX_RESULTS = 4

  local function call_method(object, method_name, ...)
    local method = get_field(object, method_name)
    if type(method) ~= "function" then return nil end
    local results = { pcall(method, object, ...) }
    if results[1] then return unpack(results, 2, 1 + MAX_RESULTS) end
    return nil
  end

  local function keep_all_results(...) return { count = select("#", ...), ... } end

  local function player_number()
    local number = 0
    pcall(function() number = get_field(rawget(_G, "Engine"), "GetFirstActiveController")() or 0 end)
    return number
  end

  -- The game name of the weapon in your hands, such as "sat_pi_alcor_mp+...", or nil.
  local function weapon_in_hands()
    local data_sources = rawget(_G, "DataSources")
    local name = get_field(get_field(get_field(get_field(data_sources, "alwaysLoaded"), "player"), "currentWeapon"), "name")
    local succeeded, value = pcall(function() return name:GetValue(player_number()) end)
    if succeeded and type(value) == "string" and value ~= "" then return value end
    return nil
  end

  local function keeps_its_icon(weapon_name)
    if weapon_name:find("^%w+_me_") == nil then return false end
    local base_name = weapon_name:match("^[^+]+")
    for _, pattern in ipairs(MELEE_WITH_AMMO) do
      if base_name:find(pattern) then return false end
    end
    return true
  end

  local function theme_allows()
    local hud_theme = rawget(_G, "CursedVanillaPlusHudChangesAllowed")
    return hud_theme ~= nil and hud_theme.allows_our_hud() == true
  end

  local function is_our_theme()
    local hud_theme = rawget(_G, "CursedVanillaPlusHudChangesAllowed")
    return hud_theme ~= nil and hud_theme.is_our_theme() == true
  end

  -- Digits in a shown number part: 0 when it is hidden, DIGITS_WHEN_UNREAD when the
  -- game gives no text, and "?" after the count in the second answer then.
  local function digits_of(part)
    if part == nil or call_method(part, "IsVisible") == false then return 0, "" end
    local alpha = call_method(part, "GetAlpha")
    if type(alpha) == "number" and alpha <= 0 then return 0, "" end
    local text = call_method(part, "getText")
    if type(text) ~= "string" then return DIGITS_WHEN_UNREAD, "?" end
    return #(text:gsub("[^%d]", "")), ""
  end

  ---------------------------------------------------------------------------
  -- 1. Catch the corner widget and the scorestreak box when the game builds them
  ---------------------------------------------------------------------------
  local menu_builder, original_build, our_build
  local function hook_widget_builder()
    menu_builder = rawget(_G, "MenuBuilder")
    original_build = get_field(menu_builder, "BuildRegisteredType")
    if type(original_build) ~= "function" then original_build = nil; return end
    local widget_hash = tostring(to_hash(WEAPON_CORNER_WIDGET))
    local scorestreak_hash = tostring(to_hash(SCORESTREAK_WIDGET))
    our_build = function(widget_name, options, ...)
      local results = keep_all_results(original_build(widget_name, options, ...))
      if state.active and results[1] ~= nil then
        pcall(function()
          if tostring(widget_name) == widget_hash then
            state.widgets[#state.widgets + 1] = { widget = results[1] }
            if #state.widgets > MAX_KEPT_WIDGETS then table.remove(state.widgets, 1) end
            log_line("weapon corner built")
          elseif tostring(widget_name) == scorestreak_hash then
            state.scorestreaks[#state.scorestreaks + 1] = { widget = results[1] }
            if #state.scorestreaks > MAX_KEPT_WIDGETS then table.remove(state.scorestreaks, 1) end
            log_line("scorestreak box built")
          end
        end)
      end
      return unpack(results, 1, results.count)
    end
    menu_builder.BuildRegisteredType = our_build
    log_line("ready")
  end

  ---------------------------------------------------------------------------
  -- 2. Pictures and ammo count
  ---------------------------------------------------------------------------
  local function show_pictures(entry, shown)
    for _, name in ipairs(PICTURES) do
      local picture = get_field(entry.widget, name)
      if picture ~= nil and call_method(picture, "IsVisible") ~= shown then call_method(picture, "SetVisible", shown) end
    end
  end

  -- Every check: the game might move it back.
  local function place_ammo_panel(entry, left, top)
    local panel = get_field(entry.widget, AMMO_PANEL)
    local width = AMMO_PANEL_PLACE.right - AMMO_PANEL_PLACE.left
    local height = AMMO_PANEL_PLACE.bottom - AMMO_PANEL_PLACE.top
    call_method(panel, "SetAnchorsAndPosition", 0, 1, 0, 1, left, left + width, top, top + height)
    -- The ammo mod and the tier: on the circle's edge, or back.
    local at_game_place = left == AMMO_PANEL_PLACE.left and top == AMMO_PANEL_PLACE.top
    for _, icon in ipairs({ { AMMO_MOD_ICON, AMMO_MOD_MIDDLE }, { PAP_TIER_ICON, PAP_TIER_MIDDLE } }) do
      local part, middle = icon[1], icon[2]
      local place = part.game_place
      if not at_game_place then
        local from_right = middle.x - part.size / 2 - (left + width)
        local from_middle = middle.y - part.size / 2 - (top + height / 2)
        place = { from_right, from_right + part.size, from_middle, from_middle + part.size }
      end
      call_method(get_field(panel, part.part), "SetAnchorsAndPosition", 1, 0, 0.5, 0.5, unpack(place))
    end
  end

  -- The tier opposite the ammo mod, or where the game has it. The panel must be at the
  -- game's place: the tier is placed from its right edge and its middle.
  local function place_tier_in_game_look(entry, opposite_the_ammo_mod)
    local place = PAP_TIER_ICON.game_place
    if opposite_the_ammo_mod then
      local from_right = PAP_TIER_MIDDLE_GAME_LOOK.x - PAP_TIER_ICON.size / 2 - AMMO_PANEL_PLACE.right
      local from_middle = PAP_TIER_MIDDLE_GAME_LOOK.y - PAP_TIER_ICON.size / 2 - (AMMO_PANEL_PLACE.top + AMMO_PANEL_PLACE.bottom) / 2
      place = { from_right, from_right + PAP_TIER_ICON.size, from_middle, from_middle + PAP_TIER_ICON.size }
    end
    call_method(get_field(get_field(entry.widget, AMMO_PANEL), PAP_TIER_ICON.part), "SetAnchorsAndPosition", 1, 0, 0.5, 0.5, unpack(place))
    if entry.tier_moved ~= opposite_the_ammo_mod then
      log_line(opposite_the_ammo_mod and "tier opposite the ammo mod" or "tier in the game's place")
    end
    entry.tier_moved = opposite_the_ammo_mod
  end

  -- The part that holds only the ammo numbers: no ammo mod icon and no tier.
  local function ammo_counter(entry)
    return get_field(get_field(get_field(entry.widget, AMMO_PANEL), AMMO_COUNTER_PANEL), AMMO_COUNTER)
  end

  local function rounded(number) return math.floor(number + 0.5) end

  -- Akimbo: the pair keeps its place while you fire. Without this, both numbers moved when the
  -- left gun fell under 10, also the right one, which had not changed (the user, 2026-12-28).
  -- So the left number counts with the most digits this weapon has shown.
  local function most_left_digits(entry, digits, read)
    local weapon = entry.last_weapon or ""
    local most = state.most_left_digits[weapon] or 0
    -- Not while hidden: right after a switch the old gun's number can still stand there.
    if digits > most and read == "" and entry.hidden_ammo == nil then state.most_left_digits[weapon] = digits end
    return math.min(math.max(digits, most), MOST_DIGITS_COUNTED_IN_AKIMBO)
  end

  -- Where the panel goes so the numbers' middle is the circle's middle.
  local function ammo_place_in_circle(entry)
    local counter = ammo_counter(entry)
    local clip_digits, clip_read = digits_of(get_field(counter, CLIP))
    local left_clip_digits, left_read = digits_of(get_field(counter, LEFT_CLIP))
    local reserve_digits, reserve_read = digits_of(get_field(counter, RESERVE))
    -- Right after a switch from a melee weapon the numbers can still be hidden: count
    -- them as unread instead of 0, so they do not start far off the middle.
    if clip_digits == 0 then clip_digits, clip_read = DIGITS_WHEN_UNREAD, "?" end
    local numbers_left = RIGHT_CLIP_END - math.max(clip_digits * DIGIT_WIDTH, reserve_digits * RESERVE_DIGIT_WIDTH)
    if left_clip_digits > 0 then numbers_left = LEFT_CLIP_END - most_left_digits(entry, left_clip_digits, left_read) * DIGIT_WIDTH end
    local numbers_middle_x = (numbers_left + RIGHT_CLIP_END) / 2
    return rounded(CIRCLE_MIDDLE.x - numbers_middle_x), rounded(CIRCLE_MIDDLE.y - NUMBERS_MIDDLE_Y),
      clip_digits .. clip_read .. "/" .. left_clip_digits .. left_read .. "/" .. reserve_digits .. reserve_read
  end

  local function place_fire_mode(entry, under_the_circle)
    local place = FIRE_MODE_PLACE
    if under_the_circle then
      local width, height = FIRE_MODE_PLACE.right - FIRE_MODE_PLACE.left, FIRE_MODE_PLACE.bottom - FIRE_MODE_PLACE.top
      place = { left = FIRE_MODE_LEFT, right = FIRE_MODE_LEFT + width, top = FIRE_MODE_TOP, bottom = FIRE_MODE_TOP + height }
    end
    -- The game anchors it to the bottom of the corner (200 high): the same place.
    call_method(get_field(entry.widget, FIRE_MODE), "SetAnchorsAndPosition", 0, 1, 0, 1, place.left, place.right, place.top, place.bottom)
  end

  -- The game stretches the box over a holder of its own, which has the place on the
  -- screen, the size and the shaking. We only shift the box inside that holder: 0 is
  -- the game's place. Every check: the game sets it right after building.
  local function place_scorestreak(entry, at_the_lightning)
    if not at_the_lightning and not entry.moved then return end
    local right, down = 0, 0
    if at_the_lightning then right, down = SCORESTREAK_MOVE.right, SCORESTREAK_MOVE.down end
    call_method(entry.widget, "SetAnchorsAndPosition", 0, 0, 0, 0, right, right, down, down)
    if entry.moved ~= at_the_lightning then
      log_line(at_the_lightning and "scorestreak box at the lightning" or "scorestreak box in the game's place")
    end
    entry.moved = at_the_lightning
  end

  ---------------------------------------------------------------------------
  -- 3. Hide the ammo numbers for a moment at a weapon switch
  ---------------------------------------------------------------------------
  -- Alpha is how solid a part is: 0 = see-through, 1 = solid. While the numbers are hidden or
  -- fading in, entry.hidden_ammo holds { own_alpha, ms_left, is_fading_in }; own_alpha is the
  -- game's, and we give it back. The time is counted in our own checks, not with a second
  -- timer: a new switch just starts the count again, and nothing can stop it halfway.

  -- True when another weapon came into the hands since the last check. The part after "+"
  -- is attachments: the same gun. The first weapon of a corner is no switch.
  local function is_weapon_switch(entry, weapon_name)
    if weapon_name == nil then return false end
    local base_name = weapon_name:match("^[^+]+")
    local last_weapon = entry.last_weapon
    entry.last_weapon = base_name
    return last_weapon ~= nil and last_weapon ~= base_name
  end

  local function hide_ammo_for_a_moment(entry, seconds)
    if seconds <= 0 then return end
    local counter = ammo_counter(entry)
    local alpha = call_method(counter, "GetAlpha")
    if type(alpha) ~= "number" then return end      -- we could not give it back: leave it alone
    -- Hidden or fading in already: alpha is ours then, so keep the one we noted.
    local hidden_ammo = entry.hidden_ammo or { own_alpha = alpha }
    entry.hidden_ammo = hidden_ammo
    hidden_ammo.ms_left, hidden_ammo.is_fading_in = seconds * 1000, false
    call_method(counter, "SetAlpha", 0, 0)          -- 0: at once
    if state.logged_alpha ~= hidden_ammo.own_alpha then
      state.logged_alpha = hidden_ammo.own_alpha
      log_line("numbers hidden at the switch to " .. entry.last_weapon .. ", own alpha " .. string.format("%.2f", hidden_ammo.own_alpha))
    end
  end

  -- The select fire button of akimbo pistols changes between two guns and one. The weapon's
  -- name stays, only the left number goes or comes, and the numbers need another place. So we
  -- hide them as at a weapon switch (the user, 2026-12-28).
  local function hide_when_akimbo_changed(entry)
    local left_is_shown = digits_of(get_field(ammo_counter(entry), LEFT_CLIP)) > 0
    local was_shown = entry.left_is_shown
    entry.left_is_shown = left_is_shown
    if was_shown == nil or was_shown == left_is_shown then return end
    if entry.hidden_ammo ~= nil and not entry.hidden_ammo.is_fading_in then return end    -- a weapon switch hides them already
    hide_ammo_for_a_moment(entry, SECONDS_HIDDEN_AT_SELECT_FIRE)
    if not state.logged_select_fire then
      state.logged_select_fire = true
      log_line("numbers hidden at select fire, for " .. SECONDS_HIDDEN_AT_SELECT_FIRE .. " s")
    end
  end

  -- Every CHECK_EVERY_MS: keeps the numbers hidden, or lets them come back.
  local function count_down_hidden_ammo(entry)
    local hidden_ammo = entry.hidden_ammo
    if hidden_ammo == nil then return end
    hidden_ammo.ms_left = hidden_ammo.ms_left - CHECK_EVERY_MS
    if hidden_ammo.is_fading_in then
      if hidden_ammo.ms_left <= 0 then entry.hidden_ammo = nil end
      return
    end
    local counter = ammo_counter(entry)
    -- The game showed them meanwhile: its value counts. The most solid one, because a fade
    -- of the game passes through lower ones.
    local alpha = call_method(counter, "GetAlpha")
    if type(alpha) == "number" and alpha > hidden_ammo.own_alpha then hidden_ammo.own_alpha = alpha end
    if hidden_ammo.ms_left > 0 then
      call_method(counter, "SetAlpha", 0, 0)
      return
    end
    hidden_ammo.ms_left, hidden_ammo.is_fading_in = FADE_IN_MS, true
    call_method(counter, "SetAlpha", hidden_ammo.own_alpha, FADE_IN_MS)
    if not state.logged_return then
      state.logged_return = true
      log_line("numbers back after the switch, alpha " .. string.format("%.2f", hidden_ammo.own_alpha))
    end
  end

  -- The game's look returns (melee weapon, other theme...): the numbers too, at once.
  local function show_ammo_at_once(entry)
    if entry.hidden_ammo == nil then return end
    call_method(ammo_counter(entry), "SetAlpha", entry.hidden_ammo.own_alpha, 0)
    entry.hidden_ammo = nil
  end

  ---------------------------------------------------------------------------
  -- 4. Centre the numbers in the same moment the game writes a new one
  ---------------------------------------------------------------------------
  local function centre_numbers_now(entry)
    if not entry.changed then return end      -- the corner has the game's look
    local left, top, digits = ammo_place_in_circle(entry)
    if digits == entry.digits then return end
    hide_when_akimbo_changed(entry)            -- before the move, so nobody sees it
    place_ammo_panel(entry, left, top)
    entry.digits = digits
    log_line("centred as the number changed, digits " .. digits .. ", panel at " .. left .. "," .. top)
  end

  -- Puts our function in the place of the game's setText or SetVisible, only on this one number
  -- of this corner. Ours calls the game's first, then centres.
  local function follow_number(entry, number, function_name)
    local original = get_field(number, function_name)
    if type(original) ~= "function" then log_line(function_name .. " of a number not found"); return false end
    local function ours(...)
      local results = keep_all_results(original(...))
      if state.active then pcall(centre_numbers_now, entry) end
      return unpack(results, 1, results.count)
    end
    -- A plain assignment, no rawset: a part of the screen is not a plain table in the game
    -- (first test, 2026-12-28: "following 0 of 3 numbers").
    local succeeded, problem = pcall(function() number[function_name] = ours end)
    if not succeeded then log_line("a number cannot be followed: " .. tostring(problem)); return false end
    entry.followed_numbers[#entry.followed_numbers + 1] = { number = number, function_name = function_name, original = original, ours = ours }
    return true
  end

  local function follow_numbers(entry)
    if entry.followed_numbers ~= nil then return end
    local counter = ammo_counter(entry)
    if get_field(counter, CLIP) == nil then return end     -- not built yet: the next check tries again
    entry.followed_numbers = {}
    local followed_count = 0
    for _, name in ipairs({ CLIP, LEFT_CLIP, RESERVE }) do
      if follow_number(entry, get_field(counter, name), "setText") then followed_count = followed_count + 1 end
    end
    -- The left number also goes and comes without a new text: two akimbo pistols, or one.
    local left_followed = follow_number(entry, get_field(counter, LEFT_CLIP), "SetVisible")
    log_line("following " .. followed_count .. " of 3 numbers, left one shown or not: " .. tostring(left_followed))
  end

  local function stop_following_numbers(entry)
    for _, followed in ipairs(entry.followed_numbers or {}) do
      pcall(function()
        local name = followed.function_name
        if followed.number[name] == followed.ours then followed.number[name] = followed.original end
      end)
    end
    entry.followed_numbers = nil
  end

  ---------------------------------------------------------------------------
  -- 5. Our look or the game's look
  ---------------------------------------------------------------------------
  local function put_back(entry)
    show_pictures(entry, true)
    place_ammo_panel(entry, AMMO_PANEL_PLACE.left, AMMO_PANEL_PLACE.top)
    place_fire_mode(entry, false)
  end

  local function update(entry, weapon_name)
    local wanted = weapon_name ~= nil and not keeps_its_icon(weapon_name) and theme_allows()
    local switched = is_weapon_switch(entry, weapon_name)
    if not wanted then
      show_ammo_at_once(entry)
      if entry.changed then
        entry.changed = false
        put_back(entry)
        log_line("game's look for " .. tostring(weapon_name and weapon_name:match("^[^+]+")))
      end
      local move_tier = is_our_theme()
      if move_tier or entry.tier_moved then place_tier_in_game_look(entry, move_tier) end
      return
    end
    follow_numbers(entry)
    if switched then hide_ammo_for_a_moment(entry, SECONDS_HIDDEN_AT_SWITCH) end
    hide_when_akimbo_changed(entry)
    show_pictures(entry, false)
    local left, top, digits = ammo_place_in_circle(entry)
    place_ammo_panel(entry, left, top)
    place_fire_mode(entry, true)
    if not entry.changed or entry.digits ~= digits then
      log_line("ammo in the circle for " .. weapon_name:match("^[^+]+") .. ", digits " .. digits .. ", panel at " .. left .. "," .. top)
    end
    entry.changed, entry.digits = true, digits
  end

  ---------------------------------------------------------------------------
  -- Start, and undo (used when this file is loaded again)
  ---------------------------------------------------------------------------
  function state.stop()
    state.active = false
    if our_build ~= nil and menu_builder.BuildRegisteredType == our_build then
      menu_builder.BuildRegisteredType = original_build
    end
    for _, entry in ipairs(state.widgets) do
      pcall(stop_following_numbers, entry)
      pcall(show_ammo_at_once, entry)
      if entry.changed then pcall(put_back, entry) end
      if entry.tier_moved then pcall(place_tier_in_game_look, entry, false) end
    end
    for _, entry in ipairs(state.scorestreaks) do pcall(place_scorestreak, entry, false) end
  end

  -- A timer is an empty widget of our own.
  local timer = LUI.UIElement.new()
  LUI.GetRoot():addElement(timer)
  local function check_now()
    if not state.active then return end
    local succeeded, error_message = pcall(function()
      if original_build == nil then hook_widget_builder() end    -- MenuBuilder may come later than this file
      if #state.widgets > 0 then
        local weapon_name = weapon_in_hands()
        for _, entry in ipairs(state.widgets) do update(entry, weapon_name) end
      end
      if #state.scorestreaks > 0 then
        local at_the_lightning = theme_allows()
        for _, entry in ipairs(state.scorestreaks) do place_scorestreak(entry, at_the_lightning) end
      end
    end)
    if not succeeded then log_line("ERROR " .. tostring(error_message)) end
  end

  -- The check every CHECK_EVERY_MS alone left the game's place on screen for up to that
  -- long after a switch from a melee weapon (seen 2026-12-18). So we also check at once
  -- when the weapon in the hands changes: the game tells its subscribers then.
  local subscribed = false
  local function follow_weapon_switches()
    if subscribed then return end
    local data_sources = rawget(_G, "DataSources")
    local name = get_field(get_field(get_field(get_field(data_sources, "alwaysLoaded"), "player"), "currentWeapon"), "name")
    if name == nil then return end
    local succeeded = pcall(function()
      timer:SubscribeToModel(name:GetModel(player_number()), check_now)
    end)
    if succeeded then
      subscribed = true
      log_line("following weapon switches")
    end
  end

  local function check_again()
    if not state.active then return end
    follow_weapon_switches()
    -- Before check_now and on its own, so an error there cannot keep the ammo hidden.
    for _, entry in ipairs(state.widgets) do pcall(count_down_hidden_ammo, entry) end
    check_now()
    timer:Wait(CHECK_EVERY_MS).onComplete = check_again
  end
  check_again()
end
