# Spec Delta

## Purpose

Defines the ultra rarity Black Ops 6 guns that the Mystery Box gives on Ashes of the Damned, Astra Malorum and Paradox Junction, the maps that have no ultra gun of their own.

## ADDED Requirements

### Requirement: One ultra gun per map
With Carry Forward on, the Mystery Box SHALL be able to give one ultra gun on each of the first three maps: the XM4 on Ashes of the Damned, the Krig C on Astra Malorum and the Maelstrom on Paradox Junction.

#### Scenario: The map's own gun
- **WHEN** the box gives an ultra gun on Astra Malorum
- **THEN** it is the Krig C, never the XM4 or the Maelstrom

#### Scenario: A later map
- **WHEN** a match is on Totenreich, Kowakujo or Rex Infernus
- **THEN** the mod changes nothing about that map's box

### Requirement: Nothing without Carry Forward
When the map's BO6 gun is not loaded in the match, the mod SHALL leave the Mystery Box as the game has it and SHALL NOT offer another gun instead.

#### Scenario: Carry Forward off
- **WHEN** a match on one of the three maps starts with Carry Forward off
- **THEN** the box gives only what it gives without this change, and no spin is lost or empty

### Requirement: The modes with the ultra gun
The ultra guns SHALL be in the box in standard, Directed, Cursed, Mister Peeks Mayhem and Starting Room matches, and SHALL NOT be in it in any Survival match.

#### Scenario: Directed
- **WHEN** a player uses the box in a Directed match on one of the three maps with Carry Forward on
- **THEN** the map's ultra gun is one of the possible results

#### Scenario: Survival
- **WHEN** a player uses the box in Survival or Cursed Survival, with or without Mister Peeks Mayhem
- **THEN** the map's ultra gun does not come out

### Requirement: The chance per spin
A spin SHALL give the ultra gun with a chance of 1% in rounds 1 to 15, 2% in rounds 16 to 35, and 3% from round 36.

#### Scenario: Early round
- **WHEN** many spins are made in round 10
- **THEN** about 1 in 100 gives the ultra gun

#### Scenario: Late round
- **WHEN** many spins are made in round 40
- **THEN** about 3 in 100 give the ultra gun

### Requirement: GobbleGums for the box keep working
A GobbleGum that decides what the box gives SHALL win over the ultra gun's chance.

#### Scenario: Wonderbar
- **WHEN** a player with Wonderbar active uses the box
- **THEN** the box gives a Wonder Weapon, not the ultra gun

#### Scenario: Respin Cycle
- **WHEN** a player uses Respin Cycle on a box result
- **THEN** the box rolls again as it does without this change

### Requirement: The gun is ultra rarity
The gun from the box SHALL be ultra rarity for the player who takes it, on the HUD and for the game, and SHALL keep that rarity while the match goes on.

#### Scenario: Taken from the box
- **WHEN** a player takes the ultra XM4 from the box
- **THEN** the HUD shows it with the ultra rarity colour

#### Scenario: Dropped and picked up
- **WHEN** a player drops the ultra gun and a player picks it up again
- **THEN** it is still ultra rarity

#### Scenario: Pack-a-Punched
- **WHEN** a player Pack-a-Punches the ultra gun
- **THEN** it gets the next Pack-a-Punch level and is still ultra rarity

### Requirement: The gun has no attachments
The ultra gun SHALL come out of the box as the plain gun, without the attachments, camo or reticle of the player's Zombie Build.

#### Scenario: Player with a Zombie Build
- **WHEN** a player with a saved XM4 Zombie Build takes the ultra XM4 from the box
- **THEN** the gun has no attachments and no camo from that build

#### Scenario: A normal BO6 gun
- **WHEN** a player takes a normal BO6 gun from the box
- **THEN** it comes as it does without this change

### Requirement: The gun is as strong as the other ultra guns
At the same Pack-a-Punch level, the ultra gun SHALL be stronger than its own legendary version, and its strength SHALL be set by comparing it in-game with an ultra gun of a later map.

#### Scenario: Against its legendary version
- **WHEN** both versions hit the same kind of zombie in the same round at the same Pack-a-Punch level
- **THEN** the ultra gun does more damage per hit

#### Scenario: A normal BO6 gun
- **WHEN** a player shoots with the same gun at legendary rarity or lower
- **THEN** its damage is the game's own
