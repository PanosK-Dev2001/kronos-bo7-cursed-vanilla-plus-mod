# Spec Delta

## MODIFIED Requirements

### Requirement: A page of its own with the options
The button SHALL open a page named CVP OPTIONS in the style of the game's settings, with one row for each option: its name, On or Off, and a description while it is selected. The page SHALL hold only the mod's options: the armor, the HUD and Der Wunderfizz in standard matches. Changing one option SHALL NOT change another.

#### Scenario: Opening the page
- **WHEN** the player presses CVP OPTIONS
- **THEN** a page opens with the rows for the armor, the HUD and Der Wunderfizz, each with its state, and no other settings

#### Scenario: Changing one option
- **WHEN** the player turns the HUD option on while all are Off
- **THEN** its row shows On at once, and the other rows still show Off

#### Scenario: The game's own settings
- **WHEN** the player closes the page and opens the game's settings
- **THEN** all of the game's pages are there as before, and the CVP OPTIONS page is not among them, nor in the settings drawer

### Requirement: Off at first, then remembered
Each option SHALL be Off until the player turns it on for the first time. After that its state SHALL stay as the player left it, after a match and after the game was closed and started again.

#### Scenario: First use
- **WHEN** the player has never changed an option
- **THEN** all show Off

#### Scenario: A new option in an update
- **WHEN** the player had turned the armor and HUD options on before the update that adds the Wunderfizz option
- **THEN** those two still show On, and the Wunderfizz option shows Off

#### Scenario: After a match
- **WHEN** the player turns an option on, plays a match and opens the page again
- **THEN** that option shows On

#### Scenario: After a restart
- **WHEN** the player turns all options on, closes the game and starts it again
- **THEN** all show On, and the next standard match follows them
