# wunderfizz-round Specification

## Purpose

Defines when Der Wunderfizz, the machine that sells every perk, comes into a match: at round 25 as in BO6, in Cursed always and in standard matches with an option of the CVP OPTIONS page.

## Requirements

### Requirement: Round 25 in Cursed
In a Cursed match without Mister Peeks Mayhem, Der Wunderfizz SHALL come when round 25 begins and not before, on every map, whatever the CVP OPTIONS page says.

#### Scenario: Before round 25
- **WHEN** a Cursed match is in round 20 to 24
- **THEN** Der Wunderfizz is not on the map

#### Scenario: Round 25
- **WHEN** round 25 of a Cursed match begins
- **THEN** Der Wunderfizz comes at its normal place, and perks can be bought from it

### Requirement: Bought perks do not bring it
Where the round 25 rule applies, buying perks SHALL NOT bring Der Wunderfizz, with any number of players.

#### Scenario: Four perks alone
- **WHEN** a solo player has bought four or more perks before round 25
- **THEN** Der Wunderfizz is not on the map, and the normal perk machines work as before

### Requirement: The option decides in standard matches
In a standard or Starting Room match the round 25 rule SHALL apply only while the option "Wunderfizz - CVP rework in Standard" is On. With it Off, the match SHALL have the game's own rule. In co-op the host's option SHALL count.

#### Scenario: Option On
- **WHEN** the option is On and a solo player buys four perks in a standard match
- **THEN** Der Wunderfizz comes only when round 25 begins

#### Scenario: Option Off
- **WHEN** the option is Off and a solo player buys four perks in a standard match
- **THEN** Der Wunderfizz comes a few seconds later, as in the game without the mod

#### Scenario: Starting Room with the option On
- **WHEN** the option is On and a Starting Room match is in round 20 to 24
- **THEN** Der Wunderfizz is not on the map, and it comes when round 25 begins

#### Scenario: Starting Room with the option Off
- **WHEN** the option is Off and round 20 of a Starting Room match begins
- **THEN** Der Wunderfizz comes, as in the game without the mod

### Requirement: Sound and machine together
The sound and effect of the coming machine SHALL play only when it really comes.

#### Scenario: Round 20
- **WHEN** round 20 begins where the round 25 rule applies
- **THEN** no sound or effect of Der Wunderfizz plays

#### Scenario: The machine comes
- **WHEN** Der Wunderfizz comes at round 25
- **THEN** its normal sound and effect play at its place just before it stands there

### Requirement: Machines it replaces stay until then
A perk machine whose place Der Wunderfizz takes SHALL stay and work until Der Wunderfizz comes.

#### Scenario: Deadshot on Rex Infernus
- **WHEN** a Cursed match on Rex Infernus is in round 24
- **THEN** the Deadshot Daiquiri machine is still there, and at round 25 Der Wunderfizz takes its place

### Requirement: The Rex Infernus boss rush keeps its machine
The boss rush of the Rex Infernus super Easter egg SHALL bring Der Wunderfizz at once in any round, as in the game without the mod.

#### Scenario: Boss rush before round 25
- **WHEN** the players start the boss rush before round 25 where the round 25 rule applies
- **THEN** Der Wunderfizz is there for the boss rush as in the game without the mod

### Requirement: Other modes stay as they are
Survival, Cursed Survival, Mister Peeks Mayhem, Directed and Rogue Run SHALL keep the game's own rule, whatever the option says.

#### Scenario: Survival
- **WHEN** the option is On and a Survival or Cursed Survival match starts
- **THEN** Der Wunderfizz is there from the start

#### Scenario: Mister Peeks Mayhem
- **WHEN** a Mister Peeks Mayhem match starts
- **THEN** Der Wunderfizz is there from the start

### Requirement: Resumed matches
A saved match with the round 25 rule SHALL follow it after it is resumed.

#### Scenario: Saved before round 25
- **WHEN** a Cursed match saved in round 21 is resumed
- **THEN** Der Wunderfizz is not on the map until round 25 begins

#### Scenario: Saved after round 25
- **WHEN** a Cursed match saved in round 26 is resumed
- **THEN** Der Wunderfizz is on the map
