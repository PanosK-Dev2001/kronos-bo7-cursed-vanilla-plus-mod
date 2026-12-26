# How the game works: reference

What the perks, augments, ammo mods, field upgrades, GobbleGums, relics and quests of Black Ops 7 Zombies do, so that a change of ours doesn't break something else without anyone noticing. Started 2026-12-26.

| File | What is in it |
|---|---|
| **[WHAT_TOUCHES_WHAT.md](WHAT_TOUCHES_WHAT.md)** | **Start here.** Look up the thing you change (salvage, armor, melee...) and see everything that uses it |
| [PERKS.md](PERKS.md) | 14 perks, their price, and 113 augments, major or minor |
| [AMMO_MODS.md](AMMO_MODS.md) | 8 ammo mods and 64 augments |
| [FIELD_UPGRADES.md](FIELD_UPGRADES.md) | 10 field upgrades and 80 augments |
| [GOBBLEGUMS.md](GOBBLEGUMS.md) | 53 GobbleGums, by rarity |
| [RELICS.md](RELICS.md) | 30 Cursed relics, the tiers and the trials |
| [quests/](quests/README.md) | What all maps share, the equipment and perks quests need, the Super Easter Egg |
| | One file per map, main quest and side quests: [Ashes of the Damned](quests/ASHES_OF_THE_DAMNED.md), [Astra Malorum](quests/ASTRA_MALORUM.md), [Paradox Junction](quests/PARADOX_JUNCTION.md), [Totenreich](quests/TOTENREICH.md), [Kowakujo](quests/KOWAKUJO.md), [Rex Infernus](quests/REX_INFERNUS.md) |

## How sure is it

- **Normal text:** read in the game's data or scripts, version 2026-10-17. The installed game can differ a little.
- **"Seen in-game":** confirmed by a log or by the user.
- **"Guide only":** from a written guide, not checked by us.
- **"Not checked":** a question still open. When a test answers it, write the answer in.
- A number without a unit is as the data has it. Lengths are game units: a player is about 70 units tall.

"Kind" in the tables is major or minor. Every perk, ammo mod and field upgrade also has "Extra slot", a second minor; it stands at the top of each file, not in every table.

## Rules for these files

- **Our own words.** The repo is public, the guides belong to others, and the game's scripts have no license. Facts and names only: never copy sentences or code.
- Real map names, never the codenames, except inside the name of a file or script.
- New fact from a test: change it here, with "seen in-game" and the date.

## Look it up yourself

The data comes from the public copy of the game's files, [ate47/bo7-source](https://github.com/ate47/bo7-source), folder `src-2026-10-17`:

| What | Where |
|---|---|
| Augments | `scriptbundle/zombie_augment/`; the BO7 ones end in `_sat`, BO6 ones in `_cer` |
| Which augments BO7 uses | `scriptbundle/zombie_augment_list/hashed/global_shared_mp.json` |
| Major or minor | `#ismajor`: true for major, missing for minor |
| What augments do | `scripts/mp/augments/`, `scripts/mp/ammomods/`, and unnamed scripts in `hashed/script/` (their numbers are in the files here) |
| Quests | `scripts/mp/zm/maps/zm_sat_<codename>/`, and unnamed scripts in `hashed/script/` |
| Numbers of a mode (perk price...) | `scriptbundle/gametypebundle/` |

## Sources

- Written guides, for the names of the relics and the way to their trials:
  [allthings.how](https://allthings.how/all-30-cursed-relics-in-black-ops-7-zombies-effects-and-unlock-conditions/) and
  [itechguides.com](https://www.itechguides.com/how-to-unlock-all-30-relics-in-black-ops-7-zombies/)
- [Call of Duty blog on augments](https://www.callofduty.com/blog/2025/09/call-of-duty-black-ops-7-zombies-augments)
- Quests: [Game8](https://game8.co/games/Call-of-Duty-Black-Ops-7/archives/556843) (all maps), PCGamesN ([Ashes of the Damned](https://www.pcgamesn.com/call-of-duty-black-ops-7/ashes-of-the-damned-main-quest-easter-egg), [Astra Malorum](https://www.pcgamesn.com/call-of-duty-black-ops-7/astra-malorum-main-quest-easter-egg)),
  Dexerto ([Paradox Junction, French](https://www.dexerto.fr/wikis/black-ops-7/easter-egg-quete-principale-paradox-junction/), [Kowakujo](https://www.dexerto.com/wikis/black-ops-7-guides-walkthrough-tips/kowakujo-easter-egg-walkthrough/), [Rex Infernus](https://www.dexerto.com/wikis/black-ops-7-guides-walkthrough-tips/rex-infernus-easter-egg-walkthrough/)),
  allthings.how ([masks](https://allthings.how/black-ops-7-zombies-how-to-get-all-four-rex-infernus-masks/), [Super Easter Egg](https://allthings.how/black-ops-7-zombies-super-easter-egg-walkthrough-all-six-toys-and-rewards/)).
  [kronorium.com](https://kronorium.com) has puzzle helpers for Kowakujo and Rex Infernus
