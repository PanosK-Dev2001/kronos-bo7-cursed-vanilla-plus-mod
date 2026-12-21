# mayhem-starting-equipment Specification

## Purpose

Defines which lethal and tactical a player starts with in the Cursed modes.

## ADDED Requirements

### Requirement: Own equipment with Mister Peeks Mayhem
In Cursed and Cursed Survival with Mister Peeks Mayhem on, a player SHALL start with the lethal and tactical of the Zombies loadout, with the game's own count. A slot the player left empty SHALL stay as the game leaves it.

#### Scenario: Both chosen
- **WHEN** a player with a lethal and a tactical in the loadout starts a Cursed match with Mister Peeks Mayhem on
- **THEN** the player holds both of them, and the two Frags are gone

#### Scenario: Saved match
- **WHEN** a player loads a saved match
- **THEN** the player has the equipment and count of the save

### Requirement: The cards open only with Mister Peeks Mayhem
The tactical and lethal cards of Confirm Loadout and Edit Loadout SHALL be open in the Cursed modes while Mister Peeks Mayhem is chosen, and locked with the padlock while it is not.

#### Scenario: Mister Peeks Mayhem chosen
- **WHEN** Mister Peeks Mayhem is chosen and the player opens Edit Loadout
- **THEN** all cards can be opened, and neither shows a padlock

#### Scenario: Not chosen
- **WHEN** Mister Peeks Mayhem is not chosen and the player opens Edit Loadout for a Cursed match
- **THEN** tactical and lethal are locked, and the match starts with two Frags and no tactical
