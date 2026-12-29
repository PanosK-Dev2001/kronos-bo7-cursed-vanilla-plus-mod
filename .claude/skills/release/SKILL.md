---
name: release
description: Make a public release of Cursed Vanilla Plus - version, zip, GitHub release, Kronos Workshop.
disable-model-invocation: true
---

# Release a version

Everything here becomes public. Ask the user before steps 5, 6 and 8, each time.
The rules of the Workshop: https://github.com/Divity/kronos-data/wiki. Read them again before each release, they may have changed.

1. **Is it ready?** On an up-to-date `main` without open changes: the `check-mod` skill passes, and nothing important in `docs/TESTING.md` is still ⬜ or ❌. List what is and let the user decide.

2. **Version and text.** Agree on the number with the user. Set `version` in `src/mod.json`, and read its `description`: it goes into our Workshop entry (step 8), so it must fit what the mod does now. The launcher keeps only 599 characters and cuts off the rest (`check.ps1` looks at this), so it names the changes and the release notes explain them. The most important sentence comes first. The Library shows only the name.

3. **Release notes** in `docs/release_notes/<version>.md`: every change one by one, and for each fix whether Black Ops 7 or Kronos caused it. From `docs/FEATURES.md` and the pull requests since the last release: what players notice, in plain words. Say what it needs (Kronos; Carry Forward for the ultra guns) and how to install it (README, "Install").

4. **Zip:** `powershell -ExecutionPolicy Bypass -File .\build.ps1 -Zip` makes `build/cursed_vanilla_plus.zip`. Look inside: `mod.json`, `scripts/`, `lua/` and `images/` in one folder `cursed_vanilla_plus`, nothing else.
   Let the user install that zip and start one Cursed match, instead of a deploy.

5. **Commit the version, and push** through a pull request, once the user agrees.

6. **Publish**, once the user has seen the notes and agrees. The Workshop downloads every file by itself, so the release gets them all beside the zip,
   and the cover image. No two files of the mod may have the same name: a release has no folders.

   ```powershell
   $files = (Get-ChildItem build\cursed_vanilla_plus -Recurse -File).FullName
   gh release create v<version> build/cursed_vanilla_plus.zip docs/images/cursed_vanilla_plus_cover.png $files --title "Cursed Vanilla Plus <version>" --notes-file docs/release_notes/<version>.md
   ```

7. Check the release page: all files are there. Download the zip once.

8. **Workshop:** fork `Divity/kronos-data`, add our entry to its `index.json`, and open a pull request there, once the user agrees.
   - `id` is `cursed_vanilla_plus`, `type` is `script` (one value only: `script`, `ui` or `assets`. It sets the tag on the card, nothing else); name, author, version and description as in `src/mod.json`; `image` is the link of the cover in the release.
   - `files` lists every file of the mod with its path (`scripts/...`, `lua/...`, `images/...`), its size in bytes, an empty `hash` and its release link. Make the list with a script from `build/`, never by hand.
   - Never change a file of a release after that: Kronos checks each one and refuses to install it. An update is a new release and a new pull request.
