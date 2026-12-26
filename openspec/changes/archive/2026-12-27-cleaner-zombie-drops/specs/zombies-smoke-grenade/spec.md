# Spec Delta

## MODIFIED Requirements

### Requirement: Random loot gives it
Random loot SHALL give the Smoke Grenade as often as the Stun Grenade: from crystals, dig sites, barnacles, Easter egg rewards and Vulture Aid, and from zombies where they drop equipment (see `zombie-drops`). Items that a quest or a player puts down SHALL stay what they are.

#### Scenario: Random drop
- **WHEN** random loot gives many common tacticals
- **THEN** about as many are Smoke Grenades as Stun Grenades

#### Scenario: Zombies without equipment
- **WHEN** a player without Picky Eater kills many zombies in a Cursed match
- **THEN** none of them leaves a Smoke Grenade

#### Scenario: Quest item
- **WHEN** a quest puts down a Decoy or a Stun Grenade
- **THEN** it stays a Decoy or a Stun Grenade

#### Scenario: Picky Eater
- **WHEN** a player with the Vulture Aid augment Picky Eater carries Smoke Grenades
- **THEN** zombies can drop more of them, like any other common tactical
