# Spec Delta

## MODIFIED Requirements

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

### Requirement: Other modes stay as they are
Survival, Cursed Survival, Mister Peeks Mayhem, Directed and Rogue Run SHALL keep the game's own rule, whatever the option says.

#### Scenario: Survival
- **WHEN** the option is On and a Survival or Cursed Survival match starts
- **THEN** Der Wunderfizz is there from the start

#### Scenario: Mister Peeks Mayhem
- **WHEN** a Mister Peeks Mayhem match starts
- **THEN** Der Wunderfizz is there from the start
