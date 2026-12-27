---
name: release
description: Make a public release of Cursed Vanilla Plus - version, zip, GitHub release.
disable-model-invocation: true
---

# Release a version

Everything here becomes public. Ask the user before steps 5 and 6, each time.

1. **Is it ready?** On an up-to-date `main` without open changes: the `check-mod` skill passes, and nothing important in `docs/TESTING.md` is still ⬜ or ❌. List what is and let the user decide.

2. **Version and text.** Agree on the number with the user. Set `version` in `src/mod.json`, and read its `description`: players see it in the launcher, so it must fit what the mod does now.

3. **Release notes**, from `docs/FEATURES.md` and the pull requests since the last release: what players notice, in plain words. Say what it needs (Kronos; Carry Forward for the ultra guns) and how to install it (README, "Install").

4. **Zip:** `powershell -ExecutionPolicy Bypass -File .\build.ps1 -Zip` makes `build/cursed_vanilla_plus.zip`. Look inside: `mod.json`, `scripts/`, `lua/` and `images/` in one folder `cursed_vanilla_plus`, nothing else.
   Let the user install that zip and start one Cursed match, instead of a deploy.

5. **Commit the version, and push** through a pull request, once the user agrees.

6. **Publish**, once the user has seen the notes and agrees:

   ```powershell
   gh release create v<version> build/cursed_vanilla_plus.zip --title "Cursed Vanilla Plus <version>" --notes-file <notes file>
   ```

7. Check the release page and download the zip once.
