# Tests

These tests run our menu and HUD files (Lua) without the game. `check.ps1` in the main folder runs them all, together with the
checks of the game scripts:

```powershell
powershell -ExecutionPolicy Bypass -File .\check.ps1
```

It takes about 20 seconds. The last line must be `ALL CHECKS PASSED`. For one file while you work on it: `.\check.ps1 -Only weapon_tabs`.

It needs Kronos (for its script compiler) and OBS Studio (for its Lua 5.1). Installed somewhere else? See the top of `check.ps1`.

## How a test works

- `test_<name>.lua` tests `cursed_vanilla_plus_<name>_post.lua`. Rename both together: a test without its file fails.
- A test builds a small stand-in for the game: a few widgets, a clock, the settings it needs. Then it loads our file and looks at what
  our file did to them.
- `check.ps1` gives it `MOD_FILE` (our built file) and `OUT_FILE` (where the results go). Every check writes a line with `PASS` or `FAIL`.
- `bo6_zombie_builds_example.json` holds BO6 Zombie Builds as Kronos saves them, for the tests that read them.

## What they cannot tell

The stand-in does only what we know about the game. So a passed test means "our file does what we meant", not "the game accepts it".
The game scripts (GSC) have no such tests: `check.ps1` compiles them and checks that every function of ours they call exists. How it plays is
tested in a match: `docs/TESTING.md`.
