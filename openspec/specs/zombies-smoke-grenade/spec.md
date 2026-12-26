# zombies-smoke-grenade Specification

## Purpose

Defines how players get and use the Smoke Grenade in every Zombies mode, and how zombies react to its smoke.

## Requirements

### Requirement: The Smoke Grenade is a tactical
In every Zombies mode a player SHALL be able to carry the Smoke Grenade in the tactical slot and throw it with the tactical button. The HUD SHALL show its icon and count.

#### Scenario: Throw one
- **WHEN** a player with two Smoke Grenades throws one
- **THEN** smoke appears where it lands, and the HUD shows one left

#### Scenario: Pick up another tactical
- **WHEN** a player with Smoke Grenades takes another tactical
- **THEN** the Smoke Grenades are dropped or kept by the same rules as any other tactical

### Requirement: Zombies lose a player in the smoke
Zombies SHALL ignore a player who stands in the smoke, for as long as the smoke lasts, unless an enemy is already right next to that player.

#### Scenario: Hidden in the smoke
- **WHEN** a player stands in the smoke and no zombie is right next to them
- **THEN** zombies stop chasing that player

#### Scenario: Zombie right next to the player
- **WHEN** a zombie is already right next to a player in the smoke
- **THEN** it can still attack

#### Scenario: Smoke ends
- **WHEN** the smoke is gone or the player leaves it
- **THEN** zombies chase that player again

### Requirement: Players can get it at the workbench
The workbench SHALL offer the Smoke Grenade as a tactical for the same Salvage as the Stun Grenade, up to the number a player can carry. The Mule Kick augments SHALL work with it as with any other tactical.

#### Scenario: Buy one
- **WHEN** a player with enough Salvage picks the Smoke Grenade at the workbench
- **THEN** the Salvage is taken and the player has one more Smoke Grenade

#### Scenario: Already full
- **WHEN** a player who carries the most Smoke Grenades tries to buy another
- **THEN** nothing is taken and nothing is given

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

### Requirement: Players can start with it
In every mode where the loadout menu lets a player pick a tactical, the menu SHALL offer the Smoke Grenade, and the match SHALL start with it.

#### Scenario: Picked in the menu
- **WHEN** a player picks the Smoke Grenade in the loadout and starts a standard match
- **THEN** the Smoke Grenade is in the tactical slot

### Requirement: The Smoked Out medal
In the modes that show medals, a player who gets five kills from inside one smoke SHALL get the game's "Smoked Out" medal. The Cursed modes show no medals, and neither does a match with the HUD option on. The Medal Collection screen SHALL show it under Gear, Zombies, with how often it was earned.

#### Scenario: Five kills
- **WHEN** a player kills five zombies from inside one smoke
- **THEN** the "Smoked Out" medal appears

### Requirement: Nothing else changes
Other equipment, the tactical a player brings in the loadout, and all modes other than the Zombies ones SHALL stay as they are.

#### Scenario: Loadout tactical in a standard match
- **WHEN** a player starts a standard match with a tactical in the loadout
- **THEN** that tactical is in the slot, not the Smoke Grenade

#### Scenario: Multiplayer
- **WHEN** a player plays a Multiplayer match
- **THEN** the mod changes nothing about the Smoke Grenade there
