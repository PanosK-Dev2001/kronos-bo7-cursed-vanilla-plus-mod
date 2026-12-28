# Spec Delta

## MODIFIED Requirements

### Requirement: Every permanent upgrade from the first match
In Rogue Run, while the switch "Unlock Rogue Run Rewards" is on, every player SHALL own all eight permanent upgrades from the start of the match: the uncommon and rare starting pistol, both extra portals, and Pack-a-Punch crystals, Aether Tools, armor upgrades and Wonder Weapons as possible rewards. With the switch off, the mod SHALL give none of them. With Custom, it SHALL give only those whose own switch is on.

#### Scenario: Starting pistol
- **WHEN** a Rogue Run match starts with the switch on
- **THEN** the player holds a pistol of rare rarity

#### Scenario: Portals
- **WHEN** the reward portals open after a round with the switch on
- **THEN** both extra portals are there for the player

#### Scenario: Custom
- **WHEN** a Rogue Run match starts with Custom, where only the rare starting pistol is on
- **THEN** the player holds a rare pistol, and has none of the other seven upgrades from the mod

#### Scenario: Switch off
- **WHEN** a Rogue Run match starts with the switch off
- **THEN** the player has the game's own starting pistol, and only the upgrades they own without the mod
