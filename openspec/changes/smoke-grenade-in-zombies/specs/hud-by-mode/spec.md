## ADDED Requirements

### Requirement: Medals with either HUD
The HUD switch SHALL NOT turn medals off. In standard, Survival and Rogue Run matches the game's own medal setting SHALL decide whether medals show, with the HUD switch ON or OFF. The Cursed modes SHALL keep what the game does there: no medals.

#### Scenario: Switch ON
- **WHEN** the HUD switch is ON, the game's medal setting is on, and the player earns a medal in a standard match
- **THEN** the medal shows, and the text of ordinary kills stays out of the middle of the screen

#### Scenario: Medals off in the game's settings
- **WHEN** the game's medal setting is off and the player earns a medal
- **THEN** no medal shows
