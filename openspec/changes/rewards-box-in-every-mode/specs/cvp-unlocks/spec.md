# Spec Delta

## ADDED Requirements

### Requirement: Two unlock switches
The Debug Options page of the settings SHALL have a category "CVP UNLOCKS" at its end, with the switches "Unlock Rogue Run Rewards" and "Unlock Zombies Intel" in this order. Each SHALL be on until the player turns it off, and SHALL be remembered when the game starts again.

#### Scenario: Never touched
- **WHEN** the player has never used a switch
- **THEN** it shows On, and the mod works as before this change

#### Scenario: Turned off
- **WHEN** the player turns a switch off and starts the game again
- **THEN** it still shows Off

### Requirement: Rogue Run rewards one by one
"Unlock Rogue Run Rewards" SHALL be a choice of Off, On and Custom, with a switch for each of the eight permanent upgrades under Show More. Changing a switch SHALL set the choice to On when all are on, to Off when all are off, and to Custom otherwise. Choosing Off or On SHALL set all switches; choosing Custom SHALL bring back the last mix.

#### Scenario: One switch turned off
- **WHEN** the choice is On and the player turns "Unlock Wonder Weapons" off
- **THEN** the choice shows Custom, and the other seven stay on

#### Scenario: Back to the mix
- **WHEN** the player chooses Off and then Custom
- **THEN** the switches are as the player last mixed them

### Requirement: Intel by switch
With the Intel switch on, all Zombies Intel SHALL be open in the menus and none SHALL lie on the maps. With it off, the menus SHALL show what the player found, and the Intel not yet found SHALL be on the maps as in the game itself.

#### Scenario: Intel off in a match
- **WHEN** the switch is off and the player starts a match on a map with Intel they have not found
- **THEN** that Intel can be found on the map
