# Tasks

## 1. Read the game's reward table

- [x] 1.1 Write the plan with the user's rules of 2026-12-28. Verify with `openspec validate`
- [x] 1.2 Add `tools/reward_table_reader`: logs every row of the table, and every card at map selection with its number, name and how many rewards the game finds. Changes nothing. Verify that `check.ps1` passes and that it runs against a stand-in for the game
- [x] 1.3 The user starts the game with the tool and goes through the maps of Standard, Directed, Survival, Cursed, Cursed Survival, Rogue Run and Starting Room once. Verify in the log that the table and the cards are there
- [x] 1.4 Write the rows, and which official playlist number belongs to which card of Kronos, in `docs/NOTES.md`. Correct `design.md` where the game differs

## 2. The open questions

- [x] 2.1 Ask the user which switches there are and where, and what Survival and Cursed Survival do. Write the answers in the spec and in `docs/DECISIONS.md`

## 3. The box

- [x] 3.1 Show the box on Kronos's cards of Rogue Run, hide it in Survival and Cursed Survival. Verify with a Lua test
- [x] 3.2 Add the two switches to the Debug Options page, and let the Intel file and the box follow them. Verify with Lua tests
- [x] 3.3 Start the Intel and Rogue Run parts of the match only when their switch is on. Verify that `check.ps1` passes
- [x] 3.4 Update the docs and `docs/TESTING.md`

- [x] 3.5 Make Unlock Rogue Run Rewards a choice of Off, On and Custom with a switch per upgrade, and let the match and the box follow it. Verify with Lua tests and `check.ps1`

## 4. In the game

- [ ] 4.1 The user looks at the box in every mode with both switches on, then off. Verify in the log, and compare the three single targets of Ashes of the Damned with their cards
- [x] 4.2 One match with Intel off, one Rogue Run match with its rewards off. Verify `CVP UNLOCKS` in the match log
- [ ] 4.3 The user mixes the rewards under Show More, looks at the box, and plays one Rogue Run match with that mix. Verify `ROGUE RUN upgrades of this match` in the match log
