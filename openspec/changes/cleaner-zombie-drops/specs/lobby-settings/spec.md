# Spec Delta

## MODIFIED Requirements

### Requirement: A page of its own with the options
The button SHALL open a page named CVP OPTIONS in the style of the game's settings, with one row for each option: its name, On or Off, and a description while it is selected. The page SHALL hold only the mod's options: the armor, the HUD, Der Wunderfizz and the zombie drops in standard matches. Changing one option SHALL NOT change another.

#### Scenario: Opening the page
- **WHEN** the player presses CVP OPTIONS
- **THEN** a page opens with the rows for the armor, the HUD, Der Wunderfizz and the zombie drops, each with its state, and no other settings

#### Scenario: Changing one option
- **WHEN** the player turns the HUD option on while all are Off
- **THEN** its row shows On at once, and the other rows still show Off

#### Scenario: The game's own settings
- **WHEN** the player closes the page and opens the game's settings
- **THEN** all of the game's pages are there as before, and the CVP OPTIONS page is not among them, nor in the settings drawer
