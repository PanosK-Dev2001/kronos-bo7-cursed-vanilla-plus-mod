# Design

## Context

Read in public copies of the game's menu scripts and in Kronos's own menu code, then confirmed in the game with `tools/reward_table_reader` (2026-12-28).

- The box is `PlaylistChallenges` (`0x1122c352f5918515`). The page hides it when a card has 0 rewards (`PlaylistUtils[0x1472570feabfa322]`).
- **Rewards of a card** are the rows of the table `CSV[0x1122c352f5918515]` that hold its playlist number.
- **Kronos's own cards** have numbers from 1000000000 on, which are in no row. These are all cards of Rogue Run, Starting Room and Cursed Survival, and five Survival maps.
- **The Intel page** goes by the name of the card (`sat_zm_mantis` for Paradox Junction), so it shows in Standard and Directed. The cards of Rogue Run and Starting Room have other names.
- **The rewards exist:** `sat_pc_zm_...`, three per card, for Survival, Cursed Survival, Starting Room and Rogue Run. The table in the game has all of them, with the official playlist numbers: `docs/NOTES.md`, "The rewards box at map selection".
- **Progress:** Kronos's `challenges.tsv` has Intel (kind 597) and none of the others (kind 603).
- **Our mod today:** Intel and Survival rewards always show as complete. It is a fixed setting in the file, not a switch in the game.

## Goals / Non-Goals

**Goals:** the box in every mode with rewards, with the game's own content; complete or not by switch.

**Non-Goals:** counting progress, giving rewards, changing Kronos's files.

## Decisions

- **Read the table in the game first.** A small tool writes it to the log, with the playlist number and name of every card. Guessing the rows from their names could show a wrong reward.
- **Give the box the official playlist number.** While a function of the box runs, and only then, the game's list of cards holds a stand-in for a card of Kronos: the same card, with the official number. The box then fills itself with its own code. Not a box of our own: it would not follow the game's look or language. Starting a match still sees Kronos's card.
- **The stand-in also says it is a Survival card.** In Zombies the game looks in this table only for Survival cards; for the others it looks in the table of the quests.
- **A category of our own, CVP UNLOCKS** (the user, 2026-12-28, after the first test: as AUDIO DEVICE on the Audio page). Kronos makes one group of the whole Debug Options page and drops every other one, and puts itself back on top of any other wrapper. So our rows first go into the group it keeps, and the window that draws the settings takes them out again and shows them under their own heading. If that fails, they still show at the end of the list.
- **The switches are saved where CVP OPTIONS are,** and a switch that was never touched counts as on.
- **Switch off in a match means: do not start our part.** The game then works as without the mod.
- **Switch off means the game's own answer.** So Intel shows what Kronos counted, and the rest is empty without any code for it.

## Risks / Trade-offs

- [With Rogue Run off nothing can be earned, so the upgrades stay locked for good] → the description of the switch says so.
- [In co-op the match reads the switches of the host only, as with CVP OPTIONS] → listed in `docs/TESTING.md`.
- [Kronos changes its numbers in an update] → go by the map and mode of a card, not by its number.
