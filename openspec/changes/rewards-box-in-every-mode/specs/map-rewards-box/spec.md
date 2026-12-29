# Spec Delta

## ADDED Requirements

### Requirement: The rewards box in Rogue Run
At map selection the mod SHALL show the game's rewards box for every Rogue Run card, with the game's own rewards of that map and mode. In Standard, Directed and Cursed the box SHALL stay as the game has it, except that Astra Malorum SHALL have no page CHALLENGES. Starting a match SHALL NOT be affected.

#### Scenario: Rogue Run
- **WHEN** the player selects a Rogue Run map
- **THEN** the box shows the three rewards of that Rogue Run map

#### Scenario: Standard and Directed
- **WHEN** the player selects a map other than Astra Malorum in Standard or Directed
- **THEN** the box shows the same rewards as before this change

#### Scenario: Astra Malorum
- **WHEN** the player selects Astra Malorum in Standard, Directed or Cursed
- **THEN** the box has no page CHALLENGES, and still shows its other rewards, with Intel last

### Requirement: No box where the mod unlocks nothing
At map selection there SHALL be no rewards box in Survival, Cursed Survival and Starting Room.

#### Scenario: A Survival map that had a box
- **WHEN** the player selects Farm in Survival
- **THEN** there is no rewards box

#### Scenario: Starting Room
- **WHEN** the player selects a Starting Room map
- **THEN** there is no rewards box

### Requirement: Completed or not by switch
With an unlock switch on, the box SHALL show the rewards that belong to it as completed. With it off, the box SHALL show the game's own progress, which is empty for rewards that Kronos does not count. Neither SHALL change the player's save.

#### Scenario: Unlock Zombies Intel on
- **WHEN** the switch for Intel is on and the player selects a map with Intel
- **THEN** its Intel reward shows as completed

#### Scenario: Unlock Zombies Intel off
- **WHEN** the switch for Intel is off and the player has found no Intel of that map
- **THEN** its Intel reward shows as not completed, with empty progress

#### Scenario: Rogue Run rewards on Custom
- **WHEN** only some permanent upgrades are on and the player selects a Rogue Run map
- **THEN** the chosen upgrades show as completed and the others as not completed; rewards that are no permanent upgrade show as completed

#### Scenario: Rogue Run rewards off
- **WHEN** the switch for Rogue Run is off and the player selects a Rogue Run map
- **THEN** its rewards show as not completed, with empty progress
