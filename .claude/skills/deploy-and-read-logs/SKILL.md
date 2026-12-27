---
name: deploy-and-read-logs
description: Put Cursed Vanilla Plus into the game, give the user test steps, and read the debug logs of their match. Use when a change is ready to test in the game, or when the user says they played, tested, or saw something go wrong.
---

# Deploy, test in the game, read the logs

## 1. Deploy

Run the `check-mod` skill first. Then:

```powershell
powershell -ExecutionPolicy Bypass -File .\deploy.ps1
```

It also clears the compiled scripts, so Kronos makes new ones. Extra tools, only when the test needs them:

| Option | Adds |
|---|---|
| `-TestTools` | `tools/test_tools`: Wonder Weapons and ultra guns from the box, Essence, salvage, damage, a count of drops, open map (doors, power, Pack-a-Punch). Switches at the top of `test_tools.gsc`, all explained in `tools/README.md` |
| `-UiInspector` | `tools/ui_inspector`: logs HUD and menu parts |
| `-Diag`, `-MenuDiag`, `-ArmorDiag` | Older diagnostics. Never on together with the mod for the last two |

## 2. Give the user test steps

Numbered, and complete:

- **Close the game completely first:** it keeps Lua files loaded.
- Which mods are on in the launcher, which loadout, which mode and map (its real name).
- What to do, and what they should see.
- One mode per test: every mode has one log, and the next match in it writes over it.

## 3. Read the logs

| Log | Where, under `D:\Games\Kronos BO7\cod25\` |
|---|---|
| A match | `kronos\cursed_vanilla_plus\debug_<mode>.json` |
| A match resumed from a save | `kronos\cursed_vanilla_plus\debug_<mode>_resumed.json` |
| Menus and HUD | `poi_reg.log`, the lines with `[cvp]`. Written anew at every game start |
| Test tools | `kronos\test_tools\` |

- Only the keys `l000` to `l<count-1>` belong to the last match. Older ones can linger above them.
- Check the time of the file: is it really the match the user means?
- What each line means: `docs/CODE_GUIDE.md`, "Debug log format".

## 4. Write it down

Put every result in `docs/TESTING.md`, with the date and where it came from (the user, the log, or both). New engine facts go in `docs/NOTES.md`.
