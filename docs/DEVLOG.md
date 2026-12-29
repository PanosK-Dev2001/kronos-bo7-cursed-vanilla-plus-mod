| Leaving Aetherium during a match kept our look; only the other way round was live (found by the user) | We only stopped. Now each part notes the game's own values first and puts them back |
| Believed the game can't be asked for a widget's alpha, so nothing could be put back | Searched too few files. `GetAlpha` exists and our own first menu tool already used it |
# Dev log

## 2026-12-10: from idea to v0.1 (one session)

### The goal
In Cursed matches the game forces the 1911 and the knife. We wanted the
player's own pistol and melee, with their saved Gunsmith Zombie Build, chosen
before loading in.

### How it went

1. **Mapped the install.** Everything a mod needs is readable on disk:
   workshop mods (`mods/<id>/`, plain `.gsc` + `.lua`), Kronos's own scripts
   (`custom_scripts/`, mostly readable), and its storage files
   (`<store>/<file>.json`). The stock BO7 game scripts are **not** on disk.
   Found:
   - the full weapon list in `challenges.tsv` (camo challenges per weapon);
   - Kronos's storage API (`nengine_store_*`), which became our logging channel
     because the game writes no log files;
   - Kronos's loadout callback in `mp_bo6_loadout.gsc`.
2. **Read how another Cursed mod hooks the weapon build** (`addbaseattachments`
   wrapper), as a reference for our own.
3. **Changed the plan: no new menu.** Instead of building a pregame UI, read
   the pick from the normal Zombies loadout. This removed the hardest part of
   the original plan (Lua UI).
4. **Diagnostic mod, run 1 (standard match).** A pass-through mod that only
   logs. Proved:
   - the loadout callback fires in Zombies, with the exact pistol and its
     attachments (`loadoutPrimary`) and the melee in `loadoutTertiary`;
   - `favoriteweapons` is the same array Kronos fills;
   - the build lookup needs the `_mp` suffix.
   The Cursed run's report was overwritten by the standard run (one file for
   every mode) → reports became one file per mode.
5. **The single-1911 mystery.** The player got a single 1911 although their
   build is akimbo. Cause: another mod that was on during that test moved build
   attachments aside until Pack-a-Punch. Not our bug.
6. **Diagnostic run 2 (Cursed).** Proved:
   - the loadout pick is still there in Cursed;
   - our hook sees the 1911 / knife request first (the log shows the nested
     re-entry clearly).
7. **Mod v0.1 written.** Choice: full build at spawn. Tested in all three
   Cursed modes, BO6 weapons, PaP up to III,
   rarity upgrades and going down: all as expected. BO6 picks and weapons with
   no saved build work through the "loadout weapon" fallback.
8. **The 1911 PaP akimbo is a stock rule.** A 1911 with no akimbo becomes
   akimbo when Pack-a-Punched (special `rec_pi_alcor_pap` receiver); a
   non-akimbo Jäger stays single. Kept on purpose: classic feel, and akimbo can
   be toggled in BO7.
9. **Polished by removing choices.** Non-pistol start → 1911 with your Zombie
   Build. Every on/off switch except `csl_debug` was removed at the user's
   request: fewer knobs, one behaviour.
10. **Repo.** Moved to `D:\Repositories\kronos-bo7-cursed-starting-loadout-mod`,
    MIT license, public on GitHub as PanosK-Dev2001, author shown as
    "AmazzingKappa (PanosK-Dev2001)".

### What worked well
- **Diagnostic first.** Every engine assumption was logged in-game before
  building on it. The real mod then worked on the first in-game run.
- **Pass-through hooks.** The diagnostic changed nothing, so its results showed
  true game behaviour.
- **One log file per mode** and clean numbered test steps made each test fast
  to run and easy to read.
- **Reading other mods' source** (Vega, Kronos and others) as a map of
  which builtins compile and which engine names mean what.

### Pitfalls and their fixes

**GSC / Kronos**
| Pitfall | Fix |
|---|---|
| `self.( name )` (dynamic field) is not valid GSC | Write each field explicitly |
| `struct` as a parameter name might be reserved | Renamed (now `loadout_struct`) |
| Edited `.gsc` but Kronos ran the old `.gscc` | Delete `scripts/compiled/*.gscc` (`deploy.ps1` does it) |
| One report file for every mode → overwritten | File name includes the gametype |
| Store keeps old keys after a shorter run | Read only up to `count` |
| `addbaseattachments` is called for ~60 non-player weapons at map load | Filter on `isplayer( self )`; cap log lines |
| BO6 Zombie Builds load ~3.5 s after spawn, the hand-out is at ~1.2 s | Fall back to the loadout's already-built weapon |
| A newly created mod folder isn't enabled automatically | Enable it in the launcher (stored in `mods.json`) |

**Windows / tooling**
| Pitfall | Fix |
|---|---|
| `gh --jq` quoting breaks in PowerShell 5.1 | Parse JSON with `ConvertFrom-Json` instead |
| `robocopy` exit code 1 looks like an error | 0–7 = success |
| Local `.ps1` scripts are blocked by default | `powershell -ExecutionPolicy Bypass -File .\deploy.ps1` |
| Moving a folder the session is running in | Copy, verify (`git fsck`), switch, then delete the old one |
| Claude's tools may not delete drive-root folders (`D:\Dev`) | The user removes them |
| First SSH connection to GitHub asks to trust the server | Compare `ssh-keyscan` with `gh api meta` fingerprints, then save |
| SSH key had a passphrase → non-interactive push failed | User removed it (`ssh-keygen -p`) |

11. **Consistent naming.** The mod is called "Cursed Starting Loadout", but its
    folders, script file and internal names said `cursed_start_loadout`. Renamed
    everything to `cursed_starting_loadout` (and the diagnostic tool to
    `starting_loadout_diag`) while only the author had it installed.

## 2026-12-11: readable code and a second file (branch `cleanup/readable-names`)

### The goal
Same behaviour, but code that someone who knows Black Ops 7 and basic coding
can read without knowing the engine.

### How it went
1. **Agreed the naming rules:** full words, `snake_case`, the `csl_` /
   `sld_` prefix, named constants instead of bare strings and numbers, and a
   plain-English comment on every game name we can't rename. GSC has no
   `const` we've seen compile, so constants are `level.csl_...` fields set
   once in `init()`.
2. **Renamed everything** in the mod and the diagnostic tool (e.g. `g` →
   `mode`, `ls` → `loadout_struct`, `csl_abba` →
   `csl_on_add_base_attachments`). Tested in all three Cursed modes, BO6 and
   BO7 picks, rifle start → 1911, PaP: same log lines as v0.1.
3. **Found an offline compiler.** Kronos's client (`XINPUT9_1_0.dll`) runs
   `tools/acts.exe gscc` on every script; we can run it ourselves to catch
   syntax errors without launching the game.
4. **Split the debug log into its own file.** The client's strings showed
   each script is compiled as `custom_scripts/<file>.gsc` and linked;
   `#using custom_scripts\cursed_starting_loadout_debug_log;` worked on the
   first in-game try (Cursed Survival, PaP on pistol and melee logged).
5. **A crash that wasn't ours.** With Carry Forward switched on, the game
   crashed at the menu and showed "no player data". Our scripts had not even
   been compiled (that happens at match load). With Carry Forward off,
   everything worked.

### Pitfalls and their fixes
| Pitfall | Fix |
|---|---|
| `git commit -F -` with a PowerShell here-string piped in fails in PS 5.1 | Write the message to a file, `git commit -F <file>` |
| A crash right after an update looks like ours | Check `scripts/compiled/`: no `.gscc` means our code never ran |

### Next
Merge the branch after review; push when the user says so. Ideas: a one-command
offline compile check, in-game self-tests for the small helper functions, and
co-op testing.

## 2026-12-11: unlocking the Cursed pre-match loadout (branch `diag/loadout-menu-lua`)

### The goal
In Cursed, the Ready Up screen's Edit Loadout shows the weapon, melee and
equipment slots locked. Unlock only the pistol and melee slots, and let the
primary slot pick pistols only. The GSC mod already hands out whatever the
loadout holds, so this is UI-only (Lua).

### How it went
1. **Learned UI mods from what was installed:** Kronos's own HUD themes
   (`bo3_hud`, ...) and Vega Menu (read only, no license). Both are Lua with
   `"type": "ui"`; Vega wraps `MenuBuilder.buildMenu` to change menus.
2. **0.1, list the widgets:** the hook worked first try and named the screens
   (`ZMLoadoutConfirmation` → `ZMLoadoutOverview`), but slot texts like
   "WEAPON LOCKED" exist whether or not a slot is locked. Dead end.
3. **0.2, trace the game modules:** wrapped 3,652 functions in `LOADOUT`,
   `CONDITIONS`, ... and logged calls. Too noisy (first 6 calls per function,
   both modes in one launch), but its survey found `Restrictions` and
   `LockState`.
4. **0.3, fair comparison:** each different call logged once, one mode per
   launch (Cursed run, save the log, Standard run). On the Ready Up screen
   only 3 of ~370 functions answered differently; 2 more per-slot ones on
   Edit Loadout.
5. **0.4, flip test:** forced the Standard answer for all 5. Unlocked, and
   the match started with the picked weapons, but the gamepad stopped
   working.
6. **0.5, narrow down:** only `CONDITIONS[#x0fa74a555af5ae806]`, tracer off.
   Unlocked, gamepad fine, picks reached the match. That check is the lock.
7. **0.6 to 0.7, who asks the lock:** flip #2 alone also opened tactical and
   lethal. Probing showed the two "per-slot" checks are gamepad button
   handlers, and that the lock only ever gets the controller number. But
   different game files ask it for different cards.
8. **0.8 / 0.8b, keep the lock for chosen code lines:** 0.8 never found the
   asking line (`debug.getinfo`), 0.8b did (`debug.traceback`), but the two
   lines we picked (10310, 10335) changed nothing on screen.
9. **0.9, keep the lock for the equipment card's file** (2026-12-13):
   tactical and lethal greyed out and closed, pistol and melee open. This is
   the rule to ship; the recipe is in `NOTES.md`.

### Pitfalls and their fixes
| Pitfall | Fix |
|---|---|
| Widget lists can't show the lock (labels always exist) | Trace the functions behind the menu instead |
| Both modes in one launch blurred the comparison | One mode per launch; copy `poi_reg.log` between runs |
| Logging the first N calls depended on click order | Log each different call/result once per window |
| Summaries never printed | `Wait()` on a shared widget cancels earlier timers: use our own widget |
| Gamepad dead in the loadout menus (0.4) | Two of the forced checks were the button handlers, so every press was ignored (found in 0.6). Never flip a check without knowing what it is given |
| 0.11 found "no difference" between two cards that looked different | It compared only `GetAlpha()`. Compare `IsVisible()` and the text as well |
| The picker's list ignored two "answer pistol instead" tries (0.17, 0.18) | Stop guessing which question it listens to; do what a click does (0.20, 0.21) |
| Looking for the text "PISTOLS" on screen never matched | Game texts carry invisible marker characters; strip them with `gsub("%c", "")` |
| 0.8 silently did nothing | A `pcall` hid the failure. Log the error once instead of swallowing it |
| Commit message started with an invisible BOM | Write it with `UTF8Encoding($false)`, not `Set-Content -Encoding utf8` (PS 5.1) |
| Endless loop in the weapon picker: BUILDS and STORE threw the player back to the pistols | The game reuses the same tabs for other things. Act once, then leave them alone |

### Next
The menu part of the mod is written (2026-12-13,
`lua/cursed_starting_loadout_menu_post.lua`, about 380 lines with comments, its debug log in a file of its own) from the
proven parts only, in the same mod (`"type": "ui"`, v0.2). It passed a syntax
check and a run against a small fake game. Diagnostic 0.22 then
showed that PISTOLS can be the only tab: one `gain_focus` on it, 0.6 s after
the picker opens, lists the pistols. The mod does that now, so there is no
leftover tab to hide. Confirmed in-game the same day, and so are
matches with both parts in one mod: Cursed (rifle equipped, spawned with the
1911) and Mister Peeks Mayhem (1911 picked, also after Pack-a-Punch), both
with the picked melee and Zombie Builds.

The diagnostic stays in
`tools/` for later questions; never enable it together with the mod.

How the padlock was found: 0.13 compared the
whole screen with normal Cursed and found the real icon, a part that is switched
off; 0.14 switches it on, which works in Edit Loadout. 0.15 does the same on the
Confirm Loadout (Ready Up) screen.

## 2026-12-13: start without armor, buy level 1 first (branch `diag/armor-wallbuy`)

### The goal
v0.3 idea: spawn without a vest; the armor wall buy sells green, then blue, then
purple. Engine facts are in `NOTES.md`, "Armor and the armor wall buy".

### Pitfalls and their fixes
| Pitfall | Fix |
|---|---|
| Diagnostic 0.1 logged "undefined" for `x = self some_function()` inside a loop, though the same call worked elsewhere | Cause not found (the compiled code looks right). Keep such values in `level.` / `self.` fields, as Vega does |
| The 0.1 log stopped after 60 s, at 283 lines, before the purchases | Not proven: likely too much saving, it rewrote every line each second. 0.2 saves new lines only, and logs far fewer |
| "Deployed but switched off" was wrong | A mod the launcher has not listed in `mods.json` yet is loaded: new mods are on by default |
| Guessed a "Level I" title by name; the game showed the raw code name | Look the text up first (`localize/ens/` in the public data). It doesn't exist |
| Diagnostic 0.4 crashed twice with DEV ERROR 0x491B87DE, about 36 s in, and the green vest never reported | Cause not proven. Suspects: plain text as a hint title, or `ui_armor_current_level` 2 without a vest (due at about 36 s). 0.5 drops both and only tries the green vest, saving each step to the log before it runs |
| 0.4 tried several new things at once, so the crash had several suspects | One risky thing per test |
| Green outline around a vest model (0.5) worked but looked bad | A thin line is not chalk. 0.6 only uses the game's own chalk colours |
| 0.6: the side vests never changed colour, and one was much bigger | The big one floated in front of the wall and the other was inside it: a wall's `anglestoright()` points out of the wall. And each colour is an object of its own, not a state |
| 0.6: the Level I title was never replaced | The title source holds a hash in a match, not text. 0.7 rewrites the prompt widget |
| 0.7: the chalk of the older objects has another outline | Keep the real wall and change its colour, don't replace it |
| 0.7: the title part never found the prompt, and logged nothing about it | Log the failures too, not only the success |
| 0.8: the wall never got its orange look | Probably the local variable changed inside a `foreach`, which can come back undefined (as in 0.1; the compiled code looks right). 1.1 uses only `return` from inside the loop |
| Starting without a vest changed the blue drawing, and we took that for the normal one | Compare with an unmodded match first. Sending vest number 0 to the HUD probably picks another drawing than the normal 1 |
| 1.1: the wall stayed orange when gold was for sale | Our orange look was set once and never taken back. The look must follow what the wall sells now, gold included |
| With the gold-only relic and no vest, our title would have said Level I on a wall that sells gold | Step aside in the title part while that relic is on |
| 1.2: the gold look turned orange after buying gold | The rule only knew "gold is for sale", not "gold is owned". And with the relic the game repaints the wall itself, so 1.3 reads the wall's look instead of remembering what we sent |

### Moved into the mod (2026-12-14, branch `feature/start-without-armor`)
Diagnostic 1.3 passed in-game: normal Cursed, gold after level 3, and the
gold-only relic. The mod got the same code in files of its own, without the test
Essence. In normal Cursed it worked on its own (log: 2500, 5000, 10000). Different from
the diagnostic, and not checked in-game yet:

- Also takes the armor points and plates the game gives when a player respawns
  without a vest. Gold is never taken.
- Wraps the text function each wall has (the diagnostic asked the game for it).
- The title part only catches the prompt when it is built. The slower search
  through the screen is gone; the logs never needed it.

### Self-revive icon on the portrait (2026-12-14, branch `feature/self-revive-icon`)
| Pitfall | Fix |
|---|---|
| The first version changed nothing: the log said `icon: false` | The part with the fitting name, `StatusIconRevive`, isn't built in Zombies. The cross is the `BRHUDPlayerStatusIconRevive` widget. A name in the code is no proof that the mode uses it |
| The offline test failed though the code was right | The simulated icon compared a fractional size exactly. Allow a small difference |

### Renamed to Cursed Vanilla Plus (2026-12-14, branch `feature/rename-cursed-vanilla-plus`)
The mod outgrew "starting loadout": it also changes the armor and the HUD. The
user decided to keep everything in one mod that improves the normal Cursed modes.

| Old | New |
|---|---|
| Folder, file names, namespace `cursed_starting_loadout` | `cursed_vanilla_plus` |
| Prefix `csl_`, log lines `[csl]` | `cvp_`, `[cvp]` |
| Lua globals `CursedStartingLoadout...` | `CursedVanillaPlus...` |
| Debug log folder `cod25/kronos/cursed_starting_loadout/` | `cod25/kronos/cursed_vanilla_plus/` |

Older entries in this file keep the old names. To Kronos it is a new mod: turn it
on again in the launcher, and delete the old folder.

### Only the area name, no compass (2026-12-14, branch `feature/area-name-without-compass`)
The user wanted the compass gone but the area name kept. The name is inside the
compass, so hiding the compass as a whole would hide it too: we hide the parts
around it. Going through all parts, instead of a fixed list, can't miss one.
The first version left the name where it was (confirmed in-game). The second moves
it up and shows it for 5 seconds after entering an area, the user's idea.
The third brings back the compass's two HUD theme pictures (the user wanted the purple
lightning), instead of borrowing the player card's: the compass already has its own, and
every theme fills it. First it was half as big and under the name; the user preferred it
behind the name, then bigger (0.75), so long names don't cover all of it.

| Pitfall | Fix |
|---|---|
| A retest showed the old behaviour | The game keeps Lua files loaded. Close it completely after every deploy |
| The text looked a bit too high on the lightning | Measured in a screenshot: 3 units. The line isn't in the middle of its glow, so center on the two together |
| A bigger effect would have moved it away from the text again | Its middle is now a share of the picture's height, right at every size |

### HUD changes only with the Aetherium theme (2026-12-14, branch `feature/hud-only-with-aetherium`)
The user's idea: the look is made for one theme, so why change the others? The icon and
the area name now ask a small file of its own which theme is on.

| Pitfall | Fix |
|---|---|
| The icon could act on an old answer for up to a second, and then stay moved all match (found offline) | Check the switch and the theme right away for every new player card |

### Map Selection order (2026-12-14, branch `feature/menu-map-order`)
The user wanted the maps in their right order in every mode: the first menu fix, and the first
change outside Cursed. Menu fixes get one file each, all named `cursed_vanilla_plus_menu_<what>_post.lua`,
so the old `menu_post` became `menu_loadout_post`. Rogue Run followed after the first working test;
its cards were matched to their names with the log and Kronos's own labels.

| Pitfall | Fix |
|---|---|
| First test: nothing changed, "map list function was not found" | The game drops a zero at the start when it shows a hash as text. Ask it for the hash (`CLUA.PushXHash`), don't compare text |
| The offline test passed all the same | It used the same wrong spelling. A simulation only proves what we already know about the game |
| A renamed Lua file would have stayed in the game and run next to the new one | `deploy.ps1` now deletes Lua files the repo no longer has |

### Hidden operators (2026-12-14, branch `feature/menu-hide-operators`)
The user picked eight tiles from screenshots. Their places say nothing to the game, so one test only
logged all 60 operators; the number of skins on every tile matched the log, which gave the loot ids.
The code both menu fixes need moved to `menu_fix_runner`.

| Pitfall | Fix |
|---|---|
| After a menu reload the runner could keep using the old copy of a fix (found offline) | It looks the fix up on every call |
| "They still appeared" after the test that only logs | Expected, but say so more clearly before the test |

### Sorted operators (2026-12-15)
The user wanted the blonde woman in 8th place, and the operators after the first eleven in some order,
the game's own one if it has any. It has: a number stored with each operator, and that is the order we
saw all the time. So we sort by name and put BlackCell last. Offline test passed; the log of the first start shows the right order.

### The BO6 camo tile (2026-12-14, branch `feature/ui-improvements`)
The Camos screen seemed to have two BlackCell tiles; the second one was BO6. It took a wrong turn
to learn that nothing is wrong with BO6 itself: it inherits the look of a widget that was BlackCell.
All menu fixes were then put together on one branch.

| Pitfall | Fix |
|---|---|
| First try changed nothing: we took BO6 for a "premium" category | The log showed that only BlackCell is, and that Kronos adds the BO6 tile itself. Read what draws the tile, not only where its data comes from |
| The offline test passed all the same | It was built on the same wrong idea. The new one first shows the bug without the fix |
| The name was back, but yellow | The BlackCell look changes the colour too. Put back everything the look touches |

### "Level II" on a wall that sells level 1 (2026-12-14)
Found by the user in Mister Peeks Mayhem. The log had 2 lines "wall text wrapped", but 3 walls got
the orange look. The older diagnostic logs show the same in all three Cursed modes: 3 wrapped, 4 orange.
So on one wall the game's own text stayed, and that says "Level II" for level 1.

| Pitfall | Fix |
|---|---|
| The loop that looks for new walls every 5 s never reached the last one. First try: moved its `foreach` to a function of its own | Did not help. In Kowakujo one of the two walls was still wrong, and all logs show text lines from the first check only. The cause is still not known |
| Second try: search every 0.25 s, each check in a thread of its own | Did not help either (Kowakujo, log of 2026-12-15): the first check found 2 walls, no later check reported a third, yet after the purchases 3 walls got the orange look. In the user's screenshot the wrong wall also seems to have the outline for "no vest", so we probably did not know that wall at all. Why is still not known |
| We kept searching for walls that the game had already made | Third try: be there first. Each new wall takes its text function from one shared place; ours is put there when the match loads, and the game's callback for a new wall fills our list. The log names each wall and how we found it. **Works** (user and logs, 2026-12-15): 3 walls in Kowakujo and 5 in Survival, all with our text from the start. The missed wall was the first one the game makes, in both maps; why the search skipped it is still not known |
| The counts were in the logs since the diagnostic, and nobody compared them | Compare how many walls each step reached |

### Survival with Mister Peeks Mayhem had the wrong ammo prices (2026-12-14)
| Pitfall | Fix |
|---|---|
| We knew Mister Peeks Mayhem by its mode name, `zm_rb_rh_mod` | In Survival the name stays `zm_rb_r_mod_survival`. The log showed it: the game's own prices were those of Mayhem, and each upgrade wrote two Pack-a-Punch lines instead of one, as in Mayhem. We now read the rule behind that. The log of 2026-12-15 shows the right prices in Survival with Mister Peeks Mayhem |

### Two guns from the Pack-a-Punch machine (2026-12-14)
Found by the user: akimbo 1911, held as one pistol (select fire), gave a second gun. Akimbo in both hands was fine.

| Pitfall | Fix |
|---|---|
| It looked like our swapped 1911 | Read in the game's script: "one pistol out" is an alternate version of the weapon, and `items_weapon_removeweapon` ignores every weapon that is not "primary". So it is a bug of the game, for any such weapon, and only where the machine takes your gun. We call that function again with the normal version. Did not work, see the next line |
| The fix first asked `hasweapon( normal version )` and stopped: "the old gun was already gone" (log of 2026-12-15), while the user still had it | The game says no while the player holds the alternate version. We now look through the weapon list, and take the gun directly if the game's function doesn't. **Works** (user and logs, 2026-12-15, Mister Peeks Mayhem and Survival with it). The game's function did nothing both times, `takeweapon()` with the gun from the list took both versions at once |

## 2026-12-15: 150 Essence for critical melee kills (branch `feature/melee-critical-kill-essence`)

### The goal
In Cursed every melee kill gives 130 Essence, critical or not; in the standard modes a critical one gives 150.
The user's condition: zombies that give 10 per kill must keep giving 10.

### How it went
1. Read the game's Cursed kill callback in the public copy of its scripts: the melee line (130) overwrites the
   critical one (100). The amount then passes one shared function after Double Points, where one function fits.
2. Log only first: a new file logs each melee kill (critical, kind, 10-point kind) and the amount in and out of
   that shared function. One Cursed match showed all we needed: head hits are critical, our callback runs first,
   130 / 260 with Double Points, and the 10-point zombies are told apart.
3. Added the 20 (times Double Points) in that shared function. Log: 150 / 130, 160 / 320 with Melee Macchiato,
   10 / 20 on 10-point zombies. Standard mode unchanged (user).
4. Ashes of the Damned: the bear quest reward (double melee Essence) was lost. Fixed, see below. Log: 320 / 280
   with the reward and Melee Macchiato.

### Pitfalls and their fixes

| Pitfall | Fix |
|---|---|
| The check "is ours still in the shared place?" said no every second, although the game called ours all match. So it put ours back 5 times and gave up | Not a problem on most maps, but on Ashes of the Damned it was: the second time, it saved **our own** function as the earlier one, and the map's function (the quest reward) was gone. The user saw 150 / 160 with the reward |
| First fix: the reads in small functions without a wait. Still failed | `gscd -a` showed the local variable `function_in_slot` compiled without a name: the compiler takes `function_` for a hashed name. And in the first version a normal local in the waiting loop read as "not a function" |
| Second fix | The function from the slot goes into a `level.` field only, an empty read is never acted on, and ours is never stored as the earlier one. **Works** (log, Ashes of the Damned): the map's function took the place at 1 s, ours went back on top once, the reward doubled our 150 |
| The log nearly filled up (185 of its 200 lines): 2 lines per kill, plus a second call with 0 a moment after each melee kill | The 0 calls are not logged |
| PowerShell 5.1 split a commit message at its quotes and committed nothing | Write the message to a file and use `git commit -F` |

## 2026-12-15: GobbleGums drop their power-up, GobbleGum HUD fixes (branch `feature/power-up-gums-drop-in-front`)

### The goal
In Black Ops 7, GobbleGums like Kill Joy start their power-up at once; in Black Ops 6 it dropped in front of you. The user
also asked for two HUD fixes, in every Zombies mode: hide used GobbleGum slots instead of showing empty circles, and put the
START :: EQUIPPED frame over the first three GobbleGums (it covered about two and a half).

### How it went
1. Read the GobbleGum scripts in the public copy: each GobbleGum's activation is a field of its `level.bgb` entry, and the
   Black Ops 6 drop is still in the game (Reign Drops uses it). Changed Kill Joy only, with a log.
2. First match: no line from our function. Second match: it ran, and Insta-Kill dropped about a second after use.
   The first time, Kill Joy was probably not among the GobbleGums used; the logs could not tell.
3. A log-only Lua file caught the GobbleGum widgets as the game builds them and logged their data and places. One match
   showed how an empty slot looks in the data and that the frame was 88 too far left.
4. Built both HUD fixes from that log; the user then asked for the frame a little higher (it was also 5 too low).
5. Who's Keeping Score still started at once: its entry did not exist yet when we changed the GobbleGums at the start.
   Now we look every second, and all six were changed (log).
6. The user asked for a rule: before changing a mechanic, check the quests and Easter eggs it could touch (now in
   `CLAUDE.md`). Applied to the GobbleGums, it found the Z-Tron arcade game, which gives every GobbleGum its own function.
7. Standard mode (user): GobbleGums as in Black Ops 7, the HUD fixes work there too.

### Pitfalls and their fixes

| Pitfall | Fix |
|---|---|
| Our log line came after the call to the drop, so "no line" could mean "never called" or "stopped inside the call" | Log at the start of our function too, and log every GobbleGum the game starts (`on_gobblegum_activated`) |
| Some GobbleGum entries only exist a moment after the match starts | Look every second, the whole match |
| Looking every second would write over the Z-Tron arcade game's GobbleGums | Change a GobbleGum only while it still holds the game's own function |
| The frame is pinned left, the row in the middle: a wider pack moves only the row | Measure both on the screen and move the frame by the difference, in its own units |
| Turning a hash into text can stop a GSC script | Log a name only when `isstring()` says it is text |
| After all slots were empty and a GobbleGum came back, the D-pad up / down hint stayed on the screen | We had hidden it with the Open prompt, thinking it was a keyboard prompt. It is the open menu's hint, see-through while the menu is closed, and our "hide" wrote down 1 instead of its 0, so "show" made it visible. Now we never touch it, and "hide" keeps an alpha of 0 as 0 |
| Our "ready" lines never reached the log: our file runs before the log file loads | Lines wait until the log is there |
| The game opens the GobbleGum menu on D-pad left with no GobbleGum (its keyboard key checks) | Wrap `LUI.GobbleGumLayer.TrapsInput` and keep that one press from the game while every slot is empty |
| With every slot empty, select fire and inspect (D-pad left) stopped working (user, 2026-12-16) | Our wrapper answered `true`, "the HUD keeps this press", so the weapon never got it. In the game, the first press opens the menu and the second goes to the weapon; with no menu, every press was kept. Now it answers `false`: the menu stays shut and the press goes to the weapon |

## 2026-12-15 and 16: Weapons from the ground get your Zombie Build (branch `feature/picked-up-weapons-use-zombie-build`)

### The goal
A weapon knocked out of the Mystery Box, or left by another player, comes with random or foreign attachments, even when you
have a Zombie Build for it. Give the player their build instead.

### How it went
1. Read the weapon pickup in the public copy: it asks an empty shared function slot (`"favorite_builds"`) before it gives the
   weapon. Checked every script that looks at picked-up weapons (Kowakujo Easter egg charms, Cursed quest and carousel marks).
2. Log only first. The first log looked like the box already used the build: every weapon had a full attachment list.
   The user saw no camo and other attachments. With the camo in the log it was clear: box weapons have `camo_none`.
3. Gave the build back in the slot. Box weapons got the build and camo; a wall weapon without a build and a
   Pack-a-Punched weapon stayed as they were (log).
4. The user's decisions: every Zombies mode, and always the full build.
   The quest check for every mode found Astra Malorum's relic challenge; now only dropped weapons change. Standard mode: works (log).

### Pitfalls and their fixes

| Pitfall | Fix |
|---|---|
| A full attachment list in the log looked like the build, so we nearly closed the spec as "nothing to do" | Compare with the build, not with "has attachments". The camo told them apart; the user's eyes were right |
| Rebuilding a Pack-a-Punched weapon would lose its Pack-a-Punch parts (the 1911's explosive rounds live in the weapon) | Pack-a-Punched weapons and those from the machine stay as they are |
| Astra Malorum's relic challenge puts a pistol on the ground without a quest mark and remembers that exact weapon | Only dropped weapons (with the game's dropped-weapon info) change; the relic weapon is also left alone by name |
| Testing a weapon without a build seemed to need hours at the box | A wall weapon goes through the same check: buy it, drop it, pick it up |

## 2026-12-16: The map's Wonder Weapon in the Mystery Box before its quest (branch `feature/wonder-weapons-in-box-without-quest`)

### The goal
In Black Ops 7 the Mystery Box gives a map's own Wonder Weapon only after its quest. Let the box give it from the start,
without breaking the quests.

### How it went
1. Read `magicbox.gsc`: one switch hides the map's weapon, and a limit per weapon. Searched every script that sets the
   switch or raises a limit: the six quests, Directed mode, Totenreich survival, an Ashes of the Damned event.
2. Log only first (Paradox Junction, Cursed): the quest turns the switch on 1 s in; the Paradox Junction limit is 1 before the quest.
3. Turned the switch off every second with the game's own function. The Paradox Junction Wonder Weapon came out of the box before
   the quest, without help. The user's decision: every Zombies mode, as with weapons from the ground.
4. The user asked whether a quest needs the weapon to come from its quest. Read every main quest, upgrade and Easter egg
   of the six maps: they check the weapon by name, or wait for the quest itself. One catch: Ashes of the Damned's reward can't be
   taken while holding an Ashes of the Damned Wonder Weapon (the game's rule).
5. A test tool for luck: first it made every spin a Wonder Weapon roll, which gave Ray Guns and legendary weapons. Then it
   forced the map's own weapon with the box's own field. With the names of all six limits in the log: none blocks a
   map's own weapon. Rex Infernus (Cursed) and Ashes of the Damned (standard) came out too.
6. The user's decision: Survival keeps the map's Wonder Weapon out, Ray Guns only. There the switch is never on without
   the mod (no quest runs), so we turn it on instead. The test tool makes every spin a Wonder Weapon roll there.
   Standard Survival and Cursed Survival: Ray Guns only (log). Then, the user's decision: not with Mister Peeks Mayhem.
   In Survival Mayhem is only a rule, so the box asks `cvp_mister_peeks_mayhem_enabled::is_on()` every second.
7. The Ballistic Knife came out of the Cursed box but never the standard one. The public game data shows why: Cursed
   has its own box, with the standard weapon list plus the knife. The user's decision: both the same. We put the
   standard list into the field the box reads at every spin.
   Forcing the knife would skip the list, so a test tool counts knives in 3000 rolls with the box's own roll (0 with the mod,
   26 in the Cursed list). Then the user asked to merge both box test tools into one, `tools/test_box`, a switch each.
8. On the way, the user found select fire and inspect (D-pad left) dead with every GobbleGum slot empty: a bug of our
   GobbleGum HUD fix (see the table).

### Pitfalls and their fixes

| Pitfall | Fix |
|---|---|
| The first test tool made every spin a Wonder Weapon roll, but it gave mostly Ray Guns and legendary weapons | Inside that roll the box picks by weight, and a pick at its limit or already held rolls again from the normal weapons. The tool now forces the map's own weapon (`level.var_a28a6b70b096f4e5`, as the training course does) |
| The log could name only 4 of the 9 limits (the names are hashed), so two `0/0` looked like Rex Infernus and Astra Malorum blocked | Guessed the names (`zm_sat_item_weapon_ww_<map>`), compiled them and compared the hashes: all matched. Astra Malorum's limit is 2, Rex Infernus has none |
| Each mode keeps only its last log, so a day of maps left one match to read | Test one map per mode, or read the log after each match |
| `perl s/(...)\d+/$1$m{$1}/`: inside the replacement `$1` is already the new match's, so the line numbers came out empty | Save the name in a variable before the substitution |
| A Perl replacement wrote `$N7` meaning "line break, then 7.": Perl read it as a variable `$N7` and the step ran into the one before | Write `${N}7`, and read the result back |

## 2026-12-21: The Paradox Junction Wonder Weapon from the box finishes its quest (branch `fix/mantis-box-ww-quest`)

1. The user got the Paradox Junction Wonder Weapon from the box, but its upgrade quest never started. The public scripts
   show why: the upgrade first waits for the flag `mantis_ww_quest_completed`, which only the quest sets. Our notes of
   2026-12-16 had seen only its later weapon check, which a box copy passes.
2. All six maps checked for the same thing. Only Paradox Junction has an upgrade stuck this way, plus four side Easter eggs.
   Astra Malorum's main quest and Rex Infernus's anvil Easter egg also follow the quest, as without the mod. Two entries of
   the old list were Directed guidance only (Kowakujo, Ashes).
3. First idea: set only the flag, and switch building off once the workbench is charged. The Easter eggs check the quest
   itself, so instead the mod completes the quest's steps as skipped, the game's own way (save resume, Kowakujo).
   Building is then off: the user's choice, the box copy is the quest weapon.
4. It worked, but nobody could build a second weapon any more. The user's idea: the workbench builds until the upgrade needs it. That is the
   first idea again, now with the quest finished at the third special zombie, so the Easter eggs still open. No undo needed.

| Pitfall | Fix |
|---|---|
| A skipped last step puts a free weapon at the workbench when no player holds one | Act only while a player holds it |
| The first draft kept a changing local in the waiting loop and counters in a `foreach` (rule 5) | Checks in functions of their own, counts in `level.` fields |
| First test (Cursed, 2026-12-21): the weapon was picked up at 35 s, but the quest was not finished and no `BOX Paradox Junction` line came | Cause not proven: the compiled code and the game's scripts look right. The watch logged only after success. Rewritten to log every stage before it runs, and to read `level.mantis_ww_quest` directly. The second test worked: quest finished 1 s after the pickup, weapon upgraded. What stopped the first version stays unknown |
| Found while reading for the two stages: with every part already found, skipping the build step left building on, and the upgrade's last step would wait forever | Switch building off ourselves when the game did not |

## 2026-12-17: The user's own operator order, and a crew background (branch `chore/standard-modes-gums-and-hud`)

### The goal

The user read out a whole new order for the operator select screen, as places of the old screen (shuffle tile = 1), and
asked that THE WARDEN and T.E.D.D. (places 10 and 11) get the crew's purple background, without its animated effect or
outline. The order is written down in `docs/OPERATOR_ORDER.md`, so it is never lost.

### How it went

1. The old log of 2026-12-14 had every loot id, but only hashed names, and many tiles share a skin count (five with 21,
   five with 1, four COMPETITORs). So one test build logged the screen's order with readable names and loot ids, which
   turned the user's places into loot ids. Checked by script: 52 ids, each once, equal to the spoken order.
2. In the public game scripts the tile (`ButtonOperatorSelect`) has a crew image behind the picture, shown only for
   operators made for this game. The same test build showed that image on THE WARDEN and a plain colour of ours on
   T.E.D.D. The crew image is background and effect in one, so the user's "only the background" is the plain colour.
3. The first colour was too blue. Measured on the user's screenshot (Windows' own decoder through WPF, no Python
   here): crew purple about 116, 68, 120; ours 142, 83, 224. The screen shows a colour about 1.5 times as bright as set,
   so the new one is set darker and redder.
4. Seeing the plain colour beside the crew, the user chose the crew's own image (with its effect) for both. The plain
   colour stays as the `plain` setting.

### Pitfalls and their fixes

| Pitfall | Fix |
|---|---|
| The user saw the test build's order unchanged and thought it had failed | The first build only logged the order; say so in the test steps in plain words, as the expected result |
| PowerShell variables ignore case: `$r` and `$R` were one variable, so every average came out 0 | Use different names (`$sum_red`, `$pixel_red`) |

## 2026-12-17: Camo categories in the user's order, BO7 Cut and BO7 PAP (branch `chore/standard-modes-gums-and-hud`)

The user asked to split Kronos's BO7 Cut Content (44 camos) into BO7 Cut (10 cut camos) and BO7 PAP (the maps'
Pack-a-Punch and relic camos, the duplicate last) and to put the categories in their own order.

1. A log-only build listed the camos by name (`sat_camo_exotic_`, `sat_camo_pap_`, `sat_camo_relic_`) and found
   that `debug.getupvalue` does not exist here, so Kronos's note of its wrapped functions can't be reached.
2. Kronos re-wraps its three camo functions before every widget build, so we change the tile list in place just
   before the Camos tab is built, and answer the tile-number, arrow and category-camos functions from our note.
3. Coming back from a category mixed the old and new order: the game fills the list again but
   `TAB[0xe48c3b2eb6514028]` keeps the open tab. The same step now also runs before that function.

| Pitfall | Fix |
|---|---|
| Our step hung on the tab's build, which doesn't happen when the tab is already open | Also run it before the tab function, which the Gunsmith calls after every fill |
| Kronos logs its fill a dozen times per weapon | Normal: count the fills against our log lines to find a missed path |

## 2026-12-17 and 18: BO7 and BO6 tabs, and menu and HUD tidy-ups (branch `feature/bo7-carry-forward`)

### The goal
With Kronos's Carry Forward and BO6 Operators on, the weapon lists and the operator screen mix both games. The
user wanted a BO7 and a BO6 tab on each, switched with the right stick, as in a video of Vega Menu. Only BO7 and
BO6, every Zombies mode, always opening on BO7. Planned as the OpenSpec change `bo7-bo6-menu-tabs`. On the way the
user asked for a start in the Black Ops 7 menu, a cleaner top bar and main menu, a BO6 camo order, and the ammo
count in the weapon circle.

### How it went
1. The UI inspector and five runs showed the game's own tab rows exist but break in Zombies (a "Legacy Weapons"
   screen, a failed operator screen): route B, our own tabs (`design.md` has every run).
2. `lootIndex` tells BO7 operators from BO6 ones; the operator screen is rebuilt from its own `_operators` list.
3. The weapon list is cut in place just before the game shows it; a tab switch asks the game to fill it again.
4. The header went from text tabs to the user's own pictures, with the game's right-stick icon, clickable, hidden
   with mouse and keyboard, and was scaled down after screenshots.
5. Menus: the level widget and the main menu mode box were found with the inspector's widget chain and hidden by
   type; on a BO6 weapon the camo tiles got their own order without Unlocked.
6. The ammo circle: the gun picture hidden, the numbers centred by digit count (no text measuring in the game Lua),
   tuned on three rounds of screenshots until the user called it perfectly centred.

| Pitfall | Fix |
|---|---|
| The right stick did nothing at first: we listened for D-pad-like left/right | The stick comes as its own event with `rightStickYaw`; one switch per push, back to the middle before the next |
| Text tabs were not clickable | Our own buttons with the click event; then the user's PNG pictures |
| The stick switched tabs while a weapon's builds were open | No switching while the builds list has the focus |
| Back from a BO6 operator's skins landed on the BO7 tab | Remember the tab and operator on the skin screen's build |
| A BO6 operator pick loads T.E.D.D. | Kronos's own bug, also with our mod off (`docs/NOTES.md`); task 2.4 blocked |
| `deploy.ps1` failed while the game ran | The game holds the PNGs open: copy only pictures that changed |
| The level widget showed for a few seconds after start | The first top bar is built before our hook: also search the screen for 3 minutes |
| The ammo numbers sat left of the circle | They are one widget deeper than the dump suggested (`ZMAmmoCounterPanel` > `AmmoCounterPanel`), so 0 digits were read |
| The circle's middle is not the weapon picture's | Measured on screenshots: 222, 107 in the corner |
| The game's place flashed for 0.1 s after switching from the knife | Subscribe to the weapon name and check at once |
| The stick still switched tabs in a weapon's builds (branch `fix/weapon-tabs-stick`) | We guessed the view from the focus; the game has a value for the open view, read that |
| BO6 weapons from the box and the ground had their attachments but no camo | Not our pickup code: the build itself said `camo_none`. Kronos leaves the camo out of saved BO6 builds; we add it to its settings |
| The RS prompt beside STATS / MASTERY flashed at every tab switch | The game fades it in again when another weapon is selected; empty its text instead of only hiding it |
| After editing a BO6 weapon the list came back on BO7 | The game builds a new picker on the way back. The scoped data (`LUI.FlowManager.GetScopedData`) did not keep our tab either (no such line in the log, 2026-12-18), so a new picker also looks at the open view (a weapon's builds: the tab you left) and at the equipped weapon |

## 2026-12-18: CVP OPTIONS, and the start without armor in standard matches (branch `feature/start-without-armor-switch`)

1. A box above SELECT MATCH, only to prove that an option reaches the match. It worked with the mouse only, so it became a
   button that opens a page of our own in the game's settings screen.
2. The armor part was already free of any mode check; only `init()` kept it to the Cursed modes.
3. The HUD option: our HUD always in the Cursed modes, in standard and Survival only by choice, nowhere else. At the user's request
   the same option brings back the game's own score feed, which Kronos had replaced with the Cursed one.
4. The user's look at it in a match: the empty GobbleGum slots follow the option too; the START :: EQUIPPED frame and the bright
   numeral boxes stay on everywhere; and the Pack-a-Punch tier moved opposite the ammo mod icon (two tries, on screenshots).
5. Does the Rex Infernus boss attack break without a vest? It divides by vest level 0: the test tool showed the game gives 0 and goes on.

| Pitfall | Fix |
|---|---|
| Kronos turns the game's score feed off in a later load step than our `init()` | Wait until its flag is set, then clear it |
| The match did not see a new dvar made by the menu | The game refuses it; the match reads the entry we keep in Kronos's BO6 build settings |
| The page opened when the button was only passed over | That event means "got the focus"; "pressed" is another one |
| Closing the page brought up the settings drawer | Open the screen "by shortcut" |
| Right after the lobby appeared the options read as empty | Kronos has not read its file yet: changes wait until it has |
| A vest from a quest would have been taken at the next respawn, in the Cursed modes too (read in the code) | Only the starting vest is taken; any later one is the player's |
| BO6 builds had no reticle either (the user) | Kronos leaves it out in the menus and sets "none" in the match: our menu file writes it down, our script puts it on the build |
| First version of that script wrote no log line at all | It had a `foreach` in the loop that waits, against our own rule, and the game gives no error, so the exact cause is not proven. Rewritten with counters in `level.` fields and a log line for each step |
| The weapon you start with never uses the build | The game makes its reticle "none" in its own check; we build that weapon once more in the loadout callback |
| With both in place no map could be booted | The log shows the reticles on the weapons, then the match drops. Third version does only what Kronos does with the camo: it writes the reticle into the build (the user's idea) |

## 2026-12-19: Rogue Run upgrades, and the HUD option there (branch `feature/rogue-run-unlocks`)

1. The game decides everything from one list on the player, so we fill that list instead of touching the pistol, portals or rewards.
2. Kronos's `challenges.tsv` was the first idea (the user): the launcher checks it by its hash, so a script it is.
3. The HUD option counts in Rogue Run too, the armor option does not: two separate questions in `init()` now.

## 2026-12-20: Rogue Run without perk machines (branch `fix/rogue-run-no-shops`)

1. The user: Rogue Run should sell nothing but the 30,000 Essence trash can; everything comes from the rewards. On Ashes of the Damned Juggernog could be bought, Deadshot not.
2. The public game files: wall buys, armor walls, the box, the ammo crate and the Arsenal are turned off by the game for good. Perk machines are turned off once, at the start.
3. Each machine's own power loop switches it on again when its area's power comes on, without asking whether Rogue Run turned it off. That fits Juggernog on and Deadshot off.
4. Our script switches such a machine off again the game's own way and stops its loop. It also logs every shop once, to check the rest in-game.
5. First test on Ashes: everything works (user and log). Only the power quest could still be done. The user: start with the power on, perks still off.
6. The game can finish a quest step as "skipped"; the skipped end of "clear the infestation" switches all three generators on at once. We do that at the start, once the perk checks run.

| Pitfall | Fix |
|---|---|
| `sed -i` in Git Bash took the Windows line endings off a file and did not add the lines | File restored from git, the lines added with the editor |
| The log named every perk machine "undefined" and called them all not scriptable | The name is on the machine (`script_notify`), not the spot. `isdefined( a ) && a isscriptableinstance()` gave 0: two ifs now |

## 2026-12-20: the Smoke Grenade, and your own equipment with Mister Peeks Mayhem (branch `feature/smoke-grenade-in-zombies`)

1. A test tool first: the Zombies equipment list has a finished Smoke Grenade, only no way to get it. Zombies already lose you in its smoke.
2. Loot: every random drop passes one callback. Quest items and a player's own drops carry a count, so they are left alone.
3. The workbench tile has a number the game does not know; our script answers it with the game's own Stun Grenade purchase.
4. The medal: the game counts the five kills, but leaves "Smoked Out" out of the list in standard and Cursed.
5. The user's next idea: your own lethal and tactical with Mister Peeks Mayhem. Given right after the game's hand-out, not instead of it, so saved matches stay as they are.

| Pitfall | Fix |
|---|---|
| The medal tables looked the same as Popcorn's, yet no medal | The game also keeps text, splash and priority; one game function fills all of them |
| The loadout picker went on showing the game's description | It asks a third function with the item's whole data; our two hooks covered other screens |
| Medals are gone with the HUD option | That option turns the game's kill text off, medals included. A try to keep them was taken out again (the user's decision) |
| Resuming a match wrote over the log of its first part | Resumed matches write to `debug_<mode>_resumed.json` |

## 2026-12-20: the Zombies lobby as one list (branch `feature/improved-lobby-menu`)

1. The user's idea: no tabs at the top, but their pages as buttons with CVP OPTIONS and SELECT MATCH, and the challenges down where SELECT MATCH was.
2. The buttons don't open pages themselves: they tell the game's own tabs to go there, so Back, sounds and the rest stay the game's.
3. CVP OPTIONS had its own button code. One file builds the whole list now, and other files only hand it a text and a press.
4. First test: the user likes it. Then SELECT MATCH first, more space between the buttons, and no challenges in the lobby of a match about to begin.
5. Second test: looks right. The bumpers go on the other pages too, and the lobby of a match about to begin gets the same buttons, with WEAPONS grey: the game has its tab switched off there.
6. Third test (controller): Back from CVP OPTIONS selected SELECT MATCH, Up from the top button went to the player name, and CAREER opened with nothing selected. Back on CAREER showed only PROGRESSION and STATS for about a second, then the lobby came back (user): the game's own closing of that page, left as it is.

| Pitfall | Fix |
|---|---|
| The bumpers still changed the page in the lobby, with no tabs to see | The game's own switch on the row of tabs, first only while the lobby showed, now on every page |
| Back from WEAPONS selected SELECT MATCH | The game builds the page again and always selects that one. The tabs remember the page before, so we select its button |
| A hidden challenges panel still listens to its buttons | It is closed, not only made invisible |
| Up from the top button went to the player name | An empty route makes the game ask the parent page for its route. Up from the top (and down from the bottom in the match lobby) now points at the button itself |
| Back from CVP OPTIONS selected SELECT MATCH | Its button says which screen it opens; the lobby notices that screen close and selects the button, also when the page is built again |
| CAREER opened with nothing selected | After its 460 ms animation we send its row the game's own "got the focus" event |
| The select sound repeated for about 3 seconds when the match lobby opened with a controller (2026-12-21) | We selected your name again every 100 ms until `getAllFocusedChildren` saw it, which it never did (the log ended in "could not be selected" every time): 20 selections, 20 sounds. A fix selected it once, but the log then showed the lobby is built twice: first the party version (INVITE PLAYER), then the real match lobby, which drops the focus again. The user chose to remove the feature: the game selects nothing, the first stick press does |

## 2026-12-20: your player card in the lobby's player panel (branch `fix/small-fixes`)

1. The user's ask: the panel says "*No details on this player"; it should show their player card showcase.
2. The menu scripts: the panel hides the showcase for a player with a Steam id but Activision id "0", which is every Kronos player. Kept it solid: still nothing.
3. A look inside the panel in-game: the showcase holds all three calling cards. It is switched off, not see-through, and so is the level card.
4. A swap of the panel's "no details" clip: never played. Then a check that switches both parts on four times a second: everything shows, but it blinks.
5. Their own `SetVisible` locked, and the "*No details" text locked off: the text is gone, the blink stays. The log says the parts are never told to switch off: an animation from a file does it.
6. Put right in the same moment after each such animation: no blink. Then a smaller box with the level card centred, and the showcase moved up below it. The user: "amazing".

| Pitfall | Fix |
|---|---|
| The panel looked "gone" at once, and the checks stopped | The game builds a part first and places it after: no parent yet. Stop only once it was placed and then lost its parent |
| A check every 250 ms left a blink | Put the parts right right after each `AnimateSequenceBinary`, before the screen is drawn |
| Hooking the clip that hides the showcase did nothing | That clip was never played; the parts are hidden by animations from files |

## 2026-12-21: the full player card in both lobbies (branch `fix/player-panel-match-lobby`)

1. The user's screenshot: in the lobby with the countdown, the emblem and calling card lie on top of the level card.
2. The menu scripts: both lobbies use the same panel. The game hides the emblem, calling card and online lines with its "no details" check, which passes for a member of a real lobby. Our smaller box was tuned in the main lobby, where they are hidden.
3. First version: the panel asked that check and took the small or the full height. It worked.
4. The user's wish: the main lobby should look the same. So those parts stay on there too, and the two heights are gone again.

| Pitfall | Fix |
|---|---|
| Places tuned in one lobby were used in every lobby | Check a shared panel in each screen that builds it |

## 2026-12-21: Der Wunderfizz at round 25 (branch `feature/wunderfizz-round-25`)

1. The user's idea: as in BO6, round 25 and nothing else. BO7 brings it at round 20 or after a few bought perks.
2. The scripts: one waiting loop with two limits, both in the rules of the mode. We change the two numbers and leave the waiting, sound and machine to the game.
3. Survival was part of the first idea. The scripts showed that Der Wunderfizz is the only perk machine there and stands from the start, so the user left it out.
4. Clearing the game's "enough perks" mark was the other way. The boss rush on Rex Infernus uses that mark to bring the machine, so we leave it alone.

## 2026-12-21: ultra guns in the Mystery Box (branch `feature/ultra-box-weapons`)

1. The user's idea: the first three maps have no box-only ultra gun, unlike Totenreich, Kowakujo and Rex Infernus. Each gets a BO6 gun: XM4 (Commando, Predator), Maelstrom (Unbalanced, Patch Pending), Krig C (Galil's Wrath, Lamentation II).
2. The BO6 guns only exist with Kronos's Carry Forward on. Loading just three guns without it needs a BO7 fastfile writer (none exists; the bundled linker writes Black Ops 3, Black Ops 4 and Cold War only) and a way for mods to load a file (Kronos has none). So: Carry Forward only, and with it off the box is as in BO7.
3. No ultra item exists for these guns, only legendary. We force the legendary item into the box's map-only field and change the item's notes to rarity 5. The box first showed the player's Zombie Build and an orange prompt: both come from the item announcement, which we now change too.
4. Swapped away, the gun vanished: the game's own function that makes an item from it gives nothing back, cause unknown. We make the item ourselves when the game didn't. Its Pack-a-Punch camo is kept.
5. The name in the hand stayed "XM4": the corner name is a plain text written from a data source, so the Lua part rewrites it.
6. Damage: the public data says ultra x1, so we first added x6. Measured, the installed game gives ultra x5 already, and the Commando did about 7 times a legendary XM4. Then x2.5, about 3 times, the user's rule; on 2026-12-22 x2, about 2.5 times: stronger than legendary, not better than the Wonder Weapon. The Maelstrom's per-pellet numbers look low only because a Maelstrom pellet is weak.
7. The box refused our gun while a normal XM4 was held. On a hit we answer with the box's own list, which skips that check.

## 2026-12-25: the Pack-a-Punch machine lost the ultra gun (branch `fix/ultra-gun-pack-a-punch-mayhem`)

1. The user, in Mister Peeks Mayhem on Paradox Junction: the machine showed a stand-in model for the ultra Krig C, and after the pickup the gun was gone. A normal BO6 gun was fine.
2. The log: the machine gave back the weapon "none". Only in Mister Peeks Mayhem does the machine make an item of the gun, with the same function that made swapped ultra guns vanish on 2026-12-21. Our Pack-a-Punch tests had not covered this machine.
3. All logs together: that function failed only on rarity 5. So the gun goes in as legendary and is ultra again at the pickup. If the machine still ends up empty, we put the packed gun into its item. Compiles.
4. Confirmed by the user and the log the same day: the Krig C packed four times (levels 1 to 4), Lamentation II, ultra after every pickup. The machine made its items each time, so the ultra rarity was the cause and the fallback was never needed.
5. Packing the 1911 next to it switched the user to the melee weapon for a moment; no gun was lost. That is the game's own choice of weapon. Both ways the machine works are now in `docs/NOTES.md`.
6. The user asked to fix that switch. The game looks for the last gun held, which is in the machine. We now name the other gun there (`cursed_vanilla_plus_pack_a_punch_mayhem_fixes.gsc`). In-game the knife still came.
7. The log: the game also counts the bare hands of the knuckle crack as the last gun held and wrote them over ours. We corrected that only one frame after the hands were gone, when the game had already chosen. Now we keep our gun named during the whole knuckle crack. Confirmed in-game.
8. The user then saw box I coloured red while box II was selected. The game colours the boxes by counting the guns without a gap, but selects by real place; before, the knife hid this. We write the colours by real place until the gun is back. In-game nothing changed.
9. The log: "guns before: undefined". The list of guns came back from a function of ours without a size, so our loop ended at once and never wrote a colour. It broke our own rule: no local variable changed inside a loop. The list and the count are fields of the player now, the log names every box with its gun and rarity, and a public name list confirms that the HUD reads the three numbers we write. In-game the colours were right.
10. But box I was still the lit one with the Krig C (box II) in the hands (the user's picture). We had taken the lightning for the mark of the selected box; it always points at the middle. The selected box is a value of the screen that the engine sets, also by counting the guns without a gap. Our script now sends the real box in a dvar and a new Lua file writes it into that value while a gun is missing. In-game nothing changed.
11. The log: our script sent 0 ("the game chooses") the whole time, also with the Krig C in the hands, so the correction never ran; why it found no box is not known. The user: a really small issue, take it out. The three box commits (e9d20cb, 2be4556, 7b6c25f) are undone; the ultra gun and weapon switch fixes stay. Lesson: check with a log line that a value reaches the screen before building on it.

## 2026-12-22: no more Cursed Reimagined support

The user's decision: Cursed Reimagined was only a reference to answer questions while building this mod, never meant to run together with it. So the mod no longer waits for that mod's hook, no longer steps its armor part aside for it, and no longer puts back the attachments its "Zombie Builds = PaP" option holds back. Without that mod nothing changes, except that our weapon hook and our start without armor no longer wait 10 frames for it. The docs no longer mention it.

## 2026-12-22: files sorted by feature (branch `refactor/feature-folders`)

1. The user wanted the 52 script and Lua files in order before the testing round: everything of one feature together, easier to follow for version 2.
2. Kronos reads flat folders. So the feature folders are only in the repo (`src/`), and `build.ps1` collects them into the flat mod. Proof that the move changed nothing: the hash of all 55 files, before and after.
3. The user's changes to the first plan: Intel under the menus; no "machines" folder with the melee Essence in it, since that is a gameplay change (now `economy/`); the start script outside the folders.
4. The main script did three jobs. Now it only starts things; settings, mode rules, starting weapons and HUD switches have files of their own. Two other scripts read a waiting time that the main script used to set: it is in the settings file now, which runs in every mode.
5. The code guide (1413 lines) is split the same way: a README in each folder, and only the shared chapters left in `docs/CODE_GUIDE.md`.
6. Left for version 2: the small helper functions that about ten Lua files each have a copy of.

## 2026-12-25: the scorestreak box at the lightning (branch `fix/scorestreak-box`)

1. The user's screenshot: the scorestreak box floats far left of the weapon circle and above the end of its lightning. They want it level with that end and the gap halved.
2. Our setting said the box was right beside the I / II boxes, the screenshot said 100 units further left. So the setting did nothing.
3. The public screen files: the part we moved is `ItemHeldInfo`, the carried bomb or flag of Multiplayer. The scorestreak box is `StreakList`, a widget beside the corner.
4. We shift that widget inside its holder, by what we measured in the screenshot. Right at the first try, confirmed by the user the same day.

| Pitfall | Fix |
|---|---|
| A part was taken for the scorestreak by its place, and never seen moving | Look its name up in the public screen files, and check in the game that the part itself moves |

## 2026-12-26: clear names, `scripts/` and `ui/`, the armor script in nine files (branch `refactor/feature-folders`)

1. The user, before testing the feature folders: scripts and UI apart inside a feature, and names that say what a file does.
2. First proposal: names like sentences (`critical_melee_kill_give_more_essence`). Too literal. The rules we ended up with are in `src/README.md`, "Names".
3. The armor script (655 lines) did five jobs, each has its own file now. Every function moved over word for word; a script compared all lines before and after.
4. Two scripts that load each other are avoided: `armor_wallbuys` gets the title function from a level field, not from `armor_wallbuy_title`.
5. "Is a saved match loading?" was in three scripts, now once in `game_mode_rules`.
6. Kronos loads the UI files by name, so new names change the order. Only `menu_hide_parts` cares: it must come after `menu_fixes_loader`, and does.
7. The user saw it in the name `smoke_grenade_drops_and_workbench`: a file with two jobs in its name is two files. So the Smoke Grenade script is three files now, and the box Wonder Weapons script too (box, standard weapon list, Paradox Junction quest). Checked line by line the same way.

Older entries above use the old names:

| Old | New |
|---|---|
| `modes` | `game_mode_rules` |
| `mister_peeks_mayhem` | `mister_peeks_mayhem_enabled` |
| `debug_log` | `debug_log_game` |
| `menu_debug_log` | `debug_log_menu` |
| `menu_fix_runner` | `menu_fixes_loader` |
| `armor` | `armor_main` and eight more `armor_...` scripts |
| `armor_title` | `armor_level_1_title` |
| `ammo_prices` | `ammo_crate_prices` |
| `melee_essence` | `melee_critical_kill_essence` |
| `power_up_gums` | `gobblegum_power_up_drops` |
| `gobblegum_hud` | `gobblegum_hud_fixes` |
| `pack_a_punch_fix` | `pack_a_punch_mayhem_fixes` |
| `wunderfizz_round` | `wunderfizz_spawn_round` |
| `box_wonder_weapons` | `mystery_box_wonder_weapons`, `mystery_box_standard_weapons`, `paradox_junction_wonder_weapon_quest` |
| `ultra_box_weapons` | `mystery_box_ultra_guns` |
| `rogue_run_no_shops` | `rogue_run_disable_perk_machines` |
| `rogue_run_power` | `rogue_run_power_on` |
| `rogue_run_unlocks` | `rogue_run_all_upgrades` |
| `smoke_grenade` | `smoke_grenade_drops`, `smoke_grenade_workbench`, `smoke_grenade_medal` |
| `smoke_workbench` | `smoke_grenade_workbench_tile` |
| `menu_smoke_grenade` | `smoke_grenade_loadout` |
| `menu_smoke_medal` | `smoke_grenade_medal_tile` |
| `starting_weapons` | `starting_pistol_and_melee` |
| `starting_equipment` | `starting_lethal_and_tactical` |
| `menu_loadout` | `loadout_unlock_slots` |
| `weapon_pickup_builds` | `weapon_pickup_zombie_builds` |
| `bo6_build_camos` | `bo6_zombie_build_camos_and_reticles` |
| `bo6_build_reticles` | `bo6_zombie_build_reticles` |
| `hud` | `hud_switches` |
| `hud_theme` | `hud_changes_allowed` |
| `ammo_in_circle` | `ammo_in_weapon_circle` |
| `area_name` | `area_name_without_compass` |
| `mission_tracker` | `mission_tracker_hide_when_off` |
| `score_feed` | `score_feed_original` |
| `self_revive_icon` | `self_revive_icon_on_portrait` |
| `weapon_slot_numerals` | `weapon_numeral_brightness` |
| `menu_debug_options` | `debug_options_page` |
| `menu_hidden_parts` | `menu_hide_parts` |
| `menu_intel` | `intel_unlocked_in_menus` |
| `no_intel` | `intel_remove_from_maps` |
| `menu_lobby_menu` | `lobby_button_list` |
| `menu_cvp_options` | `lobby_cvp_options` |
| `menu_challenges_panel` | `lobby_challenges_panel` |
| `menu_player_showcase` | `lobby_player_card` |
| `menu_map_order` | `map_selection_order` |
| `menu_operators` | `operator_order` |
| `menu_operator_tabs` | `operator_tabs` |
| `menu_operator_backgrounds` | `operator_backgrounds` |
| `menu_weapon_tabs` | `weapon_tabs` |
| `menu_camo_order` | `camo_category_order` |
| `menu_camo_categories` | `camo_bo6_tile` |
| `menu_tactical_order` | `tactical_order` |

## 2026-12-26: shared names of the game in one file (branch `refactor/feature-folders`)

1. The user asked if the hashes at the top of our files are places in memory (no: fixed numbers made from the parts' real names), and if they could stand in one place.
2. Counted: the menu and HUD files use 269 hashes, 238 in one file only, 31 in two or more, some under different labels (`LOBBY_PAGE` and `PLAY_TAB_WIDGET`). Only the 31 moved: the others explain the code beside them.
3. A file with a global table, read in the game, was not used: the order in which Kronos loads UI files is not known for sure, and the shared file would have to be first. `build.ps1` fills the hashes in instead.
4. Checked: the built files compared with the tested build differ only in our own labels and spaces before comments. The 763 offline checks pass. A misspelled label and a written-out hash both stop the build.
5. The game scripts use 76 hashes, 7 of them in two or more files. They stay: GSC has no field access by a variable, so `level.var_...` must stand in the code.

## 2026-12-26: CVP OPTIONS below the challenges (branch `feature/cvp-options-below-challenges`)

1. The user: CVP OPTIONS is our own page, so it should stand a little apart from the game's pages in the list.
2. Bottom right and a bigger gap in the list were considered. The user's own idea won: everything stays in one column, and the challenges panel separates the two.
3. The panel moved up (its top from 564 to 486) and the button got a place of its own at 930. It stays there on every page of the panel, although the camos page can be higher than the daily one.
4. The menu scripts: the controller never selects anything in the challenges panel, so Down from CAREER goes straight to CVP OPTIONS. Down on it stays, as in the match lobby.
5. First test: the user likes the place, but the button was easy to miss when the menu opens. Tried bigger: 66 high with text of 44 (the other buttons 46 and 33, SELECT MATCH 89).
6. Second test: easier to see, but the user prefers the smaller one after all. Back to the size of WEAPONS, OPERATORS and CAREER.

## 2026-12-26: zombies drop no equipment (branch `feature/cleaner-zombie-drops`)

1. The user: the floor gets too crowded. Zombies should drop only salvage, plates and ammo; equipment comes from the workbench and the loot of the map. OpenSpec change `cleaner-zombie-drops`.
2. The drop lists in the game's data showed what falls and how often, and one surprise: self-revive kits stand in the same list as grenades. So we go by the type of an item, not by its list. The user keeps them.
3. "The dropper is a zombie" was no good sign for random loot: a relic challenge and quest items also drop from zombies. The game calls one function only before a zombie's loot, so the mark goes there.
4. First a counter in the test tools, without changing a drop. One match to round 20: the mark works. It also showed that Vulture Aid leaves more on the floor than all equipment of the zombies.
5. The user wanted more zombies to drop salvage, not more salvage per pile: half of the stopped drops become a pile.
6. The GobbleGum Dead Drop rolls a zombie's list a second time. The user: it should bring salvage, no equipment. So we stop the equipment there too.
7. In the same change: the Wunderfizz option also counts in Starting Room.
8. 2026-12-27: the zombie drops option counted in Starting Room too, until the user saw that no map has a workbench at spawn. Zombies keep the game's own drops there.
9. 2026-12-27: quests need equipment that zombies no longer drop. The user's decision: that is fine, no extra equipment on the maps. Quests get a little harder, but the player gets tools back: more salvage, the workbench, which sells every item the quests need, and the loot crystals. The mod is not made for speedrunners; what counts is that every quest can be finished.

| Problem | Cause and fix |
|---|---|
| Every marked drop said the zombie was `undefined` instead of normal or special | The game waits for its turn before it rolls the loot, and has cleared `aicategory` by then. We note it when the zombie dies |
| The next match: every line said "not noted" | The game clears everything scripts wrote on a dead zombie, our note too. The notes are now in a list of our own, found by the place where the zombie died. Without that, zombies of boss fights and quests would have lost their own drop lists |
| No kill counted as made with a suppressor, although the FG42 had one | The tool looked for "suppressor" in the attachment names; that muzzle is `sat_muzzle_hybrid_ar_wren`. Then it asked the game, `weapon issilenced()`, which said no for the same kind of muzzle. Claude took that as "no suppressor"; the user knew better: it is the Redwell Shade-X Suppressor, and its text gives extra salvage. The tool now writes both |
| The GobbleGum Dead Drop was missed when the quests and GobbleGums were checked | The copy of the game's scripts on this PC lacks the folder of the unnamed scripts (`hashed/`). The important searches were repeated online over that folder: nothing else rolls a zombie's normal loot |

## 2026-12-26: only the games in Call of Duty HQ (branch `feature/hq-home-only-games`)

1. The user: clean up the home page of Call of Duty HQ. No FEATURED, no LAST PLAYED, only GAMES, and no empty places where the others were.
2. Hiding the two parts would leave the gaps, and the controller would still start on the hidden FEATURED tile. The menu scripts show that the page has its own layout without each of them, so we make it use that.
3. Pitfall found while reading: the list of games starts at another place when FEATURED has no width. Set too early, there would be one tile more than now. So it is set after the list is filled.
4. Without the two, GAMES stood at the left. It is put in the middle, and 100 lower, since the row below is gone.
5. Tested in the game (2026-12-27): it works, and the log shows both parts gone. Left and right with a controller work.
6. The user, on a screenshot: also no STORE and BATTLE PASS, no season, and no arrow at the right, because right on Warzone went to ALL GAMES. The arrow is the game's own; it shows when a tile of GAMES is selected, so FEATURED kept it off the screen before.
7. The tabs leave through the game's own "is it hidden?" functions, the season and the arrow through our list of hidden parts. The arrow is only hidden: the page keeps switching it on, and would stop with an error without it. A hidden part gets no controller focus, so that is enough.
8. Tested in the game (2026-12-27): it works, no errors in the log.

## 2026-12-26: a reference of how the game works (branch `docs/game-reference`)

The user's idea, before the first release: the game has so many perks, augments, GobbleGums and relics that a change of ours can break one
without anyone noticing. So `docs/game/` now has them all, and `WHAT_TOUCHES_WHAT.md` turns it around: look up "salvage", see everyone who uses it.

- **Source:** the public copy of the game's files, data first and scripts for the numbers and the fine print. The two written guides gave only the names of the relics and the
  way to their trials; they disagree in places, so that column says "guides only".
- **BO6 and BO7 stand side by side in the data** (`_cer` and `_sat`). The game has a list of what BO7 uses; only that is in our files (289 augments).
- **Found on the way, by reading only:** without a vest Frenzied Guard and Blast Repair give no armor, and Iron Core gives its 100 health at once.
- **Pitfall:** the `duration` in the GobbleGum data is often wrong (Dead Drop: 60, really 300 s). The number in the script counts.
- **2026-12-27, the quests** (the user's request): `docs/game/quests/`, one file per map with the main quest, Pack-a-Punch, Wonder Weapon, boss and side quests, and one page for what all maps share.
  The steps come from written guides, everything marked "(script)" from the game's scripts. The lookup list has a "Quests" line in almost every section.
- **Useful for us:** the list of equipment that quests need (our zombie drops rework takes it from the zombies), Kowakujo's Coin Purse in the Mystery Box, and the boss rush, which turns down ultra guns.
- **Pitfall:** the boss scripts hold a test start of the developers that hands out guns, perks and GobbleGums. It looks like part of the fight; look who calls a function before writing it down.

## 2026-12-27: checks in the repo (branch `refactor/checks-and-agent-docs`)

The user asked for a scan: too many names and numbers nobody understands, and is the repo ready for coding agents? The biggest gap was that nobody else could check the mod:
the Lua tests lay outside the repo, and the scripts were compiled by hand.

- **One command, `check.ps1`:** build, compile all scripts, look for calls to functions of ours that do not exist, run the 33 Lua tests (792 checks).
- **Why the look for calls:** the compiler accepts a call to a function that is not there. Only the game notices, as a match that does not load. The renaming that comes next makes such mistakes likely.
- **Proved with mistakes made on purpose:** a syntax error, a wrong name in another script and in the same one, a missing `#using`, a missing bracket in Lua, two maps swapped. All were found.
- **Left out:** the three tests of `tools/ui_inspector`. They expect settings of the tool that we change at every use, so they failed on `main` too.

**CLAUDE.md and skills.** More than half of `CLAUDE.md` was a history of features. It is now a short guide (commands, where to look, how we work). Which mode gets what, with the user's decisions
and their dates, moved to `docs/DECISIONS.md`. The steps for checking, deploying, adding a feature and releasing are skills in `.claude/skills/`: a coding agent reads one only when it needs it.

**Readable names in the scripts.** 89 hashed names of the game stood in the scripts 232 times.
- GSC can't keep a field or function name in a constant, so the build does it, as it already did for the Lua files: we write `level.GAME_BOX_WEAPON_LIST`, `build.ps1` writes `level.var_54989577c4e434aa`.
- **Pitfall:** three labels were wrong at first, made from a quick look (`var_f5062c36d13e920c` hides the score feed, not the area names). Every label was then checked against the code that uses it, and the
  forced results of the box against the public copy of `magicbox.gsc`.
- **Numbers:** the ones that need explaining became constants. Percentages, screen middles and places in a list stay.
- **Proof that nothing changed:** the built scripts, with the constants' values put back, are the same as before, line by line. `check.ps1` now also finds a constant that is read but never set.

**The tools too (2026-12-28, asked by the user).** `tools/` still had raw hashes in 111 places in its scripts, and nothing checked them.
- **Same build, same checks:** `build.ps1 -Tools` fills in the labels (29 more, 118 now), `deploy.ps1` installs that, `check.ps1` compiles the tools and looks for wrong names.
- **`test_tools` split:** eleven tests stood in one script of 1357 lines, with the explanations hundreds of lines above the code. Now each test has a script of its own with its explanation at the top,
  and `test_tools.gsc` holds only the switches.
- **`ui_inspector`:** its numbers have names, and its log says `pack_a_punch_level=` where it said `b9be=`.
- **[tools/README.md](../tools/README.md)** lists every tool and switch, and which three diagnostics are finished.
- **Proof:** a function by function comparison with the old script, and two of the inspector's tests gave the same results on the old and the new file. The third test has a mistake of its own and could not run.

**Tests in feature folders (2026-12-28, asked by the user).** The 33 tests stood side by side in `tests/`. Now they are in the folders of `src/` (`tests/menus/lobby/`, `tests/hud/`...),
and `check.ps1` finds a test in the wrong folder. The tests themselves did not change.

**Perk machines in Rogue Run (2026-12-28, found by the user).** Some showed a box with "needs power", others nothing. We only took the power away from a machine that came back on; the game also makes it unusable.
Now we call the game's own function, which does both.

## 2026-12-28: no Warzone under GAMES (branch `fix/hq-only-black-ops-7`)

The user: opening Warzone crashes the client, so only Black Ops 7 should stand under GAMES; ALL GAMES keeps Warzone for the day it works offline.
- **How:** the page builds no tile for a game with a width of 0 columns, as we already used for FEATURED. Right after the game filled its list, every tile that is not `SAT`
  (its short text for Black Ops 7) gets 0. The page then sets the selection and the width itself, and our centring follows it.
- **Safe side:** when Black Ops 7 is not in the list, nothing is hidden and the log names the games.

## 2026-12-28: the rewards box and the CVP Unlocks (branch `feature/rewards-box-in-every-mode`)

The user missed the box with a map's rewards in Rogue Run: it is in the real game, not in Kronos.

- **Read the table first.** `tools/reward_table_reader` wrote the game's reward table and every card to the log. The rewards were all there; Kronos's cards only have playlist numbers the table does not know.
- **A stand-in card instead of a box of our own.** Only while a function of the box runs, Kronos's card has the official number. The game does the rest, in its own look and language.
- **A second lie was needed.** With the right number alone the box stays away: in Zombies the game looks in this table only for Survival cards.
- **Switches, because "completed" is a claim.** Two in the Debug Options: Intel and Rogue Run Rewards. Off also means off in the match.
- **No section of our own there, at first.** Kronos makes one list of the whole page and drops every other group, so our switches were its last rows, with "CVP Unlocks" in their names.
- **First test:** the box was right on all 12 Rogue Run cards. The switches were missing: we copied our own copy of the page, and the game stops with an error there. The test now does the same as the game.
- **Then a category after all,** asked by the user, as AUDIO DEVICE on the Audio page. Kronos only handles the list; the window that draws it comes after Kronos. There we take our rows out and give them a heading.

**Rogue Run rewards one by one (2026-12-28, asked by the user).** Off, On or Custom, with a switch per reward under Show More, like the game's HUD Widget Visibility.
- **Show More** is two fields on a row: a mark and the list of rows inside. Kronos copies only the number of each row, so we add them when the window draws the page.
- **Custom by itself:** a row only knows its own change. An event of the game makes the other rows read their value again; a value that did not change does nothing, or they would call each other forever.

## 2026-12-28: loot outlines in their rarity colour (branch `fix/loot-outline-colors`)

White outlines in Cursed Survival, Rogue Run and Starting Room, open since 2026-12-15.

- **A test that proved nothing:** the first tool looked for the game's `ExecNow` by its plain name, found nothing and wrote no setting. The offline test had the plain name too, so it passed.
  Now the tool logs an error, and the test only has the function under its hash, as the game does.
- **Ten settings, then one.** All ten missing settings gave the right colours. A second version changed only the main suspect and logged the other nine as untouched, after a
  restart of the game, because the values of the match before stay.
- **Not put back afterwards.** The tool did that. In a resumed match Kronos writes no settings, so putting back 0 could have made the outlines white in a mode where they are right.

## 2026-12-28: the ammo count hides at a weapon switch (branch `claude/ammo-circle-switch-fade-006307`)

The user saw the ammo count in the weapon circle jump a little at a switch between guns with another number of digits. The centring stays; only the jump had to go.

- **Cause, from old match logs:** the game changes the weapon's name first and the digits about 0.1 second later. So the new gun was first centred for the old gun's digits.
- **Fix:** at a switch we make the numbers see-through, place them as before, and let them fade in after 0.5 seconds. Only the part with the numbers: the ammo mod icon and the tier don't move, so they stay.
- **No second timer:** the check we already run every 0.1 second counts the time. A new switch starts the count again, and it runs before everything else, so an error elsewhere cannot leave the ammo hidden.
- It ran in the game (log, 2026-12-28: hidden, and back with the same alpha). Its list of tests in docs/TESTING.md is still open.

**From 10 to 9 while firing (2026-12-28, seen by the user).** The number slid to the middle. Hiding it was no option here, the user said.
- **Cause:** our check runs every 0.1 second, so the 9 stood right of the middle until the next one.
- **Fix:** our own function around `setText` of the three ammo numbers, as we already do for the names of the ultra guns. The check stays as a backup.
- **First test: nothing followed** (log: `following 0 of 3 numbers`). We attached with `rawget` and `rawset`, but a part of the screen is no plain table in the game. The gun names use a plain assignment, now this too.
  The offline test used plain tables and passed; its numbers now refuse `rawget` as the game's do.
- **Second test: right with one gun, two slides left with akimbo.** Select fire changes two 1911s to one without a new weapon name, so nothing was hidden. And centring the pair for the left gun's
  digits moved the right number too, which had not changed. Now select fire counts as a switch (the left number goes or comes), and the pair keeps the place for the most digits the left number had.
- **Third test: right,** with the 1911 (2026-12-28). The user then wanted select fire faster than a weapon switch, because it is the same weapon: 0.25 seconds, a setting of its own.
- **Three digits stood too far right** (screenshot of the user, akimbo 101 and 101). We count every digit equally wide, but a 1 is less than half as wide as a 0. Akimbo guns with three digits now get the place of two.

## 2026-12-29: getting ready for version 1.0 (branch `docs/release-readme-and-test-sessions`)

Texts, the cover image and the order of the last tests. No script or menu file changed.

- **The description was almost cut off.** The rules of the Workshop name no limit, so it grew to 813 characters. The launcher copies it into a space for 600 characters, the end mark included, so 599 stay.
  Now it only names the changes, the release notes explain them (`docs/release_notes/1.0.md`), and `check.ps1` counts the characters.
- **The Library shows only names.** The user looked there for the description and saw none. The launcher reads it only for the list of the Workshop.
- **Type `script` instead of `ui`:** the mod is mostly gameplay. One value only, and it only sets the tag on the card: 28 mods of that type in the Workshop have Lua files too.
- **No zip for the Workshop:** it downloads every file of the mod from the GitHub release by itself.

## 2026-12-29: the test sessions, and the page CHALLENGES (branch `fix/astra-malorum-challenges-page`)

- **Seen by the user in test session 4:** the rewards box of Astra Malorum has a page more than every other map.
- **Cause:** the game looks the map's playlist number up in its table of quests, and only Astra Malorum is in it.
- **Fix:** while the box asks, the card has a number that is in no table. The stand-in cards for Rogue Run already worked that way.
- **Pitfall found while reading:** two functions count the pages, and the box takes the last page for Intel. We had wrapped one of them. Both now, or Intel would have shown as a challenge.

## 2026-12-29: box weapons lie on the ground with your build (branch `feature/box-drop-zombie-build`)

An idea of the user, for version 1.0: in the box you see your Zombie Build, but knocked out of it the weapon lay there with random attachments.

- **Cause:** the box makes a second item for the ground and gives it no weapon (`spawnoptions.weapon` is empty), so the item script makes one of its own.
- **Fix:** the callback `"item_spawn_begin"` runs just before any item is made. For a weapon from the box we put the build in there. The ultra guns already used that way.
- **How we know it is the box's drop:** the item that makes it has `mdl_current_weapon`, a player opened it, and no weapon is chosen yet. The weapon in the box itself always has one.

## 2026-12-29: ultra guns a bit easier to get (branch `feature/ultra-gun-odds`)

The user's decision, after the test on Astra Malorum: 3, 4 and 5% per spin instead of 1, 2 and 3%, in the same rounds (1 to 15, 16 to 35, from 36).

- On average that is 1 in 33, 25 and 20 spins, before 1 in 100, 50 and 33.
- The three chances moved from the ultra gun script to the settings, because the user may change them again.
