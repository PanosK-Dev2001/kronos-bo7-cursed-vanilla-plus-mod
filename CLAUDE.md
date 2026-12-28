# Cursed Vanilla Plus: project guide

A Black Ops 7 Zombies mod for the Kronos offline client: game scripts (GSC) for the matches, Lua for the menus and the HUD.
It improves the normal Cursed modes. Four lobby options bring parts of it to other modes, and some fixes work in every Zombies mode.
**Which mode gets what is the user's decision:** look it up in `docs/DECISIONS.md` before you change a feature, and write new decisions there.

## Commands

| Command | Does |
|---|---|
| `powershell -ExecutionPolicy Bypass -File .\check.ps1` | Checks everything without the game, in about 20 seconds. The last line must be `ALL CHECKS PASSED` |
| `powershell -ExecutionPolicy Bypass -File .\deploy.ps1` | Builds the mod and copies it into the game |
| `powershell -ExecutionPolicy Bypass -File .\build.ps1 -Zip` | Builds `build/cursed_vanilla_plus`, and a zip of it. Never edit in `build/` |

Step by step, in `.claude/skills/`: `add-feature`, `check-mod`, `deploy-and-read-logs`, `open-pull-request` (with a style review by a sub-agent), `release`.

## Where to look

| Doc | Read it for |
|---|---|
| `src/README.md` | The map: one folder per feature, the naming rules, where something new goes. Each folder has its own README: update it with the code |
| `docs/DECISIONS.md` | Which mode gets what, and what must stay as it is |
| `docs/CODE_GUIDE.md` | What all files share: timeline of a match, variables, the rules any rewrite must keep |
| `docs/NOTES.md` | Engine facts we proved: hooks, loadout fields, Zombie Builds, weapon names, where the public game scripts are |
| `docs/game/` | How the game itself works: perks, augments, GobbleGums, relics, quests. Start with `WHAT_TOUCHES_WHAT.md` |
| `docs/TESTING.md` | What is tested in the game and what is not. `tests/README.md`: the tests without the game |
| `docs/FEATURES.md` | Every change in one line, for players |
| `tools/README.md` | The test tools: which switch does what, and where the results are |
| `docs/DEVLOG.md` | How we got here, and every pitfall we hit |
| `openspec/` | Specs per feature, and the archived plans. Larger features start with a plan here |

## How we work

- **Start every iteration's message with a short overview:** what we changed and how, naming the real thing we use, and what we want to learn.
  Too vague: "I'm trying to get level 1 armor working." Right: "The wall seems to pick its colour from the vest number the game sends to the HUD.
  I changed that number to 2 after you buy level 1, to see if the wall turns purple."
- **After every change or fix, explain it:** what was wrong, why, and how the change solves it. Plain words, real names.
- **Investigate first, build in small steps.** The game's own scripts are not on disk. Prove an engine fact in the game first (diagnostic tool or debug log), then build on it.
- **The user tests in the game, Claude reads the logs.**
- **Before changing a game mechanic** (points, power-ups, GobbleGums, weapons, perks...), look it up in `docs/game/WHAT_TOUCHES_WHAT.md` and search the public game scripts for every
  quest and Easter egg that uses the same function, callback or field. Say in the design what you checked, test one such case, and write what you learn into `docs/game/`.
  Why: our melee Essence change once broke the Ashes of the Damned bear quest reward, unnoticed until a test.
- **Ask before** changing behaviour or settings, and before every push: the repo is public.
- **Use the real map names, never the codenames,** in messages, test steps and docs. A codename only stands in the name of a file, script or field, with the real name beside it.
  `zm_sat_...`: `firefly` = Ashes of the Damned, `ruby` = Astra Malorum, `mantis` = Paradox Junction, `locust` = Totenreich, `hornet` = Kowakujo, `scarab` = Rex Infernus.

## Readable code

- Someone who plays Black Ops 7 and knows basic coding must understand every name. `snake_case`, full words, the players' own words.
- **No bare numbers** that need explaining, and **no bare hashes**. Settings: `src/core/scripts/cursed_vanilla_plus_settings.gsc`. Other constants: in the `start()` of the file (GSC, `level.cvp_...`)
  or `UPPER_CASE` at its top (Lua). A name of the game that is only a hash gets a label: `level.GAME_BOX_WEAPON_LIST`
  from `src/core/scripts/game_names.gsc` (GSC), `GAME_NAMES.<label>` from `src/core/ui/shared_game_names.lua` (Lua). `build.ps1` fills them in. See `src/README.md`, "Names of the game".

## GSC rules learned the hard way

- No dynamic field access (`self.( name )` is not GSC): write each field out. Avoid `struct` as a name.
- Wrap callbacks and hooks, never replace them: save the previous function, call it, and pass through when not acting.
- Only use builtins already seen compiling in Cursed Reimagined, Vega or Kronos's scripts; when unsure, grep those first.
- Weapon names compare as strings: `weapon.basename == "sat_pi_alcor_mp"`. Zombie Build lookups need the `_mp` suffix.
- Never start a name with `function_` or `var_`: the compiler takes it for a hashed name. Check with `acts.exe gscd -a`.
- A function read with `utility::getsharedfunc` goes into a `level.` field, not a local variable: in a waiting loop the local read as "not a function".

## This PC

- Game: `D:\Games\Kronos BO7\cod25\kronos\`, mods in `mods\`, which are on in `mods.json`. Our folder there is `cursed_vanilla_plus`: Kronos remembers "on" by that name, so avoid renaming it.
- Read-only references, for learning (no license): `mods\cursed_reimagined\`, `mods\vega_menu\`, Kronos's `custom_scripts\`.
- Working files are CRLF: scripted edits must handle both line endings. No Python or Node; Perl works.
- PowerShell 5.1: no `&&`; `robocopy` exit code 1 means success. Commit with `git commit -F <file>`: a message with quotes gets split.
- `git` and `gh` are in `C:\Program Files\Git\cmd` and `C:\Program Files\GitHub CLI`. The commit identity is set in the repo, and pushing works without a password.
