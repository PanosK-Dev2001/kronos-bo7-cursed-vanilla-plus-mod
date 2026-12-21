# Tasks

## 1. Before building

- [x] 1.1 Finish the check of quests and Easter eggs on Ashes of the Damned, Astra Malorum and Paradox Junction that use the box, ask for a weapon class, or look at a weapon's rarity. Verify that the table in `design.md` names each with its result
- [x] 1.2 Add a switch to `tools/test_tools` that makes every spin give the map's ultra gun. Verify that it compiles with `acts.exe gscc`

## 2. One gun as proof: the XM4 on Ashes of the Damned

- [x] 2.1 Add `cursed_vanilla_plus_ultra_box_weapons.gsc` with the gun table, the loaded check, the roll and the log lines, started from `init()`. Verify that the scripts compile, and in-game that the box gives a gun the screen calls XM4 (its game name)
- [x] 2.2 Give the plain gun instead of the Zombie Build. Verify in-game with a saved XM4 build that the gun has no attachments and no camo, and that a normal BO6 gun from the box still has its build
- [x] 2.3 Set the gun to ultra at the pickup, and make sure it lies on the ground when swapped. Verify in-game and in the log that it is ultra after the pickup, after dropping it and picking it up, and after each Pack-a-Punch level
- [x] 2.4 Look at screenshots of the gun in the box, on the ground and on the HUD. Verify with the user which colours are right and whether the box glow needs a fix
- [x] 2.6 Name the ultra gun Commando, and Predator once Pack-a-Punched, beside the ammo and in its prompt. Verify in-game, and that a normal XM4 is still called XM4
- [x] 2.5 Write the results and hashed names in `docs/NOTES.md` and start the section in `docs/TESTING.md`. Verify that both name the log lines

## 3. Strength

- [x] 3.1 Log the damage of an ultra gun of a later map, of the legendary XM4 and of our ultra XM4, on the same kind of zombie, round and Pack-a-Punch level. Verify that the log has all three numbers
- [x] 3.2 Add the damage number and set it with the user. Verify in the log that the ultra XM4 does about 3 times the legendary one per hit, and that the legendary one is unchanged
- [x] 3.3 Add both to `docs/NOTES.md` and `docs/TESTING.md`. Verify that the measured numbers are there

## 4. The other two guns

- [x] 4.1 Add the Maelstrom on Astra Malorum (Unbalanced, Pack-a-Punched Patch Pending). Verify in-game its name, model on the ground, rarity, attachments and Pack-a-Punch, and set its damage to about 3 times a legendary Maelstrom
- [x] 4.2 Add the Krig C on Paradox Junction (Galil's Wrath, Pack-a-Punched Lamentation II), in both times of the map. Verify the same as in 4.1
- [x] 4.3 Update README, `docs/FEATURES.md`, `docs/CODE_GUIDE.md`, `docs/DEVLOG.md` and the scope lines of `CLAUDE.md`. Verify that each says that Carry Forward is needed and that co-op does not work with it

## 5. Whole check

- [x] 5.1 Carry Forward off, one match on one of the three maps. Verify in the log that the part stopped, and with the user that the box works as before
- [x] 5.2 The real chance: count the hits of our roll in 3000 rolls for rounds 10, 20 and 40 with the test tool. Verify about 30, 60 and 90
- [x] 5.3 Wonderbar, Respin Cycle and the GobbleGum that upgrades the box's gun, each once with the test switch. Verify that the first two decide the result and the third raises the gun's Pack-a-Punch level
- [x] 5.4 A player who already holds the normal version of the gun. Verify what the box gives, and settle it with the user if the ultra one can't come out
- [x] 5.5 Directed, Cursed, Mister Peeks Mayhem and Starting Room. Verify in the log that the part runs in each; in Survival and Cursed Survival that it does not
- [x] 5.6 Resume a saved match with the ultra gun in hand. Verify that the gun and its rarity are still there
- [x] 5.7 Finish one quest or Easter egg from task 1.1 with the ultra gun in hand. Verify with the user that its reward works

## Workflow follow-up

- Ask the user before pushing.
- Archive the change once the user has confirmed it in-game and it is merged.
