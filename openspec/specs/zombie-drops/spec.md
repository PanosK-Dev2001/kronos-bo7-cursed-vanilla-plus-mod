# zombie-drops Specification

## Purpose

Defines what killed zombies leave on the ground, so the floor stays readable: which drops are stopped, what becomes salvage instead, in which modes, and which drops always stay the game's own.

## Requirements

### Requirement: Zombies drop no equipment
Where the rework is on, the random loot of a killed normal, special or elite zombie SHALL NOT be a lethal, a tactical or a scorestreak.

#### Scenario: Normal zombies
- **WHEN** a player kills many normal zombies in a Cursed match
- **THEN** none of them leaves a lethal or a tactical

#### Scenario: Special and elite zombies
- **WHEN** a player kills special and elite zombies in a Cursed match
- **THEN** none of them leaves a lethal, a tactical or a scorestreak as random loot

### Requirement: Basic drops stay
Salvage, armor plates, ammo and self-revive kits SHALL drop from zombies at least as often as in the game without the rework, and each SHALL give the same amount.

#### Scenario: Special zombie
- **WHEN** a player kills a special or elite zombie in a Cursed match
- **THEN** it leaves its large ammo pack as before

#### Scenario: One salvage pile
- **WHEN** a player picks up a salvage pile of a zombie
- **THEN** it gives as much salvage as in the game without the rework

### Requirement: Half of the stopped drops become salvage
Of the drops the rework stops, about half SHALL become one normal salvage pile at the same place. The others SHALL leave nothing.

#### Scenario: Many stopped drops
- **WHEN** the rework has stopped many drops in a match
- **THEN** about half of them became a salvage pile and the rest left nothing

### Requirement: Modes with the rework
The rework SHALL always be on in Cursed, Cursed Survival and Mister Peeks Mayhem. In standard and Survival it SHALL be on only with its option on the CVP OPTIONS page. In every other mode zombies SHALL drop what the game gives them, whatever the option says.

#### Scenario: Cursed with the option Off
- **WHEN** the option is Off and the player starts Cursed, Cursed Survival or Mister Peeks Mayhem
- **THEN** zombies drop no equipment

#### Scenario: Standard and Survival with the option Off
- **WHEN** the option is Off and the player starts a standard or Survival match
- **THEN** zombies drop lethals, tacticals and scorestreaks as the game does

#### Scenario: Standard and Survival with the option On
- **WHEN** the option is On and the player starts a standard or Survival match
- **THEN** zombies drop no equipment

#### Scenario: Other modes
- **WHEN** the option is On and the player starts Directed, Rogue Run or Starting Room
- **THEN** zombies drop what the game gives them

### Requirement: The suppressor keeps its salvage bonus
The extra chance of a salvage pile when a weapon with a suppressor kills a zombie SHALL be as large as in the game, on top of the salvage of the rework.

#### Scenario: Kills with a suppressor
- **WHEN** a player kills many zombies in a Cursed match with a weapon with any suppressor
- **THEN** about 3 in 100 kills leave one more salvage pile, besides what the zombies drop by themselves

#### Scenario: Kills without a suppressor
- **WHEN** a player kills zombies with a weapon without a suppressor
- **THEN** no zombie leaves that extra pile

### Requirement: The GobbleGum Dead Drop brings no equipment
Where the rework is on, the additional loot that Dead Drop makes zombies drop SHALL follow the same rules as their other random loot: no lethals, tacticals and scorestreaks, and about half of those become salvage.

#### Scenario: Dead Drop in Cursed
- **WHEN** a player uses Dead Drop in a Cursed match and kills many zombies in its 5 minutes
- **THEN** they leave clearly more salvage than before, and no lethal, tactical or scorestreak

#### Scenario: Dead Drop without the rework
- **WHEN** a player uses Dead Drop in a standard match with the option Off
- **THEN** zombies drop more salvage and more equipment, as in the game

### Requirement: Vulture Aid stays as it is
Everything the perk Vulture Aid and its augments drop SHALL stay as in the game.

#### Scenario: Picky Eater
- **WHEN** a player with the augment Picky Eater holds Smoke Grenades and kills many zombies in a Cursed match
- **THEN** some of them drop Smoke Grenades, and no other lethal or tactical than the ones the player holds

#### Scenario: Ammo and Essence
- **WHEN** a player with Vulture Aid kills zombies
- **THEN** they drop the perk's ammo and Essence as before

### Requirement: Quest drops stay
An item that a quest or an Easter egg makes a zombie drop SHALL drop as in the game. Zombies to which a boss fight or a quest gives a drop list of its own SHALL keep that list.

#### Scenario: Oscar
- **WHEN** a player kills Oscar on Astra Malorum in a Cursed match
- **THEN** he leaves his special Death Machine

#### Scenario: Bongo side quest
- **WHEN** a player kills Oscar during the Bongo side quest on Astra Malorum
- **THEN** he leaves the trinket the quest needs

#### Scenario: Boss fight
- **WHEN** a player kills zombies in a boss fight whose zombies have a drop list of their own
- **THEN** they drop what the game gives them

### Requirement: Relic challenges stay
While a challenge that unlocks a relic is running, zombies SHALL drop what the game gives them, equipment included.

#### Scenario: Only explosive kills
- **WHEN** a player is in the relic challenge that counts only explosive kills
- **THEN** zombies drop equipment as in the game

#### Scenario: After the challenge
- **WHEN** the challenge is over and the Cursed match goes on
- **THEN** zombies drop no equipment again

### Requirement: Other loot stays
Loot that does not come from a killed zombie SHALL stay as it is: crystals, pods and other things to break, dig sites, rewards, the Mystery Box, the workbench, power-ups, and what players drop.

#### Scenario: Crystal
- **WHEN** a player breaks crystals in a Cursed match
- **THEN** they can still give lethals, tacticals and scorestreaks

#### Scenario: Workbench
- **WHEN** a player opens the workbench in a Cursed match
- **THEN** it sells the same equipment for the same salvage as before
