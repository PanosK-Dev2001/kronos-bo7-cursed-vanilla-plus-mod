# Testing list

What still needs a test in the game, and what already passed. One section per feature: what was
wrong, what we did, and a table with every test and its result.
**What to test next:** [the sessions before the release](#test-sessions-before-the-release).

**Marks:** ✅ works · ❌ does not work · ⬜ not tested yet

**After a test:** change the mark, write the result in a few words, and add the date.
**New feature or fix:** add a section here with its tests (copy the template at the end), and put each open test in a session.
**Anything with guns:** test the Pack-a-Punch machine in Mister Peeks Mayhem and in another mode. They work differently, see "The two ways the Pack-a-Punch machine works" in `NOTES.md`.
When everything in a section is ✅, move its line in the overview to "Finished".

## Overview

| Feature | Still to test | Pull request |
|---|---|---|
| [Box weapons on the ground](#box-weapons-on-the-ground) | A weapon without a build, co-op | |
| [Loot outlines](#loot-outlines) | Co-op | |
| [Rewards box and CVP Unlocks](#rewards-box-and-cvp-unlocks) | Co-op | |
| [Zombie drops](#zombie-drops) | A relic challenge, Directed, Rogue Run (skipped at the user's word, 2026-12-27) | 48 |
| [Scorestreak box at the lightning](#scorestreak-box-at-the-lightning) | HUD option Off | 44 |
| [Ammo stays centred while you fire](#ammo-stays-centred-while-you-fire) | Co-op | 57 |
| [Ammo hides at a weapon switch](#ammo-hides-at-a-weapon-switch) | Respawn | 57 |
| [Test tool: open map](#test-tool-open-map-doors-power-pack-a-punch) | Ashes of the Damned (six doors stayed closed), the perk machines on Astra Malorum, the three later maps, Survival, doors only | 44 |
| [Your other gun after packing](#your-other-gun-after-packing) | Akimbo held as one pistol with a second gun | 45 |
| [Ultra gun in the Mystery Box](#ultra-gun-in-the-mystery-box) | The Commando at about 2.5 times legendary (x2) and its look in the box and on the ground, the box set to BO6 guns only, the normal machine with the ultra Krig C, the Mister Peeks machine with the Commando | 39, 45 |
| [Der Wunderfizz at round 25](#der-wunderfizz-at-round-25) | Saved match, modes that keep their machine, co-op | 38 |
| [Paradox Junction Wonder Weapon quest](#paradox-junction-wonder-weapon-quest) | Building a second weapon, Easter eggs, saved match, Directed, co-op | 29 |
| [Rogue Run without shops](#rogue-run-without-shops) | Maps other than Ashes of the Damned and Kowakujo, co-op | 28 |
| [Rogue Run power on Ashes](#rogue-run-power-on-ashes) | Co-op | 28 |
| [Full player card in both lobbies](#full-player-card-in-both-lobbies) | Co-op | 37 |
| [Start without an armor vest](#start-without-an-armor-vest) | Respawn, co-op | merged |
| [CVP OPTIONS in co-op](#cvp-options-in-co-op) | Everything | merged |

**Finished:** [Test tools split into files](#test-tools-split-into-files) (2026-12-29), [Zombies lobby menu](#zombies-lobby-menu) (2026-12-29), [Pistols only after renaming a build](#pistols-only-after-renaming-a-build) (2026-12-29), [Mission Tracker setting](#mission-tracker-setting) (2026-12-29), [HUD option in Starting Room](#hud-option-in-starting-room) (2026-12-29), [Operator order](#operator-order) (2026-12-29), [Self-revive icon](#self-revive-icon) (2026-12-29), [Zombies Intel](#zombies-intel) (2026-12-20), [Readable names and numbers](#readable-names-and-numbers) (2026-12-27), [Without the Cursed Reimagined code](#without-the-cursed-reimagined-code) (2026-12-26), [Files sorted by feature](#files-sorted-by-feature) (2026-12-26).

## Test sessions before the release

The open tests, sorted so that one session needs as few restarts as possible. Sessions 1 to 4 come before the first release, 5 and 6 when there is time, the rest after it.
**After a session:** mark the step here, and write the result in the section of the feature. A step marked "Release" has no section: write its result in the step itself.

| Session | What | When |
|---|---|---|
| [1](#session-1-fresh-install-and-one-cursed-match) | Fresh install and one Cursed match | Before the release |
| [2](#session-2-the-settings-of-another-player) | The settings of another player | Before the release |
| [3](#session-3-the-other-modes) | The other modes, a few rounds each | Before the release |
| [4](#session-4-menus) | Menus, no match needed | Before the release |
| [5](#session-5-guns-and-the-pack-a-punch-machine) | Guns and the Pack-a-Punch machine, with the test tools | If there is time |
| [6](#session-6-co-op) | Co-op, with a friend | If there is time. Until then the release notes say it is not tested |
| [Later](#after-the-release) | Rare cases | After the release |

### Session 1: fresh install and one Cursed match

Setup: a new zip (`build.ps1 -Zip`), put into the game by hand as a player would. Aetherium theme, Carry Forward on, the test tools off. Take an akimbo gun along, and a self-revive kit.

| Step | Status | Feature |
|---|---|---|
| Delete the old mod folder, unpack the zip into `mods`, turn the mod on in the launcher: the name in the Library is right, our lobby menu is there (the type in `mod.json` is now `script`), and a Cursed match loads | ✅ | Release. 2026-12-29 (the user on the call, and log), Cursed on Totenreich: the files are those of the zip, every menu part started, no errors; own 1911 and melee weapon with their Zombie Builds |
| Switch between a normal and an akimbo gun, also very quickly: the ammo numbers disappear, come back in place, and half a second feels right. The ammo mod icon and the Pack-a-Punch tier don't blink | ✅ | [Ammo hides at a weapon switch](#ammo-hides-at-a-weapon-switch) |
| Gun to melee weapon and back, fire, reload, buy ammo, throw a grenade, hit with the melee button, drink a perk, use a GobbleGum: the numbers are there afterwards | ✅ | [Ammo hides at a weapon switch](#ammo-hides-at-a-weapon-switch) |
| Go down and get up with the self-revive kit: the numbers are back. Buy a second kit: its icon is back on the portrait | ✅ | [Ammo hides at a weapon switch](#ammo-hides-at-a-weapon-switch), [Self-revive icon](#self-revive-icon) |
| With a scorestreak: its box stays in place at every weapon switch, and with the next scorestreak | ✅ | [Scorestreak box](#scorestreak-box-at-the-lightning) |
| Buy level 1 or 2 at the armor wall, save, restart the game, continue the match: the vest is as you left it | ✅ | [Start without an armor vest](#start-without-an-armor-vest) |

### Session 2: the settings of another player

Setup: a HUD theme other than Aetherium, and Carry Forward and BO6 Operators off. Put both back on afterwards.

| Step | Status | Feature |
|---|---|---|
| Menus: weapons and operators open without BO7 and BO6 tabs, nothing is empty or broken | ✅ | Release. 2026-12-29 (the user, on the call): only BO7 weapons and operators, primary and melee |
| Cursed with a pistol that has no Zombie Build: you start with it, and without a vest | ✅ | Release. 2026-12-29 (the user on the call, and log), Cursed on Totenreich: Jäger 45, akimbo as in the loadout (log: `no build for it`, `loadout weapon`), own melee weapon, no vest |
| The same match: the game's own HUD, compass and ammo count, and nothing hides at a weapon switch | ✅ | [Ammo hides at a weapon switch](#ammo-hides-at-a-weapon-switch) |
| Change to Aetherium during the match and back: our HUD comes and goes | ✅ | [Ammo hides at a weapon switch](#ammo-hides-at-a-weapon-switch) |
| Spin the Mystery Box a few times: normal guns, no error in the log | ✅ | [Ultra gun in the Mystery Box](#ultra-gun-in-the-mystery-box) |

### Session 3: the other modes

Setup: Aetherium theme. A few rounds each, in one go without restarting the game: that also tests the loot outlines in a second match.

| Step | Status | Feature |
|---|---|---|
| Cursed Survival: buy armor at the wall, zombies drop no equipment, and the workbench sells it | ✅ | [Armor](#start-without-an-armor-vest), [Zombie drops](#zombie-drops) |
| Mister Peeks Mayhem: zombies drop no equipment, and the workbench sells it. Pack your only gun, then your melee weapon: nothing gets stuck | ✅ | [Zombie drops](#zombie-drops), [Your other gun after packing](#your-other-gun-after-packing) |
| Starting Room, HUD option On: our HUD, and coloured loot outlines | ✅ | [HUD option](#hud-option-in-starting-room), [Loot outlines](#loot-outlines) |
| Starting Room, HUD option Off: the game's own HUD | ✅ | [HUD option](#hud-option-in-starting-room) |
| Starting Room, options for zombie drops and Wunderfizz On: the log has `DROPS zombies drop what the game gives them` and `WUNDERFIZZ limits, ours: waits=1 round=25` | ✅ | [Zombie drops](#zombie-drops), [Der Wunderfizz](#der-wunderfizz-at-round-25) |
| Rogue Run on a map other than Ashes of the Damned: no perk machine sells or shows a box, traps and the trash can do, coloured loot outlines | ✅ | [Rogue Run without shops](#rogue-run-without-shops), [Loot outlines](#loot-outlines) |
| Rogue Run on Ashes of the Damned: the three power switches look flipped after about 10 seconds | ✅ | [Rogue Run power](#rogue-run-power-on-ashes) |
| Continue a saved match of one of these three modes after a restart: the loot outlines are coloured | ✅ | [Loot outlines](#loot-outlines) |
| Directed, Mission Tracker Off: the tracker still shows | ✅ | [Mission Tracker setting](#mission-tracker-setting) |

### Session 4: menus

Setup: no match needed. A controller for the steps that name it.

| Step | Status | Feature |
|---|---|---|
| Cursed loadout: rename, duplicate and reset a build, each time back to the list: still only pistols | ✅ | [Pistols only](#pistols-only-after-renaming-a-build) |
| Operators: Nick Cage beside Doom Slayer, Hunter Killer last | ✅ | [Operator order](#operator-order) |
| Lobby: CVP OPTIONS and the daily challenges page don't overlap. The bumpers do nothing on WEAPONS, OPERATORS and CAREER | ✅ | [Zombies lobby menu](#zombies-lobby-menu) |
| Lobby with a controller: Up on the top button stays, Down from CAREER goes to CVP OPTIONS and Up back, Back from CVP OPTIONS selects it again, CAREER opens with its row selected | ✅ | [Zombies lobby menu](#zombies-lobby-menu) |
| Lobby of a match about to begin: OPERATORS and CAREER open, WEAPONS is grey | ✅ | [Zombies lobby menu](#zombies-lobby-menu) |
| CVP OPTIONS: Wunderfizz is the third row, reached with the controller too | ✅ | [Der Wunderfizz](#der-wunderfizz-at-round-25) |
| Rewards box at map selection: there in Standard, Directed and Cursed, not in Survival and Cursed Survival (look at Farm, Exit 115 and Launchpad too) | ✅ | [Rewards box](#rewards-box-and-cvp-unlocks) |
| Astra Malorum in Standard, Directed and Cursed: no page CHALLENGES any more, the Intel page is still there | ✅ | [Rewards box](#rewards-box-and-cvp-unlocks) |
| CVP UNLOCKS: choose Off, On and Custom in the row itself, the switches follow. With Custom the box shows only the chosen upgrades as completed. Restart: the same mix | ✅ | [Rewards box](#rewards-box-and-cvp-unlocks) |
| Both switches On again: the box and a Rogue Run match are as before | ✅ | [Rewards box](#rewards-box-and-cvp-unlocks) |

### Session 5: guns and the Pack-a-Punch machine

Setup: `deploy.ps1 -TestTools`, Carry Forward on. Afterwards turn the test tools off in the launcher.

| Step | Status | Feature |
|---|---|---|
| Cursed on Paradox Junction: Essence and salvage, open doors, power, Pack-a-Punch and the ultra gun are there, and `test_tools/open_map_zm_sat_mantis.json` and `test_tools/drops_zm_rb_r_mod.json` are written | ✅ | [Test tools](#test-tools-split-into-files) |
| Ashes of the Damned: the Commando's critical hits are about 1340 and 11230 (Pack-a-Punch 0 and 3, all perks). It looks right in the box and on the ground | ⬜ | [Ultra gun](#ultra-gun-in-the-mystery-box) |
| Mister Peeks Mayhem: pack the Commando on Ashes of the Damned: it comes back, still ultra (Unbalanced on Astra Malorum: done) | ⬜ | [Ultra gun](#ultra-gun-in-the-mystery-box) |
| Mister Peeks Mayhem on Paradox Junction: a normal, legendary Krig C from the machine stays legendary | ⬜ | [Ultra gun](#ultra-gun-in-the-mystery-box) |
| Normal machine: pack the ultra Krig C. The gun stays in the hands and is still ultra (Unbalanced: done) | ⬜ | [Ultra gun](#ultra-gun-in-the-mystery-box), [Your other gun after packing](#your-other-gun-after-packing) |
| Mister Peeks Mayhem: pack an akimbo 1911 held as one pistol: you hold the other gun, and there is no second 1911 | ⬜ | [Your other gun after packing](#your-other-gun-after-packing) |
| Any of the first three maps, `tt_test_ultra_odds` on: about 90, 120 and 150 hits in 3000 rolls | ✅ | [Ultra gun](#ultra-gun-in-the-mystery-box) |
| The box set to BO6 guns only: the ultra gun still comes | ⬜ | [Ultra gun](#ultra-gun-in-the-mystery-box) |
| Any mode, melee the box: a weapon without a build drops as before (a BO7 weapon with a build: done) | ⬜ | [Box weapons on the ground](#box-weapons-on-the-ground) |

### Session 6: co-op

| Step | Status | Feature |
|---|---|---|
| Armor option On at the host: every player starts without a vest and can buy one, also after a respawn | ⬜ | [CVP OPTIONS in co-op](#cvp-options-in-co-op), [Armor](#start-without-an-armor-vest) |
| HUD option On at the host: do the others see our HUD? Is everybody's own ammo count right? | ⬜ | [CVP OPTIONS in co-op](#cvp-options-in-co-op), [Ammo stays centred](#ammo-stays-centred-while-you-fire) |
| Wunderfizz option and CVP Unlocks: those of the host count | ⬜ | [Der Wunderfizz](#der-wunderfizz-at-round-25), [Rewards box](#rewards-box-and-cvp-unlocks) |
| Lobby: a friend's player panel looks right | ⬜ | [Full player card](#full-player-card-in-both-lobbies) |
| Rogue Run: no perk machine sells to anybody, the power on Ashes of the Damned is on, the others' loot outlines are coloured | ⬜ | [Rogue Run without shops](#rogue-run-without-shops), [Rogue Run power](#rogue-run-power-on-ashes), [Loot outlines](#loot-outlines) |
| Paradox Junction: a friend builds the Wonder Weapon while you kill the special zombies, and both can upgrade theirs | ⬜ | [Paradox Junction quest](#paradox-junction-wonder-weapon-quest) |
| Knock a weapon out of the box, a friend picks it up: they get their own build | ⬜ | [Box weapons on the ground](#box-weapons-on-the-ground) |

### After the release

Rare cases, and tools that players never get. Their tests stay in the sections below:

- [Zombie drops](#zombie-drops): the relic challenge, and the option On in Directed and Rogue Run.
- [Der Wunderfizz](#der-wunderfizz-at-round-25): a match saved between round 20 and 24, the modes that keep their machine, and Rogue Run.
- [Paradox Junction quest](#paradox-junction-wonder-weapon-quest): building a second weapon, the Easter eggs, a saved match, Directed.
- [Scorestreak box](#scorestreak-box-at-the-lightning): standard with the HUD option Off.
- [Test tool: open map](#test-tool-open-map-doors-power-pack-a-punch): the other maps.

## Readable names and numbers

**The problem:** the scripts were full of names like `level.var_6781718da4f78d1c` and numbers without a name.

**The change (2026-12-27):** every such name of the game has a label (`src/core/scripts/game_names.gsc`), and the numbers that need explaining are constants. Nothing should play differently.

**Checked without the game (2026-12-27):** `check.ps1` passes. The built scripts were compared with the ones before: the same code, except for the lines that set the new constants.
In the menu and HUD files a few lines were rewritten; their tests pass, but no test sees the real screen.

| Test | Status | Result |
|---|---|---|
| Cursed on Paradox Junction: the match loads; own pistol and melee; no vest, and blue, purple, orange chalk at the armor wall | ✅ | 2026-12-27 (the user and log): all 36 scripts compiled new, 1911 and knife with their Zombie Builds, no vest. All three levels bought; the log has levels 1 and 2 and the orange wall, then it was full (200 lines) |
| The same match: area name with its effect, ammo and fire mode icons in the weapon circle, self-revive icon on the portrait | ✅ | 2026-12-27 (the user and log): the icon was on the portrait without buying a self-revive |
| The same match: pack a gun, spin the box, the log has no `ERROR` | ✅ | 2026-12-27 (the user and log): packed the map's Wonder Weapon and an assault rifle, many spins, no error lines from the mod |
| Menus: Zombies lobby list and challenges panel, the line under the BO7 / BO6 tabs on weapons and operators, the backgrounds of THE WARDEN and T.E.D.D. | ✅ | 2026-12-27 (the user and log) |

## Box weapons on the ground

**The problem:** the Mystery Box shows your Zombie Build, but when you melee the box, the weapon lay on the ground with other attachments and no camo.

**What we changed:** it lies there with your build. In the log of the match: `BOX DROP ... -> your build`.

| Test | Status | Result |
|---|---|---|
| Melee the box: the weapon on the ground looks as it did in the box | ✅ | 2026-12-29 (the user on the call, and log), Cursed on Paradox Junction: on the ground with the camo and attachments of the build |
| Pick it up: still your build, with the rarity of the box | ✅ | 2026-12-29 (the user on the call, and log), Cursed on Paradox Junction: the same camo and attachments at the pickup, rarity 1 |
| An ultra gun you have a Zombie Build for: plain on the ground, and ultra after the pickup | ✅ | 2026-12-29 (the user on the call, and log), Cursed on Astra Malorum with the test tools: Unbalanced, without attachments in the box, on the ground and in the hand, rarity 5. A normal BO6 weapon in the same match dropped with its build |
| A BO7 weapon with a build: lies there with it | ✅ | 2026-12-29 (the user, and log), Mister Peeks Mayhem on Paradox Junction: a submachine gun (`sat_sm_bear`), with the camo and attachments of the build at the pickup, and the log shows the build on the ground too |
| A weapon without a Zombie Build: drops as before | ⬜ | |
| A Wonder Weapon: drops as before | ✅ | 2026-12-29 (the user on the call, and log), Cursed on Astra Malorum: the LGM-1 lay there plain, and got its skin at the pickup. The user has never seen equipment or scorestreaks in the box, so those are not tested |
| A BO6 weapon with a build (Carry Forward on) | ✅ | 2026-12-29 (the user on the call, and log), Cursed on Paradox Junction: four BO6 weapons, among them a normal Maelstrom |
| Co-op: another player picks it up and gets their own build | ⬜ | |

## Loot outlines

**The problem:** in Cursed Survival, Rogue Run and Starting Room dropped items had a white outline from a distance, not the colour of their rarity.

**What we changed:** Kronos leaves one setting of the game off for these three modes. We turn it on just before the match starts.
In the log (`poi_reg.log`): `loot outlines: Rogue Run: rarity colors were 0, now 1`.

| Test | Status | Result |
|---|---|---|
| Test tool, ten settings at once: coloured outlines | ✅ | 2026-12-28 (the user on the call, and log), Rogue Run on Ashes of the Damned. The user also saw it in Cursed Survival |
| Test tool, only the one setting: coloured outlines | ✅ | 2026-12-28 (the user on the call, and log), Starting Room on Kowakujo |
| The mod itself, without the tool: Rogue Run | ✅ | 2026-12-29 (the user on the call, and log), Kowakujo |
| The mod itself: Cursed Survival | ✅ | 2026-12-28 (the user on the call, and log), Paradox Junction |
| The mod itself: Starting Room | ✅ | 2026-12-29 (the user on the call, and log), Ashes of the Damned: salvage green, equipment blue |
| A resumed match after a restart of the game | ✅ | 2026-12-29 (the user on the call, and log), Cursed Survival on the lighthouse map of Totenreich. Rogue Run has no Save & Quit |
| A second match without a restart in between | ✅ | 2026-12-29 (the user on the call, and log), Ashes of the Damned: after Cursed Survival and Mister Peeks Mayhem |
| Co-op: the other players' outlines | ⬜ | |

## Rewards box and CVP Unlocks

**The problem:** at map selection the box with a map's rewards was missing in Rogue Run, and nothing we unlock could be turned off.

**What we changed:** the box shows there with the game's own rewards, and is hidden in Survival and Cursed Survival. Starting Room stays without one. Astra Malorum has no page CHALLENGES any more. Two switches under CVP UNLOCKS at the end of the Debug Options,
"Unlock Rogue Run Rewards" (Off, On or Custom, with a switch per reward under Show More) and "Unlock Zombies Intel", decide whether rewards show as completed, and whether matches have what we unlock.
In the logs: `rewards box` and `debug options: window: category shown` (menu), `CVP UNLOCKS` (match).

| Test | Status | Result |
|---|---|---|
| Rogue Run, all 12 cards: a box with three rewards, completed | ✅ | 2026-12-28 (the user and log): 3 rewards on each card, no errors |
| Ashes of the Damned, Target Luci, Mal and Mo: the text in the box fits the card | ✅ | 2026-12-28 (the user): they look right |
| Starting Room: no box | ✅ | 2026-12-28 (log): 0 rewards on all 6 maps |
| Survival and Cursed Survival: no box, also on Farm, Exit 115 and Launchpad | ✅ | 2026-12-29 (the user, on the call) |
| Standard, Directed, Cursed: the box as before | ✅ | 2026-12-29 (the user, on the call). Astra Malorum has an extra page, CHALLENGES, in all three: always had it, not ours. Hidden since, see below |
| Astra Malorum in Standard, Directed and Cursed: no page CHALLENGES, and the Intel page still right | ✅ | 2026-12-29 (the user on the call, and log: 2 rewards instead of 3) |
| Debug Options: the two switches are there | ✅ | 2026-12-28 (the user). Missing in the first build: our code copied its own copy of the page |
| They stand under a heading of their own, CVP UNLOCKS, Rogue Run first | ✅ | 2026-12-28 (the user, on the call) |
| Rogue Run Rewards Off: the box shows empty progress | ✅ | 2026-12-28 (the user, on the call): on every card |
| Intel Off: the Intel menu and the box show your own progress | ✅ | 2026-12-28 (the user, on the call) |
| Both switches after a restart of the game: still as you left them | ✅ | 2026-12-28 (log): both loaded as Off |
| Match with Intel Off: Intel lies on the map | ✅ | 2026-12-28 (the user and log), Paradox Junction: found an audio log and picked it up, Kronos counted it, and it shows in the menus. The try before got stuck on the loading screen with the same switches, so the switch is not the cause |
| Intel On, then Off again: your own progress is still there | ✅ | 2026-12-28 (the user, on the call; the switching is in the log) |
| Rogue Run Rewards: Off, On and Custom, and Show More opens eight switches | ✅ | 2026-12-28 (the user, on the call): looks as wanted, works with controller and mouse |
| Turn one of the eight on or off: the choice goes to Custom by itself, and to Off with the last one | ✅ | 2026-12-28 (log, and the user on the call) |
| Choose Off, On and Custom in the row itself: the switches follow, and Custom brings the last mix back | ✅ | 2026-12-29 (the user, on the call) |
| Custom: the box shows only the chosen upgrades as completed (Endurance has the pistols and armor) | ✅ | 2026-12-29 (the user, on the call). The log had the right answers for all 12 cards (2026-12-28) |
| Rogue Run match with Custom: only the chosen upgrades (log: `ROGUE RUN upgrades of this match`) | ✅ | 2026-12-28 (the user on the call, and log), Ashes of the Damned: rare pistol and the 4th reward. Pack-a-Punch crystals were on but none came up; rewards are random |
| Change a switch during a match: nothing changes in that match, and the change is kept | ✅ | 2026-12-28 (the user on the call, and log), Rogue Run: Armor Upgrades turned on during the match. No crash, and the new mix was there back in the lobby and in the file of Kronos |
| Custom after a restart of the game: the same mix | ✅ | 2026-12-29 (the user, on the call) |
| Rogue Run match with its rewards Off: no rare pistol, no extra portals | ✅ | 2026-12-28 (the user and log), Ashes of the Damned: grey pistol, three portals instead of five, after round 1 only perks, ammo mods and ammo |
| Rogue Run with its rewards Off, first goal reached (round 5): does the box count it? | ✅ | 2026-12-28 (the user and log): no, it stays empty. Kronos does not have these challenges. Kept as it is |
| Both On again: a match as before | ✅ | 2026-12-29 (the user on the call, and log), Paradox Junction: blue starting pistol, 8 of 8 upgrades |
| Co-op: the switches of the host count | ⬜ | |

## Test tools split into files

**The change (2026-12-28):** `tools/test_tools` was one long script. Now each test has its own, and the names of the game have labels. The tests themselves do the same.

**Checked without the game (2026-12-28):** `check.ps1` compiles them, and every function was compared with the old script.

| Test | Status | Result |
|---|---|---|
| Deployed with `-TestTools` as the switches stand now, Cursed on Paradox Junction: a lot of Essence and salvage, all doors open, the power on, the Pack-a-Punch machine there, the ultra gun from the box | ✅ | 2026-12-29 (the user, and log), Mister Peeks Mayhem on Paradox Junction, and Cursed on Astra Malorum |
| The same match: `test_tools/open_map_zm_sat_mantis.json` and `drops_zm_rb_r_mod.json` are written | ✅ | 2026-12-29: the first on Paradox Junction, the second on Astra Malorum |

## Zombie drops

**The problem:** killed zombies leave so many different things on the floor that it gets hard to read.

**The change:** they drop no lethals, tacticals and scorestreaks. Half of those drops become a salvage pile. Always in the Cursed modes; in standard
and Survival with the option "Zombie drops - CVP rework in Standard". The log has a line `DROPS ...` for the first 25 stopped drops, then totals. The test
tool (`-TestTools`, switch `level.tt_test_drops`) counts everything that lands on the ground in `test_tools/drops_<mode>.json`.

| Test | Status | Result |
|---|---|---|
| Before the change: zombie loot can be told apart from Vulture Aid, Picky Eater, the box and quest items | ✅ | 2026-12-26 (log), Cursed on Paradox Junction to round 20: the mark was on all zombie loot and on nothing else |
| Cursed: no lethals, tacticals and scorestreaks from normal and special zombies | ✅ | 2026-12-26 (the user and log), Paradox Junction past round 25: 1181 kills, none dropped one |
| The same match: salvage, armor plates and ammo still fall, special zombies leave their large ammo pack | ✅ | 2026-12-26 (log): 160 salvage, 140 plates, 12 large ammo packs for 12 special zombies |
| The log: scorestreaks were stopped, about half of the stopped drops became salvage | ✅ | 2026-12-26 (log): four scorestreaks; 20 of the first 50 became salvage |
| The log names the kind of zombie, no line says "not noted" | ✅ | 2026-12-26 (log), Astra Malorum: all named. In the match before every line said "not noted", the game clears the note on a dead zombie; fixed |
| Elite zombies: the same, with their large ammo pack | ✅ | 2026-12-26 (log): Oscar's random C4 was stopped, his ammo pack fell |
| Picky Eater still drops the lethal and tactical you hold; Vulture Aid its ammo and Essence | ✅ | 2026-12-26 (the user and log): 17 Frags and 7 Smoke Grenades; 119 ammo, 164 Essence |
| Crystals still give lethals and tacticals | ✅ | 2026-12-26 (the user and log) |
| A gun with a suppressor (normal, Monolithic, Redwell Shade-X): about 3 in 100 kills leave one more salvage pile | ✅ | Redwell Shade-X: 2026-12-26 (log), standard with the option On, without Dead Drop: 10 more piles in 211 kills. The other two not tried |
| The GobbleGum Dead Drop: more salvage for 5 minutes, no equipment; the log has lines "second roll" | ✅ | 2026-12-26 (the user and log): 18 more plates and most of 40 more salvage piles, no equipment; the one grenade of a second roll became salvage |
| The option: Off at first, the others as they were; still On after a restart | ✅ | 2026-12-26 (menu log) |
| The option: fourth row, reached with mouse and with controller | ✅ | 2026-12-27 (the user) |
| Equipment that quests need can still be found | ✅ | 2026-12-27, not a match: the workbench sells all of it (read in the game's data), and the maps have some lying around, like Molotovs on Totenreich and Stun Grenades on Ashes of the Damned (the user) |
| Standard, option Off: zombies drop equipment | ✅ | 2026-12-26 (the user and log), Totenreich: an Impact Grenade within 9 kills, the log says `DROPS zombies drop what the game gives them` |
| Standard, option On: they do not | ✅ | 2026-12-26 (log), Paradox Junction: 215 kills, 7 drops stopped, 3 of them became salvage |
| Starting Room, option On: zombies drop equipment as the game does, the log says `DROPS zombies drop what the game gives them` | ✅ | Changed on 2026-12-27: until then the option counted there (5 rounds on Ashes of the Damned). No map has a workbench at spawn (the user). 2026-12-29 (the user on the call, and log), Ashes of the Damned: Stun Grenades, Molotovs and Hunter Bots |
| Astra Malorum: Oscar leaves his special Death Machine | ✅ | 2026-12-26 (the user, screenshot and log), and his damaged drone |
| Astra Malorum: Oscar leaves the trinket of the Bongo side quest | ✅ | 2026-12-26 (log) |
| Relic challenge "only explosive kills": zombies drop equipment during it, none after it | ⬜ | |
| Cursed Survival and Mister Peeks Mayhem: it works, and there is a workbench | ✅ | Cursed Survival works: 2026-12-29 (the user on the call, and log), Vandorn Farm. Three pieces of equipment became salvage, the workbench sells lethals and tacticals. Mister Peeks Mayhem on Astra Malorum too, with a Smoke Grenade from the workbench |
| Directed and Rogue Run, option On: the log says `DROPS zombies drop what the game gives them` | ⬜ | |

## Only the games in Call of Duty HQ

**The problem:** the home page of Call of Duty HQ (the back arrow of the Black Ops 7 menu) shows Black Ops 7 three times: FEATURED, GAMES and LAST PLAYED.

**The fix:** only GAMES, in the middle of the screen. Since 2026-12-27 also no STORE and BATTLE PASS tabs, no season at the top left and no arrow to ALL GAMES at the right. In the log: `[cvp] hq home games: GAMES in the middle, 848 wide; featured gone, last played gone, playlists gone`.
Also `hq store: hidden`, `hq battle pass: hidden`, `hidden season in Call of Duty HQ: hidden` and `hidden arrow to ALL GAMES: hidden`. Offline: all checks pass (2026-12-27).

| Test | Status | Result |
|---|---|---|
| Back from the Black Ops 7 menu: only GAMES with Black Ops 7 and Warzone, in the middle, no empty places | ✅ | 2026-12-27 (the user and log): "it works"; both parts gone, no errors |
| Black Ops 7 is selected first; left and right (controller or arrow keys) go between the two | ✅ | 2026-12-27 (the user, with a controller, and a screenshot) |
| The tabs are only HOME and ALL GAMES, and the bumpers go between them | ✅ | 2026-12-27 (the user: "it works", and log) |
| The side panel (the button at the top right) has no STORE and no BATTLE PASS either | ✅ | 2026-12-27 (the user: "it works") |
| No SEASON 1 COMING SOON at the top left | ✅ | 2026-12-27 (the user: "it works", and log) |
| No arrow at the right edge; right on Warzone does nothing | ✅ | 2026-12-27 (the user: "it works", and log) |
| Black Ops 7 opens its menu | ✅ | 2026-12-28 (the user) |
| ALL GAMES and back to HOME: still the same | ✅ | 2026-12-27 (the user: "it works") |
| Restart the game: it still goes to the Black Ops 7 menu by itself | ✅ | 2026-12-27 (log) |

**Since 2026-12-28 also no Warzone under GAMES** (it crashes the Kronos client). In the log: `[cvp] hq home only black ops 7: left out: WZ2` and `GAMES in the middle, 400 wide`.
The two rows above that name Warzone are from before that.

| Test | Status | Result |
|---|---|---|
| Back from the Black Ops 7 menu: only the tile of Black Ops 7, in the middle | ✅ | 2026-12-28 (the user: "Only Black Ops 7 appears", with mouse and controller; log: `left out: WZ2`, 400 wide) |
| ALL GAMES still has Warzone (don't open it) | ✅ | 2026-12-28 (the user) |

## Scorestreak box at the lightning

**The problem:** the scorestreak box floated far left of the weapon circle and above the end of its lightning. Our code already
tried to place it, but moved another part (the carried bomb or flag icon of Multiplayer).

**The fix:** we move the real box 34 to the right and 20 down: half the gap, its middle at the lightning's height. In the log:
`[cvp] ammo in circle: scorestreak box built` and `scorestreak box at the lightning`.

| Test | Status | Result |
|---|---|---|
| Cursed, with a scorestreak: the box is level with the lightning's end, a small gap between them | ✅ | 2026-12-25: "perfect" (the user, screenshot and log), Paradox Junction with Mister Peeks Mayhem |
| It stays there when you switch guns and to the melee weapon | ✅ | 2026-12-29 (the user, on the call) |
| Use the scorestreak and get another one: same place | ✅ | 2026-12-29 (the user, on the call) |
| Standard with the HUD option Off: the box in the game's place | ⬜ | |

## Test tool: open map (doors, power, Pack-a-Punch)

**The idea:** test without playing the map open first. `tools/test_tools`, switches `level.tt_open_doors`, `level.tt_power_on` and
`level.tt_open_pack_a_punch` (all on). It writes `kronos/test_tools/open_map_<map>.json`: a `STATE` line after each step, and every door still closed.
Pack-a-Punch must be off to test a quest.

| Test | Status | Result |
|---|---|---|
| Ashes of the Damned, Cursed: doors open, three generators on, Pack-a-Punch usable | ⬜ | 2026-12-30 (log): three generators on, and the Commando packed. 22 of 28 doors open; the log does not say what the other six are |
| Astra Malorum: doors open, power on, Pack-a-Punch usable | ✅ | 2026-12-30 (log), Mister Peeks Mayhem: 12 of 12 doors, power on, Unbalanced packed |
| Paradox Junction: the same | ✅ | 2026-12-25 (the user and log), Mister Peeks Mayhem: 14 of 14 doors, power on, quest done 9 s after the flag. Two of the four `STATE` lines say `undefined of undefined` for the doors: a fault in the log line, cause unknown |
| Totenreich: the same | ⬜ | |
| Kowakujo: the same | ⬜ | |
| Rex Infernus: the same, after the forge has come down | ⬜ | |
| Astra Malorum: perk machines on | ⬜ | Not in the log |
| Survival: the edge of the area stays closed | ⬜ | |
| Only doors on, Pack-a-Punch and power off: the quest can still be played | ⬜ | |

## Your other gun after packing

**Problem:** in Mister Peeks Mayhem the game often put the melee weapon in your hands while your gun was in the Pack-a-Punch machine.
**Change:** we name your other gun as the last one you held, so the game switches to that one. Log: lines `PAP SWITCH`.
**Not a bug of ours, left as it is:** with gun 1 in the machine, the game shows gun 2 as box I beside the ammo until you have both again (the user's decision, 2026-12-25).

| Test | Result | Notes |
|---|---|---|
| Mister Peeks Mayhem, two guns: pack the 1911, you hold the other gun after the knuckle crack | ✅ | 2026-12-25 (the user and log), second version, twice. First version: the knife once, the Krig C once |
| Pack the other gun: you hold the 1911 | ✅ | 2026-12-25 (log), first version. The 1911 is first in the game's list, so it came without our fix too |
| Pack the melee weapon: you hold a gun, and can pick the melee weapon up | ✅ | 2026-12-29 (the user, on the call), Mister Peeks Mayhem on Astra Malorum |
| Only one gun: pack it, nothing gets stuck | ✅ | 2026-12-29 (the user on the call, and log), Astra Malorum: the game gave the melee weapon, and the 1911 came back. Also with a second gun: a BO6 shotgun and the map's Wonder Weapon, each time the other one was in the hands |
| Akimbo 1911 held as one pistol (select fire): the other gun, and no second 1911 | ⬜ | The older fix in the same file. No second 1911: 2026-12-29 (the user on the call, and log), Astra Malorum. With another gun to hold not tried yet |
| Another mode, normal machine: the gun stays in the hands | ✅ | 2026-12-29 (log), Cursed on Astra Malorum: Unbalanced was upgraded in the hands, up to level 3. Our code does nothing there |

## Ultra gun in the Mystery Box

**The idea:** Totenreich, Kowakujo and Rex Infernus have ultra guns that only come from the Mystery Box. The first three maps get one
each from Black Ops 6: XM4 on Ashes of the Damned (Commando, Pack-a-Punched Predator), Maelstrom on Astra Malorum (Unbalanced, Patch Pending),
Krig C on Paradox Junction (Galil's Wrath, Lamentation II). Only with Kronos's Carry Forward on.

**So far:** all three guns tested (build 9); left are the side cases below. The game multiplies a legendary gun's damage by 4 and an
ultra one's by 5; we multiply ours once more, by 2 (`level.cvp_ultra_damage_commando`, `_unbalanced`, `_galils_wrath`), for about 2.5 times legendary (the user's decision, 2026-12-22; it was 2.5 for about 3 times until then). In the log: lines with `ULTRA`; names in `poi_reg.log`, lines `[cvp] ultra gun names:`.
The test tool writes the odds of our roll in `test_tools/odds_<map>.json` (3000 rolls per round).
The test tool writes the damage of every gun in `test_tools/damage_<map>.json`.

| Test | Status | Result |
|---|---|---|
| Every spin gives a gun the screen calls XM4 (test tool) | ✅ | 2026-12-21: XM4, red light and red outline in the box |
| Its rarity on the HUD is ultra after the pickup | ✅ | 2026-12-21: red, log says rarity 5 |
| No attachments and no camo, with an XM4 Zombie Build saved | ✅ | 2026-12-21, in the hand |
| The plain gun already in the box, not the Zombie Build | ✅ | 2026-12-21, build 3 |
| A normal BO6 gun from the box still has your Zombie Build | ✅ | 2026-12-21 (the user) |
| Swapped for another gun it lies on the ground, picked up again still ultra and at its Pack-a-Punch level | ✅ | 2026-12-21, build 4 (screenshot and log): at a wallbuy and for a gun on the ground |
| Swapped while Pack-a-Punched: keeps its camo on the ground | ✅ | 2026-12-21, build 5 (the user) |
| Carrying it, a normal XM4 is picked up: ours lies on the ground, and the other way round | ✅ | 2026-12-21, build 5 (the user and log) |
| Holding a normal XM4, the box still gives the Commando; taking it drops the XM4 | ✅ | 2026-12-21, build 6 (the user and log) |
| In the prompt: called Commando, Pack-a-Punched Predator, no attachments (box, knocked out of it, ground) | ✅ | 2026-12-21, builds 3 and 4 |
| In the hand: called Commando, Pack-a-Punched Predator; a normal XM4 keeps its names (XM4, Xyster Meister) | ✅ | 2026-12-21, build 5 (the user and log) |
| Prompt of the gun is red | ✅ | 2026-12-21, build 3 |
| The box set to BO7 guns only (Kronos): the gun still comes | ✅ | 2026-12-21 |
| The box set to BO6 guns only (Kronos) | ⬜ | Should work the same, from the code |
| Pack-a-Punched: still ultra | ✅ | 2026-12-21 (log): rarity 5 at levels 1, 2 and 3 |
| Mister Peeks Mayhem, Pack-a-Punch machine, Paradox Junction: the Krig C floats in it with a red outline, is picked up as Lamentation II, stays in the hands and is ultra, level 1 | ✅ | 2026-12-25 (the user and log). Before the fix the gun was lost (the user and log, 2026-12-25). Log: lines `ULTRA machine` |
| The same for levels 2 and 3 | ✅ | 2026-12-25 (the user and log), level 4 too |
| The same with Unbalanced (Astra Malorum), level 1 | ✅ | 2026-12-30 (log): picked up from the machine as Patch Pending, still ultra (rarity 5) |
| The same with the Commando (Ashes of the Damned) | ⬜ | |
| Mister Peeks Mayhem: a normal, legendary Krig C from the machine stays legendary | ⬜ | |
| Mister Peeks Mayhem: Fully Packed on the ultra gun | ✅ | 2026-12-25 (menu log): Lamentation II |
| Mister Peeks Mayhem: another gun packed while the ultra one is held Pack-a-Punched: ours is still there or on the ground | ✅ | 2026-12-25 (the user and log): the 1911 packed twice, the Krig C stayed. The game shortly switched to the melee weapon, see "The two ways the Pack-a-Punch machine works" in `NOTES.md` |
| Normal machine (not Mister Peeks Mayhem): the ultra Commando at levels 1, 2 and 3 | ✅ | 2026-12-21 (the user measured its damage at each level). 2026-12-30 (log), Cursed: level 1, Predator, still ultra (rarity 5) |
| Normal machine: Unbalanced | ✅ | 2026-12-29 (log), Cursed on Astra Malorum: upgraded in the hands up to level 3. At level 1 it is called Patch Pending and is still ultra (rarity 5) |
| Normal machine: the ultra Krig C | ⬜ | Should work the same: the gun is swapped in the hands and our machine fix does nothing there |
| Knocked out of the box: plain, and ultra after the pickup | ✅ | 2026-12-21, build 2 (screenshot and log) |
| Unbalanced: how it looks in the box and on the ground | ✅ | 2026-12-29 (the user on the call), Astra Malorum: right in both, without attachments |
| The Commando: how it looks in the box and on the ground | ⬜ | |
| Carry Forward off: the box as before | ✅ | 2026-12-21, standard, Paradox Junction (the user and log): "not in the game (Carry Forward off?)", normal box. 2026-12-29 (the user on the call, and log), Cursed on Totenreich: three BO7 weapons, each with its Zombie Build |
| Odds of 3, 4 and 5%: 3000 rolls per round give about 90 (rounds 1 to 15), 120 (16 to 35), 150 (from 36). Switch `tt_test_ultra_odds` | ✅ | 2026-12-29 (test tool), Paradox Junction: 2.76% (248 of 9000), 3.91% (352 of 9000), 5.30% (318 of 6000). 2026-12-30, Astra Malorum: 3.02% (272), 3.98% (358), 4.72% (283). Ashes of the Damned: 2.97% (267), 3.94% (355), 5.10% (306) |
| The same roll with the old odds of 1, 2 and 3% | ✅ | 2026-12-21, build 10, Astra Malorum and Paradox Junction (test tool): 1.04% (187 of 18000), 1.99% (359 of 18000), 2.85% (342 of 12000) |
| Wonderbar and Crate Power: Wonderbar gives a Wonder Weapon, Crate Power gives the gun Pack-a-Punched (Predator) | ✅ | 2026-12-21, build 10 (the user) |
| Respin Cycle on the ultra gun: the re-spin gives the same rarity or higher | ✅ | 2026-12-21 (the user): gave a blue gun. The game does the same with a Wonder Weapon from the box (seen by the user without the mod), so left as it is (the user's decision) |
| Directed, Cursed, Mister Peeks Mayhem and Starting Room: it runs; Survival and Cursed Survival: it does not | ✅ | 2026-12-21, build 10 (the user and logs): Directed on Astra Malorum, Cursed on Ashes of the Damned, Mister Peeks Mayhem and Starting Room on Paradox Junction all gave it; Survival on Ashes of the Damned had no ultra part. Cursed Survival by the user only (its log was not rewritten) |
| A saved match resumed with the ultra gun in hand: still there and ultra | ✅ | 2026-12-21 (the user): Kronos gives every BO6 gun back invisible after a resume, ours too. A Kronos issue, not ours |
| A quest or Easter egg finished with the ultra gun in hand: its reward works | ✅ | 2026-12-21 (the user): the bear quest on Ashes of the Damned gave the Commando back and its reward worked |
| Damage per hit: legendary XM4, Commando, Predator on Ashes of the Damned | ✅ | 2026-12-21, build 7 with x6 (the user and log): about 7.2 times a legendary one, too strong. Numbers in `docs/NOTES.md` |
| Damage per hit of an ultra gun of a later map, to compare | ✅ | 2026-12-21, build 7: the ultra MP40 of Totenreich, about 1.9 times a legendary MP40 |
| A normal XM4 does the damage it always did | ✅ | 2026-12-21, build 7 (log): exactly the game's x4 on a body hit |
| Commando with x2: critical hits about 1340 and 11230 (Pack-a-Punch 0 and 3, all perks) | ⬜ | Build 11, 2026-12-22 |
| Commando with x2.5: critical hits about 1680, 3510, 7020, 14040 (Pack-a-Punch 0 to 3, all perks) | ✅ | 2026-12-21, build 9 (the user and log): 1678 and 14036, 3.0 times the legendary XM4 |
| Astra Malorum: the box gives the Maelstrom, red, no attachments, called Unbalanced, Pack-a-Punched Patch Pending | ✅ | 2026-12-21, build 9 (the user) |
| Astra Malorum, with x2.5: it does about 3 times a legendary Maelstrom, which keeps its own damage | ✅ | Build 9 (the user and log): critical hits 378 and 6292 per pellet at Pack-a-Punch 0 and 3; the same numbers as the XM4, so 3 times by calculation. Kept as it is (the user, 2026-12-21) |
| Paradox Junction: the box gives the Krig C, red, no attachments, called Galil's Wrath, Pack-a-Punched Lamentation II | ✅ | 2026-12-21, build 9 (log): attachments taken off, both names |
| Paradox Junction, with x2.5: it does about 3 times a legendary Krig C, which keeps its own damage | ✅ | Build 9 (the user and log): critical hits 2162 and 18513 at Pack-a-Punch 0 and 3; 3 times by calculation |
| Paradox Junction: still there and still ultra after travelling to the other time | ✅ | 2026-12-21, build 9 (the user) |
| Both: swapped for another gun it lies on the ground, picked up again still ultra | ✅ | Paradox Junction: three times, still Lamentation II (log, 2026-12-21); Astra Malorum (the user, 2026-12-21) |

## Der Wunderfizz at round 25

**The problem:** Der Wunderfizz came at round 20, or much earlier: as soon as you had bought 4 perks alone, 5 with two players.

**The fix:** it comes at round 25, as in BO6, and bought perks don't matter. Always in Cursed; in standard and (since 2026-12-26) Starting Room with the option
"Wunderfizz - CVP rework in Standard". Every other mode is left as it is.

Tests marked "test build" use an installed copy set to round 5, so nobody has to play 25 rounds each time.

| Test | Status | Result |
|---|---|---|
| Cursed, test build: four perks bought before round 5, and no machine and no sound yet | ✅ | 5 perks bought, nothing came (user and log, Astra Malorum, 2026-12-21) |
| Cursed, test build: as round 5 begins, sound, effect and machine come together, and it sells perks | ✅ | Came in round 5 (user and log, Astra Malorum, 2026-12-21) |
| The option: still On after the game was closed and started again | ✅ | Menu log, 2026-12-21 |
| The option: third row, Off at first, the other two as they were; with a controller too | ✅ | 2026-12-29 (the user, on the call): third of four rows, with a controller |
| Standard, option Off: four perks bring the machine at once | ✅ | User, 2026-12-21; the next match wrote over its log |
| Standard, option On, test build: four perks don't, round 5 does | ✅ | 5 perks bought, came in round 5 (user and log, Astra Malorum, 2026-12-21) |
| Standard, option On, with the real setting: the machine at round 25 | ✅ | Came in round 25 (user and log, Totenreich, 2026-12-21) |
| Cursed with the real setting: nothing at round 20, the machine at round 25 | ✅ | 2026-12-26 (log), Paradox Junction: there at round 25, with 3 perks bought |
| Resume a Cursed match saved between round 20 and 24: no machine before round 25 | ⬜ | |
| Rex Infernus, test build: Deadshot stays until the machine takes its place | ✅ | Cursed: 6 perks bought, came in round 5 (user and log, 2026-12-21) |
| Rex Infernus: the boss rush before round 25 has its machine | ✅ | Standard, option On: the boss rush brought it in round 1 (user and log, 2026-12-21) |
| Survival, Cursed Survival, Mister Peeks Mayhem, Directed with the option On: the machine stands from the start | ⬜ | |
| Starting Room, option On: the log says `WUNDERFIZZ limits, ours: waits=1 round=25` | ✅ | 2026-12-29 (log), Ashes of the Damned |
| Starting Room, option Off: the limits stay the game's (round 20) | ✅ | 2026-12-21 (log) |
| Rogue Run, option On: the limits stay the game's | ⬜ | |
| Co-op: the host's option counts | ⬜ | |

## Paradox Junction Wonder Weapon quest

**The problem:** you could get the map's Wonder Weapon from the Mystery Box, but its upgrade never
started. The upgrade waits until the game marks the weapon quest as done, and that only happened when
you built the weapon yourself.

**The fix, first version:** as soon as a player held the Wonder Weapon, the mod finished the whole weapon quest. That
worked, but nobody could build a second weapon at the workbench any more.

**The fix now:** holding the Wonder Weapon only starts the upgrade. The parts and the workbench keep working, so you
or a friend can still build one. When the third special zombie of the upgrade dies, the workbench switches from building
to upgrading, and parts left on it are gone. Directed is left as it is.

| Test | Status | Result |
|---|---|---|
| Box weapon in hand: the workbench still takes parts | ✅ | 3 parts lay on it at the switch (log, standard, 2026-12-21) |
| The special zombies come two rounds later, one per round (future Nuketown) | ✅ | All three came and charged the workbench (log, standard, 2026-12-21) |
| Build a second weapon before the third special zombie dies, then upgrade | ⬜ | |
| Don't build: after the third special zombie the workbench stops building and parts on it are gone | ✅ | Switched within a second of the third one, building off, 3 parts cleared (log, standard, 2026-12-21) |
| The weapon can be upgraded after that | ✅ | Upgraded weapon picked up 31 seconds later, then Pack-a-Punched (log, standard, 2026-12-21) |
| Collect all four parts, don't build, kill the third special zombie: the upgrade still works | ✅ | The same match: all parts were found, the mod switched building off itself (log, 2026-12-21) |
| Mannequin head Easter egg (past Nuketown, soul box): opens after building or the third special zombie | ⬜ | Worked in the first version, up to its reward (user, 2026-12-21) |
| Alchemy, cooking / bunker and scarf Easter eggs, the same | ⬜ | |
| Save and continue the match between the special zombies | ⬜ | |
| Standard mode | ✅ | "The perfect implementation" (user, 2026-12-21) |
| Cursed modes, this version | ✅ | 2026-12-26 (the user and log), Cursed: up to the upgraded weapon, nothing built |
| Directed: the box weapon does not start the upgrade | ⬜ | |
| Co-op: a friend builds one while you kill the special zombies | ⬜ | |
| Co-op: both players can upgrade theirs | ⬜ | |

## Rogue Run without shops

**The problem:** in Rogue Run everything should come from the rewards. The game switches the perk machines
off once, but they switched themselves on again when their area got power, so you could buy perks.
After our fix some machines still showed a box with "needs power", others none (2026-12-28).

**The fix:** the mod closes such a machine again, now with the game's own function, so none shows a box. Only the trash can and the map's traps sell something.

| Test | Status | Result |
|---|---|---|
| Ashes of the Damned: no perk machine sells | ✅ | Confirmed (user, 2026-12-20) |
| Ashes of the Damned: no perk machine shows a box | ✅ | 2026-12-28 (the user, on the call; log: 9 machines closed again) |
| The other maps: no perk machine sells | ⬜ | Kowakujo works: 2026-12-29 (the user on the call, and log), Kowakujo, 3 of its 12 machines tried, no box either. The remaining maps not tried |
| Traps and the trash can still sell | ✅ | 2026-12-29 (the user, on the call), Kowakujo |
| Co-op | ⬜ | |

## Rogue Run power on Ashes

**The problem:** Rogue Run on Ashes of the Damned made you do the power quest first.

**The fix:** the mod finishes the power quest at the start, so all three generators are on. In the first test
the three power switches still looked off and could be used, so the mod now flips those too.

| Test | Status | Result |
|---|---|---|
| All three generators are on from the start | ✅ | 3 of 3 (log, 2026-12-20) |
| The three power switches look flipped and can't be used, about 10 seconds in | ✅ | The user, on the call of 2026-12-29: saw the switches flipped on in an earlier test of this change, so not looked at again with 1.0 |
| Co-op | ⬜ | |

## Mission Tracker setting

**The problem:** with Mission Tracker Off in the HUD settings, the quest tracker still showed. The intro at
the start of a match shows it without asking the setting.

**The fix:** the mod keeps the tracker and its pop-up hidden while the setting is Off. In Directed it always stays on.

| Test | Status | Result |
|---|---|---|
| Off: the tracker stays hidden | ✅ | Confirmed (user and log, 2026-12-21) |
| On again: it comes back; Off again: it hides | ✅ | Confirmed (log, 2026-12-21) |
| Directed with the setting Off: the tracker still shows | ✅ | 2026-12-29 (the user on the call, and log), Rex Infernus: `Directed: true, the tracker is left to the game` |

## Zombies Intel

**What we changed:** all Zombies Intel is open in the menus, and none lies on the maps. This is only what the menus show: nothing is saved, and
no reward or XP is given. Since 2026-12-28 it has a switch: [Rewards box and CVP Unlocks](#rewards-box-and-cvp-unlocks).

| Test | Status | Result |
|---|---|---|
| Intel counts and reward boxes in the menus | ✅ | Confirmed (user, 2026-12-20) |
| No intel on the map | ✅ | Confirmed in Mister Peeks Mayhem |

## Zombies lobby menu

**What we changed:** the tabs at the top are gone. SELECT MATCH, WEAPONS, OPERATORS and CAREER are one
list at the top left, and the bumpers no longer change the page. The lobby of a match about to begin has
WEAPONS (grey), OPERATORS and CAREER in the same place.
Since 2026-12-26 (branch `feature/cvp-options-below-challenges`) CVP OPTIONS stands below the challenges instead of below CAREER.

| Test | Status | Result |
|---|---|---|
| CVP OPTIONS below the challenges: the place, on the camos page | ✅ | Confirmed (user, 2026-12-26). A bigger button was tried too; the user prefers this size |
| The other buttons of the list still open their pages | ✅ | Confirmed (user, 2026-12-26) |
| CVP OPTIONS below the challenges: nothing overlaps on the daily page | ✅ | 2026-12-29 (the user, on the call), with a controller |
| CVP OPTIONS opens its page | ✅ | Log, 2026-12-26: opened, and back from it its button was selected |
| Controller: Down from CAREER goes to CVP OPTIONS, Up goes back to CAREER, Down on CVP OPTIONS stays there | ✅ | 2026-12-29 (the user, on the call) |
| The list in the Zombies lobby; Back selects the button you came from | ✅ | Confirmed (user, 2026-12-20) |
| Match lobby: OPERATORS and CAREER open, WEAPONS is grey | ✅ | 2026-12-29 (the user, on the call) |
| The bumpers do nothing on WEAPONS, OPERATORS and CAREER | ✅ | 2026-12-29 (the user, on the call), with a controller |
| Controller: Up on the top button stays there | ✅ | 2026-12-29 (the user, on the call). It went to the player name before |
| Controller: Back from CVP OPTIONS selects CVP OPTIONS | ✅ | 2026-12-29 (the user, on the call) |
| Controller: CAREER opens with its row selected | ✅ | 2026-12-29 (the user on the call, and log) |

## Full player card in both lobbies

**The problem:** in the lobby of a match about to begin, your emblem and calling card lay on top of your level card:
we had made the box smaller, because the main Zombies lobby leaves that space empty.

**The fix:** the main lobby now shows the emblem, calling card, "Online" and "Party is closed" too, and both lobbies
use the game's full height.

| Test | Status | Result |
|---|---|---|
| Match lobby: emblem and calling card, the online lines, the level card, the showcase, nothing on top of each other | ✅ | Confirmed with the first version, same places (user, 2026-12-21) |
| Main Zombies lobby: looks the same as the match lobby, with your own emblem and calling card | ✅ | Confirmed (user, 2026-12-21) |
| Main Zombies lobby: nothing blinks after half a minute, or after coming back from CAREER | ✅ | Confirmed (user, 2026-12-21), the log shows no errors |
| Co-op: a party member's panel in the main lobby | ⬜ | |

## Pistols only after renaming a build

**The problem:** the Cursed loadout shows only pistols, as it should. After you opened the menu of a build (rename,
duplicate, reset), every weapon class was there again.

**The fix:** the mod took that small menu for leaving the weapon list. It now looks at the full screen below it.

| Test | Status | Result |
|---|---|---|
| Cursed loadout: rename a build, go back to the list: still only pistols | ✅ | 2026-12-29 (the user, on the call) |
| The same after duplicate and reset | ✅ | 2026-12-29 (the user, on the call) |

## Ammo stays centred while you fire

**The problem:** with less than 10 bullets left in the magazine the number slid to the middle a moment too late.

**The fix (2026-12-28):** we centre in the same moment the game writes the number, instead of at the next check. In the log: `[cvp] ammo in circle: following 3 of 3 numbers` and `centred as the number changed, digits ...`.

| Test | Status | Result |
|---|---|---|
| Cursed, Aetherium theme: fire from 10 to 9 and on to 0. No slide, and the number never disappears | ✅ | 2026-12-28 (the user on the call, and log), Cursed Survival on Paradox Junction, 1911 held as one pistol. The first version did not attach |
| Reload: back to two digits without a slide | ✅ | 2026-12-28 (the user on the call: everything works fine; log) |
| A gun with 100 bullets or more: from 100 to 99 | ✅ | 2026-12-28 (the user on the call, and log): changes at once, no slide. Its place with three digits is fine for the user too |
| Akimbo guns: fire until both are under 10. Nothing moves | ✅ | 2026-12-28 (the user on the call, and log), standard on Paradox Junction, 1911: same place under 10 and through the reload. The version before moved both numbers |
| Akimbo guns, select fire to one gun and back: the numbers disappear for a moment, no slide | ✅ | 2026-12-28 (the user on the call), 1911. The version before slid: the weapon's name does not change there. That was with half a second |
| The same, now 0.25 seconds: still no slide, and is it the right time? | ✅ | 2026-12-28 (the user on the call: everything works fine; log) |
| The same two with akimbo guns other than the 1911 | ✅ | 2026-12-28 (the user on the call, and log): an akimbo SMG (`sat_sm_bear`), standard on Paradox Junction |
| Akimbo guns with three digits (101 and 101): in the middle, and nothing moves when it goes down | ✅ | 2026-12-28 (the user on the call, and log): perfect. The version before stood 12 too far right (screenshot) |
| Co-op: your own ammo count | ⬜ | |

## Ammo hides at a weapon switch

**The problem:** the ammo count is centred in the weapon circle for each gun. After a switch to a gun with another number of digits you saw it jump to the left or right.

**The fix (2026-12-28):** at a switch the numbers disappear for half a second, get their new place, and fade in. Setting: `SECONDS_HIDDEN_AT_SWITCH`. In the log:
`[cvp] ammo in circle: numbers hidden at the switch to ..., own alpha 1.00` and `numbers back after the switch, alpha 1.00`, each once. Offline: all checks pass.

| Test | Status | Result |
|---|---|---|
| Cursed, Aetherium theme: switch between two guns, one of them akimbo. The numbers disappear, come back, and don't jump | ✅ | 2026-12-29 (the user on the call, and log), Cursed on Totenreich: 1911 made akimbo by the Pack-a-Punch, and an assault rifle |
| Is half a second right, or longer (up to 1 second)? | ✅ | 2026-12-29 (the user, on the call): saw the half second and asked for no change |
| Switch very quickly many times, then wait: the numbers are back | ✅ | 2026-12-29 (the user, on the call) |
| The ammo mod icon and the Pack-a-Punch tier don't blink | ✅ | 2026-12-29 (the user, on the call): both stay, and change to those of the new weapon |
| Gun to melee weapon and back: the melee weapon keeps its icon, the numbers come back with the gun | ✅ | 2026-12-29 (the user, on the call) |
| Fire, reload, buy ammo: the numbers stay | ✅ | 2026-12-29 (the user, on the call) |
| Throw a grenade, hit with the melee button, drink a perk, use a GobbleGum: the numbers are back afterwards | ✅ | 2026-12-29 (the user, on the call): "everything seems fine" |
| Go down and get up: the numbers are back | ✅ | 2026-12-29 (the user, on the call) |
| Die and respawn: the numbers are back | ⬜ | |
| Another HUD theme during a match: the game's own ammo count, no hiding | ✅ | 2026-12-29 (the user on the call, and log), Cursed on Totenreich: the standard theme and back to Aetherium, in the same match. Our HUD put the game's parts back, no errors |

## Operator order

**What we changed:** on the operator screen Nick Cage is beside Doom Slayer, and Hunter Killer is last.

| Test | Status | Result |
|---|---|---|
| Both are in their new places | ✅ | 2026-12-29 (the user, on the call) |

## HUD option in Starting Room

**What we changed:** Starting Room now follows the option "HUD - CVP rework in Standard", as Rogue Run does.
The armor option never touches it.

| Test | Status | Result |
|---|---|---|
| Option On: our HUD (area name, ammo in the weapon circle) | ✅ | 2026-12-29 (the user on the call, and log), Ashes of the Damned |
| Option Off: the game's own HUD | ✅ | 2026-12-29 (the user on the call, and log), Kowakujo with the Aetherium theme: the game's compass, gun picture and score feed |

## Start without an armor vest

**What we changed:** in the Cursed modes you start without a vest and buy level 1, 2 and 3 at the armor walls.
Standard and Survival do the same with the option "Armor - CVP rework in Standard".

| Test | Status | Result |
|---|---|---|
| Cursed: no vest at the start, buy level 1, 2 and 3 | ✅ | 2500, 5000 and 10000 Essence (log) |
| Standard and Survival with the option On | ✅ | Confirmed (user and logs, 2026-12-18) |
| Cursed Survival: buy armor | ✅ | 2026-12-29 (the user on the call, and log), Vandorn Farm: no vest at the start, level 1 for 2500 |
| Die and respawn | ⬜ | |
| Continue a saved match: your vest is as you left it | ✅ | 2026-12-29 (the user on the call, and log), Cursed on Totenreich: level 3 with full armor after a restart of the game, and the wall sells the next one |
| Co-op | ⬜ | See CVP OPTIONS in co-op |

## Self-revive icon

**What we changed:** the self-revive icon sits on your character portrait instead of beside the armor plates.

| Test | Status | Result |
|---|---|---|
| The icon is on the portrait | ✅ | Confirmed in-game |
| Use it, then buy a second one: the icon comes back | ✅ | 2026-12-29 (the user, on the call) |

## CVP OPTIONS in co-op

**How it should work:** the host's options count for the whole match. We are not sure that the HUD option
reaches the other players' screens.

| Test | Status | Result |
|---|---|---|
| Armor option On at the host: every player starts without a vest | ⬜ | |
| HUD option On at the host: the other players see our HUD too | ⬜ | May fail |

## Without the Cursed Reimagined code

**What changed (2026-12-22):** the mod no longer waits for or works around Cursed Reimagined (the user's decision: it was only a
reference). Our weapon hook and our start without armor now go in 10 frames earlier.

| Test | Status | Result |
|---|---|---|
| Cursed: your own pistol and melee at the start, with their Zombie Builds | ✅ | 2026-12-26 (log): both with their Zombie Build |
| Cursed: no vest at the start; the wall sells level I | ✅ | 2026-12-26 (the user and log) |
| A weapon picked up from the ground gets your Zombie Build | ✅ | 2026-12-26 (log): five weapons with their build and camo |

## Files sorted by feature

**What changed (2026-12-22, 2026-12-26):** the files lie in one folder per feature (`src/`), with clear names, and `scripts/` and `ui/` where a
feature has both. The main script is split in five, the armor script in nine, the Smoke Grenade and box Wonder Weapons scripts in three each. Nothing should work differently.

**Checked without the game (2026-12-26):** all 35 scripts compile, every call between them has its function, and the 31 offline Lua tests pass
(763 checks). Compared line by line with `main`: only names, comments and the few lines that connect the split files differ. Only the game
links the scripts together, and the UI files now load in another order (by name), so one match per mode and one look through the menus is needed.

| Test | Status | Result |
|---|---|---|
| Cursed: the match loads; own pistol and melee, no vest, our HUD (also covers the section above) | ✅ | 2026-12-26 (the user and log), Paradox Junction, a match to round 25 |
| Cursed: buy armor level 1, 2 and 3 at the wallbuy: 2500, 5000 and 10000; the title "Level I Armor Vest" first; chalk blue, purple, orange; plates on the HUD only once you own a vest | ✅ | 2026-12-26 (the user and log): 2500, 5000, 10000, then the game's gold vest for 45000; title at two walls, all four walls change their look, plates only after the first vest |
| Menus: the lobby list, CVP OPTIONS, weapon and operator tabs, camos, map order, Intel, no double XP tokens (also on the loading screen) | ✅ | 2026-12-26 (the user and log): every part started, none reported an error |
| Smoke Grenade: buy it at the workbench; it also drops from zombies | ✅ | 2026-12-26 (the user and log): bought for 250, and 3 of 13 common tacticals became smoke |
| Paradox Junction, Cursed: hold its Wonder Weapon from the box; two rounds later the special zombies come (the log says "stage 1"); after the third one the workbench upgrades ("stage 2") | ✅ | 2026-12-26 (the user and log): stage 1 at the pickup, three special zombies, stage 2, upgraded weapon 26 seconds later |
| Cursed: the log says "BOX weapon list: the standard one now" | ✅ | 2026-12-26 (log) |
| Mister Peeks Mayhem: also your own lethal and tactical | ✅ | 2026-12-26 (the user and log), Ashes of the Damned: Molotov and Smoke Grenade from the loadout |
| Standard, only the HUD option On: our HUD, a vest at the start, Der Wunderfizz at the game's round | ✅ | 2026-12-26 (the user and log), Totenreich: vest level 1 kept, limits stay the game's (round 20, 3 perks) |
| Standard, HUD option Off: the game's own HUD | ✅ | 2026-12-26 (the user and log), Astra Malorum: the game's own HUD and score feed |
| Standard, armor option On: no vest, the wall sells level I | ✅ | 2026-12-26 (the user and log), the same match, with the Wunderfizz option On: vest taken, level 1 for 2500, limits ours (round 25). It starts the armor files from another place than Cursed does |
| Rogue Run: all upgrades, no perk machine sells | ✅ | 2026-12-26 (the user and log), Ashes of the Damned: 8 of 8 upgrades, 3 of 3 generators on, every perk machine that came on was switched off again |

## Template for a new section

```markdown
## Name of the feature

**The problem:** what went wrong, in one or two sentences.

**The fix:** what the mod does now.

| Test | Status | Result |
|---|---|---|
| What to do and what you should see | ⬜ | |
```
