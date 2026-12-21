# Design

## Context

Read on 2026-12-21 in the public copies of the game scripts and mode data (sources in `docs/NOTES.md`). Nothing of this has been tried in-game yet, and the installed game version may differ.

**How the machine comes** (`perk_machines::function_e3d3bfcc06c89350`): in modes with the waiting rule, the machine's place waits in a loop until the round is high enough or the flag "enough perks bought" is set. It looks again after each round and each bought perk. Only after the loop come the sound, the effect, 2 seconds, and the machine itself. The sound is used nowhere else in the scripts.

| Hashed name | Meaning | Game's value |
|---|---|---|
| `level.gametypebundle.var_c0e626638c3cdd4c` | the machine waits at all | see below |
| `level.gametypebundle.var_7910192e66e7774c` | the round it comes in | 20 |
| `level.gametypebundle.var_d2a7b8fafa40d741` | bought perks needed, plus one per player | 3 |
| `level.var_af8e5ce115d7696f` | perks bought by the team | |
| `level.var_865fa84b8f7cc220` | the flag that ends the wait | |

`level.gametypebundle` holds the rules of the mode. The game loads it at the very start (`struct.gsc`), before our `init()`.

| Mode | Waits |
|---|---|
| Standard `zm_rb`, Cursed `zm_rb_r_mod`, Rogue Run `zm_rb_echo`, Starting Room `zm_rb_startroom` | yes |
| Survival `zm_rb_survival`, Cursed Survival `zm_rb_r_mod_survival`, Mister Peeks Mayhem `zm_rb_rh_mod`, Directed `zm_guided` | no |

### Quests and scripts that use the machine (checked 2026-12-21)

| Script | What it does | With round 25 |
|---|---|---|
| Rex Infernus boss rush (`zm_sat_scarab_br`) | Sets the flag itself, so the machine comes; turns the machines on and off between the fights | Works as before: we leave the flag alone |
| Rex Infernus (`zm_sat_scarab`) | Names Deadshot as the machine that is replaced. It is removed after the wait | Deadshot stays longer, as wanted |
| Paradox Junction boss fight (`zm_sat_mantis_boss_fight`) | Packs away the perk machines and puts them back. Skips one that has not come yet; one put back looks at the round again | No second machine, and after round 25 it comes back |
| Paradox Junction main quest (`zm_sat_mantis_quest_mq`) | Uses the place of the machine as a spot for its hints, not the machine | No change |
| Kowakujo assault rounds (`zm_sat_hornet_assault_rounds`) | Adds the machines to its list once Der Wunderfizz is there; looks again each round | Happens later |
| Totenreich blizzard (`zm_sat_locust_blizzard`), zombie webs (`zombie_loom_web_content`) | Freeze or web a machine; both allow for one that is not there yet | Happens later |
| Saved matches (`zm_save`) | Save the number of bought perks and the flag; a resumed match looks at the round after loading | See the decision below |
| Survival (`zm_rb_survival`) | Places no normal perk machines, and places Der Wunderfizz without a thread of its own, so a wait would hold up its setup | We never touch Survival |

## Goals / Non-Goals

**Goals:**
- Let the game do the waiting, sound, effect and machine; change only its two limits.
- One number for the round, so a test can use round 5.

**Non-Goals:**
- What the machine sells, its prices, its place, or its power.
- Bringing it early in saved matches from before this change, or keeping it away there (the user does not mind which, 2026-12-21).

## Decisions

- **Change the two limits in the mode's rules, once, in `init()`:** the round to 25 and the extra perks to 100, so buying perks can't reach it. The round is a setting, `level.cvp_wunderfizz_round` (0 = the game's own rule); the perk limit is a constant of the new script. Other mods on this PC (Vega Menu, Boss Battle) already write to these rules, but not to these two fields. Rejected: a loop of ours that clears the flag, because it would also undo the boss rush; hiding a machine that already came, because its sound would have played at round 20.
- **Do not set the extra perks to 0.** The game then stops counting bought perks, which are saved with the match.
- **At `init()`, not later:** a match resumed in round 20 to 24 looks at the round once, right after loading. With the old limit still there the machine would come at once.
- **Ask the mode by name, and the waiting rule too:** `zm_rb_r_mod` always, `zm_rb` with the option, and in both only when the game says the machine waits. Any other mode is left alone, also one we do not know. `cvp_mister_peeks_mayhem::is_on()` is not used: it looks at a Pack-a-Punch rule that Vega Menu can turn on in standard matches.
- **The option** is one more line in `OPTION_ROWS`: entry `cvpwunderfizz`, name "Wunderfizz - CVP rework in Standard", remembered like the other two. Its description says that Cursed always does this and that Survival never does. `init()` reads it with `cvp_option()`, at the host, as it does the armor option.
- **"Round 25" means the machine is there when round 25 begins.** The game wakes the loop at the end of a round and raises the round number just after, in the same step. The scripts do not show which comes first. The first test logs it. If the machine comes only after round 25, the limit we write becomes one lower, and the setting still says 25.
- **Debug log lines:** the mode's old and new limits at the start, and the round and number of bought perks when the machine comes.

## Risks / Trade-offs

- [The game may not take a changed limit, or read the data somewhere else] → Task 1.2 proves it with round 5. The option is built already, but tested after that.
- [A standard match saved with the option Off and four bought perks keeps the flag] → With the option turned On later, the machine still comes. Accepted.
- [The option turned Off for a resumed match] → The game's own limits count again from the next bought perk or round. Accepted.
- [Vega Menu has its own handling of Der Wunderfizz in one of its modes] → It only touches machines that already came. Tested with Vega Menu off, as usual.
- [Players miss the early machine in Cursed] → README and release text say so; the setting 0 brings the game's rule back.
