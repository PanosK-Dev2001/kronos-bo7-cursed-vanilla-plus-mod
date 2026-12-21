# Proposal

## Why

In BO6 Der Wunderfizz, the machine that sells every perk, came at round 25 and nothing else mattered. In BO7 it comes at round 20, or much earlier: as soon as the team has bought 3 perks plus one for each player (4 solo, 5 with two players, 7 with four). The user wants the BO6 rule back, built into Cursed and as a choice in standard matches (the user's decision, 2026-12-21).

## What Changes

- **Cursed:** Der Wunderfizz comes at round 25, however many perks were bought. Always, without an option.
- **Standard:** the same, only with a new option on the CVP OPTIONS page, "Wunderfizz - CVP rework in Standard". It is Off at first, and Off is the game's own rule.
- The machine comes as it does today, with its own sound and effect, but at round 25. Nothing is heard or seen at round 20.
- On Rex Infernus the machine takes the place of Deadshot Daiquiri, so Deadshot now stays until round 25 (the user wants this).
- The boss rush of the Rex Infernus super Easter egg still brings the machine at once, as the game does it.
- **Not changed:** Survival and Cursed Survival, where it is the only perk machine and stands there from the start; Mister Peeks Mayhem and Directed, where it also stands there from the start; Rogue Run and Starting Room.

## Capabilities

### New Capabilities
- `wunderfizz-round`: when Der Wunderfizz comes, in which modes, and what stays the game's own.

### Modified Capabilities
- `lobby-settings`: the CVP OPTIONS page gets a third option.

## Impact

- New script `mod/cursed_vanilla_plus/scripts/cursed_vanilla_plus_wunderfizz_round.gsc`, started from `init()` in `cursed_vanilla_plus.gsc`, with its settings there.
- `lua/cursed_vanilla_plus_menu_cvp_options_post.lua`: one more line in `OPTION_ROWS`.
- README, `docs/FEATURES.md`, code guide, notes, devlog, the testing list and the scope lines of `CLAUDE.md`.
