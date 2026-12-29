# Development notes

Findings from building and testing the mod (December 2026, Kronos BO7).
Everything here was checked in-game with `tools/starting_loadout_diag` or the
mod's own debug log, unless marked as a guess.

## How the starting weapons are handed out

1. **Spawn (t ≈ 0.2 s).** The game builds the player's loadout and calls the
   loadout-built callback `level.var_1f72e89d9af3c430` with `self` = player and
   the loadout struct. Kronos's `custom_scripts/mp_bo6_loadout.gsc` already
   sets this callback, so a mod must **wrap** it (call the previous one), not
   replace it. It fires in Zombies, Cursed modes included.
2. **~1 s after spawn.** In the Cursed modes the stock "starting weapon
   override" (`level.zm_mode_modifiers.var_a551bdc7e905a4fd` is true) builds
   `sat_pi_alcor_mp` (1911) and `sat_me_knife_mp` (knife) with
   `weapon::makeweaponwithdefaults()`, which passes each through
   `self [[ level.addbaseattachments ]]( weapon )`, then gives the result.
   Whatever the hook returns is what the player gets.
3. The loadout's own weapons are built first and then replaced by the override.

## Loadout struct fields (Zombies)

| Field | Holds | Example |
|---|---|---|
| `loadoutPrimary` | Starting weapon name (no `_mp`) | `sat_pi_timir` |
| `loadoutPrimaryAttachments` | Its attachments | `sat_stock_akimbo_pi_timir`, ... |
| `loadoutPrimaryVariantID` | Blueprint id | `0` |
| `var_94d0f8ea18599de3` | The built primary weapon object | `sat_pi_timir_mp` |
| `loadoutSecondary` | Unused in Zombies | `none` |
| `loadoutTertiary` | **Melee weapon** | `sat_me_ballisticknife` |
| `var_9dcef9a8722c3abb` | The built melee weapon object | `sat_me_ballisticknife_mp` |
| `loadoutMeleeSlot` | Unused in Zombies | `none` |

## Zombie Builds

- Saved builds are in `self.favoriteweapons[ "<weapon>_mp" ]`. Kronos's
  `zm_bo6_builds.gsc` writes to `self.var_9b26c9a8c154627`: it is the **same
  array** (same keys at the same time).
- Build entry fields: `.attachments` and `.attachmentvariantids` (17 slots,
  `"none"` / `0` when empty), `.variantid`, `.camoref`, `.reticle`,
  `.cosmeticattachment`, `.stickers`, `.chroma`.
- `weaponmetadata::function_c68204eff69ed046( "<weapon>_mp" )` builds the
  weapon from that entry, or returns `undefined` with no build. It needs the
  `_mp` suffix. Building re-enters `level.addbaseattachments`.
- Only weapons in the mode's weapon list get entries (47 BO7 weapons here).
- **BO6 (`t10_`) builds arrive ~3.5 s after spawn**, after the hand-out. For
  BO6 picks the mod uses the loadout's built weapon object instead, which
  already carries the BO6 build.
- Weapons with no saved build (e.g. `sat_me_maru`, a BO6 pickaxe) also fall
  back to the loadout's built weapon. Works fine.
- Wall-buys use the build, and so does the weapon that floats in the Mystery Box. **The one knocked out of the box does
  not**, in Cursed and in the standard mode: the game makes a second item for the ground with an empty
  `spawnoptions.weapon`, so it lies there with `camo_none` and other attachments (log, 2026-12-15 and 16). Our script
  fills it in at `#"item_spawn_begin"` (2026-12-29). See "Weapons picked up from the ground".

## Pack-a-Punch

- PaP rebuilds from the gun's own attachments and adds pack parts
  (`sat_zm_<weapon>_pack`, receivers).
- **Stock rule, 1911 only:** PaP adds `sat_stock_akimbo_pi_alcor` and
  `sat_rec_pi_alcor_pap`, so the 1911 becomes akimbo even with no akimbo in the
  build. Other pistols keep exactly their
  attachments (a non-akimbo Jäger 45 stayed single). Kept on purpose: it is
  the classic feel and akimbo can be toggled in BO7.

## Weapon names

Source: `cod25/kronos/challenges.tsv` (camo challenges per weapon) and Kronos's
UI Lua. In-game names are only listed where confirmed.

| | BO7 (`sat_`) | BO6 (`t10_`) |
|---|---|---|
| Pistols | `sat_pi_alcor` (1911), `sat_pi_timir` (Jäger 45), `sat_pi_atlas`, `sat_pi_orion` | `t10_pi_p12_paris30`, `t10_pi_p13_usugar9`, `t10_pi_p14_mable`, `t10_pi_p14_stiger`, `t10_pi_p42_pyork` |
| Melee | `sat_me_knife`, `sat_me_ballisticknife`, `sat_me_shockbaton`, `sat_me_maru`, `sat_me_castor`, `sat_me_nashira`, `sat_me_saiph`, `sat_me_wasat` | `t10_me_p15_knife`, `p16_bat`, `p30_cleaver`, `p31_drill`, `p36_skateboard`, `p37_katanas`, `p38_sais`, `p39_nunchaku`, `p40_bostaff`, `p48_keene`, `p51_pickaxe`, `p55_bgloves`, `p59_csaw` |

`sat_pi_ztronraygun` is a Wonder Weapon and is excluded from pistol picks.

## Kronos facts used

- Mods live in `cod25/kronos/mods/<id>/` (`mod.json`, `scripts/*.gsc`,
  `lua/*_post.lua`). Kronos compiles each `.gsc` to `scripts/compiled/*.gscc`
  on launch; delete the `.gscc` to force a rebuild. Enabled state is in
  `cod25/kronos/mods.json`.
- Kronos's client is the proxy DLL `cod25/XINPUT9_1_0.dll`. Its strings show
  how it compiles scripts: `gscc ... --name "custom_scripts/{}.gsc"`, i.e.
  every `.gsc` (Kronos's and mods') is compiled **on its own**, named
  `custom_scripts/<file>.gsc`, then linked (`not linked (unresolved imports)`
  on failure).
- **A mod can have several script files** (tested 2026-12-11): the main file
  writes `#using custom_scripts\<other_file>;` and calls the other file's
  non-private functions as `<its_namespace>::<function>( ... )`, including
  `&<its_namespace>::<function>` and callbacks registered from the other file.
  Kronos compiles mod scripts when a match loads, not at game start (one
  `.gscc` per file in `scripts/compiled/`). Because every file becomes
  `custom_scripts/<file>`, file names must be unique across all installed
  mods (guess: a clash would break one of them), so prefix them with the mod id.
- **No folders inside `scripts/` or `lua/`:** Kronos's own scripts and every mod seen are flat, and the name it gives a
  script has no place for a folder. Not tried in the game. Our feature folders are only in the repo; `build.ps1` makes them flat (2026-12-22).
- **Offline compile check:** Kronos ships the compiler it uses,
  `cod25/kronos/tools/acts.exe` (Atian tools). Same output as in-game:
  `acts.exe gscc <file>.gsc -o <out> -g bo7 -p bo7 --name "custom_scripts/<file>.gsc"`.
  Syntax errors come back with file, line and column and a non-zero exit code.
  It does not check links between files; only the game does that.
- **A mod can have several Lua files**, each named `<name>_post.lua` (Vega Menu
  has nine). They share data through a global table (`rawset(_G, ...)`); read
  it when needed, because the load order is not known.
- **Offline check for Lua files:** the game's menus run LuaJIT. OBS Studio
  ships the same engine (`C:\Program Files\obs-studio\bin\64bit\lua51.dll`);
  calling `luaL_loadfile` on it from PowerShell reports syntax errors with the
  line. With a few fake game tables the file can even be run.
- `cod25/kronos/crash/crash.txt` logs a "handled fault outside any module" in
  almost every session, since before this mod existed; the match carries on.
  With Kronos's Carry Forward option on (`settings.json` `game.carryForward`)
  the game crashed at the menu and showed "no player data" (2026-12-11), before
  any mod script was compiled. `cod25/poi_reg.log` is the client's own log
  (`cfwd:` lines are Carry Forward, `gsc:` lines the script loader).
- **The launcher's Workshop texts have fixed sizes** (read in `KronosLauncher.exe`, 2026-12-29): name 127 characters, author 63, version 31, description 599. The rest is cut off.
  `\n` in a description becomes a real line break; whether the card shows it is not seen yet. The Library shows only the name.
- Storage API: `nengine_store_set( store, key, value )` /
  `nengine_store_save( store, file )` writes
  `cod25/kronos/<store>/<file>.json`; `nengine_store_load` / `_get` read it.
- Gametypes: `zm_rb_r_mod` (Cursed), `zm_rb_r_mod_survival`
  (Cursed Survival), `zm_rb_rh_mod` (Mister Peeks Mayhem), `zm_rb` (standard).
- Pregame loadout pages (Lua): `ZMLoadoutOverview`, `ZMLoadoutConfirmation`.

## UI (Lua) mods and the pre-match loadout lock

Found with `tools/loadout_menu_diag` (2026-12-11 to 2026-12-13, versions 0.1 to 0.22).

- **UI mods:** `mod.json` with `"type": "ui"` or `"script"` (it only sets the tag in the Workshop) and `lua/<name>_post.lua`
  (name must not clash with a Kronos core Lua file). Kronos runs them in the
  game's menu Lua (LuaJIT). `KRONOS.log(text)` writes to `cod25/poi_reg.log`
  as `k1 mod: <text>`; that log is rewritten at every game start.
- **Every menu is built by `MenuBuilder.buildMenu(name, data)`.** Wrapping it
  (call the original, return its results) sees every menu open. Menu names
  arrive as hashes; compare with `xhash("ZMLoadoutOverview")`.
- **Screens:** Ready Up = `ZMLoadoutConfirmation`; its Edit Loadout =
  `ZMLoadoutOverview` (the main-menu Loadout is the same menu). The weapon
  picker opened from a slot is a menu whose name hash is `#x044300646996dd154`
  (another, `#x098656c93d636232b`, opened from other slots).
- **Game widgets are not plain Lua tables:** `pairs()` finds no fields and
  their ids are hashes, so listing widgets can't show which are visible.
- **Game modules are plain Lua tables** (`LOADOUT`, `CONDITIONS`, `GUNSMITH`,
  `WEAPON`, `Restrictions`, ...). Their function names are hashes
  (`CONDITIONS` has 1,527 functions, none with a readable name). A function
  can be replaced in its table, which is how Kronos's own Lua changes menus.
- **`Wait()` on the same widget cancels the previous timer.** Use a widget
  of your own (added to the root) as a timer.
- **THE CURSED LOCK:** `CONDITIONS[#x0fa74a555af5ae806](controller)` returns
  `true` in Cursed and `false` in Standard. Making it return `false` while
  the Ready Up / Edit Loadout menus are open unlocks the pistol and melee
  slots; picks made there reach the match, and this mod hands them out
  (tested: Orion pistol + knife, and a sniper pick → 1911 + Castor). The
  gamepad keeps working with only this change.
- With that check unlocked, the weapon picker offers **every** weapon class,
  not just pistols.
- **How the weapon picker can be filtered** (from the 0.3/0.4 call traces; 0.16
  tests it). While `#x044300646996dd154` is built, the game asks for every class
  `Restrictions[#x0d90a19e867ee86ba](class)` and for weapons
  `Restrictions[#x01a8455c98823a980](weapon)` (= `IsWeaponRestricted`). Both
  answered `false` every time we traced them.
  - Classes asked: `weapon_dm`, `weapon_assault`, `weapon_smg`, `weapon_sniper`,
    `weapon_shotgun`, `weapon_pistol`, `weapon_dmr`, `weapon_lmg`,
    `weapon_projectile`, `weapon_melee2`, `weapon_secondary_special`,
    `weapon_wonder`, `weapon_battle`, `weapon_melee`.
  - `WEAPON[#x06e2002df32e6fc3c](number, slot)` was asked with slot 1 in one
    picker opening and slot 3 in another; probably primary and melee (not proven).
  - **PROVEN (0.16, 2026-12-13): answering `true` hides the class.** With every
    class except `weapon_pistol`, `weapon_melee` and `weapon_melee2` restricted,
    the primary picker has one tab, PISTOLS. The melee picker is unaffected.
  - The picker's menu data says which slot it is for: `weaponSlot` 0 = primary,
    2 = melee.
  - The **list** starts in the class of the equipped weapon, not in the first
    tab. With an assault rifle equipped it showed only that rifle.
    The obvious questions are **not** what picks that class (tried, the
    answers were given and the list stayed the same):
    `WEAPON[#x05bc2faa8af806c59](weapon)` = class of a weapon (0.18; it only
    changed the label next to the weapon to "PISTOL"), and
    `LOADOUT[#x05332ce251602c7a1](controller, slot)` = name of the equipped
    weapon (0.17).
  - With only PISTOLS left the tab already counts as selected and cannot be
    clicked. The `gain_focus` event below does work on it.
  - **PROVEN (0.20, 2026-12-13): keep the equipped weapon's class as a second
    tab.** The picker then opens on that class (only the equipped weapon is in
    it), and clicking PISTOLS lists all pistols. Equipping one works, and the
    next time only the PISTOLS tab is there.
  - The class tabs are not a `TabManager`: no `SetTabs` call (0.19) and no
    part on the screen with `FocusTab` (0.20).
  - **PROVEN (0.21, 2026-12-13): switch to PISTOLS automatically** by giving
    the tab focus: `tab:processEvent({ name = "gain_focus", controller = 0,
    focusType = FocusType.Gamepad })`. `button_action` did nothing. The tab is
    the widget with id `#x0cb1a77bc71036960_<number>` (2 = second tab; also in
    its data as `index`), three levels below the menu: menu >
    `#x0d92753ef0779b5cd` > `#x0dc60d4695ff7ed49` > tab. 0.21 finds it by the
    English text "PISTOLS"; the mod itself should use the id or index, so it
    works in every language.
  - Texts read with `widget:getText()` carry invisible marker characters (codes
    30 and 31). Remove them (`text:gsub("%c", "")`) before comparing.
  - **The mod's own version (v0.2) works in-game** (2026-12-13, marksman rifle
    equipped: tabs `weapon_dmr`, `weapon_pistol`; switched by itself). The
    marksman tab could still be opened, though it held only the equipped rifle.
    Every tab hears which one was selected: event `#x0b286975db5a765b3` with
    `index`.
  - **The tabs are reused** (2026-12-13): once the player picks a weapon, the
    same row shows BUILDS and STORE. Sending the player back to PISTOLS
    whenever the first tab was selected therefore made an endless loop (44
    times in the log), and hiding the first tab (`SetVisible(false)`) did not
    last 250 ms. Both were removed.
  - **PROVEN (0.22, 2026-12-13, light machine gun equipped): no second tab is
    needed.** With PISTOLS as the only tab, one `gain_focus` on it (id
    `#x0cb1a77bc71036960_1`, 0.7 s after the picker opens) lists all pistols.
    The mod now does this, confirmed in-game (2026-12-13). Also seen: a tab's `SetAlpha(0, 0)` lasts, but the
    same tab then stays invisible as BUILDS.
  - **Popups are built with `MenuBuilder.buildMenu` too**, and the screen below stays open without being built again. The menu of a
    build (rename, duplicate, reset: `0x5de686daa6eaed8c`) is one. Our filter took it for leaving the picker, so the next time
    the game made the class tabs (circle, out of the builds) every class was there. `LUI.FlowManager.GetFirstNonPopUpMenu()` gives
    the full screen below the popups. Fix of 2026-12-20, not checked in-game yet.
- **One mod can hold both GSC and Lua.** Vega Menu does: `"type": "ui"` with a
  `lua` and a `scripts` folder. Kronos's log also lists the `scripts` folder of
  our `"type": "ui"` diagnostic when it loads scripts ("gsc: custom scripts
  from ..."). Our own mod is built this way since v0.2 and both parts work in-game (2026-12-13).
- **HOW TO UNLOCK PISTOL + MELEE BUT KEEP TACTICAL + LETHAL LOCKED** (proven
  in-game with diagnostic 0.9, 2026-12-13). The lock is one yes/no for the
  whole mode and is never told which slot it is for, so look at who asks:
  1. Wrap `CONDITIONS[#x0fa74a555af5ae806]` while the Ready Up / Edit Loadout
     menus are open.
  2. On each call read the call chain with `debug.traceback("", 1)`.
  3. If the chain contains the **equipment card file `#x43864af90e0c92084`**,
     return the game's own answer (`true`, locked). Otherwise return `false`.

  Result: the tactical and lethal cards are greyed out and can't be opened;
  pistol and melee stay open. Only one chain needs to keep the lock:
  `#x4541b1f72c4f3396a:11637` (`PreExecute`: may this card's button run) ←
  `#x459cd0757d7411bd9:670` ← `:731` (`SetCommand`) ←
  `#x43864af90e0c92084:1108` (equipment card). The weapon card asks the same
  line from `#x466a622ece6906938:1705`, which is how the two are told apart.
  Missing with this alone: the small padlock icon on the two cards.
- **Equipment rule confirmed with 0.10** (2026-12-13): the pistol/melee picker
  and the field upgrade picker (`#x013b806f669a6bb82`) open, the
  tactical/lethal picker never does.
- **The padlock icon:** in 0.10 the only screenshot with padlocks was normal
  Cursed, where all four cards have one. Card widget ids inside Edit Loadout:
  tactical `#x055b8e2d341f05380`, lethal `#x0ad48027e9fe8a6e9`.
- **THE PADLOCK ICON** (found with 0.13, 2026-12-13): every card has a padlock
  part, id `#x01ffecc209dece68f`, directly under the card. It is switched off
  with `SetVisible(false)`; its alpha is always 1, so comparing `GetAlpha()`
  alone (0.11) missed it. On tactical and lethal it is the only part of the
  card that differs between our rule and normal Cursed. Show it with
  `icon:SetVisible(true)`: PROVEN in Edit Loadout (0.14), once per screen is
  enough. Confirm Loadout has the same card ids and needs the same step: PROVEN too (0.15).
- **The "locked look" animations** (0.11 log): `#x0c89dd680dd6134bc` and
  `#x08b6113fded6a4d91`. Played on a locked card, its details widget
  (`#x070095edf07506af0` weapons, `#x084685972b18fb049` equipment) and
  `#x065366faf6a291813`. Pistol and melee play them only in normal Cursed;
  tactical and lethal play them with our rule too.
- `soe_white` is a plain white image that ships with Kronos itself
  (`Assets/Images/soe_white.png`), usable for drawing simple shapes. 0.13 drew a small padlock on the cards with
  it (`LUI.UIImage`, `SetAnchorsAndPosition(1, 0, 0, 1, ...)` = measured from the
  top-right corner): that works, kept only as a fallback.
- Widget functions seen working in Kronos/Vega: `GetAlpha()`,
  `SetAlpha(alpha, milliseconds)`, `getFirstChild()`, `getNextSibling()`,
  `getParent()`, `addElement(widget)`; animations are played with
  `ACTIONS.AnimateSequence(widget, sequence)`.
- Keeping the lock for lines 10310 and 10335 instead (0.8b) changed nothing
  on screen and did not stop the equipment picker from opening.
- Unlocking for everyone (0.5) also opens tactical and lethal. Equipment
  picked there is still replaced in the match.
- **`CONDITIONS[#x0eed23599bb8b5035]` and `[#x0a39864d748316ee1]` are button
  handlers, not slot checks** (0.6 slot probe). They get `(widget, input)`,
  where input is a button-press table: `key="DPAD_DOWN"`, `"BUTTON_B"`,
  `"BUTTON_LSHLDR"`, `button`, `qualifier="dpad"/"gamepad"`, `controller`, and
  they return true when the press was handled. Test 0.4 forced them to false,
  so the menus ignored every press: that is why the gamepad died. Never flip them.
- **Who asks the lock:** only `CONDITIONS[#x08a484c7776ba5ac5](controller)`
  (game file `#x43a35fac483296bdf` line 10530), always with the controller
  alone, so the lock itself knows nothing about slots. #x08a484 is asked by:
  `GUNSMITH[#x015fbbb545075837e]` (can the item be edited), menu `build` and
  `PreExecute` functions, and several functions in game file
  `#x4541b1f72c4f3396a` around lines 9005-11637, among them
  `#x08914e42cf6d0c6ef` (lines 10383-10456; asks both the lock and the
  Gunsmith check, maybe once per slot).
  0.7 showed `#x08914e42cf6d0c6ef` lives in `LOADOUT` and is called as
  `(menu, controller, loadout)` once per Edit Loadout build (loadout data
  `name = "Custom Loadout 1"`): it sets up the whole overview, not one slot.
- The lock is asked from these places in game file `#x4541b1f72c4f3396a`
  (by line): 9005 (data subscriptions), 10335 (in a local function at 10319,
  run from #x08914e line 10383 while the menu builds), 10249/10273 (focus
  handler of the pistol and melee slots, which also asks the Gunsmith
  check), 10310 (another focus handler, seen only when tactical/lethal were
  focused), 11637 (`PreExecute` of a button command).
- `GUNSMITH[#x015fbbb545075837e](slot_widget, controller)` is asked only for
  the pistol and melee slots. The widget's data source holds the weapon:
  `widget:GetDataSource().ref:GetValue(0)` = `"sat_pi_alcor"` /
  `"sat_me_ballisticknife"`. Values in data sources are read with
  `:GetValue(controller)`.
- **Finding who called a game function:** `debug.traceback("", 1)` works and
  gives `#file:line` per game frame. `debug.getinfo(level)` found nothing in
  our test; Kronos only calls `getinfo` with a function.
- Slot widgets carry a `slotName` field (a userdata; `GetValue` gives nothing).
- Pickers: pistol and melee open menu `#x044300646996dd154`, tactical and
  lethal open a different one, `#x0df664ac2918b29f7`.
- `GUNSMITH[#x015fbbb545075837e](item, controller)` also differs (false in
  Cursed); it gets its answer from the lock, through #x08a484.

## Armor and the armor wall buy (for the v0.3 idea)

Read in decompiled scripts and tried in-game with `tools/armor_wallbuy_diag`
(results of 0.1, 2026-12-13, Cursed on one map, at the end of this section). The stock scripts are not on this PC, but public
decompiled copies exist on GitHub: `ate47/bo7-source` and
`ProjectHiNAtyu/CoDs_GSC_Wiki_Library_IW8Plus` (path `07_SAT/`). Read them for
facts only, never copy code. The files here are `mp/wallbuy.gsc`,
`mp/wallbuy_armor.gsc`, `mp/armor.gsc` and `mp/zm/systems/zm_armor.gsc`.

- **Vest level** = `player.platecarrierlevel` (1 green, 2 blue, 3 purple).
  Points: `player.armorhealth` out of `player.maxarmorhealth`. Spawning gives
  level 1 unless the player already has a level.
- **One wall, all maps.** Maps only mark the spot. Every armor wall is created by
  the same function, from one shared list (`zm_sat_wallbuys`), as the same
  object, `wallbuy_zm_sat_armor_universal`. No map script mentions it.
- **It sells vest level + 1** (at most 3; 4 = golden with a relic tier).
  Prices are in `level.var_139e91e252a2df0c[ level ].costbase`: level 2 = 4000,
  level 3 = 10000, **no entry for level 1**. The mod sets 2500 and 5000 (v0.3), and 2000 / 4000 / 8000 with Mister Peeks Mayhem.
- **Look:** part `"wallbuy"` of the object, normally `"universal"`; weapon walls
  use `"green"`, `"blue"`, `"purple"`, `"orange"`, `"base"`. Shared by all players.
- **Text:** the game's text for level 1 has the level 2 title.
- **New walls:** `wallbuy.gsc` takes the text function of every armor wall from the shared function
  `"wallbuy_armor"` / `"hash_eb2053cea864e5ab"`, and then runs the callback `"on_variant_wallbuy_spawn"` on the wall.
- **Plates without a vest** can be carried but not used: the game sees 0 of 0
  points as "armor full".
- The game's "no armor" mode (`zmmodenoarmor`) also changes what the wall buy
  does, so it is not the way to start without a vest.
- **In-game (0.1):** the player spawns with level 1, 50 of 50 points and 3 plates;
  later the mode's own points are 125 / 300 / 669. Taken away before round 1, the
  vest stays away. After adding a price entry for level 1, the wall offers it and
  the purchase works (seen by the user; the log stopped before it). A plate can't
  be used without a vest. One map can have several armor walls (3 here).
- **Purchases (0.2, log):** level 1 for 2500 gives 125 points, level 2 for 4000
  gives 300, level 3 for 10000 gives 669.
- **Look (0.2):** the wall has exactly six looks. `"universal"` is blue and changes
  by itself after a purchase; `"base"`, `"green"`, `"blue"`, `"purple"` and
  `"orange"` are all drawn **orange**. There is no green vest outline.
- **Wanted look (user, 2026-12-13):** green for level 1; if that is impossible,
  blue for level 1, purple for level 2, orange for level 3.
- **Green outline (0.5): works, rejected.** The vest model with the outline
  `outline_depth_green` showed up on all 4 walls without a crash, but it is a
  thin line, not chalk. The look must be the game's own chalk.
- **The older chalk objects (0.7, seen in-game):** `wallbuy_zm_t10_armor_rare`
  (blue), `_epic` (purple) and `wallbuy_zm_sat_armor_legendary` (orange) load
  fine, but have **another outline** than the real wall. Not usable. There is
  none for level 1, so probably no green chalk exists.
- **The real wall recolours itself (user, 0.7):** blue with no vest and with
  level 1, purple from level 2 on. It shows the colour of the NEXT vest in the
  stock order (level 2 blue, level 3 purple). It probably follows the per-player
  HUD number `ui_armor_current_level`; with relics (`ui_zm_relic_tier` 1+) the
  wall also sells the gold vest after level 3.
- **0.8 result (log, 2026-12-13):** sending HUD number 2 to a level 1 owner near
  a wall ran without a crash; its look on the wall and the HUD is not described
  yet. The orange step (the wall's own `"orange"` state from level 2 on) **never
  ran**, a bug in the tool.
- **The wanted blue (user, 2026-12-14):** the tall outline of a normal match. A
  normal match starts with vest level 1 (0.9 log), so HUD number 1. Our start
  without a vest sends 0, which draws another blue outline. So probably the
  drawing follows the number: 0 other blue, 1 tall blue, 2 and 3 tall purple.
- **Blue settled (1.0, user):** the real wall with HUD number 1. Sending 1 to a
  player without a vest ran several times without a crash.
- **Base flow settled (1.1, user, Cursed and Mister Peeks Mayhem):** near a wall
  (1000 units) send the vest level plus one: 1 blue, 2 purple. When everybody
  owns level 2, the walls get their own `"orange"` state. HUD and outline fine.
- **Gold vest:** for sale (45000) after level 3 when `level.zm_relic_tier` is 1 or
  higher, or as the only vest with the gold-only relic
  (`level.zm_mode_modifiers.var_2dc492758425fa76`). Owning it:
  `player.var_a1faa64d8c07872e`. **Gold look settled (1.2, user):**
  the normal look `"universal"` with HUD number 3 draws the real gold, also for
  the gold-only relic (where the game itself sets `"orange"`). 1.3 keeps it after
  the purchase too, by reading the wall's look and correcting it (confirmed by the user).
- **Hiding the armor plates on the HUD:** the gold-only relic sets the per-player
  `ui_show_armor_global` to 0 and runs the callback `toggle_squad_armor` (a struct
  with `player` and `activate`). 1.2 does the same while you own no vest; the plates
  come back with the first vest (log).
- **The gold-only relic also stops plates, with switches we don't use** (from the
  code): drops with `common_item::function_5734400f32ca9803( "armor", ... )`
  (undone by `function_134b9624f3886a06`), the crafting table with the omnvar
  `ui_show_armor_plates_crafting_bench`. So hiding the HUD plates leaves drops and
  crafting alone.
- **Wanted flow (user):** no vest, buy blue (level 1), the wall turns purple, buy
  it (level 2), the wall turns orange, buy it (level 3).
- **A wall's `anglestoright()` points out of the wall** (the stock upgrade
  effect uses it that way). 0.2 and 0.6 hung their extra vests along it, so one
  floated in front of the wall and the other was hidden inside it.
- Without a vest, don't send that HUD number: a suspect for the 0.4 crash.
- **Title:** the game has "Level II Armor Vest" and "Level III Armor Vest"
  (`shared_hintstrings/wallbuy_armor_hint_level_ii` / `_iii`) but no "Level I".
  The other family, "Armor Vest: Lv1." (`armor_vest_lv1_pickup`), has all three.
  We want the first. Plain text as a title is a suspect for the 0.4 crash,
  so only give the game text names until that is settled. Being tried:
  the GSC part sets "Armor Vest: Lv1." and a Lua file rewrites it on the prompt
  (widget `zminteractiveobjectbutton`, its part `text`) as the level 2 title with
  "II" changed to "I". 0.6 tried the value behind it
  (`_DataSources.cg.hud.hints.interactiveObject.title`) but that holds a hash,
  not text. 0.7 never found that widget. 0.8 catches it when the
  game builds it: that worked, the log
  shows the title being replaced.
- The game's English texts are in `ate47/bo7-source`, `localize/ens/` (Zombies:
  `ens_ingame_zm.json`). Look there before guessing a text name.

## Prices in the Cursed modes

Read in the decompiled scripts and data (`ammo_cache.gsc`, `wallbuy.gsc`, `gametypebundle`, version
2026-10-17), not all seen in-game:

- **Each mode names its own price lists.** Mister Peeks Mayhem has another ammo crate list
  (`zm_sat_ammo_cache_mpm_mod`) than Cursed and Cursed Survival (`zm_sat_ammo_cache_r_mod`), and
  another Pack-a-Punch list. That is the "discount".
- **Armor has no discount.** All three modes use the same list, `zm_sat_wallbuys_r_mod`. The log agrees:
  in Mister Peeks Mayhem level 2 was 4000 before our change and level 3 sold for 10000. Gold is 45000 in
  the only gold entry there is, for every mode.
- **Ammo crate:** Cursed has 500 / 1500 / 3500 / 7500 / 10000 (not upgraded, then Pack-a-Punch 1 to 4),
  Mister Peeks Mayhem 250 / 1250 / 3000 / 6000 / 8000, both with 10000 for Wonder Weapons (both seen in the debug log).
  In a match they are fields of `level._ammo_cache_info`. The crate asks the game whether a weapon is a
  Wonder Weapon, so no list of ours is needed.
- **Ammo from a weapon on the wall** has prices of its own (`level.var_a1e014d3b627d368`), from the
  wall list, so the same in all three modes. Not changed by us.
- **"Family Discount"**, an augment of the Mister Peeks field upgrade, makes ammo cheaper near the
  placed Mister Peeks, at the crate and the wall. It comes on top of our prices. The armor wall has no such code.

### Mister Peeks Mayhem in Survival

The mode name stays `zm_rb_r_mod_survival`; there is no Survival version of `zm_rb_rh_mod`. Only the rules
(`level.gametypebundle`) change. Seen in the log of one match: the crate had the Mayhem prices, and each
upgrade ran the Pack-a-Punch code twice, which happens when the machine takes your gun. That rule is
`var_2a42ba6a1a4e260d`: on in Mayhem, off in Cursed Survival (from the data).

### The two ways the Pack-a-Punch machine works

The game has one rule for it, `level.gametypebundle.var_2a42ba6a1a4e260d`. The two ways split at one line, right after the
callback `"on_pap_machine_purchase"` (public script `mp/pack_a_punch.gsc`).

| | Normal machine | Mister Peeks machine |
|---|---|---|
| Where (rule) | Everywhere else: standard, Cursed, Cursed Survival ... (off) | Mister Peeks Mayhem, in Cursed and in Cursed Survival (on) |
| What happens | The gun is swapped for the packed one in your hands (`pap_weapon`) | The machine makes an item of your gun, takes the gun, makes a second item of the packed gun about 2 s later, and you pick that up (`function_893799cfb3f4d2d7`) |
| Your hands | The gun never leaves them | Knuckle crack for 2.5 s, then the game picks another weapon |
| Upgrades run | Once | Twice: in the machine and again at the pickup |
| Not picked up | Cannot happen | The gun is gone after about 11 s |
| What can go wrong | Little | The item cannot be made (ultra guns), the gun is not taken (akimbo held as one pistol), the pickup changes the gun |

The Fully Packed GobbleGum swaps in the hands in every mode, so **it does not test the Mister Peeks machine**.

**When to test both:** every change to guns, rarity, builds, camos, reticles, attachments, names, ammo mods, pickups or
starting weapons. Pack one gun at the machine in Mister Peeks Mayhem, levels 1 to 3 with every pickup, and one in any
other mode.

**The game may put your melee weapon in your hands, fixed by us** (the user, 2026-12-25: the 1911 packed while also carrying the packed Krig C; the Krig C was
still there). This is the game, not the mod. After the knuckle crack `inventory_utility::takegunlessweapon()` calls `forcevalidweapon()`: that
wants the last gun you held (`self.lastdroppableweaponobj`), but the machine has just taken it. So it takes the first weapon
of `getweaponslistprimaries()`. The order in the log (2026-12-25): 1911, melee weapon, dive knife, climbing hands, Krig C. A gun picked up again
keeps its place. So the 1911 comes next when you pack the Krig C, and the melee weapon when you pack the 1911.
Our fix (`cursed_vanilla_plus_pack_a_punch_mayhem_fixes.gsc`): while the gun is in the machine we set `self.lastdroppableweaponobj` to the other gun, so the
game switches to that one itself. The game writes this field at every weapon change (`updatelastweaponobj()` in
`mp/weapons.gsc`), also for the bare hands of the knuckle crack (`self.gunnlessweapon`). Our first version named the gun once, the game wrote over it, and
the knife came anyway (log). So we keep it named while `self.is_crafting` or `self.gunnlessweapon` is set. Who else reads it (checked 2026-12-25): reviving, last stand, scorestreaks and a gnome
Easter egg of Totenreich, to hand back the gun you held; the field still names a real gun you carry. Confirmed in-game 2026-12-25; the log
shows `iw9_gunless_mp` being replaced.

**Numeral boxes while a gun is in the machine: a small bug of the game, left as it is** (the user's decision, 2026-12-25; three tries, all taken out, see `DEVLOG.md`): with the 1911 (box I) in the machine, the ultra Krig C in box II was shown as box I. Two values of the
game move, both by counting the guns you have now, without a gap. This is the game's own bug:
- **The colours:** `ui_primary_weapon_rarity`, `ui_secondary_weapon_rarity`, `ui_tertiary_weapon_rarity`, written by `item_weapon::function_cf9036e07d207279()`. In the HUD's Lua:
  `0x4CD8C06ECB8ADFA1`, `0x1A68730F6770B5F7`, `0x83882CDBEAD63259` (name list `csv/iw/omnvars.csv` in yxbxO/xhashdb, useful for other hashed omnvars too). Writing them by real place from a script works (log and picture), but then the lit box no longer matches the colour.
- **The selected box:** `_DataSources[0x95EE2F82995715A1][0x331408192FB5B5C6][0xE19EC7D571176E5F][0x94A506BB1BF31ADD]`: 1, 2 or 3, 0 without a gun. Set by the engine, no script variable for it;
  `HudActiveWeapon` lights the box from it. Writing it with `:SetValue( player, box )`, as Kronos does with other values, was never really tried: our script always sent 0 (log). The code is in commit 7b6c25f.
The lightning beside the boxes is decoration: it always points at the middle one, whichever is selected.

### Alternate weapons at the Pack-a-Punch machine

A weapon can have an alternate version (a launcher under a rifle; akimbo pistols held as one, by select
fire). `weapon getnoaltweapon()` gives the normal version. The `inventorytype` of an alternate one is "altmode", not "primary", and
`item_weapon::items_weapon_removeweapon` returns without doing anything for such a weapon.
`hasweapon( held_gun getnoaltweapon() )` was false although the weapon list had both versions of the 1911, and
`items_weapon_removeweapon` with that same weapon did nothing (logs, 2026-12-15). So the weapon we worked out is
probably not quite the one in the list. `takeweapon()` with the gun taken from `getweaponslistall()` works, and takes both versions.

### White loot outlines in Cursed Survival, Rogue Run and Starting Room (solved 2026-12-28)

Seen by the user on 2026-12-15 (Survival with Mister Peeks Mayhem): loot and mystery box items have a white outline
instead of their rarity color. Quick look, cause not found:
- Our mod sets no outline and no rarity.
- `common_item.gsc` picks a dropped item's state from `level.commonitem.raritydefs`. That list is loaded for every mode
  with an item list, and the Zombies modes in the game data that have one share the same one. So no difference per mode there.
- `..._magic_box_bunny_rarity_white` in the Mayhem scripts is only a smoke effect.
- **The cause:** Kronos starts exactly these three modes itself (`source_gametype` `local_zm_rb_r_mod_survival`, `local_zm_rb_echo` and
  `local_zm_rb_startroom` in its `zm_local_start_post.lua`). Every other mode uses a playlist of the game, with about 50 settings (dvars); the
  local modes get 2 to 4, and for some others Kronos writes a default.
- **The setting is `0xf7c13201f7e94b73`:** 1 in the playlists, 0 in a local mode. Proven in two steps with a test tool (2026-12-28): ten missing
  settings at once gave coloured outlines in Rogue Run, then this one alone gave them in Starting Room, the others logged as untouched.
  In the public files we found only one reader, the item buttons of the inventory, which look up an item's colours another way when it is on.
- **Order counts:** Kronos writes its settings about half a second before the start, so ours must come after (`request.written` exists then). A
  resumed match gets no settings from Kronos at all.
- **`Engine.ExecNow` is only there under its hash:** `rawget( Engine, "ExecNow" )` finds nothing. Our first test wrote no setting because of that, silently.

- **The other settings we looked at.** 13 settings (dvars) have the same value in all four playlists and are missing in the three local modes. Nobody knows
  their real names. The first test set ten of them. Before it, in Rogue Run on Ashes of the Damned (log, 2026-12-28), five already had the playlists' value:

| Setting | In the playlists | In a local mode | Result |
|---|---|---|---|
| `0xf7c13201f7e94b73` | 1 | 0, written by Kronos | **The cause** |
| `0x479863b4738da210` | -240 | 40 | Not needed for the outlines |
| `0x739bbd49f9779978` | 1 | 0 | Not needed |
| `0xa1461e779d78662a`, `0xbaab65d95adecc36` | 1 | No value | Not needed |
| `0x1851db151f127033`, `0x330ea57ea86fcb72`, `0x4f5db955e1b6ee9a`, `0x90e0d6a242bfc176`, `0xa51b2866600a0be5` | 15, 1, 5, 0, 30 | The same | Not needed |
| `0xc5a3ce6529ef6314` | 1 | 0, written by Kronos | Not in the test |
| `0x56c1e5374b115ae9` | 0 | 1, written by Kronos | Not in the test |
| `0x0e4ee199928e3c65` | `sat_lb_events_s1_daisy` (text) | Not looked at | Not in the test |

So if something else is different in Cursed Survival, Rogue Run or Starting Room only, start with the settings above that differ.

**How to test such a setting again.** The test tool is deleted (2026-12-28), its way was:
1. Wait until Kronos starts a match: the global `LUMEN_ZM_LOCAL_START.request`, with the mode in `request.record.source_gametype`. Act once `request.written` exists.
2. Send Kronos's own command with `Engine.ExecNow` (found by its hash): `set #x3<hash without 0x> <value>`. Text goes in quotes.
3. Log the value before and after. The functions that read a setting are in `cursed_vanilla_plus_loot_outline_rarity_colors_post.lua`, which does the same for its one setting.
4. First set all of them. If that helps, set one alone and only log the others.
5. A test that sets something for one mode should put the old value back when another mode starts, unless Kronos sets it there itself.

## Smoke Grenade in Zombies

From the public copy of the game's data (2026-10-17). Tested 2026-12-20 on Paradox Junction, in Cursed and in standard (`zm_rb`): the grenade,
its smoke, icon and count work, and look normal (user). Log: `ignoreme` is 1 in every smoke and 0 outside, 2 is the most you can carry.

- The Zombies equipment list (`level.equipment.table`) has `equip_smoke`: tactical, weapon `sat_smoke_grenade_mp`, radius 330, 13 s.
- Ready Zombies pickup: `itemspawnentry:zm_sat_item_smoke`. (`zm_t10_item_smoke` is a Black Ops 6 name without an entry: dropping it
  gives nothing.) Crafting another tactical drops your Smoke Grenades, and they can be picked up again (user, log).
- The drop list of Zombies, `zm_sat_items_equipment`, and five others (probably its `_lv2` to `_lv6`) have the pickup **without a weight**, so it never drops. (Stun
  Grenade 200, Decoy 100.) The engine rolls the list from its own data, so a script cannot change the weight. The callback
  `#"item_spawn_begin"` can change the item before it lands (`params.itembundle`).
- The workbench's item list has no entry for it.
- `zm.gsc` sets `self.smoke_end_time` while a player is in smoke, and `ignoreme` (zombies ignore the player) when no enemy is within
  60 units. `points.gsc` counts `self.smoke_kills`; the "Smoked Out" medal comes at 5.
- **No medal** (standard match, log: 8 and 9 kills from one smoke). The score event lists of standard (`score_event_list_zm_rb_sat_mp`) and
  Cursed (`score_event_list_zm_rb_r_mod_sat_mp`) mark `medal_smokedout` as `omitted`, and none of the other equipment medals. In Cursed there was no
  smoke with more than 1 kill, so it could not come there.
- Second test (standard): "Popcorn" appeared, "Smoked Out" did not, although the tables we had filled looked the same. The game also keeps the text,
  splash and priority of each medal. `events::function_592cb76dd6724256( entry )` fills all of them from one entry.
- **Random loot** reaches `item_spawn_begin` without a `count`: zombies, crystals (`loot_crystal.gsc`), breakables (`spawn_loot.gsc`) and Vulture Aid (self = the player) with
  the item's data; Rex Infernus motes, `zm_barnacle.gsc` and every `zm_round_reward_bundle` with its name (an asset). Quest items (`zm_quest::spawn_quest_item`, `drop_quest_item`)
  and a player's own drops always have a count. `common_item::function_a87dc047f584d2c7` (main quest rewards) skips this callback.
- **Description in the loadout** (2026-12-20): the picker ("EquipmentSelect") ignores `desc` of the list entry. It gives the item's whole data to
  `LOOT[0x8aed306887947ea1]` ( controller, data ), which returns the text field. Other screens ask `EQUIPMENT[0x2792b7f52ad7cc62]` ( ref, game mode ) or
  `LOOT[0x5417e90e7479211a]` ( kind, ref, loot number, game mode ). We first hooked only those two, and the picker went on showing the game's text. The workbench does use its list's text.
- **Medals and the HUD option** (user, 2026-12-20: with the HUD rework on, medals never show). The flag `level.var_f5062c36d13e920c` stops all of
  `killeventtextpopup()`, the medals included, see "The score feed". We tried that flag at 0 and `level.var_46dc170ddb18e3e9` at 1,
  which stops the score text but not the medals (worked in standard, 2026-12-20), and took it out again: the user's decision the same day. So with the HUD option on there are no medals. Kronos's points beside the card read the Essence balance, not these.
  In Cursed the game's own script sets the first flag; we leave that alone. `scr_disablescoresplash` is no use: it stops both.
- **The game's medal setting** (2026-12-20, not followed up): during that try "Smoked Out" still showed with medals turned off (user). Its score event entry and splash data are the same as
  Popcorn's, apart from text, picture and rank, and nothing from `showsplash()` to the Lua `SplashManager` looks at which medal it is. So the setting should treat all medals alike.
  Which setting it was, and whether other medals stayed away, is not known yet.
- **Medal Collection** (Lua `MEDALS`): `0x4b22ee7eecf174c6` ( kind, tab, function ) calls the function once per medal of the mode's list; `omitted` ones have no data and are skipped.
- Murder Holes test (Kowakujo, standard, 2026-12-20): the first upgrade gave Decoys and the log has no `SMOKE drop` line, so our rule skipped them because of their count, not by luck.
- Third test (standard, 2026-12-20): workbench 250, refused when full; 1 of 7 common tacticals became smoke in 18 minutes.
- **Workbench:** the menu sends `"craft_purchase"` and the item's number; the game ignores a number it does not know. The menu numbers the items of all tabs by
  counting them, so an item added too early shifts the numbers of the next tabs.
- **Loadout menu:** the tactical list leaves out equipment without the "show in the menu" mark; the Zombies smoke misses it.
- **Picky Eater** (Vulture Aid) drops what you hold with 3 %, only the Wonder tacticals less. The Mule Kick augments work with every piece of equipment. Read in the scripts, confirmed in-game by the user (2026-12-20).
- Drop chance: in the logs up to 2026-12-20, 4 of 20 common tacticals became smoke (about 1 in 4 expected).
- Test: `tools/test_tools`, switch `level.tt_test_smoke_grenade` (off now), writes `kronos/test_tools/smoke_<mode>.json`.

## What zombies drop

From the public copy of the game's scripts and data (2026-12-26), with one match counted by `tools/test_tools`, switch `level.tt_test_drops`: Cursed, solo,
Paradox Junction, up to round 20 (`kronos/test_tools/drops_zm_rb_r_mod.json`, read while the match ran: 510 normal, 56 armored and 4 special zombies, no elite one).

- **How a zombie's loot falls:** `loot_drops::on_ai_killed` picks a drop list by the kind of zombie and the round, waits for its turn, and calls `level.var_597f31ee570896c0`
  ( spawnoptions, players, origin ), self = the zombie. Then it rolls the list. The ammo (`zm_item_ammo::spawn_chance_ammo`) goes the same way, so there are two calls per kill (1140 for 570).
- **A mark works:** a field we write into `spawnoptions` in that call is there in the callback `item_spawn_begin`. All loot of zombies had it. Vulture Aid, Picky Eater,
  the Mystery Box, crystals and quest items had none.
- **At that call everything scripts wrote on the zombie is already gone**, because of the wait: `aicategory` (undefined in all 1140), and a field of our own in the second match (2400 of 2400). `subclass` is
  still there. In the callback `on_ai_killed` all of it is. `spawnoptions.baseorigin` is the place where the zombie died, stored before the wait.
- **Item types:** `common_item::function_16e8c106491eeaca( item )` gives text: `lethal`, `tactical`, `armor`, `currency`, `ammo`, `weapon`, `generic` (all seen). Scorestreaks are
  `killstreak` and self-revive kits `revive` in the data; none fell in this match.

| Killed (rounds 1 to 20) | Plates | Salvage | Lethal / tactical | Expected |
|---|---|---|---|---|
| 514 normal and special ones | 17 (3.3 %) | 58 (11.3 %) | 18 (3.5 %) | 3 / 9 / 3 % |
| 56 armored ones | 32 | 2 | 1 | 40 to 50 / 15 / 5 % |

- Each of the 4 special zombies left its large ammo pack.
- **Vulture Aid is the biggest source:** bought in round 12, it left 39 ammo packs, 46 Essence and 12 salvage by round 20, and Picky Eater (or the player) 4 Frags. All zombies together left
  132 items in the whole match, 19 of them equipment.
- **Suppressor:** the game rolls 3 % for one more salvage pile after the zombie's loot, when the weapon `issilenced()`. There are three: the normal one, the Monolithic Suppressor (`mono_suppressor`)
  and the Redwell Shade-X Suppressor (`muzzle_hybrid`, the user's); the texts of the last give "Chance to drop extra salvage". Seen in a match with it (standard, option On, 2026-12-26):
  10 such piles in 211 kills. Our test tool's own `params.sweapon issilenced()` in the callback `on_ai_killed` said no for all of them; why is not known, so the tool also goes by the name of the attachment.
- **Starting Room on Totenreich has no salvage** (read, not seen): `zm_sat_locust_ltm_startroom.gsc` tells the game to replace every salvage pile by nothing
  (`common_item::function_f77c7eedea4fc99f`, kept in `level.commonitem.var_60b382bc384e5620`). No other map does. The game looks that up before `item_spawn_begin`, so a pile we put in there would still fall.
- **Dead Drop (GobbleGum):** for 5 minutes every kill of the player who used it rolls the zombie's drop list a second time (`loot_drops::function_935f8b619d093b69` takes the function that says yes). That
  roll does not call `level.var_597f31ee570896c0`, so it has no mark. Its script is one of the unnamed ones (`hashed/script/script_3e201e31212eaecb.gsc`).

## Starting equipment in the Cursed modes

Read in the public `zombie_mode_modifiers.gsc` and `zm_rb_r_mod.gsc`, 2026-12-20:

- You spawn with the whole loadout. One second later the game takes everything and gives the 1911, the knife and two `sat_frag_grenade_zm`
  (`melee_override`, `lethal_override`). It has no tactical to give. Cursed and Mister Peeks Mayhem share this.
- `self.loadoutequipmentprimary` (lethal) and `self.loadoutequipmentsecondary` (tactical) keep the loadout's picks.
- `ZMRELIC[0xd2720f9b536bb057]( controller )`: is Mister Peeks Mayhem chosen in the lobby? Kronos asks the same for Cursed and Cursed Survival.
- Test (Mister Peeks Mayhem, 2026-12-20): the cards were open and the player started with the chosen lethal; a resumed match kept its saved equipment;
  without Mister Peeks Mayhem the cards were locked and the start was two Frags. The fresh start has no log: the resumed match wrote over it, so resumed matches now have their own file.

## Kill Essence in the Cursed modes

From the public copy of `zombie_mode_modifiers.gsc` and `points.gsc`, all confirmed in the logs of 2026-12-15:

- **The kill callback** (`set_classic_points`, only in Cursed) picks the amount: 60 by default, 50 for legs and arms,
  70 for the upper torso, 100 for a critical hit, then **130 for any melee kill**. The melee line comes last, so a critical
  melee kill is 130 too. Later lines lower it again: 50 for explosives, equipment, vehicles, scorestreaks, field upgrades,
  ammo mods, augments and perks, 10 for traps. Special 250, elite 500, `hvt` 750, boss 1000 (all players who hurt it).
  Mission and quest zombies (`kiastring` `zombie_kia_mission_kill`, `_special`, `_elite` and `hash_2a7922a73e6eb69`)
  always give 10. Their `aicategory` is still `normal` (log).
- **Melee Macchiato** (`m_mod_closing_argument`) adds its bonus there, on top of the 130: **10** (log).
- **Every hit** that doesn't kill gives 10 too, through the same give-points function, with no score event info.
- **Critical:** `self.last_dmg_struct.biscritical`. Head and neck melee hits are critical, also a torso hit once (log);
  arms, torso and "none" mostly not.
- **Then `points::zm_modify_points`**: adds a GobbleGum bonus, multiplies by `self.zombie_point_scalar` (undefined until the
  first Double Points, then 1 or 2), then asks the shared function `"zombie"` / `hash_f2c6034e2393f380` for a last change
  (`self` = the player, args: the score event info, the points). The info has `smeansofdeath = "MOD_MELEE"` for a melee kill.
  The result is given once; the "+N" on the screen is drawn from that same amount.
- A moment (1 frame) after each melee kill the game calls that shared function again, with 0 and the melee info. Unknown why.
- **Order:** our `on_zombie_ai_killed` callback, added in our `init()`, runs **before** the game's (log, every kill).
- **Ashes of the Damned** (`zm_sat_firefly_bear_attack_quest.gsc`) puts its own function in that shared place about 1 s into
  the match and does not keep the one before. It doubles melee kills for players with the bear quest reward
  (`self.var_655852b1b8481deb`), rounded down to a 5. Ours adds the 20 first, so the reward doubles 150: 300, and 320 with
  Melee Macchiato (log).

### Three compiler traps (acts, found while doing this)

- An array built in a local variable inside a `foreach` and handed back by a function of ours read "undefined" as its size at the caller, though a `foreach` over
  it worked and the compiled code looks right (box colours, 2026-12-25). Build it in a `self.cvp_` or `level.cvp_` field, count in a field too.
- A local variable that holds the function read with `utility::getsharedfunc` read as "not a function" in our
  checking loop (it has a `wait`), while the same read into a `level.` field, or in a function without a wait, saw it.
  Keep such a function in a `level.` field.
- A local variable named `function_...` (ours was `function_in_slot`) compiles **without a name** (`gscd -a` shows the
  empty name): the compiler takes `function_` for a hashed name. Never start a name with `function_` or `var_`.
- To see what the compiler made: `acts.exe gscd -a <name>.out.gscc -o asm`.

## GobbleGums that give a power-up

From the public copy of `bgb.gsc` (hashed `script_aa3bac81ad4fc8e.gsc`) and one file per GobbleGum, confirmed in the
logs of 2026-12-15:

- **Each GobbleGum** registers with `bgb::register( name, "activated", 1, ..., &validation, &activation )`, which makes
  the entry `level.bgb[ name ]`. Its field `var_eeaed1eb223197cd` is the activation; the game calls it on the player,
  without arguments, in `bgb::function_eee93a5975c3c02b`, then sends the callback `on_gobblegum_activated`
  (`params.name` is text, `params.rarity`). Changing the field changes what the GobbleGum does (log: our function ran).
- **Six start a power-up at once** (`powerups::powerup_activate`): Kill Joy (`insta_kill`), Who's Keeping Score
  (`double_points`), Cache Back (`full_ammo`), On the House (`free_perk`), Power Keg (`full_power`; only usable with a
  field upgrade), Immolation Liquidation (`fire_sale`).
- **The Black Ops 6 drop is still there**: the shared function `"bgb"` / `hash_6a2d092be9b7041e` (power-up, place, safe),
  also reached through `bgb::function_9ecd75f64d86a93f`. Reign Drops uses it. With no place and safe = 1 it tries spots
  about 100 units in front of the player on the navmesh, 6 times, and starts the power-up at once if none works; then
  `powerups::powerup_drop( ..., "gobblegum" )`. In a match the power-up lay on the ground about 1 s after use (log, Kill Joy).
- **Not every entry exists at the start.** In Cursed on Ashes of the Damned, Who's Keeping Score and Power Keg were missing
  at t = 0 and there about 1 s later (log). So we look every second.
- **Other scripts that touch GobbleGums** (checked 2026-12-15):
  - The **Z-Tron arcade game** (`ztron_gobblegums.gsc`) sets its own `var_eeaed1eb223197cd` on every GobbleGum when its
    game resets. We change a GobbleGum only while it holds the game's own function.
  - **Challenges** (`zombie_challenges.gsc`) count `on_gobblegum_activated` and power-ups picked up with source
    `"gobblegum"`; both still happen.
  - The **training course** (`training_course.gsc`) gives a pack with these GobbleGums; it isn't a Cursed mode.

## The GobbleGum HUD

From the public dump of the HUD Lua (`ProjectHiNAtyu/CoDs_Lua_Dump_IW8Plus`, `Sourcecode/SAT_S6_Last`) and the
`[cvp]` log of 2026-12-15 (screen 1920 x 1080):

- **The slots on the right** are `ZMGobbleGumModalList` (type `0x91ac3e89b457d0b1`; its list is the field
  `0x29dc929234996ed2`), with 3 items `ZMGobbleGumModalHUDItem` (`0x2b865f045351bbd5`), each 420 x 62, 64 apart.
- **An empty slot:** the item's data field `0x83cf8e8f9081468b` holds the game's "no GobbleGum" value
  (`GOBBLEGUM[0x145efcb6929e31e1]`, 10 in our matches), and `GOBBLEGUM[0xc1dbbf2e5176f527]( data, player )` is false.
  GobbleGums in the slots had values like 29, 5 and 93. The game draws an empty slot as a dark circle with an "x".
- **The START :: EQUIPPED frame** is `GobbleGumStartEquipped` (`0x5118c692e83630c8`). `GobbleGumPack` (695 wide) and
  `EditGobbleGumLoadoutButton` (688 wide) build it pinned to their left edge, and the row of five GobbleGums (field
  `0xda540426d753409c`) to their middle. In the menus they line up: the frame is 5 wider than the first three on each side.
- **In the overview of a match** (Select) the pack is `GobbleGumPack` drawn **870** wide: the row moved, the frame did not.
  It sat 88 too far left and 5 too low, its bottom on the pack's border. Moving it with `SetAnchorsAndPosition` works
  (log: 88 off, then 0).
- **That pack is Kronos's, not the game's:** `scoreboardInfo` in `kronos/Assets/Lua/ui/LUIFPSCounter.lua` adds it to every
  `ZMScoreboardMenu` (`0x849e44d7e67e2975`), 290 to 470 from the top. Leaving a match that gets saved shows the same screen with
  `ZMScoreboardSavingStatus` (field `0x76a642e0e2bbc8f5`); its "Saving..." text (`0xbe5026b5336c8ae0`) is at 264 to 322, so under
  the pack. The player table grows upwards from 840: it starts at 566 with four players (stock HUD Lua, 2026-12-20).
- Hiding a slot with `SetAlpha( 0, 0 )` keeps the others where they are (log and user, Cursed and standard).
- **D-pad left** opens the GobbleGum menu in `LUI.GobbleGumLayer.TrapsInput` (Lua, not GSC): it sets the "menu open" value
  (`0xc79f52deef151ec9`) and tells the server, without asking whether the player has a GobbleGum. The keyboard key
  (`ToggleListExpansion`) does ask, and does nothing with none. `LUI.GobbleGumLayer[0x2a03d95d9e3a9a1c]( player )` says
  whether the menu is open. Using a GobbleGum goes to the server as `luinotifyserver` (bgb.gsc).
- **What `TrapsInput` answers** decides who gets the press: `true` = the HUD keeps it, `false` = it goes on to the weapon
  (select fire on D-pad left, a double tap inspects). With the menu closed the game opens it and answers `true`; with
  the menu open, D-pad left answers `false`, so the second press reaches the weapon (stock HUD Lua, 2026-12-16;
  in-game: answering `true` with every slot empty stopped select fire and inspect).
- **Beside the slots** (`0xbd508949ec3104f9`, a text) is the D-pad up / down hint of the open menu: see-through (alpha 0)
  while the menu is closed. D-pad right with the menu closed makes the whole slot list see-through, D-pad left brings it back.
- **Our Lua files load before the `[cvp]` log file**, so a line written in the first moments is lost unless kept until it is there.

## Zombie Builds of BO6 weapons (Kronos)

- Kept by Kronos, not the game: `Assets/Lua/bo6_zombie_builds_post.lua` writes them in the settings `kronos_bo6_zmb`,
  `kronos_bo6_zmb1`..`39` (900 characters each), `mp_bo6_store.gsc` saves those in `kronos\bo6zmb\builds.json`, and
  `zm_bo6_builds.gsc` puts them in the player's `favoriteweapons` in the match (result in `kronos\bo6zmbapply`).
- Entries: `<weapon>=<blueprint>;`, `@a` attachments, `@v` their blueprints, `@i` place in the list of saved builds,
  `@c` camo. For a saved build Kronos writes no `@c` (31 of 31 builds, 2026-12-18), so `camoref` was `camo_none` in the
  box and at a pickup (log). Charms and stickers have no entry at all.
- **Reticles:** Kronos writes none, and its match script sets `reticle` to "none" and skips entries it does not know. We write `@r`
  and set it on the build ourselves. The game's `buildweapon()` takes the same name as for a BO7 build (`reticledata:<name>`,
  public copy). A saved build gives it with `0x484d8b7ead300d6d`.
- **The starting weapon** does not use the build: `class.gsc` builds it from the loadout, and `function_d6a06bf022cc9c90` first makes
  the reticle "none" when the optic's data has no `reticlecategory` (public copy). `function_4af0b444e167186d( weapon )` reads the
  reticle that is on a weapon. First test (17:40): the menu half worked (13 builds with `@r`), the match half did not.
  **Second test (17:51, Survival): the reticles were really on the weapons** (start weapon `scope0` -> `scope3`, all 13 builds `scope3`,
  none refused), **but the match dropped a few seconds after the start**, before the HUD was up; the user could not boot any map. No error
  text anywhere. Not known yet: the start weapon or the 13 test builds, and whether the reticle's files are loaded in a match.
  With the script off, Cursed and standard loaded again (17:55 and 17:57). Third version: only writes the reticle into the builds, as Kronos
  does with the camo; no new starting weapon, no test builds. **Confirmed in-game (2026-12-18, standard, user and log):** the map loads, the ABLE18
  starts with the optic's normal reticle, and after dropping it and picking it up it has the build's reticle (`cer_reticle_microreflex04_01_zm`).
  So the reticle itself is fine in a match; the drop came from the new starting weapon or the test builds. Not tested: from the box,
  after Pack-a-Punch.
- **Swapping a held weapon:** `zm_sat_hornet_ee_roll.gsc` (`function_f1adcf6e411f375b`) notes ammo, Pack-a-Punch level, ammo mod and rarity,
  then `takeweapon`, `giveweapon`, `switchtoweaponimmediate`, and puts them back. We do the same for the starting weapon, as soon as
  Kronos's builds are there (`self.zm_bo6_zb_ver`, about 4.0 s). **Confirmed in-game (2026-12-18, standard, user and log)** with 3 s more: swapped
  at 7.0 s, ammo 45 / 300 kept. The user wanted it faster, so that margin is gone: swapped at 3.6 s
  (log, standard). At that moment the weapon has no reserve ammo yet (45 / 0): `zm.gsc` `on_player_spawned` fills clip and reserve of every
  weapon in `self.primaryinventory` after `begin_round_logic`, so the new weapon is filled too (confirmed by the user: 300 in reserve).
  **Cursed (2026-12-19, user and log):** the Grekhova kept the normal reticle, without a `RETICLE start` line. The script only looked at the
  weapon in hand when the builds came; with the melee weapon out it found no reticle and stopped. Now it looks through all weapons carried. Confirmed by the user
  in Cursed, also after Pack-a-Punch (log: swapped at 8.5 s, with the Grekhova in hand; with the melee weapon in hand has no log of its own).
- **"Disconnected due to transmission error" while a map loads (2026-12-19):** Cursed with 2 relics, on Ashes of the Damned and Totenreich, also after a restart. No
  match script had been linked yet (no `frontend=0` line in `poi_reg.log`, no debug log). Cursed loaded on both maps later that day with the
  same mod files. Cause not found. Searched the public scripts: no quest remembers the starting weapon; `primaryweaponobj` is only
  used for statistics and by a killstreak.
  **Again 2026-12-21** (standard, Ashes of the Damned, Carry Forward on): again no `frontend=0` line, so again before any match script; a match with the
  same mod files had loaded at 18:52. Same evening, crashes at `cod25-cod.exe+815e2ff` (18:05 and 18:56; the first before that build was installed)
  and `ntdll.dll+1f5a3` within 3 s of a launch, before any mod loads (also on 12-19 and 12-20). Cause still not found.
- A saved build: `WeaponBuildEntry.new( controller, WeaponBuildUtils[0x63f4d0aba52160b4]( place ) )`, with
  `0x296e1ad6c0c05ba1` valid, `0xe8d8971e4e50aed8` weapon, `0x8ba57ffc3d100343` camo (public copy, 2026-12-18).
- If the game refuses a build with its camo, Kronos drops the attachments too ("blueprint only" in `bo6zmbapply`).
- **Confirmed in-game (2026-12-18, user and logs):** 31 of 31 builds got their camo, none refused; right camo from the
  box and after a pickup. Later in that session 6 builds, all made from a blueprint, were "not found" in the saved list
  (why is not known). They keep the camo already written; a new camo on them may only follow after a restart.
- The BO7 / BO6 tabs opening on the equipped weapon or operator: confirmed in-game by the user the same day.

## Weapons picked up from the ground

From the public copy of the game's scripts (`common_item_weapon.gsc`) and our `PICKUP` log lines (2026-12-15 and 16):

- **Every pickup** runs `item_weapon::function_5be1bc100827adc7` on the player. Before it gives the weapon it asks the
  shared function `"favorite_builds"` / `hash_b2236b923c23b575` ( item, weapon ) and goes on with the `[ item, weapon ]`
  it gets back. Nobody in the game fills that slot. After it, the game puts the item's Pack-a-Punch level, ammo mod and
  rarity on the weapon, then calls `#"hash_9aafcac01b1facc6"` and `#"item_weapon_picked_up"` with the weapon given.
- The starting weapons, wall-buys, box knock-outs and dropped weapons all go through it. Dropped weapons and box
  knock-outs carry `item.var_6828becb300b1c44` (what the game keeps of a dropped weapon); a weapon a script puts down
  fresh (wall-buy, quest) does not.
- **A Pack-a-Punched weapon** carries Pack-a-Punch parts in the weapon itself (the 1911: `sat_zm_pi_alcor_pack`,
  `sat_rec_pi_alcor_pap`; the Heron: `sat_zm_ar_heron_pack`) and a Pack-a-Punch camo; the item holds only the level.
- `getweaponcamoname( weapon )` gives the camo; the build's is `favoriteweapons[...].camoref`.
- Wonder Weapons have no build (Ray Gun: `build=0`).
- **Game scripts that look at picked-up weapons:** the Kowakujo Easter egg "roll" (four charms: `cos_sat_327_beckcat`,
  `cos_sat_328_puffer`, `cos_sat_330_puppet`, `cos_sat_329_ninjakite`), the Cursed script (`item.from_quest`, carousel
  `item.var_b9ee5f4f2da11ed6`), Astra Malorum's relic challenge (a random Atlas, Orion or Timir without a quest mark, remembered
  in `level.weapon_relic`), the relic knife (`from_quest`), Pack-a-Punch (`item.pap_owner`), Astra Malorum's Wonder Weapon, the
  Kowakujo sword, the Totenreich crossbow, Z-Tron (own weapons) and Mule Kick (reads the weapon given).
- **Seen with the mod (log):** Otter, Vulture, Puma, Heron, Shepherd (Cursed) and Timir, Shepherd, Kara (standard) got
  the build and its camo; the Orion without a build and a Pack-a-Punched Heron stayed as they were.

## Wonder Weapons in the Mystery Box

From the public copy of the game's scripts (`magicbox.gsc`, the six maps' quest scripts) and our `BOX` log lines (2026-12-16):

- **One switch** hides the map's own Wonder Weapon: `level.var_20cf5eda0c956d52`, set with
  `magicbox::function_2e49cd8681e36211( 1 or 0 )`. While it is 1, the box's Wonder Weapon roll uses the general list
  (`wonderweaponitemspawnlist`: Ray Gun, Ray Gun Mark II) instead of the map's (`level.var_8b6bf63f61fe01f9`), and the
  spin leaves the map's weapon out. Only `magicbox.gsc` reads it.
- **Who sets it:** every map's Wonder Weapon quest turns it on about 1 s into the match (log, every mode) and off when
  done. Directed mode turns it on for the whole match. Totenreich survival and an Ashes of the Damned start-room event turn it off.
- **How a spin picks:** a roll of 0 to 100 against `level.s_magicbox_scaling.var_e706c54ff9d8cadc` (per range of
  rounds: `supportchance`, `equipmentchance`, `ultrachance` = Wonder Weapons ...). Inside the Wonder Weapon roll, one
  item from the list by weight; the map's own is the rarest. When that item is at its limit or the player already
  holds it, the box rolls again from the normal weapons (`level.var_54989577c4e434aa`), up to 10 times.
- **Limits:** `level.var_8d848b3dc37f33a9[ item ]` with `itemmax` and `spawneditems`; players holding one count too.
  The same 9 on every map: Paradox Junction, Totenreich, Kowakujo 1, Astra Malorum 2, three others 1, two others 0 (log). Ashes of the Damned and Rex Infernus
  have none. `magicbox::function_6c4ffb8218367c4b( item, n )` raises one: the Kowakujo and Ashes of the Damned quests by 4, Totenreich
  and Paradox Junction by 3, Astra Malorum and Rex Infernus not at all.
- **Box item names:** `itemspawnentry:zm_sat_item_weapon_ww_<map>`. Compiled, they give the hashes the map scripts
  use: Paradox Junction `hash_415cacfc80d21aab`, Ashes of the Damned `hash_e5db3b642aea010`, Totenreich `hash_4e5e12b8328b46fd`, Rex Infernus
  `hash_4844829b9d56a021` (a way to name a hashed item: guess, compile, compare).
- **A forced box result:** `level.var_a28a6b70b096f4e5` = an item name (without `itemspawnentry:`) replaces the roll;
  the limit still applies. The game's training course uses it; our test tool `tools/test_tools` too (Wonder Weapons switch; `tools/test_box` until 2026-12-17).
- **Quests that need the Wonder Weapon** check it by name (`weapon.basename == "sat_ww_mantis_zm"` ...), so a box copy
  counts: main quest kills and shots (Ashes of the Damned, Kowakujo, Paradox Junction, Astra Malorum), Rex Infernus's Pack-a-Punch step (once the copy is
  Pack-a-Punched), Kowakujo's lanterns, the Totenreich Wonder Weapon kill Easter eggs and challenges.
- **What waits for the Wonder Weapon quest itself** (all six maps checked again 2026-12-21, public scripts, hashed ones
  too; corrects the list of 2026-12-16, which missed the first wait of the Paradox Junction upgrade and counted guidance as blocks):
  - **Paradox Junction:** the upgrade: `script_6f175ab567ad9495` `execute()` waits for the flag
    `mantis_ww_quest_completed`, then 2 rounds, and only then checks the weapon by name (a box copy counts there). Its
    last step (`script_1eeb27472f818925`) waits for `mantis_ww_quest_crafting_table_build_disabled`. Four side Easter eggs
    wait for the quest's own `.completed`: alchemy (`script_169bdade354e8571`), mannequin (`script_470fade07a532cfa`),
    cooking / bunker (`script_6a5d140c45dd59e1`), scarf (`zm_sat_mantis_quest_ee_scarf.gsc`). **Our fix:** holding the
    weapon sets the flag, see "The Paradox Junction upgrade in two stages" below.
  - **Astra Malorum:** the main quest's first step: Oscar gives the dial code only after Wonder Weapon quest steps
    2, 3 and 7 (`ruby_mq_platform_value_set`, set in `zm_sat_ruby_quest_mq.gsc`, waited for in `zm_sat_ruby_galileo.gsc`).
    Also the TEDD laser trap task and a Mister Peeks reward (`ruby_wwq_complete`). Left as in the game, the user's decision (2026-12-21):
    setting that one flag would open the main quest, but it would cheapen the map.
  - **Rex Infernus:** the anvil Easter egg (`zm_sat_scarab_ee_anvil.gsc`) waits for the quest's
    `zm_quest_completed`; it reuses the quest's anvil. The main quest does not (`WW_STEP_6_COMPLETE` is one of four ways
    into the first hidden room, the rest is guidance).
  - **Totenreich:** only extra sources of the weapon wait for `ww_step_08` (the Glocke drop, a Mister Peeks reward)
    and one fishing roll for the quest. No quest is blocked.
  - **Kowakujo, Ashes of the Damned:** nothing. Kowakujo's `completed_ww_step_6` and Ashes of the Damned's
    `is_ww_quest_complete` only steer the Directed guidance (Ashes of the Damned's check sits in a function no one calls).
  - Code that returns early when `zm_quest::function_b0a5181ebe7bb905()` is false is Directed guidance only, not a block.
- **A quest's reward is that exact item** (Paradox Junction, Rex Infernus, Ashes of the Damned), so a box copy never finishes a quest. Astra Malorum ends on
  any Astra Malorum Wonder Weapon not from the box (`loot_source != "magicbox"`), only once its reward lies there.
- **Ashes of the Damned's reward** can't be picked up by a player who holds an Ashes of the Damned Wonder Weapon (`hasweapon`), and the quest
  waits for that pickup.
- **Survival** (`zm_rb_survival`, `zm_rb_r_mod_survival`): the Wonder Weapon quests don't run there (Kronos turns them
  on only outside Survival), so without the mod the switch is never on and the map's own weapon can come out. The
  Totenreich lighthouse raises its limit by 3 and turns the switch off at `magicbox_ready`. Our mod keeps it on there
  (the user's decision): Ray Guns only. Not with Mister Peeks Mayhem on (the rule `var_2a42ba6a1a4e260d`): there
  the map's own weapon can come out, as in the other modes.
- **Ballistic Knife (public game data, scriptbundle `itemspawnlist/hashed/ingame_zm.json`):** Cursed has its own box,
  `magicbox:magicbox_sat_zm_r_mod`, named by the Cursed rules (`gametypebundle/zm_rb_r_mod.json`). Its weapon list is the
  standard one with one sub-list swapped: `zm_sat_items_magicbox_weapon_misc_list_r_mod` instead of `..._misc_list`, the
  same 8 entries plus `itemspawnentry:zm_sat_item_weapon_me_ballisticknife`. So the Ballistic Knife is in the Cursed box
  only. Not checked: which box Survival and Mister Peeks Mayhem use (their rules are not in the public data).
  The box reads the list from `level.var_54989577c4e434aa` at every spin (set in `magicbox::setup_magicbox_weapons`,
  from the box's own `weaponitemspawnlist` or else `level.weaponmetadata[ "magicbox_settings" ].weaponitemspawnlist`).
  The user's decision (2026-12-16): the Cursed box gives the standard weapons, so we put the standard list in.
  Quests: the knife's other uses are damage only (`zombie_damage.gsc`, a Kowakujo enemy); none needs it from the box.
  **Seen (test tool, Cursed, Paradox Junction, 2026-12-17):** 3000 rolls of each list with the box's own roll: the Cursed
  list 26 Ballistic Knives, the standard list 0, and the list the box uses with the mod 0 (the same as standard).
- **Nothing else changes with the standard list in Cursed** (checked 2026-12-17 in the public data, for the user's
  question about the map-only Ultra weapons of Totenreich, Kowakujo and Rex Infernus). The standard box list
  (`hash_337bdd61e4585be`) and the Cursed one (`hash_ae08efc47d42818`) share the same seven sub-lists with the same
  weights; only the misc one differs, and `..._misc_list_r_mod` is `..._misc_list` entry for entry (same weights,
  same two entries without a weight) plus the Ballistic Knife: 55 against 56 weapons. The per-map item list files
  (`itemspawnlist/hashed/zm_sat_<map>.json`) replace none of these lists, and the per-map Wonder Weapon lists are
  the same in both boxes (Ray Gun, Ray Gun Mark II, the map's own). The box's other lists (support, equipment,
  Wonder Weapons, misc, the map's extra list) are not touched by this change.
  How the names were matched: the data keys lists by the game's FNV-1a hash (start `0x47F5817A5EF961BA`, prime
  `0x100000001B3`, lowercase, 63 bits) of `itemspawnlist:<name>`, and items of `itemspawnentry:<name>`.
- **Seen in Survival (log):** standard Survival on Astra Malorum and Cursed Survival on Paradox Junction: `Ray Guns only`
  from 0 s, and the box gave a Ray Gun and a Ray Gun Mark II.
- **Seen with the mod (log):** Paradox Junction (Cursed, no test tool), Rex Infernus (Cursed) and Ashes of the Damned (standard, with the test tool): the switch was off from 1 s and the map's own weapon came out of the box.
- **A quest finished with a box copy in hand (log, Cursed, Paradox Junction, with the test tool, 2026-12-17):** the first spin gave
  `sat_ww_mantis_zm` (27 s, limit 1/1). The user kept it through the quest; the reward appeared at 8.6 min (2/1: the
  quest spawns it itself, the box limit does not stop it), was picked up, and the limit went from 1 to 4 (the quest's +3
  when done). After that, each pickup of a Paradox Junction raised the count: 3/4, 4/4, 5/4. It seems a dropped and picked-up
  weapon counts as a new copy; at or over the limit the box just rolls another weapon. The game's own counting, not ours.
- **The Paradox Junction upgrade in two stages** (`cvp_watch_paradox_quest`, the user's decision, 2026-12-21; read in the
  public scripts, confirmed in-game). Three things wait for three different marks:
  - the flag `mantis_ww_quest_completed`: only the upgrade's first step. **Stage 1:** we set just this one at the pickup, so
    the parts and building go on as in the game;
  - the flag `mantis_ww_quest_crafting_table_build_disabled`: only the upgrade's last step, which begins after three special
    zombies (`crafting_table_charges` 3, kept in the save). **Stage 2:** then we finish the quest as below;
  - the quest's `.completed`: the four side Easter eggs. They share mannequins and acid with the quest, so they open only when
    the weapon is built or at stage 2. The box limit also stays 1 until then.
  - Built first: the game sets the second flag itself and finishes the quest at the pickup, we stop.
  - A skipped step whose `execute` already runs is only ended, its skipped `execute` never runs. So with every part found, the build
    step does not switch building off: the upgrade would wait forever. We then do it (`cvp_switch_building_off_if_needed`).
  - Parts put on the workbench stay there after a skip: the cleanup frees `ww_parts`, which nothing sets. We free `var_6afd41378ae2cf21`.
  - **Seen (log, standard, 2026-12-21):** stage 1 at 29.8 s; special zombies counted at 226, 635 and 695 s; stage 2 at 695.4 s. Of the 2 top
    steps 1 was done (every part found), so building stayed on and we switched it off; 3 parts cleared. Quest done, limit 4, upgraded weapon
    picked up at 726.6 s. Not seen yet: building a second weapon before stage 2, a saved match, co-op.
- **Finishing the Paradox Junction quest** (stage 2; until the two stages it was done at the pickup, and all "seen" facts here are from
  that version, 2026-12-21, in Cursed with the test tool):
  - `zm_quest::function_e65609834444650c( step, save_restored, skipped = 1 )` marks a step completed (and its sub-steps)
    and notifies it; the quest's own thread then ends the step's setup thread, runs its `cleanup( skipped, save_restored )`
    and goes on. The next steps are already completed, so each runs its `execute` with skipped = 1 (which returns early)
    and its `cleanup`. The save system uses it on resume, Kowakujo's main quest to skip its Wonder Weapon quest (while
    that quest runs), and we already use it for the Ashes power in Rogue Run.
  - The Paradox Junction quest is `level.mantis_ww_quest`, made only when the rules have Wonder Weapon quests
    (`getmatchrulesdata( "zmData", "wwQuest" )`, so not in Survival). Seven steps, the last `build_the_weapon`
    (`script_5d7ec2b299be2712`): skipped, its `execute` switches building at the workbench off and sets
    `mantis_ww_quest_crafting_table_build_disabled`; its `cleanup` turns the box switch off, raises the limit by 3 and sets
    `mantis_ww_quest_completed`. When skipped it also puts a free weapon at `ww_respawn_node_weapon`, but only when no
    player holds `sat_ww_mantis_zm` once the loading screen is over: that is why we act only while one does.
  - The other steps' ends, skipped: the parts go into the quest inventory, the chemistry set shows "used", the acid pool
    plays its explosion. A step half done keeps what it already put on the map (a cyst, a part on the ground).
  - The quest weapon's own tracking (`var_d8b9fb9a067d1a56`, respawn at the workbench after a death) is set only by
    picking up the built weapon, so it never follows the box copy.
  - **Seen (log, Cursed, 2026-12-21):** box copy picked up at 39.7 s, quest finished at 40.7 s; 5 s later quest done=1, quest flag=1,
    building off=1, box limit 1 -> 4. The upgraded weapon (`sat_bar_ww_mantis`) was picked up at 13.4 min and Pack-a-Punched. `level.mantis_ww_quest.steps`
    had 2 entries, not 7: probably the parts are sub-steps of the first one. The mannequin head Easter egg (past Nuketown, soul box, crystals)
    worked to its reward (user, 2026-12-21). The other three (alchemy, cooking / bunker, scarf), other modes and co-op are not tested.
  - The main quest has a step that needs the *upgraded* weapon (`zm_sat_mantis_quest_mq.gsc`), so it needs this too.

## Test results (v0.1)

| Mode | Picks | Result |
|---|---|---|
| Cursed | Jäger 45 akimbo + ballistic knife | Full build, PaP III on both |
| Mister Peeks Mayhem | 1911 akimbo + Maru | 1911 build, Maru via loadout weapon, PaP III |
| Cursed Survival | BO6 usugar9 + BO6 pickaxe | Both via loadout weapon, PaP III keeps akimbo |
| Mister Peeks Mayhem | AR + shock baton | 1911 kept, melee swapped |
| Cursed Survival | Jäger 45 single | Stays single after PaP I |
| any | 1911 without akimbo | Single at spawn, akimbo after PaP (stock) |
| any | AR (default 1911 build) | 1911 with Zombie Build |
| any | Going down | Keeps the swapped pistol and melee |

Still untested: see "Test results (armor and HUD)" below.

## Test results (armor and HUD)

2026-12-14, only this mod on, unless the row says otherwise:

| What | Mode | Result |
|---|---|---|
| Levels I to III | Cursed | Bought for 2500, 5000, 10000; wall blue, purple, orange |
| Gold after level III, gold-only relic | Cursed | Works in diagnostic 1.3 (same code), not tried with the mod itself |
| Self-revive icon on the portrait | Cursed | In place, gone after going down |
| Renamed mod | Cursed | Pistol and melee swap, no vest, prices and icon work |
| Area name, purple lightning theme | Cursed | Shows on entering an area, fades after 5 s, lightning behind the text. Size 0.75 chosen |
| HUD changes with another theme | Cursed | Off: the normal compass and icon |
| Changing the theme during a match | Cursed | Live both ways: the 19 hidden parts and the icon go back to the game's values (log) |
| Map order | Standard, Directed, Cursed, Survival, Cursed Survival | Right order (user, log) |
| Map order | Rogue Run | Right order (user) |
| Hidden operators | Operator select screen | The eight are gone (user, log) |
| Moved operators | Operator select screen | Cowboy and skeleton officer are blocks 10 and 11 (user, log) |
| Sorted operators | Operator select screen | 11 fixed, 41 by name, the 4 BlackCell ones last: Catalyst, Cipher, Revenant, Valkyrie (log). Replaced 2026-12-17 by the user's own order, `docs/OPERATOR_ORDER.md` |
| Operator names and loot ids | Operator select screen | All 52 shown ones logged with name, loot id and skins (log, 2026-12-17), in `docs/OPERATOR_ORDER.md` |
| Crew background | Operator select screen | The game's crew image on THE WARDEN: purple background and the animated effect in one image (user, screenshot). A plain colour of ours under the picture works; the first one was too blue (user, screenshot, 2026-12-17). The user then chose the crew image for both |
| BO6 camo tile | Gunsmith > Camos > Universal | Says BO6, normal frame, no logo (user, screenshot). Its name was still yellow; the fix for that ran without errors (log) |
| Camo category order, BO7 Cut and BO7 PAP | Gunsmith > Camos > Universal | The user's order across the rows, BO7 Cut 10, BO7 PAP 34, also after coming back from a category (user, screenshots, log, 2026-12-17). 1911, Ballistic Knife, Samar, Ray Gun; the Ray Gun has 56 in Kronos's category, 22 stay in BO7 Cut |

**CVP OPTIONS, confirmed by the user and the logs (2026-12-18):** standard with both options on, and with the HUD option off; Survival with both
on; Mister Peeks Mayhem with both off (still our HUD and no vest). Plain Cursed goes through the same check as Mayhem; no log of its own.

**Still untested from CVP OPTIONS (2026-12-19):** only co-op; the user tested the rest. The armor runs in the match scripts, at the host,
so the host's option counts. The HUD option is read there too, but reaches the screen through `setdvar( "cvp_our_hud" )` at the host: another
player's screen may not get it.

**Still untested:** co-op (2+ players); respawning without a vest; saved rounds; armor
purchases in Cursed Survival; buying a second self-revive (the icon should come back); the menu
fixes after a match, and the operator and camo screens outside Zombies.

## The player card and the self-revive icon

From the public dump of the game's screen files (`ProjectHiNAtyu/CoDs_Lua_Dump_IW8Plus`,
folder `Sourcecode/SAT_S6_Last`, facts only, no license). The icon's new place is confirmed in-game.

- **Card:** widget type `0xD30BF3E68FB029BB` (`BRHUDHealthAndArmorContainer`).
  Its parts are fields of it, by hash.
- **Armor plates:** field `0xA515856DFE7F1A41` (`BRHealthEquipment`).
- **Self-revive icon:** field `0xD33144CE9E24A5BB` (`BRHUDPlayerStatusIconRevive`),
  30 x 60; the cross is the picture `0xDD40200319D54E84` in it. The game's
  animations set the icon's position. Not `0xC1507E7953500A40`
  (`StatusIconRevive`): that one is never built in Zombies (log).
- **Teammate's card:** type `0xE54B4026FF46FE99` (`BRHealthAndArmorBarsPartyMember`),
  with the same icon and portrait fields. Where its cross ends up is in animation
  data the dump doesn't have, so the icon part logs it when such a card exists.
- **Portrait:** field `0x0CD5C9989138A349` (health bars), in it
  `0x489F6653667638E3` (`ZMOperatorPortrait`), in it the picture `0xB5A5CF4077B52CB2`.
- **Position:** `getCurrentGlobalRect()` gives a widget's place on the screen,
  `SetAnchorsAndPosition( 0, 1, 0, 1, left, right, top, bottom )` moves it, counted
  from its parent's top left corner.
- **Script to screen:** a dvar set with `setdvar( "name", "1" )` can be read in Lua
  with `Dvar.GetDvarString( xhashdvar( "name" ) )`.

## The compass and the area name
From a public copy of the HUD files. Checked in-game: hiding the parts (12 in the
compass, 9 in the heading) leaves only the area name.

- **Compass:** widget type `0x56CD14A086232B2F` (`Compass`), also a field of the Zombies HUD.
  Holds the bar, its glow and letters, and the heading.
- **Heading:** `0xDD1A75B992B1FD93` (`CompassDegree`), a field of the compass. Holds the
  degrees (`0x44577C32585CA330`, or `0x0996E7B69336EEDA` for N, E, S, W) and the area name.
- **Area name:** text `0x02BB694A8A1C1C5E` (the game's name: `LocationCallout`) in the heading.
  The game sets its text and color (the same color value as the degrees). In the
  game's own place it is at 912,62 to 1108,88 on a screen 1080 high.
- **Theme pictures:** fields `0xCA703C78CC727608` and `0x0865D1A8DDA4CC63` of the compass,
  912 x 128. The HUD theme fills them, so each theme has its own effect there. We show both:
  in Aetherium only `0x0865D1A8DDA4CC63` (the theme's `compass_backer_image`) should have
  a picture, going by the public data, so that one is the lightning.
  In Aetherium the line is about 5 percent of the picture's height above its middle,
  the middle of the glow about 3 percent (measured in screenshots). The heading is added
  after the pictures, so the area name is drawn in front.
- **Where the theme's pictures come from:** data source `hud_editor`, in it
  `current_theme_bundle` (the applied HUD theme), values `0xB6EEEB97D2C624F1` (first
  picture) and `compass_backer_image` (second). The compass only builds the two parts when
  `HUDEDITOR[ 0x21C0204DBBC3B668 ]()` is true. The player card has theme pictures too.
- **Files in the dump:** compass `hash_5c11773c444b9cf0.lua`, heading
  `hash_679627ad0bca0f28.lua`, HUD themes `hash_7ea203a34f74282e.lua` and
  `hash_4cb6a136fdecc4c7.lua`, player card `hash_13340336b3064395.lua`.
- **Reading a widget:** `GetAlpha()`, `GetScale()` and `GetAnchorsAndPosition()` (a table:
  `left`, `right`, `top`, `bottom` and `leftAnchor` ... `bottomAnchor`) exist, so what we
  change can be put back exactly. `IsVisible()` is false for an alpha of 0 too.
- Field `0x48EADE0F687544F8` of the compass seems to draw markers on the bar (a guess).
- Every part keeps its own name in field `0x08B72E07B55C3AC0`. `getFirstChild` and
  `getNextSibling` go through the parts of a widget. `SetAlpha( 0, 0 )` hides one at once.

## The Mission Tracker setting (2026-12-21)
Bug (user): with "Mission Tracker" Off in the HUD settings the quest tracker still showed in a Zombies match, until the
setting was switched On and Off again. Read in the public HUD Lua (`SAT_S6_Last`); cause and fix proven in-game (log and user, 2026-12-21).

- **The setting is read correctly.** It is the saved option `questVis` (on this PC only the plain entry exists, no
  `questVis_zm` or `_mp`). The HUD keeps a copy, `_DataSources.0xee5f6d7b48b44de8.0x38f426acf144eb75.0x1787f05a6939d038`,
  and the quests turn it into "the tracker is allowed", `_DataSources.zm.0x95ee2f82995715a1.0x1b4410b3fe3102ca.0x9c41304e1a49a6bf.0xef49e4376f2fa46c`
  (`ZMQUEST.0xe0c630378d998ab5`: the copy is true, or the game type is `zm_guided`; Directed forces the tracker on and greys
  the option). A logged match had all three false from start to end, and the tracker showed anyway.
- **Two widgets follow "allowed"**, both built by `LUI.ZMHUD`: the quest tracker `ZMQuestTrackingWidget` (type `0x5985ec6e703283a7`,
  HUD id `0x7c702b2799dbe78a`) and its splash on a new quest step, `ZMQuestTrackingSplashWidget` (type `0x50d71334f6777714`,
  HUD id `0xe8a2fb27a6f0ae79`). They hide themselves when the value changes.
- **The cause: the HUD intro.** At the start of a Zombies match, each widget in the intro list of the HUD wrapper
  (`HUDUtils.0xc156d9425a4ece68`, `hash_792953082ba642f9.lua`) is made visible again after its delay (2500 ms for these two)
  and plays its intro sequence `0x9a068edc1373cf0b`, which fades the parts inside it in. It does not ask the setting.
  "Allowed" stays false, so nothing hides them again; switching the setting is a change, which is why that helped.
- **Directed always keeps its tracker** (the user, 2026-12-21): the file checks the mode first (condition `0x6522dee3cc14ee84`, else
  the game type `zm_guided`) and never hides anything there, nor when it cannot tell the mode.
- **The fix**, `src/hud/ui/cursed_vanilla_plus_mission_tracker_hide_when_off_post.lua`: catch both widgets at build and keep the widget itself at
  `SetAlpha( 0 )` while "allowed" is false; the intro only animates its parts. The tracker still plays its animations and
  still tells the game `quest_ui_tracker_showing`, so the quest scripts see no change.
- Not the cause, ruled out on the way: `WCMissionTracker` (`hash_6882d45bc043ec05.lua`) is the tracker of another mode
  (`0x08b06407b55677d4`, "ob"). Fifteen other HUD switches have a copy made the same way (`CompassVis`, `squadVis`,
  `scoreVis` ...); none was reported.

## HUD themes
From the same public copies. Reading the number in a match works, also right after the
player picks another theme during the match (log, 2026-12-14).

- **Which theme is on:** `_DataSources.hud_editor.current_theme_bundle`, read with
  `:GetValue( controller )`; the controller is `Engine.GetFirstActiveController()`.
- **Each theme has a number**, its `lootid`: Aetherium 123282, Default 114130, Iris 123572,
  BlackCell 124811. The full list is in `ate47/bo7-source`,
  `src-2026-10-17/scriptbundle/hudtheme/`.
- The saved choice is the profile value `appliedhudthemeid`.

## The score feed
Read 2026-12-18 in Kronos's files and the public game scripts. Our change works in a standard match with the HUD option off
(`SCORE FEED the game's own is back, frames waited=1`, and confirmed by the user).

- **The game's own:** a kill shows in the middle of the screen ("+150 Critical Melee Kill"), from `killeventtextpopup()` in
  `scripts/mp/events.gsc`. It returns at once when `level.var_f5062c36d13e920c` is 1. The Cursed script (`zm_rb_r_mod`) sets that.
- **Cursed:** numbers beside the player card instead: the game's `ZMPlayerInfo` (`0xac6292508927d6f5`) gets one more part
  there (`0x5c4f58305b1b40d0`).
- **Kronos, in the other modes:** `custom_scripts\cursedpointshud.gscc` sets the same flag, once, at match load, in `zm_rb`, `zm_guided`,
  `zm_rb_survival`, `zm_rb_startroom`, `zm_rb_echo`, `zm_training_course` and `zm_rb_daisy`. `Assets\Lua\cursed_points_hud_post.lua`
  draws the numbers; its global table `LumenCursedPointsP2` has `enabled` and `Disable()`.
- **Directed (`zm_guided`, 2026-12-19):** it had Kronos's numbers too (user). It is now always as
  standard with both options off: `cvp_game_hud` = 1, so the empty GobbleGum slots show too. No option reaches it: tested with both on
  (user, and the log: `SCORE FEED the game's own is back, frames waited=1`, no `ARMOR` line).
- **Starting Room (`zm_rb_startroom`, 2026-12-20):** runs the standard script plus a few rules of its own; neither it nor the maps' Starting Room scripts use the flag.
  It follows the HUD option as Rogue Run does. Kronos's numbers are now only left in `zm_training_course` and `zm_rb_daisy`.
- The flag stops the text and the medals: Essence and score events are given elsewhere.

## The permanent upgrades of Rogue Run
From the public copy of `zm_rb_echo.gsc` (2026-12-19). Confirmed in a match on Kowakujo the same day, with both options on (user, and the
log: `owns 8 of 8` 15 s after the spawn): the better pistol, armor upgrades among the rewards, our HUD, Rogue Run's own armor.
Not seen yet: a Pack-a-Punch crystal (the rewards are random), and Rogue Run with the HUD option off.

- Eight upgrades, each tied to an online achievement in `level.var_d0ac5374bbc2b3a0`: `start_pistol_uncommon` (71018), `start_pistol_rare` (71020),
  `extra_portal` (71012), `extra_portal_2` (71007), `unlock_pap_crystals` (71011), `unlock_aether_tools` (71004),
  `unlock_armor_upgrade` (71019), `unlock_wonder_weapons` (71003).
- The two portals are separate (places 4 and 5 of the portal list), so owning both gives two more. The pistol is the better of its two.
- What a player owns: `self.var_e0b80cc615b06c35[ name ]` = 1. Only `zm_rb_echo.gsc` uses these two fields, no quest script.
- None of the eight is in Kronos's `challenges.tsv`. Adding them there is no way out: the launcher checks that file by its hash, and it is not part of a mod.
- The best weapon rarity and Pack-a-Punch level follow `level.zm_relic_tier` of the match, not these upgrades.

## The shops in Rogue Run
From the public copies of `zm_rb_echo.gsc`, the maps' `*_echo.gsc`, `perk_machines.gsc`, `wallbuy.gsc` and the Rogue Run settings
bundle (`ate47/bo7-source`, `src-2026-10-17/scriptbundle/gametypebundle/hashed/global.json`, the entry with `#namekey` `zm_rb_echo`), read 2026-12-20.
Not checked in-game yet: the first test logs every shop (`ROGUE RUN SHOPS` lines).

- **Wall buys and armor walls:** never made. The settings bundle has `disablewallbuys` true (weapon walls, checked in `wallbuy.gsc`) and
  `#hash_c1e5bbace58c9528` true (armor walls, `level.gametypebundle.var_c1e5bbace58c9528` in the same file).
- **Mystery Box, ammo crate, Arsenal:** `zm_mode_modifiers` `set_no_mystery_box`, `set_no_ammo_cache`, `set_no_arsenal`, called by `zm_rb_echo.gsc`.
  Their switches: `level.zm_mode_modifiers.var_7d3d84e96a1a43b5`, `var_3177d46e962e42e5`, `var_e07d21157dd37afb`.
- **Power switches** are made unusable; traps are reset to buyable.
- **Perk machines:** once, right after the flag `arsenal_ready`, `zm_rb_echo.gsc` turns off every content feature of type `perk_machine`
  (`perk_machines::function_d3eec0146d52a887`: `disable_change` = 1, `perk_machine_power_off( undefined, 1 )`, and it makes the machine unusable). Der Wunderfizz and perk choice
  machines are another content type and are not turned off.
- **Why a machine comes back on:** each machine runs its own power loop (`perk_machines::function_8eaa7adaaea867ff`). It switches the machine on when
  the flag `power_on` is set, or `power_on<script_int>` for a machine of one area. Ashes of the Damned powers its machines at the start
  (`level.vending_machines_powered_on_at_start`); an area machine then goes off and waits for its area flag (`power_on1` .. `3`, set by the Pack-a-Punch
  quest steps). The loop never reads `disable_change`, so when such a flag comes later the machine is on again, and buying only checks that the `base`
  part is not `power_off`. Seen by the user on Ashes: Juggernog open, Deadshot closed (2026-12-20). The loop ends on the notify `<perk>_power_thread_end`
  on the machine.
- **The box at a machine:** `power_off` alone shows it with "needs power"; an unusable machine shows none. We only took the power away, so on Ashes 9 machines showed the box and
  3 did not (found by the user, 2026-12-28). Now we close them with the game's own function.
- Paradox Junction has its own fix for machines made later (shared function `perk_machine` / `#hash_5e022045e830ce8b`, called after a machine is made). It
  skips Der Wunderfizz and the content key `perk_machine_choice_spawn`. The other maps have none.
- Rewards give perks straight to the player (`zombie_perks::grab_and_use_perk`), never through a machine.
- **Only the map's traps and the trash can (30,000 Essence) may be bought from** (the user, 2026-12-20). Traps cost Essence and can be used again.
- **First test (Ashes, 2026-12-20, the user and the log):** works. At the start all 12 perk machines off, 24 wall spots with no wall, box, ammo crate
  and Arsenal off; the power flags `power_on1` .. `3` did not exist yet. A machine was switched off again 9 times (at about 164 s, 504 s and 688 s),
  and none could be bought. The spots' `script_noteworthy` and `script_int` were empty: the perk name is on the machine (`script_notify`). At the moment of
  switching off, the `base` part state read undefined, not `power_activate`.

## Der Wunderfizz
From the public copies of `perk_machines.gsc`, the map scripts and the mode rules (`gametypebundle`), read 2026-12-21.
**Confirmed in-game the same day** (user and log, solo on Astra Malorum, Cursed and standard, with the round set to 5): the game takes changed limits.
`WUNDERFIZZ limits, game's own: waits=1 round=20 perks=3`, then `ours: waits=1 round=5 perks=100`, still so at the start of the match, and
`WUNDERFIZZ is there: round=5 perks bought=5 game's mark for enough perks=undefined`. So the machine comes in the break before its round, not a round late.
With the real setting it came in round 25 (standard, option On, Totenreich, the same day).

- **How it comes** (`perk_machines::function_e3d3bfcc06c89350`): its place waits in a loop while the round is below
  `level.gametypebundle.var_7910192e66e7774c` (20) and `level.var_865fa84b8f7cc220` is not set. It looks again at each `on_round_end` and `perk_purchased`.
  After the loop: 4 seconds, the sound and effect, 2 seconds, the machine. That sound is used nowhere else.
- **Bought perks:** each one counts in `level.var_af8e5ce115d7696f`. From `level.gametypebundle.var_d2a7b8fafa40d741` (3) plus the number of players on,
  the game sets `level.var_865fa84b8f7cc220`. With 0 there it does not count at all.
- **Which modes wait** (`level.gametypebundle.var_c0e626638c3cdd4c`): standard, Cursed, Rogue Run, Starting Room. Not Survival, Cursed Survival,
  Mister Peeks Mayhem and Directed: there it stands from the start.
- **Survival has no normal perk machines** (`zm_rb_survival.gsc`), and it places Der Wunderfizz without a thread of its own, so a wait there would hold up its setup.
- **Rex Infernus:** the boss rush (`zm_sat_scarab_br.gsc`) sets `level.var_865fa84b8f7cc220` itself, so the machine comes at once.
  The machine takes the place of Deadshot, which is removed only when it comes. Confirmed in-game 2026-12-21 (user and log): in Cursed both machines of the map,
  the normal one and the one of the boss rush, came in the set round; in standard the boss rush brought both in round 1 (`game's mark for enough perks=1`).
- **Paradox Junction:** the boss fight (`zm_sat_mantis_boss_fight.gsc`) packs the perk machines away and puts them back, but skips one that has not come yet.
- **Saved matches** (`zm_save.gsc`) keep the count and the mark. A resumed match looks at the round once, right after loading.

## The power quest of Ashes of the Damned
From the public copy of `zm_sat_firefly_pap_quest.gsc` and `zm_quest.gsc` (2026-12-20). Not checked in-game yet.

- Ashes has the Pack-a-Punch quest (`firefly_pap_quest`) and a power quest (`level.var_759d027eca7a10d1`, `#hash_9deee04807c7b80c`) with three steps:
  `clear_infestation_setup`, `clear_infestation`, `flip_power_switch`. Rogue Run leaves it in.
- Three generators in `level.pap_quest.a_generators`: the lake cabin (`power_on1`), the farm (`power_on2`), Ashwood / Sunken (`power_on3`). The private
  `activate_generator()` sets the flag, the area's light world event (`we_lgt_power_on_cabin` / `_farm` / `_ashwood`), the generator's look, and opens a
  door (Rogue Run already opened them all on Ashes). The generator's entity flag `activated` is then set.
- `zm_quest::function_e65609834444650c( step )` completes a step as skipped. The quest runner then calls the step's end function with `b_skipped`.
  The end of `clear_infestation`, skipped and not from a save, switches all three generators on without waiting. The game itself completes the rest
  of the power quest this way once `power_on1` and `power_on2` are set.
- **The power switches are not flipped by a skip** (seen by the user, 2026-12-20): the generators and flags came on, but the three switches still
  looked off and could be used. The game's flip (private `attempt_flip_power_switch`) ends with: farm and Ashwood handle model
  (`handle_mdl`) turned -90 on z, its parts `fx` `on` and `base` `hide`, switch part `usable` `unusable`; lake cabin part `electrical_box` `on`;
  entity flag `on` on the switch (the flip then returns at once). The game's own "power already on" switch setup does the same. We copy that.
- A skipped power step does not move the Pack-a-Punch quest on (its calls are behind `!b_skipped`), and a forced generator skips the wood barrier progress.
- The jump pads stay off in Rogue Run: `level.var_96d4f8dc0c3cfea3` = 1 makes `is_jumppads_enabled()` false whatever the power flags.
- Kowakujo and Astra Malorum set power only from their Pack-a-Punch quests; Paradox Junction has no power quest.

## Opening a whole map: doors, power, Pack-a-Punch
From the public copy of the game's scripts (2026-12-25), for `tools/test_tools`. Checked in-game on Paradox Junction (2026-12-25), not on the other maps.

- **The game's own way:** `zm_utility::open_sesame()`, a developer function, still there in the released scripts: power switches on, 10000 Essence and some
  salvage, `doorbuy::open_all_doorbuys()`, then the level flag `open_sesame`.
- **Doors:** `level.a_s_doorbuys`, each with `.interact` (deleted, or `b_doorbuy_opened`, once open). Survival marks the edge of its area with
  `interact.var_df00f5fbf4a6d195`, and those stay shut. `open_all_doorbuys()` clears `level.var_1f0b531f139f7db0` (power doors open without power), which
  Ashes of the Damned keeps on: put it back afterwards.
- **Pack-a-Punch:** the quest of all six maps listens for the flag `open_sesame` and completes its steps as skipped. Totenreich does so only when its quest has already
  started (4 s after `begin_round_logic`). Kowakujo stops listening once `power_on` is set, so the flag has to come before the power.
- **The flag does more:** Ashes of the Damned turns on the three generators and the garage, Astra Malorum opens the portal to Mars, Kowakujo marks a piece of
  main quest evidence as found, and several quest steps stop. Never use it to test a quest.
- **Power:** Astra Malorum, Kowakujo and Rex Infernus set `power_on` at the end of the Pack-a-Punch quest (Rex Infernus once the forge is down). Totenreich has a real switch
  (`electric_power_switch::function_2d462dbfcc76b0db( 1 )` flips all of them), Paradox Junction flips its own at the start, Ashes has the power quest above.
- Quests: `level.zm_quests[ ref ]`: `firefly_pap_quest`, `ruby_pap`, `mantis_pap_quest`, `locust_quest_pap`, `hornet_pap_quest`, `scarab_pap_quest`.

## The ammo count in the weapon circle
`src/hud/ui/cursed_vanilla_plus_ammo_in_weapon_circle_post.lua`, Aetherium theme only, where our HUD shows.
Found with the UI inspector and the public dump (2026-12-18); the places below were tuned on
screenshots until the user called them **perfectly centred** (2026-12-18). Keep them.

- **The corner** is one game widget, `ZMHUDLoadoutWidget` (build type `0x05671cb57eb82497`,
  about 360 x 200, its origin at about 1533, 851 on a 2031 x 1080 screen). With Aetherium the
  game never moves its parts, so a place we set stays.
- **Weapon picture:** two copies (`0x1636f88bf5d83896` main, `0x69cee846c0c6d4aa` faint);
  guns show a rendered picture, melee weapons an icon in the same widget.
- **Ammo numbers:** `ZMAmmoCounterPanel` (`0x979c695fd683d45c`, game place -125..157, 40..120)
  > AmmoCounterPanel (`0xcc883c4f7bf18671`) > AmmoCounter (`0xbcc54b148b646f21`). Clip number
  right end at x 204.5 in the panel, the akimbo left clip's at 131; about 28 wide per clip
  digit, 12 per reserve digit. The game cannot measure text: we centre by digit count.
- **The centred places (final):**
  - middle of the numbers at **x 222, y 107** in the corner (the numbers' middle is 50 below
    the panel's top);
  - fire mode icons (`WeaponAltInstruction`, `0xaba06547da296214`, 100 x 27) at
    **left 183, top 198**;
  - ammo mod icon (`0x4126cc0e7b8196fd`, 32 x 32) and Pack-a-Punch tier (`0xe0b3b9f107fab685`, 20 x 20),
    both inside the ammo panel, right of the numbers (placed from the panel's right edge and middle):
    on the circle's edge at **195, 179** and **269, 179**, under the akimbo numbers (2026-12-18, the
    circle's edge about 81 from its middle; confirmed in-game by the user). They are not in the fire mode
    part (`WeaponAltInstruction`), which holds only the fire mode icons.
  - **while the corner has the game's look** (option off, melee weapon, other modes) only the tier moves, to
    **266, 195**: the game has it at 258, 190 and the ammo mod at 198, 196, not mirrored around the circle
    (looks centred at x 232). Both game places are in the game's own screen file. 191 was a little too high (the user, 2026-12-18).
  - The circle is not centred on the weapon picture (219, 112.5): the first try there and a
    second at 259, 122 were both off.
- **The scorestreak box is not in the corner** (2026-12-25). It is `StreakList` (`0xf668b9e5a785ca3b`), added to the HUD beside it
  (74 x 279, 499 from the right, 74 from the bottom; the corner is 400 x 200, at 65 and 21), so its middle is at about x -71
  in the corner. Multiplayer uses the same widget. Until that day we moved `0x18b65747a92461e5` in the ammo panel instead: that is
  `ItemHeldInfo`, the carried bomb or flag of Multiplayer, never seen in Zombies.
  - The game gives each HUD widget a holder with its place, scale and shaking, and stretches the widget over it (all 0). We
    shift the widget inside the holder: **34 right, 20 down**.
  - Measured at 2560 x 1440: about 1.43 pixels per unit across and 1.35 down, the HUD tilted by about 2 degrees. The lightning ends about
    190 pixels left of the circle's edge. The box shakes and the corner does not: the gap varies by about 15 pixels.
- **Melee weapons** (`<game>_me_...`) keep the game's look, except the Ballistic Knife, which
  has ammo and is treated as a gun (the user, 2026-12-18).
- **Weapon switches:** a check every 0.1 s alone showed the game's place for a moment after
  switching from a knife to a gun. We also subscribe to
  `DataSources.alwaysLoaded.player.currentWeapon.name` (`SubscribeToModel`, as the game's own
  WeaponImage does) and check at once.
- **10 to 9 slid (2026-12-28):** the numbers are aligned to the right, and we looked at them only every 0.1 second. So the 9 stood where the last digit of the 10 was until the next check.
  The game writes each ammo number with `setText` on its own part (public copy of `AmmoCounter`), so we now centre right after that call.
  Attach with `number.setText = ...`: `rawget` and `rawset` fail on a part of the screen (log, 2026-12-28).
- **The digits are not equally wide** (screenshot, 2026-12-28, akimbo 101 and 101): about 23 units for a 0, about 10 for a 1. `DIGIT_WIDTH` (28) is no real width, it fits the middle we chose for two digits.
  So "101" is hardly wider than "88", and with a full third digit the pair stood 12 too far right.
- **Akimbo pistols held as one keep their weapon name** (log, 2026-12-28): only the left clip number goes, by its `SetVisible`.
- **The name changes before the numbers** (match logs, seen again 2026-12-28): right after a switch from akimbo pistols the new gun still had their digits
  (`2/2/3, panel at 82`), and its own one check later (`2/0/3, panel at 46`). That was the visible jump, so the numbers are hidden at a switch.
  Only `AmmoCounter` is hidden: the panels around it hold the ammo mod and the tier, and by the public game files follow the game's setting for the ammo counter's opacity.

- **The gun's name** beside the corner is a plain text in it, `0x2989878a1c3a5cd1` (the widget `WeaponName` is only for other HUDs). It is
  written with `setText` from `_DataSources` `0x08a25107b54a1a2f` > `0x4580fab03b7eb9c0` > `0xa55a4e6de0bb623a` > `0x455f116bf695c8f6`,
  the first time while the corner is being built (2026-12-21).
- **Gun damage by rarity** (2026-12-21): times 1, 1.5, 2, 3, 4 for grey to legendary (public weapon data) and **5 for ultra (measured; the public data
  says 1, so the installed game differs)**. Pack-a-Punch 1, 2, 3: times 2, 4, 8, stored on each gun.
  Critical hits with all perks, no drop-off, Pack-a-Punch 0 / 1 / 2 / 3 (user and log):
  legendary XM4 556 / 1171 / 2342 / 4685; ultra XM4 with our x6 4029 / 8421 / 16843 / 33686;
  legendary MP40 793 / 1587 / not measured / 6350; ultra MP40 (`sat_sm_mammoth_mp`, Totenreich) 1346 / 3083 / 6166 / 12332.
  Body hits: legendary XM4 176 = 44 x 4, ultra 1320 = 44 x 5 x our 6. So without us the ultra XM4 is only about 1.2 times the legendary one.
  Health of a normal zombie, round 10 / 20 / 30 / 40 / 50 / 60: 575 / 2045 / 10084 / 25209 / 41869 / 50000.
  `level.var_f7d8c385fccc43b4[ gun name ]` holds a function per gun that changes its damage afterwards: self = the zombie, it gets the hit, gives back the damage.

## The operator and camo screens
From the same public copies, checked with the log (2026-12-14).

- **Operators:** `OPERATOR[0xf984b15da88608ac]( controller, options )` returns the sorted list and how
  many are unlocked. An entry has `lootID`, `ref` and `bundle`. The grid has 13 columns; its first
  tile is the shuffle tile, so the first operator is the second tile.
- **The game's own order** is by side (`superFaction`), then by a number stored with each operator
  (`displayOrder`). So there is no better default to fall back on: this is the order that looks random.
- **Is it a BlackCell operator?** `OPERATOR[0x8c28fc94b77fed2a]( ref, season )`, with the season from the
  operator's details, field `0x28dfd5e2759ba3f8`. The tile asks the same for its colour.
- **The operator tile** is widget `0x830b559187400e41` (`ButtonOperatorSelect`). Its picture is part
  `0x2ab612888528489a`; behind it, part `0x3281713f79b37c0c` is the crew image (purple background with
  an animated effect, one image). The tile function `0x5bd0e218f082370c`( tile, operator details ) shows it
  when `OPERATOR[0xb60abd1d0ee08560]( details )` is true: the operator's list of games (field
  `0xd55de59fd0461c20`) has this game in it. The game first calls `SetOperatorLootID`, so
  `tile._operatorLootID` is the operator's loot id by then. The part exists only in some modes (the
  condition `CONDITIONS[0x6597dbc5b9c78590]`, true in the Zombies menus).
- **Colours:** `SetRGB` takes `{ r, g, b }` from 0 to 1 (or the game's colour numbers). On the operator
  screen a colour shows about 1.5 times as bright as set. `a:addElementBefore( b )` puts `a` in `b`'s
  parent, just under `b`.
- **Camo categories:** `WEAPON_CAMO_CATEGORY[0x5edef36c87c43df4]` fills the list of tiles in
  `WEAPON_CAMO_CATEGORY[0x2931b7f8ff93f2af]`. Only BlackCell has `isPremium` there.
- **MWII, MWIII, BO6 and BO7 Cut Content are tiles Kronos adds**, in `LUIFPSCounter.lua`
  ("camo categories: cut content tiles" in the log).
- **Grids use their widgets again** while scrolling (`virtualizeDataSource`). A widget that changes
  its look for one tile must change it back for the next; the camo tile doesn't.
- **Kronos's extra camo categories** (`LUIFPSCounter.lua`, read 2026-12-17): each is a list of camo groups (one camo,
  its loot ids on all weapons); for a weapon it shows the groups none of whose ids is in another category. It runs its
  camo set-up before every widget the game builds and wraps three functions again when another one is there: the
  tile fill, `WEAPON_CAMO_CATEGORY[0xa5b4e3922e70bfe6]` (a category's camos) and `WEAPON_CAMO[0xb31cc9599692e6fd]`.
  It also wraps the tile-number function `WEAPON_CAMO_CATEGORY[0x9a9d38f26b83d305]`, answering for its own tiles by
  their place. Its notes are locals: this game's `debug` has `getinfo` and `traceback`, but no `getupvalue` (log).
- **BO7 Cut Content's camos by name** (log, 1911): `sat_camo_exotic_01`..`10` (cut from the game),
  `sat_camo_pap_<map>_01`..`03` and `sat_camo_relic_<map>_01`..`03` (the maps' Pack-a-Punch camos), and
  `sat_camo_pap_global_04`, also in another category.
- **The Camos tab** is widget `0x362dd8d6deed5589` (`CamoCategories`), a grid of 2 rows filled column by column. The
  Gunsmith fills the tile list and then calls `TAB[0xe48c3b2eb6514028]( menu, tab type, ... )`, which does nothing when
  that tab is already open: coming back from a category, the list is new but the tab is not.
- **Opening a tile:** the game asks `WEAPON_CAMO_CATEGORY[0x9a9d38f26b83d305]( controller, place - tiles before )`
  (`0x6c9c8cfe88a4825e` gives "tiles before", 1 for Unlocked) and then `WEAPON_CAMO[0xcc8ead9ead6e2a32]( controller,
  category )`, which fills `WEAPON_CAMO[0x5e80d963c7f29703]` and sets the grid's count. The `<` `>` arrows use
  `0xe3f525aa32807849` and `0x3b7ace65b86ba5d5` on the game's own categories only.
- **Equipping a camo fills the open category again** (2026-12-20): opening a tile closes the Camos tab, which empties the
  tile list (`WEAPON_CAMO_CATEGORY[0x61a00636711f6e88]`). `WEAPON_CAMO[0x57bc3805b5c60779]` (equip) then calls
  `WEAPON_CAMO[0x6c91dfb8acc7781e]`, which turns the tile's number into its category again. We stopped answering once the
  list was empty, so the number was read in the game's order and another category opened. Fixed (user, 2026-12-20).
- `ACTIONS[0x52ba1b6fe5fa3c7b]( widget, controller, look )` gives a widget another look;
  `0x7ad14c6e7156b923` is the normal one.
- **Watching a value:** `widget:AddDataSourceSubscriber( target, get_value_from_data, on_value )`.
  It is called again when the widget gets other data.
- **The shuffle tile** (read in the public copies, 2026-12-19): `OPERATOR[0x28572aa1432e0304]( controller, kind, side )` picks the operator.
  Shuffling all asks the list we filter; shuffling favourites takes any saved favourite
  (`PLAYERPROFILE[0x7766374e6d556a11]`), so one that has no tile on the screen can still come up: one we hide, or a BO6 operator while Kronos's BO6 Operators is off.
  Seen 2026-12-19: a robot nobody picked, while the log had `local operators west 1044fee70a2600cc`, the BO6 Grey, with BO6 Operators off.
  The robot was not among the user's favourites. So most likely the game had no such operator and showed another one, as in the
  next point; whether the shuffle or an old pick chose Grey is not proven. The same saved list gives the place of a favourite when
  one is removed, so never filter it outside the shuffle.
- **Who is equipped, from the save:** `players\stats_11_55326.bin` has the operator ids as plain 8-byte numbers (low byte first) at 54422
  (west) and 54462 (east). BO6 ids and names are in Kronos's `LUIFPSCounter.lua`. The favourites are not stored there as ids.
- **Picking a BO6 operator does not work in Kronos (seen 2026-12-18, Cursed Vanilla Plus off, so not ours).**
  The pick is saved (Kronos's log line `lobby: local operators west <ref> east <ref>` changes with each pick;
  east was NIKOLAI, `6eb958c258f756f0`), but the lobby shows the operator picked before, and a match loads with
  T.E.D.D. instead. Once, after BO6 picks, no pick changed the saved operator at all, BO7 ones too, and a map load
  hung; later runs saved picks again without any change of settings (cause unknown). In the match log Kronos builds
  its BO6 skin table only after the match scripts link ("BO6 pack is loaded now - running the skin table build
  again"), which may be too late for the player's operator. A copy of the saves from that day is in
  `cod25\players_backup_2026-12-18_0049`. Kronos's settings have a match option "BO6 Operator" (`bo6_operator`) that
  switches to a BO6 operator during a match.
  Later the same day (2026-12-18) a BO6 operator picked from our tab did load in a Cursed match: the bug comes
  and goes.

## The BO7 and BO6 tabs
Proven in-game 2026-12-17 and 18 (`tools/ui_inspector`, our log lines, the public dump). The full story of the
runs is in `openspec/changes/archive/2026-12-18-bo7-bo6-menu-tabs/design.md`; the files are
`src/menus/operators/cursed_vanilla_plus_operator_tabs_post.lua` and `src/menus/weapons/cursed_vanilla_plus_weapon_tabs_post.lua`.

- **The game's own tab rows can't be used in Zombies.** Both screens have a tab row `0x80d06d74ad5d2a5c` (BO7, BO6,
  MW3), built only when `LOADOUT[0xfb636265a05082e6]()` says yes. Forced on, the weapon list became the game's
  "Legacy Weapons" screen (one BO6 tab, no way out of the menu) and the operator screen's menu code failed. So the
  tabs are our own; where the game's row is on (Multiplayer, Warzone) our files stand aside.
- **Operators:** the screen is SoloOperatorSelect `0x6f5877a0229c03a2`, the OPERATORS tab of the lobby menu. It keeps
  its list in `_operators` and draws grid `0x6f9269969df7d039` from it (`SetNumRows`, `SetNumChildren`,
  `RefreshContent`). **A BO7 operator has the field `lootIndex`, a BO6 one has none** (all 52 / 72, no exception);
  the "list of games" field `0xd55de59fd0461c20` does not tell them apart. The skin screen is ItemDetails
  `0x2bf79e19a8b0091c`.
- **Weapons:** the weapon list screen is WeaponBaseSelect (`#x044300646996dd154`). `WEAPON[0x651a6c4adce94d00]( picker,
  controller )` fills its list each time the class changes, and as its last step hands the same table to
  `LOADOUT[0x2a4a8b69a4073ac3]( controller, list, blueprints )`, which shows it. A row's `bundleData` holds the weapon
  name (`0x89e9c01960f4c582`): `sat_` is BO7, `t10_` BO6. Heading rows (SEASONAL, PROGRESSION) have
  `0xe960b8e9adb741b0` true and their text in `0x39f7fcec8fcb623d`. Cutting that table in place just before it is
  shown keeps the picker, its scoped data and the screen in step. The builds list is `0x5021d169df7de2f8`.
  Which view is open is the game's value `_DataSources[0x08a94a07b5502cf8][0x41cbd901b87fabb6][0xf5e2f4190ce482de]`
  `[0x8c58f68f1b37dd22][0xad24d66cac2db1e8]`: 1 the weapon list, 2 the builds (table `WeaponBuildUtils[0xa8779724e5380640]`,
  public copy, 2026-12-18). The focus alone is no safe sign: the stick still switched tabs in the builds view.
- **The right stick** reaches the menus as event `0xdbc220b2d867b42c`, sideways in `rightStickYaw`. On the operator
  screen it did nothing before; on the weapon list it switches STATS / MASTERY (the panel does not switch by itself).
  Its prompt is `[{button_stick_horizontal_r}]`.
- **STATS / MASTERY** (public copy of WeaponBaseSelect, 2026-12-18): the picker hears the gamepad button event
  `0x13db0863509199a1` (its handler in `m_eventHandlers`), asks `CONDITIONS[0xa8fd4d43f1b91b42]` / `[0x52f6ced43ad4074f]`
  ( picker, event ) whether the right stick went left / right, and sets two on/off values with
  `DatasourceUtils[0x45c26814372f380e]( controller, value, on )`: off = STATS, on = MASTERY. The values are
  `_DataSources...[0x8c58f68f1b37dd22][0xc5afc092f2bf14c9]` and, when `MASTERY[0x73faf8416d26772b]()`,
  `_DataSources[0x65bd4931568b0af6][0x294fa1b3f0f5f070][0x5da8a0d5db28bc7e][0xc5afc092f2bf14c9]`.
  The panel is LoadoutItemDetails `0x354c9534d2cdc8b2` (a part of the picker); its RS prompt left of STATS is the
  text `0x356cf8ff6e7ead5b`, built only when MASTERY is shown, faded by the game's own animations.
- **Clicks and input:** a click on a widget is event `0xe6b5f268c17d0d24`; `0x63f8d1201ea0ad95` tells whether mouse
  and keyboard are in use (the stick icon hides then).
- **Pictures of our own:** `images/<name>.png` of the mod, used by name (`cvp_tab_bo7`). The game keeps them open
  while it runs, so `deploy.ps1` copies only pictures that changed.

## The challenges panel and the XP tokens of the Zombies lobby (2026-12-20)

From the public dump of the menu Lua; in-game 2026-12-20: works (user and log, box 358 instead of 430 with 4 rows).

- Both are fields of `ZMPlayMenu` (`0x7b4082f076a1aac5`), named after their type: `ChallengePlaylistContainer`
  (`0xee20bb189595aaaf`) and `LobbyTokensButton` (`0x3f5ce2c88a2f6a6d`). The Multiplayer and Warzone menus have their own copies.
- Once a match is about to begin the screen is another one: `LobbyPlayTab` (`0xfa33f32901703730`) or `PrelobbyMainTab` (`0xe068147fcd4509ae`), shared with
  Multiplayer, with the same two fields (seen by the user, 2026-12-20). `GameModesUtils[0x589367a5b3c4aa7f]()` says whether the chosen mode is Zombies.
  `LobbyPlayTab` plays animations on its tokens at every change of state, but only if the field is there. Our change there works (user, 2026-12-20).
- The panel fills `_orderedChallengeTypes` about 100 ms after it was built, through `WEAPON[0xe63f17cb67ff4bed]`. Weekly goes in
  when `CONDITIONS[0xf6b62727dc4f49ec]()` is true. The number of small bars at the top right follows the length of that list.
- Only the open page exists (made new at every change). `panel:UpdateContainerHeight( page )` takes the page's height from
  `getLocalRect` and moves the box and the button prompts in 150 ms. The daily page gets the 430 of its holder, whatever its rows need.
- **Pause menu:** it opens the side menu `GlobalPanelBase` (`0x82939243d08c3159`), which builds the same panel as its field
  `0xa99b06b32753ff62`, only in a match. `CONDITIONS[0x3f4ec3ecb1cadeb4]()` is "in a match", `GameModesUtils[0x589367a5b3c4aa7f]()` "Zombies"
  (Kronos uses it too). From the public dump; our change there is confirmed in-game (user, 2026-12-20).

## The tabs of the Zombies lobby (2026-12-20)

From the public dump of the menu Lua. In-game 2026-12-20 (user and log): tabs gone, all pages open, Back goes to the lobby.

- The lobby is `ZMMainMenu` (`0x89e9918304f5ed42`). Its field `0xa4b3acf19c88894f` (`MainMenuTabs`) has the logo, the row of tabs
  (`0xd92753ef0779b5cd`) and the open page. The PLAY page is `ZMPlayMenu`. The lobby of a match about to begin is another screen (`0x5581b8d8a3324627`).
- `MAINMENUTABS.Layouts` lists the tabs of every screen: PLAY, WEAPONS `0x422b75235c38fd23`, OPERATORS `0x6f5877a0229c03a2`, CAREER `0x3744606a3e0acbbc`,
  and event and Battle Pass tabs that are hidden offline.
- `MainMenuTabs:FocusTabByID( page, focus type )` opens a page, and answers false for a tab that is hidden or switched off.
- Back on another tab goes to PLAY (`backButtonCallback`), or one tab to the left when `MAINMENUTABS[0x5ece094f00432c2d]()` is true. Our log says which.
- The game's own `HideTabs` also stops the bumpers, and `ShowTabs` is called by other screens, so we move the row off the screen instead.
- The bumpers stop with `tabs:DisableAll()` (`_isAllDisabled`) and work again with `EnableAll()`; `FocusTabByID` does not look at it.
  `ShowTabs` switches them on again, so our timer looks every time. In-game 2026-12-20: works (off in the lobby only then; off on every page since, not checked yet).
- Every change of page builds the new page again. By then `tabs.previousTabIndex` is the page before (0 is the first), and
  `_tabsData[ index + 1 ].id` its name. `ZMPlayMenu` selects SELECT MATCH with two functions in `ACTIONS` (`0x64668e5bfbaf4efc`, `0xe421f7cd8120e08d`);
  we call the same two again for our button. In-game 2026-12-20: works (log).
- **The match lobby** is `ZMPublicLobby` (`0x5581b8d8a3324627`) with the same `MainMenuTabs`; its page is `LobbyPlayTab` (`0xfa33f32901703730`), shared with
  Multiplayer. The screen sets a dvar that switches the WEAPONS tab off; `tabs:GetTabElementById( page ):IsEnabled()` says so. Our buttons there: not checked in-game yet.
- **The game waits 350 ms before a tab changes page** (timing test, 2026-12-20, log): `FocusTabByID` itself takes 2-3 ms, then `MainMenuTabs` sets
  `_waitingOnTabChange` and `_newTabTimestamp` 350 ms ahead and builds the page only then (a game setting, hash `0xBEC0FD256AD997E1`, read only there; skipped
  in some modes we don't have). Pages were there 378-443 ms after the press. The bumpers get the same wait, but there the tab highlight moves at once.
  The function that finishes the change is local to the tab code, not reachable from ours. CVP OPTIONS: its screen is there about 105 ms after the press.
- In the match lobby LEFT from the players goes to the box of the match (the field of SELECT MATCH), or stays on the players when that box is not shown.
- A button's outline has corners that reach about 9 below it (screenshot).
- The challenges panel is as high as its page; its NEXT button ends 382 below its top with the daily page (measured on a screenshot).
- **The challenges panel is never selected** (public copy, 2026-12-26): `ZMPlayMenu` calls `ACTIONS[0xe2fc3593354bba12]` on it, which sets
  `skipingFocusableElement`: the search for the next button passes over it. Its NEXT and TRACKED work by their own keys. Its parts, from its top:
  title at 21, NEXT until at most 411 (camos page, screenshot; the daily page depends on its rows). "VOICE: ALL LOBBY" starts at 1020 on the screen.
- **Controller routes** (public copy, `LUI.UIElement.GetNextFocusableElement`): a widget's `navigation.up` etc. may be a widget or a function. When it is empty the
  game asks the parent widget, and so on upwards: that is how Up from the top button reached the player name. A route to the widget itself keeps the focus there
  (it loses and gets the focus again). Not checked in-game yet.
- `ACTIONS[0xe421f7cd8120e08d]( widget, player, sound )` ("select now") only sends the widget the event "got the focus" (`0xb0a3c7cac3e03af5`);
  `ACTIONS[0x64668e5bfbaf4efc]( page, widget )` removes the page's own handler of that event and makes the widget its default focus.
  "Got the focus" does not end the focus of another widget: `ACTIONS[0x285d8d671fd56b4e]( widget, player )` ("lost the focus", `0x4d1c5e597aae67d3`) does.
- **Your name in the match lobby** (2026-12-21, public copy, confirmed in-game): `LobbyPlayerList:GetFocusableContainer()` is the list of rows. When it gets the
  focus it passes it to your own row (not with direction "left"), if the row exists. `LobbyPlayTab` selects the box of the match or that list itself, but
  when the page is built, before the rows are there.
  The list finds your row by the row's data: `row:GetDataSource()[0x4580fab03b7eb9c0][0x38e8102d8fd96b98]:GetValue( player )` ("this is you").
  **Every selection plays the select sound.** `#rows:getAllFocusedChildren()` stayed 0 after your row was selected (log, every match lobby,
  2026-12-21): a loop that selected until that check saw the focus played the sound 20 times (user: "for like 3 secs"). The game's own
  list checks with `getFirstInFocus()`; `your_row:isInFocus()` did say true (log, 2026-12-21).
  **The match lobby is built twice** (screenshots and log, 2026-12-21): first a party version (INVITE PLAYER at the top right), then the
  real match lobby screen, which drops the focus our script gave your row. The user chose to remove the feature (2026-12-21):
  the match lobby opens with nothing selected, as the game has it.
- **CAREER** is `MPBarracksMenu` (`0x3744606a3e0acbbc`). Its row of PROGRESSION, STATS... is the field `0x9bb14b296de16337`, built at scale 0 and
  grown by an animation of 460 ms. Opened through the tabs it selects nothing; we send the row "got the focus" 500 ms later. Not checked in-game yet.
  Back on CAREER first sends the page the tab-switch event (probably the page's handler `0x34c16afd32db3d21`, which animates that row), then goes to PLAY like every tab (`backButtonCallback`).
  In-game (user, 2026-12-20): Back shows only PROGRESSION and STATS for about a second, then the lobby. The same handler also changes the 3D scene; we leave it.

## The player panel of the Zombies lobbies (2026-12-20)

- The panel at the right when a party member is selected is `SocialPlayerInfos` (`0xcb92e10599bc6354`). The Zombies
  PLAY tab (`ZMPlayMenu`) builds it and only shows or hides it whole. Its parts (fields): header `0x3a506cb501761960`
  (names), box `0xdf1b346ca03f7d6c` (a plain frame, `GenericPanel`), Presence `0x2e0a485f7ffcf924` ("ONLINE", "Party is closed"),
  level card (Progression) `0xdffc2cf2d66f1248`, showcase `0xd7f8f87220a5dceb` (calling cards, mastery badges, more details).
- Kronos gives every player Activision id "0" and a Steam id. The game treats that as a player whose details it can't fetch:
  - `SOCIAL[0xc3d5eb1c731442cb]` (no Activision id, but a platform id) makes the showcase and the level card see-through;
  - `SOCIAL[0xb7df1d383652d1c6]` switches on the header's "*No details on this player" text (`0x42b5bc3744982c89`) and hides Presence;
  - and the showcase and the level card are switched off without their `SetVisible`: by animations from a file
    (`AnimateSequenceBinary`), every few seconds, when the header refreshes. The panel's own "no details" clip
    (`ACTIONS.AnimateSequence`) is not what does it: it was never played.
- The data is all there: 3 calling cards, the badges, level 1000. Shown again (see the code guide), the panel works,
  NEXT SHOWCASE and EDIT included. Confirmed in-game 2026-12-20, also that the flicker ended once the parts were put
  right right after each `AnimateSequenceBinary` (a check every 250 ms alone left a blink).
- Places in the panel (500 x 820), the game's own: box 100 to 464, in it the emblem and calling card of the header (113 to 206),
  Presence (206 to 300) and the level card (310 to 444, ours 20 to the left); showcase 480 to 820.
- The lobby of a match about to begin (`LobbyPlayTab`) builds the same panel. There `SOCIAL[0xb7df1d383652d1c6]` says no, since
  it also passes for a member of the current lobby, so the game shows the header's emblem `0x99ab8a015671d37b` and calling card
  `0xe5a59957285a94b1` and Presence. In the main lobby it makes them see-through. Until 2026-12-21 we used a smaller box in both
  (box 100 to 270), and in the match lobby the emblem and card lay on the level card. Now they stay on in the main lobby too.

## The CVP OPTIONS button and page (2026-12-18)

- First test box, log of 14:44: a click was remembered (`cvpnoarmor` in `kronos_bo6_zmb39`, written to Kronos's
  `builds.json`, all builds intact), but a new dvar made from the menu was refused (`match dvar false`). So the match has
  to read the remembered entry. It survived a restart (`remembered as 0 (setting 39)` in the next
  game start). The match sees it: `CVP OPTIONS: armor=1 hud=1` in `debug_zm_rb.json` (15:02).
- Right after the lobby appears the settings are still empty: Kronos's lobby script (`mp_bo6_store.gsc`) has not read
  its file yet. It fills all 40 at once, each only when empty, so a change written before that could replace what the
  file has. Our page waits until one has text, or 5 seconds in the lobby without any.
- The lobby's controller routes are in the `navigation` table (`up`, `down`, `left`, `right`) of each button. The game
  writes them again in `Lobby[0xb844a5a5b69a9834]` (public copy of the menu scripts).
- The settings screen (`0x62fef28ef5004504`) asks `OPTIONS` for its pages and rows; Kronos's Debug Options add rows
  the same way. `ACTIONS[0x8ae007e284e3fc26]` opens it at a page. Our own page in it works (second test, 2026-12-18).
- LOADOUT, AUGMENTS, ZOMBIES SKINS and FIRING RANGE are the widget `0x5347348e83c176eb` (`MPWeaponMenuButton`), its text the
  field `0x39f7fcec8fcb623d`. It needs no data of its own and takes any size (read in the public copy); CVP OPTIONS uses it.
- Button events: `0xb0a3c7cac3e03af5` is "got the focus" and `0xe7eefe998522ec88` is "pressed".
- The settings screen brings up the settings drawer when it closes, unless it was opened "by shortcut" (third value
  of the open function). A group of rows without a name is shown as UNAVAILABLE.
- **The Debug Options page** (2026-12-20) is the game's own hidden page `OPTIONS.TabIds.DEBUG`. Kronos opens it (`OPTIONS[0x48ae2d737a67eea6]`
  says yes) and puts its rows before the game's five: Debug Keyboard, Print Weapon Attributes, Show Uno ID and twice Combat Roll
  Camera. The settings drawer and the icon column of the settings screen both draw a page's field `0xdbff4cc56c2092f0` with
  `RegisterMaterial`, and this page has no working picture there; PATCH NOTES uses `icon_section_patch_notes`. Works (user, 2026-12-20; log: the icon was empty).

## The home page of Call of Duty HQ (2026-12-26)

From the public copy of the menu scripts (`hash_7077e4678a49d236.lua`, `hash_226360f1571f78a9.lua`); our change works in-game (the user and log, 2026-12-27).

- The menu `mainmenu` shows the page `CODHQHome` (`0x4ee904189cbd65f9`), 1920 x 1080. Tiles are 400 wide per column, 528 high, 48 apart.
- **Order of building:** featured data (`CODHQ[0x130f655a2a7cc87d]`), list of games (`CODHQ[0xb8c14ceb029e2a6f]`), playlists, last played, the parts,
  then the layout. A playlist update from the network does all of it again on the same page.
- **FEATURED** has a width in columns, `_DataSources[0xc464c94184cfc50d][0x925d4aabdb3d77da][0xca30f9448d48152a][0x6911f8de1f27bf19]`. With 0 the
  layout hides it and starts with GAMES; the game's own setting to hide it does the same. The list of games reads the same number: it fills from place 2
  of the page when there is a FEATURED, else from place 1 (then one tile more, and the first one two columns wide). So we write the 0 after that.
- **The tiles of GAMES** have a width in columns too (the same field); the page builds none for a tile with 0. Field `0x41c171b52673603c` says which game it is, with the
  short texts of `PLAY_MENU[0x8cc5027069723fd2]`: `SAT` = Black Ops 7, `WZ2` = Warzone. ALL GAMES fills a list of its own. Works (log and the user, 2026-12-28).
- **The list is filled again without being emptied:** with the back arrow it also held one or two places without a game (`#x00`). They get a width of 0 too, as every tile that is not `SAT`.
- **LAST PLAYED** is there when `CODHQ[0x465529480b70e020]( player, last game )` says yes. The page has a sequence of its own for "no".
- **The row of playlists** below GAMES was still on when the page was built at game start (log, 2026-12-27), just before the mod opens Black Ops 7. With the back arrow it was off.
- **Tabs:** `MAINMENUTABS.Layouts` gives the list for a menu, `MAINMENUTABS.TabData[tab].isHidden` leaves tabs out. For STORE and BATTLE PASS it asks the two functions we answer; `CODHQ[0xf38f6f92773c03f7]`, the list of the side panel, asks the same two.
- **The season** is `CODHQBPStatus` (`0xc8e0a77a33b16f2e`) in `CODHQMenuTitle` (`0x7d6b7c790fca0085`); the title only uses it when it is there.
- **The arrow** is `CODHQTabsArrow` (`0x9c3e3bdecc4d2acf`), the game's own, and the `right` neighbour of the last tile: focus on it opens the next tab. `GetNextFocusableElement` (`hash_2f06f7cd1006a8c3.lua`) skips an
  invisible neighbour and asks that one for its own neighbour. ALL GAMES has the same arrow at its left edge, to HOME; we left it.
- `LAYOUT[0xb091709c762029d5]( part, width )` keeps the left side of a part tied to the left (anchors 0, 1), and the middle of one tied to the middle (0.5, 0.5).

## The XP tokens on the loading screen and in the pause menu (2026-12-21)

- **Tokens on the loading screen and in the pause menu (2026-12-21, from the public dump, confirmed in-game):** 16 screens build `LobbyTokensButton`.
  The loading screen of a match is `LoadingParallax` (`0x1cd72da255210708`, picked by `LUI.LoadingScreenManager`; its other choice, `0x13da6dd365dbae0b`,
  has no tokens). It builds them only when four conditions are true and uses the field for nothing else. The pause menu's side panel shows
  `GlobalPanelNavigation` (`0x9b5f10de5ca4516e`) as its NAVIGATION page; it builds the tokens only in a match, animates them with
  `AnimateSequenceBinary`, and on a change of a data source calls `LAYOUT[0xafc1d4e5471e6e5b]( part, name, tokens, -9.5 )`, which
  calls `tokens:getCurrentGlobalRect()` without checking for nil: so there the field must stay.
  In-game 2026-12-21 (user and log): pause menu works. Loading screen: the tokens showed 1-2 seconds, log "hidden (built before the hook)". When a
  match loads the menu Lua starts again; the menu fixes loader loads before the menu_hide_parts file (alphabetical), so its first try missed them and the
  next came 1 second later, and the screen search also looked once a second. Now `hook_now` and a search every 100 ms for 10 seconds: confirmed in-game 2026-12-21 (user, and log: hidden by the hook as it was built).

## A vest level of 0 in the game's own scripts (2026-12-18)

From the public copy of `zm_armor.gsc`, `zm_save.gsc` and `zm_sat_scarab_boss_fight.gsc`; only the division was tried in-game:
- The game gives level 1 only when a player has no level at all. After our part set 0, a respawn gives 0 again, so a level
  above 0 later on always comes from a purchase, a quest, a pickup or a GobbleGum.
- **Saved without a vest, loaded with the armor option off (2026-12-19, user):** no vest, the wall says level 1 for 0 and sells nothing: the
  game's price list has no level 1. Kronos's save file had no `armor_level` at all (it leaves out zeros). Our rescue
  (`start_if_saved_without_vest`) never started and the log does not say why; its check needed `is_loading_saved_round` and a level that
  equals 0. Rewritten: with the option off, any living player at level 0 starts it. It logs level, kind and the loading mark. Works (user).
  The other way round, saved with level II and loaded with the option on: level 2, 300 of 300 points (log, 2026-12-19).
- A saved match keeps level 0 and gives it back, but the room for armor points may then be that of level 1 (375). The
  armor part sets it to 0, or a plate would be divided over 0 levels.
- One Rex Infernus boss attack takes `maxarmorhealth / platecarrierlevel`: 0 / 0 without a vest, in the Cursed modes too.
  **Harmless:** `tools/test_tools` tried it in a standard match (`divide_zm_rb.json`, 2026-12-18): `0 / 0` and `375 / 0` both
  give 0, and the script goes on.
- `#"is_loading_saved_round"` is the game's function `hash_8b52dcc4e869e5e5` (checked by compiling both names).

## Zombies Intel (2026-12-20)

- Which intel you found is in the player's save: `zombieIntel`, one number per piece. The match reads and writes it itself
  (`scripts/mp/zombie_intel.gsc`, `getplayerdata`); Kronos's menu code (`syncIntel`) adds what it recorded.
- So never write all of it into the save to unlock it: the match would take those pieces for found.
- **No intel in matches** (`src/menus/intel/scripts/cursed_vanilla_plus_intel_remove_from_maps.gsc`, confirmed in-game 2026-12-20: 9 places emptied in Mister Peeks Mayhem). `player_has_intel` (`scripts/common/intel.gsc`) stands
  before every spawn, button and hand-out. It calls the shared function `#"intel"`, `#"get_intel_collected"`, registered in `zmpostinit` before the first
  round; ours says yes. Pieces built into a map skip the question, so the list of places (`level.var_d269a296de42db6b`) is emptied too.
- Quests checked (public scripts, all six maps): 14 quest and Easter egg scripts hand out intel with `collect_intel` as an extra, Kowakujo's
  `zm_sat_hornet_sq_quest.gsc` puts an audio log on the map at its end, and Rex Infernus spawns two documents. None waits for a piece: only the intel scripts
  themselves use the "collected" and "played" signals. Small set pieces stay: hay bales, paper stacks, the chalk drawings of Paradox Junction.
- The menus ask `ZMIntelUtils[0xfca24e6bb4f19e9e]`, which first asks an "all unlocked" function that always says no. Our menu
  fix answers yes there. Only one other place asks it: an item label in the open-world mode.
- In-game 2026-12-20 (user): all counts full, and the big percentage of a map follows them (100%). Only the reward box follows a challenge.
- The reward box (`PlaylistChallengeItem`, with `BarracksChallengeItem` inside) gets its values from `ZMIntelUtils`: `0x01b1778e0bc04138` complete (the lock),
  `0x6057d90710e09899` the bar, `0x840057fcf1394a0f` the percentage. They are used for this box only, and asked for when the Intel screen first opens,
  so our menu fix changes them there and the challenge stays as it is. Works (user, 2026-12-20).
- The same box at map selection is page `0x1122c352f5918515` (`PlaylistChallenges`). It asks `PlaylistUtils` instead: `0x2e14f2a942bbbe52` complete,
  `0x9a265b103329b52d` the bar, `0xb7b3ba969fa8b7bf` the percentage (empty at 0). They are for every challenge of that panel; the third
  thing they are given says which kind it is, 3 for intel (`PlaylistUtils[0x63b40d39f4a57bec]`). Works (user, 2026-12-20).
- The three challenges of a Survival map are kind 1 in the same panel. Multiplayer uses kind 1 too, so our fix asks if the mode is
  Zombies. Their third value is a count, the text `0x4589b9d3130dd7a5` (done, needed), not a percentage. Not checked in-game yet.

## The rewards box at map selection (2026-12-28)

From the game itself, with `tools/reward_table_reader`: the user selected every map of every mode, solo.

- **No box when a card has 0 rewards.** The game finds rewards by the card's playlist number, in the table `CSV[0x1122c352f5918515]` (145 rows). Intel goes by the card's name instead.
- **Kronos's own cards** (numbers from 1000000000) are in no row. 0 rewards, so no box: all 12 of Rogue Run, all 6 of Starting Room, all 8 of Cursed Survival, and 5 of Survival
  (Ashwood, Mars, Nuked, Eidskallen Lighthouse, Tenshu). Also Dead Ops Arcade 4 casual, a card of the game itself.
- **With a box:** Standard and Directed 2 (Astra Malorum 3), the other three Survival maps 3, Cursed 4 (Astra Malorum 5, Rex Infernus 1), Dead Ops Arcade 4 solo and hardcore 1.
- **Columns of a row:** 0 number of the challenge, 1 its name, 2 playlist numbers with `|` between them, 3 title, 4 description, 5 place in the box, 6 goal, 7 item you get, 8 probably XP.
- **The official playlist numbers** for the cards of Kronos. Any one of a row will do; three rewards each:

| Mode | Map or difficulty | Playlists | Challenges `sat_pc_zm_...` |
|---|---|---|---|
| Survival | Ashwood | 455, 456, 457 | `survival_ashwood` |
| | Mars | 301, 303 | `survival_mars` |
| | Nuked | 594, 595, 596 | `survival_future` |
| | Eidskallen Lighthouse | 658, 659, 660 | `survival_lighthouse` |
| | Tenshu | 724, 725, 726 | `survival_castle` |
| Cursed Survival | Farm | 515, 516, 517, 722 | `r_mod_survival_farm` |
| | Exit 115 | 491, 492, 493, 721 | `r_mod_survival_exit115` |
| | Launchpad | 512, 513, 514, 720 | `r_mod_survival_launchpad` |
| | Ashwood | 506, 507, 508, 718 | `r_mod_survival_ashwood` |
| | Mars | 509, 510, 511, 719 | `r_mod_survival_mars_temple` |
| | Nuked | 685, 686, 687, 717 | `r_mod_survival_future` |
| | Eidskallen Lighthouse | 699, 700, 701, 716 | `r_mod_survival_lighthouse` |
| | Tenshu | 727, 728, 729, 730 | `r_mod_survival_castle` |
| Starting Room | Ashes of the Damned | 533, 534, 535 | `firefly_startroom` |
| | Astra Malorum | 530, 531, 532 | `ruby_startroom` |
| | Paradox Junction | 527, 528, 529 | `mantis_startroom` |
| | Totenreich | 524, 525, 526 | `locust_startroom` |
| | Kowakujo | 521, 522, 523 | `hornet_startroom` |
| | Rex Infernus | 518, 519, 520 | `scarab_startroom` |
| Rogue Run | Ashes of the Damned, Target: Luci, Mal and Mo | 663 to 665, 666 to 668, 669 to 671 | `echo_firefly_one`, `_two`, `_three`. In this order: the texts fit the cards (the user, 2026-12-28) |
| | All Targets | 672, 673, 674 | `echo_firefly_all` |
| | Endurance | 675, 676, 677 | `echo_firefly_infinite` |
| | Astra Malorum Casual, Normal, Hardcore | 788 to 790, 801 to 803, 798 to 800 | `echo_ruby_casual`, `_normal`, `_hard` |
| | Paradox Junction Casual, Hardcore | 824 to 826, 830 to 832 | `echo_mantis_casual`, `_hard` |
| | Kowakujo Casual, Hardcore | 838 to 840, 841 to 843 | `echo_hornet_casual`, `_hard` |

- **Eight Rogue Run rewards are its permanent upgrades,** the same number that our `rogue_run_all_upgrades` gives in every match. All on Ashes of the Damned: Wonder Weapon, Aether Tools, Permanent 4th,
  Pack-a-Punch Crystals, Augments, Uncommon and Rare Starting Pistol, Armor Upgrades. The others are GobbleGums and cosmetics.
- **Kronos counts none of these challenges** (kind 603 is not in its `challenges.tsv`), only Intel.
- **Which table:** in Zombies the game looks in this one only when the card says `isZMSurvivalPlaylist`. Otherwise it looks in the table of the quests. So a stand-in card needs both: the official number and that answer.
- **The page CHALLENGES of Astra Malorum** (2026-12-29, from the public copy of `PlaylistUtils`, and the counts above): Zombies cards that are not Survival use the table of the quests, also by playlist number.
  In it are 72, 287 and 416, Astra Malorum in Standard, Directed and Cursed. No other map has a row there.
- **The order of the pages:** first those of kind 4 (the extra ones of Cursed), then the ones from a table, Intel last. The box takes a page for Intel when its number is the total, and the total comes from
  `PlaylistUtils[0x699a8e44f88833d0]`, not from the function that counts the rewards (`0xfd6d763bea2f5597`). So change both, or Intel turns into a challenge.
- **Our box for Rogue Run** (`map_rewards_box`) is built on this. In the game (2026-12-28): 3 rewards on all 12 cards, completed.
- **The Debug Options page has one group:** Kronos builds the page from its own rows and those of the game's first group, and drops the rest. New rows show only at the end of that first group.
- **A category there:** the widget `0x2ccf0c2ee9a439c8` draws the settings. Its `UpdateOptions( player, groups, ... )` gets the finished groups, after Kronos, and draws a heading above each group from its name. It gets the same tables again when the player comes back to a page, so give it new ones.
- **Copy a settings table of the game only once.** Going through it with `pairs` works for the game's own table, but a copy that kept its behaviour (metatable) stops with an error of the game. So change the first copy.

## Ultra guns in the Mystery Box (2026-12-21)

From the public copies of `magicbox.gsc`, `common_item_weapon.gsc` and `zombie_damage.gsc`, then checked in the game
(log lines `ULTRA` in `debug_<mode>.json`, `[cvp] ultra gun names:` in `poi_reg.log`).

- **Spin hooks:** `magicbox::function_1b154b89e87377fa( fn )` adds a function the box asks at every spin, on the box,
  with ( player, forced rarity, is respin ). The first that gives back a list wins; Wonderbar and Respin Cycle register
  theirs first. A list given back also skips the box's "already holds this gun type" check.
- **The box's own fields:** `self.var_3c704de0975a27cf` = a map-only gun item to give (without `itemspawnentry:`);
  `self.var_182083fc5337ebe9` = the item chosen; `self.var_c472ba9c1811f8cf` = 1 on a map-only gun spin.
  Forced results it reads, on the box or on level: `var_a28a6b70b096f4e5` (any item), `var_aef038a20b4915b3`,
  `var_1eb327601c5d083f`, `var_1d277c93fff5ec4d`, `var_3c704de0975a27cf`, `var_63e8ca608d91f693`.
- **Item notes:** `item.var_6828becb300b1c44` holds rarity, attachments and camo. The pickup copies it to the player;
  a dropped gun gets it back. Changing `rarity` to 5 there makes the gun ultra for the HUD and the damage.
- **Rarity of a held gun:** `item_weapon::function_fb81bd2fe070faa6( weapon )` (on the player).
- **The announcement:** `#"item_spawn_begin"` gives `params.spawnoptions.weapon` (the gun to make, the Zombie Build at
  first) and `params.metadatapayload[ 1 ]` (the rarity the prompt reads). Both can be changed there.
- **No ultra box items** exist for the BO6 guns, only the legendary ones: `zm_t10_item_weapon_ar_p01_coslo723_orange`
  (XM4), `zm_t10_item_weapon_sh_p27_jhavana_orange` (Maelstrom), `zm_t10_item_weapon_ar_p05_fable_orange` (Krig C).
  The guns: `t10_ar_p01_coslo723_mp`, `t10_sh_p27_jhavana_mp`, `t10_ar_p05_fable_mp`. Without Carry Forward the gun
  name comes back as "none".
- **A swapped-away ultra gun** vanished: the game picks it and takes it, but its function that makes the item gives
  nothing (our own call too). Cause unknown; we make the item from the box entry instead.
- **The Pack-a-Punch machine of Mister Peeks Mayhem** (rule `var_2a42ba6a1a4e260d`) uses that same function,
  `item_weapon::function_53da2af5697709f8`, to make an item of your gun, and packs the gun out of that item. With an ultra gun
  it got nothing and packed the weapon "none": a stand-in model with a red outline, and no gun at the pickup (the user and log,
  2026-12-25: `PICKUP none ... pap(item)=1 rarity=5`). Standard and Cursed swap the gun in the hands; the Fully Packed GobbleGum
  does too and worked in the same match. In all logs the function failed only on rarity 5, never on legendary ones of the same
  type, so we send the gun in as legendary (`item_weapon::function_40e1cbd0e1f47d1a( weapon, rarity, update the HUD )` = set
  rarity). Proven in-game 2026-12-25: as legendary both items of the Krig C were made, four times out of four, so the ultra
  rarity was the cause. See "The two ways the Pack-a-Punch machine works". Order in the machine: `"on_pap_machine_purchase"`, the item of your gun, the gun is taken,
  about 2 s later the item of the packed gun, `"zm_packed_weapon"`, the pickup, where the game packs the gun once more to the
  item's level (`item.var_951c89546ec50477`). Unclaimed, the item goes after about 11 s.
- **Who listens to the machine** (checked 2026-12-25): challenges, telemetry, voices, and quests of Rex Infernus only. None on
  the first three maps reads the rarity there.
- **Damage:** `level.var_f7d8c385fccc43b4[ basename ]` = a function per gun (self = zombie, gets the hit, gives back the
  damage), asked after rarity, Pack-a-Punch and critical. Flag 65536 on `idflags` = a hit without rarity. Rarity and the
  numbers measured: see "Gun damage by rarity" above.
- **Odds of the box** (public data, `level.s_magicbox_scaling`): any Wonder Weapon 3% in rounds 1 to 15, 4% to 25, 5% to 30,
  7% to 35, 10% from 36, shared equally by the Ray Gun, the Ray Gun Mark II and the map's own. Ours: 3, 4, 5% (1, 2, 3% until 2026-12-29).
- **Carry Forward** is read from Kronos's launcher settings at game start, before any script; `kronos_cfwd` only tells
  if it is on. One file holds all 69 BO6 guns (`global_stream_cfwd_mp.ff`), and Kronos raises the weapon pool from
  1300 to 2000 for it (a match used 815 without, 1424 with). A mod can't load a file of its own.
- **Seen in the game (build 9, 2026-12-21):** all three in the box, red, no attachments, both names, Pack-a-Punch kept,
  swap and pickup, time travel on Paradox Junction. Critical hits with all perks, Pack-a-Punch 0 and 3: Commando 1678 /
  14036, Galil's Wrath 2162 / 18513, Unbalanced 378 / 6292 per pellet.

## Finding the real name behind a hash
The hashes in the screen files (Lua) are plain FNV-1a, 64 bit, of the name in lower case:
start at `0xCBF29CE484222325`; for each character, xor, then multiply by `0x100000001B3`.
So a guessed name can be checked without the game: `compass` gives `0x56CD14A086232B2F`.
The hashes in the public GSC and json data are made another way and don't match these.

**A hash that starts with a zero loses that zero as text** (2026-12-14): `0abec982187838da` shows as
`#x0abec982187838da`, not `#x00abec...` (the first digit after `#x` is the kind of hash). Searching a
module for the full text then finds nothing. Get the key from the game instead:
`rawget( Lobby, CLUA.PushXHash( "0x0abec982187838da" ) )`. Names of files (maps, cards): `CLUA.PushXHashAsset`.
