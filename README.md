# Cursed Vanilla Plus

![Cursed Vanilla Plus: three skulls, the middle one with a crown](docs/images/cursed_vanilla_plus_cover.png)

A Black Ops 7 Zombies mod for the [Kronos](https://github.com/Divity/kronos-data) offline client.

**[Watch the video on YouTube](https://youtu.be/BLA5s3dsQ_A)**: the main changes of version 1.0.

The normal Cursed modes, with a few improvements:

- **Your own starting weapons.** Cursed always starts you with the 1911 and the
  knife. Here you start with the pistol and melee weapon from your normal Zombies
  loadout, built with your saved Zombie Build (attachments, camo, everything).
  With Mister Peeks Mayhem on you also start with your own lethal and tactical.
- **The Smoke Grenade, in every Zombies mode:** a tactical from loot, the workbench or your loadout. Zombies lose track of you in its smoke.
- **Start without an armor vest** and buy your way up from level 1.
- **Der Wunderfizz at round 25,** as in BO6, however many perks you buy. In standard and Starting Room matches it is an option.
- **Less clutter on the floor:** killed zombies drop no lethals, tacticals and scorestreaks, only salvage, armor plates and ammo, with a little more salvage. In standard and Survival matches it is an option.
- **CVP OPTIONS in the Zombies lobby:** turn the start without armor and our HUD on for standard and Survival matches too, the HUD for Rogue Run and Starting Room, Der Wunderfizz at round 25 for standard and Starting Room, and the zombie drops for standard and Survival.
- **Other ammo crate prices,** lower in Mister Peeks Mayhem.
- **Loot outlines in their rarity colour in Cursed Survival, Rogue Run and Starting Room too:** from a distance they were white there.
- **GobbleGums drop their power-up in front of you, in every Zombies mode,** as in BO6, instead of starting it at once.
- **Weapons from the ground get your Zombie Build, in every Zombies mode:** a weapon knocked out of
  the Mystery Box comes with your attachments and camo.
- **The map's own Wonder Weapon in the Mystery Box from the start, in every Zombies mode,** without
  doing its quest first. In Survival the box gives only the Ray Guns,
  except with Mister Peeks Mayhem.
- **An ultra gun in the Mystery Box on the first three maps,** with Kronos's Carry Forward on: the
  Commando (XM4) on Ashes of the Damned, Unbalanced (Maelstrom) on Astra Malorum and Galil's Wrath (Krig C)
  on Paradox Junction. Rare, about 2.5 times the damage of the legendary gun.
- **Every permanent upgrade in Rogue Run from the first match:** the rare starting pistol, both extra portals, and Pack-a-Punch
  crystals, Aether Tools, armor upgrades and Wonder Weapons among the rewards. Nothing is saved to your progress.
- **The same Mystery Box weapons as in the standard mode:** Cursed adds the Ballistic Knife to its box; we
  take it out again. You can still pick it as your melee weapon.
- **A tidier HUD in the Cursed modes,** with the Aetherium theme: the area name without the compass, the self-revive icon on your
  portrait and the ammo count in the weapon circle. In standard, Survival, Rogue Run and Starting Room it is an option.
- **Two fixes beside the ammo, in every Zombies mode:** the Roman numeral boxes are all as bright, and the Pack-a-Punch tier
  sits opposite the ammo mod icon (Aetherium theme).
- **The game's own score feed in standard, Survival, Directed, Rogue Run and Starting Room:** kills in the middle of the screen again ("+150 Critical Melee Kill").
- **Tidier menus, in every Zombies mode:** maps in the right order, no broken or
  duplicate operators, the BO6 camos under their own name, the camo categories in our order (with
  Kronos's BO7 cut content split into BO7 Cut and BO7 PAP), and no level widget or mode box cluttering the menus.
- **GobbleGum HUD fixes, in every Zombies mode:** the START :: EQUIPPED frame and its text sit on the first three
  GobbleGums, and used GobbleGums leave no empty circle (in standard, Survival, Rogue Run and Starting Room only with the HUD option).
- **BO7 and BO6 tabs, in every Zombies mode:** with Kronos's Carry Forward and BO6 Operators on, each weapon
  class and the operator screen get a BO7 and a BO6 tab, switched with the right stick or a click.
- **Start in the Black Ops 7 menu** instead of Call of Duty HQ, and a home page there with only the games.

All changes on one page, by mode: [docs/FEATURES.md](docs/FEATURES.md).

Called "Cursed Starting Loadout" up to v0.3.

## What it does

| Your pregame loadout | You spawn with |
|---|---|
| Starting weapon is a pistol (BO7 or BO6) | That pistol, with its full Zombie Build |
| Starting weapon is anything else | The 1911, with your 1911 Zombie Build |
| Melee weapon picked | That melee weapon, with its Zombie Build |
| No melee picked | The knife, with your knife Zombie Build |
| No Zombie Build saved for the weapon | The weapon as your loadout built it, or the plain default |
| Lethal and tactical, with Mister Peeks Mayhem on | Your own ones, with the game's normal count |
| Lethal and tactical, without Mister Peeks Mayhem | Two Frags and no tactical, as in normal Cursed |

- Active in **Cursed**, **Cursed Survival** and **Mister Peeks Mayhem** only. In every other mode
  matches are untouched, unless you turn an option on (see CVP OPTIONS); only the menus, the HUD, the power-up GobbleGums, the Smoke Grenade, weapons picked up from the ground and the
  Mystery Box's Wonder Weapons change (see Menus, HUD, GobbleGums, Smoke Grenade, Weapons from the ground and Wonder Weapons in the Mystery Box).
- Pack-a-Punch, rarity upgrades and going down all work normally. The stock
  game still makes the 1911 akimbo when you Pack-a-Punch it.
- **Pick right before the match:** on the Confirm Loadout screen of a Cursed
  match, Edit Loadout now opens the pistol and melee slots. The pistol slot
  offers pistols only. Tactical and lethal open only with Mister Peeks Mayhem on
  (Cursed and Cursed Survival); without it they stay locked, as in normal Cursed.
- An empty lethal slot keeps the two Frags. A match you resume keeps the equipment you saved it with.
- Your picks are saved in your normal Zombies loadout, so picking them in the
  Zombies menu works too.

### Start without armor

You spawn with no armor vest and no plates. The armor wallbuy sells one level at a time:

| You own | The wall sells | Price | With Mister Peeks Mayhem | Chalk |
|---|---|---|---|---|
| No vest | Level I | 2500 | 2000 | Blue |
| Level I | Level II | 5000 | 4000 | Purple |
| Level II | Level III | 10000 | 8000 | Orange |
| Level III, when the match sells gold | Gold | 45000 | 45000 | Gold |

- The armor plates on the HUD are hidden until you own a vest. Plates can still drop and be crafted.

### Der Wunderfizz at round 25

Der Wunderfizz is the machine that sells every perk. Black Ops 7 brings it at round 20, or as soon as the team has bought 3 perks
plus one for each player (4 alone, 5 with two players). Here it comes at round 25, as in Black Ops 6, and bought perks don't matter.

- Always in **Cursed**; in **standard** and **Starting Room** with its option (see [CVP OPTIONS](#cvp-options)). In co-op the host's option counts.
- Not in Survival, Cursed Survival, Mister Peeks Mayhem and Directed: there the machine stands from the start, and stays.
- On Rex Infernus it takes the place of Deadshot Daiquiri, so Deadshot stays until round 25. The boss rush of the super Easter egg still brings the machine at once.

### Zombie drops

Killed zombies leave no lethals, tacticals and scorestreaks on the floor any more. Get them at the workbench, from crystals and from the other loot of the map.

- **Zombies still drop** salvage, armor plates, ammo and, very rarely, a self-revive kit.
- **A little more salvage:** half of the drops we stop become a normal salvage pile (50), the others leave nothing.
- **The GobbleGum Dead Drop** still gives more salvage, armor plates and ammo for 5 minutes, but no equipment.
- **Not changed:** Vulture Aid and its augments (Picky Eater drops the equipment you hold), the extra salvage of a suppressor, quest drops such as Oscar's special Death Machine on Astra Malorum,
  zombies of boss fights with drops of their own, and the challenges that unlock a relic.
- Always in **Cursed, Cursed Survival and Mister Peeks Mayhem**; in **standard and Survival** with its option (see [CVP OPTIONS](#cvp-options)). Never in Directed, Rogue Run and Starting Room.
  In co-op the host's option counts.

### CVP OPTIONS

A button in the menu of the Zombies lobby, for mouse and controller. Everything there is Off until you turn it on, and
stays as you left it after a restart.

| Option | When On |
|---|---|
| HUD - CVP rework in Standard | Standard, Survival, Rogue Run and Starting Room matches also show [our HUD](#hud) (Aetherium theme only), and the points of a kill beside your player card as in Cursed (every theme) |
| Armor - CVP rework in Standard | Standard and Survival matches also start without armor, with the wall prices 2500, 5000 and 10000 of [Start without armor](#start-without-armor) |
| Wunderfizz - CVP rework in Standard | In standard and Starting Room matches [Der Wunderfizz comes at round 25](#der-wunderfizz-at-round-25), as in Cursed. Survival never changes |
| Zombie drops - CVP rework in Standard | In standard and Survival matches [zombies drop no lethals, tacticals and scorestreaks](#zombie-drops), as in the Cursed modes |

- The Cursed modes always start without armor and show our HUD, whatever the options say. Rogue Run and Starting Room follow the HUD option, but always keep their own armor and zombie drops.
  Directed is always as standard with all options Off.
- **With the HUD option Off** standard, Survival, Rogue Run and Starting Room have the game's own HUD, empty GobbleGum slots and all. That includes its score feed: a kill shows in the
  middle of the screen. Kronos replaces that feed with the Cursed one; we put it back. Only three fixes
  stay: the place of the START :: EQUIPPED frame, the equally bright I / II / III boxes, and with the Aetherium theme the
  Pack-a-Punch tier (I, II, III) on the circle's edge, opposite the ammo mod icon.
- Co-op is not tested yet. The host's armor option counts for everybody. The HUD option is also read from the host, but
  the other players' screens may not follow it.
- A match saved without a vest can still buy level I when you load it with the option Off.

### Ammo crate prices

| Weapon | Cursed, Cursed Survival | Mister Peeks Mayhem |
|---|---|---|
| Not upgraded | 1000 | 500 |
| Pack-a-Punch 1 | 2500 | 1000 |
| Pack-a-Punch 2 | 5000 | 2500 |
| Pack-a-Punch 3 | 7500 | 5000 |
| Pack-a-Punch 4 | 10000 | 10000 |
| Wonder Weapon, any level | 10000 | 10000 |

Ammo bought from a weapon on the wall keeps the game's own prices. In Cursed Survival, the Mister Peeks
Mayhem prices count when you play it with Mister Peeks Mayhem on.

### Critical melee kills

Cursed gives 130 Essence for every melee kill, critical or not. With this mod a critical melee kill
(a head or neck hit) gives **150**, as in the standard modes.

| Melee kill | Essence | Double Points |
|---|---|---|
| Critical | 150 | 300 |
| Not critical | 130 (as before) | 260 |
| Zombie that gives 10 per kill | 10 (as before) | 20 |

- The Melee Macchiato augment keeps its bonus on top: 160 for a critical kill.
- Special, elite and boss zombies keep their own amounts.
- On Ashes of the Damned the bear quest reward still doubles melee kills: 300 for a critical one.

### GobbleGums

In Black Ops 7 these GobbleGums start their power-up at once. With this mod they drop it on the ground
in front of you, as in Black Ops 6, so you pick it up when you want it.

| GobbleGum | Power-up |
|---|---|
| Kill Joy | Insta-Kill |
| Who's Keeping Score | Double Points |
| Cache Back | Max Ammo |
| On the House | Free perk |
| Power Keg | Full Power |
| Immolation Liquidation | Fire Sale |

- The game looks for a safe spot in front of you first, so the power-up shows up about a second
  later. With no safe spot (a wall, a ledge), it starts at once, as before.
- Reign Drops and all other GobbleGums work as the game made them.
- In every Zombies mode: Cursed, standard and Survival (since 2026-12-17; before, Cursed only).
- The Z-Tron arcade game gives GobbleGums its own rules; there we leave them alone.

### Smoke Grenade

As in Black Ops 6 Zombies: zombies lose track of you while you stand in its smoke, unless they are very close.
In every Zombies mode. Multiplayer is untouched.

| How to get it | Details |
|---|---|
| Loot | As often as the Stun Grenade, about one in four of the common tacticals: from zombies, crystals, dig sites and other random loot |
| Workbench | 250 salvage, the Stun Grenade's price |
| Loadout | In the tactical list of the Zombies loadout, wherever the mode lets you pick a tactical |

- Max Ammo, swapping, Vulture Aid's Picky Eater and the Mule Kick augments work with it.
- **Smoked Out:** five kills from inside one smoke give this medal, and it is on the Medal Collection screen. Modes and
  options that show no medals (Cursed, or our HUD option) do not show this one either.
- Items a quest gives you never turn into smoke.
- Setting: `level.cvp_smoke_grenade` in `src/core/scripts/cursed_vanilla_plus_settings.gsc`.

### Camos and reticles of BO6 Zombie Builds

With Carry Forward on, Kronos gives BO6 weapons from the Mystery Box the attachments of your Zombie Build, but not
the camo. This mod adds the camo of your saved build, in the box and from the ground. Charms and stickers are not
kept by Kronos. File: `src/zombie_builds/ui/cursed_vanilla_plus_bo6_zombie_build_camos_and_reticles_post.lua`.

The reticle of your optic is kept the same way. The weapon you start with gets it a few seconds into the match. Kronos's match script cannot read
one, so a script of ours writes it into the build: `src/zombie_builds/scripts/cursed_vanilla_plus_bo6_zombie_build_reticles.gsc`.

### Weapons from the ground

A weapon on the ground keeps the attachments it lies there with, even when you have a Zombie Build for it.
With this mod, picking it up gives you your Zombie Build of that weapon: its attachments, camo and everything
else. A weapon you knock out of the Mystery Box already lies there with your build, as you saw it in the box.
In Black Ops 7 it has other attachments and no camo.

- In **every Zombies mode**, the standard one too. Multiplayer is untouched.
- Rarity and ammo stay as they were on the ground.
- In co-op, a weapon from the box shows the build of the player who opened it. Whoever picks it up gets their own build, if they have one for it.
- Left as they are: weapons you have no Zombie Build for (Wonder Weapons too), Pack-a-Punched weapons
  (they keep their Pack-a-Punch parts, such as the 1911's explosive rounds), weapons from the
  Pack-a-Punch machine, and weapons a quest or challenge puts on the ground (such as the relic pistol
  on Astra Malorum and the Kowakujo Easter egg weapons with their charms).

### Loot outlines

From a distance, a dropped item has an outline in the colour of its rarity. In Cursed Survival, Rogue Run and Starting Room every
outline was white in Kronos. With this mod they have their colour there too. The other modes always had it.

### Wonder Weapons in the Mystery Box

Each map has its own Wonder Weapon. In Black Ops 7 the Mystery Box only gives it after you finish that
weapon's quest; before that, the box gives the Ray Guns instead. With this mod the box can give the
map's own Wonder Weapon from the start.

- In **every Zombies mode**, the standard one too. Multiplayer is untouched.
- **Survival is the other way round:** there the box never gives the map's own Wonder Weapon, only the Ray Gun
  and the Ray Gun Mark II, also on the Totenreich lighthouse, which adds it without the mod. With **Mister Peeks Mayhem**
  on, Survival is like the other modes: the map's own Wonder Weapon can come out.
- The odds stay the game's own: a Wonder Weapon is rare, the map's own the rarest of them.
- The box's limits stay too: before the quest, one Paradox Junction, Totenreich or Kowakujo Wonder Weapon at a time and
  two Astra Malorum ones; Ashes of the Damned and Rex Infernus have no limit. The quests raise them as usual.
- The quests still work and give their reward. Main quests, upgrades and Easter eggs that need the
  Wonder Weapon accept one from the box. Steps that need the Wonder Weapon *quest* done still need it:
  Astra Malorum's main quest (Oscar's code) and Rex Infernus's anvil Easter egg.
- **Paradox Junction:** its upgrade waits for the Wonder Weapon quest. So there, holding the Wonder Weapon from
  the box starts the upgrade two rounds later. You can still find the parts and build a second weapon until the
  third special zombie of the upgrade is dead. From then on the workbench upgrades instead of builds, and parts left
  on it are gone. Its four side Easter eggs open when the weapon is built or at that moment. Not in Directed, whose
  guidance follows the quest.
- On Ashes of the Damned the quest's reward can't be picked up while you hold an Ashes of the Damned Wonder Weapon
  (the game's rule): swap the one from the box away first.
- **Cursed box = standard box:** Cursed has its own box whose weapons are the standard ones plus the
  Ballistic Knife. In the Cursed modes the box uses the standard list, so the Ballistic Knife is not in it.
  No quest needs it from the box.

### Ultra guns in the Mystery Box

Totenreich, Kowakujo and Rex Infernus each have an ultra rarity gun that only comes from the Mystery Box.
With this mod the first three maps get one too, a Black Ops 6 gun:

| Map | Gun | Name | Pack-a-Punched |
|---|---|---|---|
| Ashes of the Damned | XM4 | Commando | Predator |
| Astra Malorum | Maelstrom | Unbalanced | Patch Pending |
| Paradox Junction | Krig C | Galil's Wrath | Lamentation II |

- **Only with Kronos's Carry Forward on**, which loads the Black Ops 6 guns. Without it these maps have no ultra gun
  and the box is as in Black Ops 7. Kronos plays Carry Forward matches alone.
- **Modes:** standard, Directed, Cursed, Mister Peeks Mayhem and Starting Room. Not Survival or Cursed Survival, and
  Rogue Run has no box.
- **Odds,** per spin: 3% up to round 15, 4% up to round 35, 5% from round 36. Up to round 25 that is as often as all
  Wonder Weapons together, later less often. No roll while you carry it, or when a GobbleGum (Wonderbar, Respin
  Cycle) or a quest decides the spin.
- **The gun:** red (ultra), with no attachments and no camo, not your Zombie Build. Its own name on the HUD and the
  prompt. It stays ultra through Pack-a-Punch, a swap (it lies on the ground) and being picked up again.
- **A normal one in your hands:** the box can still give the ultra one, and the normal one goes on the ground.
- **Damage:** about 2.5 times the legendary gun at the same Pack-a-Punch level, stronger than legendary but not better than the map's Wonder Weapon. The game gives legendary guns 4 times
  and ultra guns 5 times their damage; we multiply the ultra one by 2 more. Hits with the gun butt are unchanged.

### Pack-a-Punch

Two fixes for the Pack-a-Punch machine of Mister Peeks Mayhem, which takes your gun while it upgrades it:

- Akimbo pistols that you held as one pistol (select fire) no longer give you a second gun.
- You then hold your other gun, not the melee weapon.

### HUD

Always in Cursed, Cursed Survival and Mister Peeks Mayhem; in standard, Survival, Rogue Run and Starting Room with the HUD option of
[CVP OPTIONS](#cvp-options); in no other mode. Made for the **Aetherium** HUD theme (the purple lightning), and only on with that theme.
With any other theme you get the game's normal HUD. To have them with every theme, set
`ONLY_WITH_AETHERIUM` to `false` (see Settings).

- **No compass.** When you enter another area, its name shows at the top of the screen for 5 seconds, with the compass effect of your HUD theme behind it.
- **The self-revive icon** (the cross) sits on the bottom right corner of your portrait, so there is no gap next to your player card.
- **The ammo count in the weapon circle.** With a gun, the circle at the bottom right shows your ammo
  instead of the gun's picture, centred, with the reserve under it (both numbers with an akimbo gun). The fire
  mode icons sit under the circle, the ammo mod icon and the Pack-a-Punch tier on its bottom edge. The
  scorestreak box sits at the end of the circle's lightning, with every weapon. Melee weapons keep their
  icon; the Ballistic Knife counts as a gun, since it has ammo. When you switch weapons, the ammo count disappears for
  half a second and comes back in its new place, so you don't see it jump. While you fire, it stays centred: at 9 bullets the 9 is in the middle at once. Akimbo guns keep one place for both numbers, and
  switching them to one gun with select fire hides the count for a quarter of a second.

**The Roman numeral boxes** beside the ammo (I, II and, with Mule Kick, III), in every Zombies mode, whatever the HUD option says, and with every
HUD theme: the box of the weapon in your hands lights up in its rarity colour, equally bright for every slot. The
game drew box III brighter: only box III got the small full-colour piece on its left edge. Boxes I and II get it too now.

**GobbleGums,** in every Zombies mode and with every HUD theme:

- **No empty slots** (standard, Survival, Rogue Run and Starting Room: with the HUD option). A GobbleGum you used leaves no empty circle on the right of the screen. The ones
  you still have stay where they are, and a slot shows again when it gets a GobbleGum back.
  Once every slot is empty, the "Open" prompt under them goes too, and D-pad left no longer opens an
  empty GobbleGum menu: it goes straight to your weapon (select fire, double tap to inspect).
- **The START :: EQUIPPED frame** in the overview (Select during a match) covers the first three
  GobbleGums. The game drew it 88 pixels too far left and 5 too low, over two and a half GobbleGums.
  Its "START :: EQUIPPED" text sits centred above the second GobbleGum, clear of the frame (the game
  left it behind, with the tail of the Q inside the frame).
- **Your GobbleGum pack while you leave a match** sits just below "Saving..." instead of on top of it.

**The Mission Tracker setting,** in every Zombies mode: with "Mission Tracker" Off in the HUD settings, the quest tracker
and its pop-up on a new quest step stay hidden. The game showed them anyway at the start of a match, until you switched
the setting On and Off again. In Directed the tracker always stays on, whatever the setting.

### Menus

These fixes are always on, not only in the Cursed modes. The operator and camo screens may be
shared with the rest of the game, so you may see those two changes outside Zombies as well.

**Lobby menu (experiment).** The Zombies lobby has no tabs at the top. SELECT MATCH, WEAPONS, OPERATORS and CAREER
stand in one list at the top left, the challenges below them, and CVP OPTIONS, the page of this mod, at the bottom, for mouse and controller. Back on one of those pages returns to the lobby,
with the button of that page selected. The bumpers do nothing any more, in the lobby and on those pages. The lobby of a match that is
about to begin has WEAPONS, OPERATORS and CAREER in the same place, and no challenges panel. WEAPONS is grey there, because the game switches it off.

**Maps.** The Map Selection screen lists the maps in this order. Maps that are not named here keep their place.

| Mode | Order |
|---|---|
| Standard, Directed, Cursed | Ashes of the Damned, Astra Malorum, then the rest |
| Survival, Cursed Survival | Vandorn Farm, Exit 115, Zarya Cosmodrome, then the rest |
| Rogue Run | Endurance, then Kowakujo, Paradox Junction and Astra Malorum, each from Hardcore to Casual, then the rest |

**Operators.** The operator select screen hides eight operators: the empty and magenta placeholder tiles, two
robots, two soldiers in grey masks, and a monster without a name. They are only hidden, not locked.
The others are in our own order: the Zombies crew first, then a fixed list chosen by hand (see
[docs/OPERATOR_ORDER.md](docs/OPERATOR_ORDER.md)). An operator the game adds later comes after them, by name,
the BlackCell ones last. THE WARDEN and T.E.D.D., right after the crew, get the crew's purple
background, with its animated effect; so do KLAUS and BRUTUS on the BO6 tab. The lists are `HIDDEN_OPERATORS` and `OPERATOR_ORDER` in
`src/menus/operators/cursed_vanilla_plus_operator_order_post.lua`, and `BACKGROUND_OPERATORS` in
`src/menus/operators/cursed_vanilla_plus_operator_backgrounds_post.lua`.

**Camos.** In the Gunsmith, under Camos > Universal, the BO6 tile showed the BlackCell logo, so there
seemed to be two BlackCell tiles. It now says BO6 and looks like the other tiles.

The camo categories are in our order, read across the rows: Unlocked, Events, Prestige, Ranked Play, CDL,
BlackCell, Promotional on top; Weeklies, Other Camos, BO7 PAP, BO6, MWIII, MWII, BO7 Cut below. Kronos's
BO7 Cut Content is split in two: **BO7 Cut** keeps the 10 camos cut from the game, **BO7 PAP** has the maps'
34 Pack-a-Punch and relic camos (the one that is also in another category last). The `<` `>` arrows inside a
category follow the same order, through every category. The settings are at the top of
`src/menus/weapons/cursed_vanilla_plus_camo_category_order_post.lua`.
On a BO6 weapon the camo categories have their own order, without Unlocked: Promotional, BO7 (Kronos's BO7 Cut,
named BO7 there), BO7 PAP, BO6, MWIII, MWII.

**BO7 and BO6 tabs.** With Kronos's Carry Forward on, each weapon class of the Zombies loadout (PISTOLS,
SHOTGUNS...) lists the BO7 and the BO6 weapons mixed together; with BO6 Operators on, so does the operator
screen. A small header above the list now has two tabs, **BO7** and **BO6**: push the right stick left or right,
or click a tab, to switch. The stick icon beside them shows only while you use a gamepad.

- The lists open on the game of the weapon or operator you have equipped. On the weapon lists the tab stays while you switch classes with the bumpers, and when you come back from the Gunsmith.
- The BO6 weapons all stand under one heading, the list's first (SEASONAL).
- A class without BO6 weapons, or the screens without Carry Forward or BO6 Operators, show no tabs and look as before.
- While a weapon's builds are open, the stick and clicks leave the tabs alone.
- Backing out of a BO6 operator's skins brings you back to the BO6 tab, on that operator.
- On a weapon list with tabs the right stick switches only the tabs; the STATS / MASTERY panel beside it
  switches by itself every 10 seconds instead (`SWITCH_PANEL_EVERY_MS`). Its RS prompt is hidden then. In the builds view, and without tabs,
  the stick switches it as in the game.
- Only BO7 and BO6: no MWIII, MWII or Vanguard tabs.
- The BO6 operators are in an order chosen by hand too, and four are hidden: CHOPPER, COMPETITOR, JACK and JILL
  (see [docs/OPERATOR_ORDER.md](docs/OPERATOR_ORDER.md)). They are recognised by their English names, so in another
  language the order and the hiding do not apply.
- Sometimes Kronos loads you as T.E.D.D. instead of the BO6 operator you picked, with or without this mod
  (seen 2026-12-18; it comes and goes, see `docs/NOTES.md`).

The files are `src/menus/weapons/cursed_vanilla_plus_weapon_tabs_post.lua` and `src/menus/operators/cursed_vanilla_plus_operator_tabs_post.lua`;
the tab pictures are `images/cvp_tab_bo7.png` and `images/cvp_tab_bo6.png`.

**Zombies Intel.** Every audio log, document and artifact is open in the Intel menu. In matches no intel lies on the
maps any more, in every Zombies mode. Quests work as always. Each map's reward box shows as unlocked too, but only there: no reward or XP is
given. Nothing is saved, and with "Unlock Zombies Intel" off the pieces you have not found are back. Files: `src/menus/intel/ui/cursed_vanilla_plus_intel_unlocked_in_menus_post.lua` and
`src/menus/intel/scripts/cursed_vanilla_plus_intel_remove_from_maps.gsc`.

**Rewards box at map selection.** The box at the bottom right shows what a map has to earn. In Kronos it is missing in Rogue Run; now it shows
the game's own rewards there. In Starting Room, Survival and Cursed Survival there is no box: Kronos does not count those rewards, and we have nothing to unlock there.
Astra Malorum had a page CHALLENGES that no other map has; it is gone.
File: `src/menus/lobby/cursed_vanilla_plus_map_rewards_box_post.lua`.

**CVP UNLOCKS.** Two switches in a category of their own at the end of the Debug Options in the settings, On at first. They count from the next match.
- **Intel.** Off: the menus show what you found yourself, and the rest lies on the maps again.
- **Rogue Run Rewards.** Off: you start Rogue Run without the eight permanent upgrades, and its rewards show as not completed. Kronos does not count them, so they can't be earned.
  Custom: choose them one by one under Show More, for example no Wonder Weapons but the rare starting pistol. Change one switch and Custom picks itself.

**Top bar and main menu.** The level, prestige and XP widget in the menus' top bar is gone, with a gamepad and
with mouse and keyboard; the other two groups stay. The mode box at the bottom right of the Black Ops 7 main
menu is gone too, and so are the double XP tokens at the bottom right of the Zombies lobby, also while a match is about to begin, on the loading screen of every Zombies match and in the pause menu (Multiplayer keeps them).
The challenges panel of the lobby where a match is about to begin is gone as well (Zombies only).
The list is `HIDDEN_PARTS` in `src/menus/general/cursed_vanilla_plus_menu_hide_parts_post.lua`.

**Challenges panel.** In the Zombies lobby and in the pause menu of a Zombies match, the panel on the left no longer has the weekly challenges page, and the box
around the daily challenges ends right under the last one. The weekly challenges still count. Multiplayer keeps its
panel. File: `src/menus/lobby/cursed_vanilla_plus_lobby_challenges_panel_post.lua`.

**Tactical list.** The LT53 Kazimir is the last one in the tactical list of the Zombies loadout, below the Cymbal Monkey.
File: `src/menus/weapons/cursed_vanilla_plus_tactical_order_post.lua`.

**Debug Options.** Kronos's Debug Options page in the settings has the icon of PATCH NOTES instead of a white square, and
the two "Combat Roll Camera" rows at its end are gone. The setting itself is still on its own page. Our CVP UNLOCKS have a category of their own at its end.
File: `src/menus/general/cursed_vanilla_plus_debug_options_page_post.lua`.

**Start in Black Ops 7.** The game starts in Call of Duty HQ; once its start-up popups are done, the mod opens
Black Ops 7 for you, once per game start. Not with Vega Menu on (it does the same), and not when the game is
told to start in Multiplayer or Warzone. File: `src/menus/general/cursed_vanilla_plus_boot_into_bo7_post.lua`.

**Only the games in Call of Duty HQ.** Its home page has no FEATURED and no LAST PLAYED tile any more.
Black Ops 7 stands alone in the middle of the screen: opening Warzone crashes the Kronos client. It is still under ALL GAMES. File: `src/menus/general/cursed_vanilla_plus_cod_hq_home_only_games_post.lua`.
The tabs STORE and BATTLE PASS are gone, also from the side panel there (`src/menus/general/cursed_vanilla_plus_cod_hq_hide_store_and_battle_pass_post.lua`), and so are the season
at the top left and the arrow at the right edge (in `HIDDEN_PARTS`, see above). The bumpers go between HOME and ALL GAMES.


**After a game or Kronos update** these fixes are built to step aside: if one no longer fits, you
get the menu as the game makes it. `cod25/poi_reg.log` then says why, in the lines with `[cvp]`.

## Install

**Manual:** the mod has to be put together first, because the files in this repo are sorted by feature.
Run this in the repo folder:

```powershell
powershell -ExecutionPolicy Bypass -File .\build.ps1
```

Then copy the folder `build/cursed_vanilla_plus` into `cod25/kronos/mods/`, and enable
**Cursed Vanilla Plus** in the Kronos launcher. With `-Zip` it also makes a zip of that folder.

**Coming from "Cursed Starting Loadout"?** Same mod, new name. Delete
`cod25/kronos/mods/cursed_starting_loadout`, so the two never run together.

**From this repo (PowerShell):** `deploy.ps1` copies the latest version from the
repo into the game. Run it from the repo folder:

```powershell
powershell -ExecutionPolicy Bypass -File .\deploy.ps1
```

What it does:

- Runs `build.ps1`, which collects the files from the feature folders in `src/` into `build/cursed_vanilla_plus/` and writes the names of the game (`src/core/scripts/game_names.gsc`, `src/core/ui/shared_game_names.lua`) into them.
- Copies `mod.json`, `scripts/*.gsc`, `lua/*.lua` and `images/*.png` (only pictures
  that changed) from there into `cod25/kronos/mods/cursed_vanilla_plus/`.
- Deletes scripts and Lua files there that the repo no longer has (renamed or removed ones).
- Deletes the old compiled cache (`scripts/compiled/*.gscc`), so Kronos
  rebuilds the scripts on the next launch instead of running an outdated copy.
- Warns you if the mod is still installed under its old name as well.
- Touches nothing else in the game folder.

Options:

| Option | Does |
|---|---|
| `-Diag` | Also deploys the diagnostic tool (`tools/starting_loadout_diag`) |
| `-MenuDiag` | Also deploys the menu diagnostic (`tools/loadout_menu_diag`). Never enable it together with the mod |
| `-ArmorDiag` | Also deploys the armor diagnostic (`tools/armor_wallbuy_diag`). Never enable it together with the mod |
| `-TestTools` | Also deploys the test tools (`tools/test_tools`): an open map, Essence and salvage, certain guns from the Mystery Box, and counts of damage, drops and odds. [All switches](tools/README.md#test_tools) |
| `-UiInspector` | Also deploys the UI inspector (`tools/ui_inspector`), which logs HUD and menu parts. Changes nothing |
| `-KronosDir "<path>\cod25\kronos"` | Your Kronos install is not at the default `D:\Games\Kronos BO7\cod25\kronos` |

Why `-ExecutionPolicy Bypass`: Windows blocks local `.ps1` scripts by default.
This runs the script once without changing any Windows setting. If you have
allowed local scripts (`Set-ExecutionPolicy -Scope CurrentUser RemoteSigned`),
plain `.\deploy.ps1` works too.

**Development loop:** edit in the repo → run `check.ps1` → run `deploy.ps1` → start a Cursed match
→ check `cod25/kronos/cursed_vanilla_plus/debug_<mode>.json`.

## Settings

Each setting is at the top of its file:

| Setting | Default | Does |
|---|---|---|
| `level.cvp_debug` | `1` | Writes a log per mode to `cod25/kronos/cursed_vanilla_plus/debug_<mode>.json` |
| `level.cvp_self_revive_icon_on_portrait` in `src/core/scripts/cursed_vanilla_plus_settings.gsc` | `1` | `0` leaves the self-revive icon next to the armor plates |
| `level.cvp_show_only_area_name` in the same file | `1` | `0` keeps the normal compass |
| `level.cvp_bright_weapon_slot_numerals` in the same file | `1` | `0`: the Roman numeral boxes I and II stay dimmer than III, as in Black Ops 7 |
| `level.cvp_critical_melee_kill_essence` in the same file | `150` | Essence for a critical melee kill, before Double Points; `130` is the game's own amount |
| `level.cvp_power_up_gums_drop_in_front` in the same file | `1` | `0`: GobbleGums start their power-up at once, as in Black Ops 7 |
| `level.cvp_picked_up_weapons_use_zombie_build` in the same file | `1` | `0`: weapons picked up from the ground stay as they lie there |
| `level.cvp_box_drops_use_zombie_build` in the same file | `1` | `0`: a weapon you knock out of the Mystery Box lies there with the game's attachments |
| `level.cvp_box_map_wonder_weapons` in the same file | `1` | `0`: the Mystery Box gives the map's own Wonder Weapon only after its quest, as in Black Ops 7 (and Survival as in Black Ops 7 too) |
| `level.cvp_box_same_weapons_as_standard` in the same file | `1` | `0`: in Cursed the box also gives the Ballistic Knife, as in Black Ops 7 |
| `level.cvp_box_weapon_starts_paradox_upgrade` in the same file | `1` | `0`: on Paradox Junction the upgrade waits until you build the Wonder Weapon, also with one from the box |
| `level.cvp_box_survival_only_ray_guns` in the same file | `1` | `0`: in Survival the box can give the map's own Wonder Weapon, as in Black Ops 7. With Mister Peeks Mayhem it always can |
| `level.cvp_no_intel_on_maps` in the same file | `1` | `0`: the Zombies Intel you have not found lies on the maps again, also with "Unlock Zombies Intel" on |
| `level.cvp_wunderfizz_round` in the same file | `25` | The round Der Wunderfizz comes in, in Cursed, and in standard and Starting Room with the option; `0`: as in Black Ops 7 |
| `level.cvp_zombie_drops_no_equipment` in the same file | `1` | `0`: killed zombies drop lethals, tacticals and scorestreaks in every mode, as in Black Ops 7 |
| `level.cvp_stopped_drops_to_salvage_percent` in the same file | `50` | How many in 100 of the stopped drops become a salvage pile; `0`: none, `100`: all |
| `level.cvp_ultra_box_weapons` in `src/core/scripts/cursed_vanilla_plus_settings.gsc` | `1` | `0`: no ultra gun in the Mystery Box of the first three maps |
| `level.cvp_ultra_chance_early_rounds`, `_middle_rounds`, `_later_rounds` in the same file | `3`, `4`, `5` | How often a spin gives that ultra gun, in percent: rounds 1 to 15, 16 to 35, and from 36 |
| `level.cvp_ultra_damage_commando`, `_unbalanced`, `_galils_wrath` in the same file | `2` | Times the game's own damage of each ultra gun; `2` = about 2.5 times its legendary version, `2.5` about 3 times, `1` about 1.2 times |
| `level.cvp_level_..._vest_price` in `src/armor/scripts/cursed_vanilla_plus_armor_prices.gsc` | see Start without armor | Armor prices, one set for Mister Peeks Mayhem and one for the other Cursed modes |
| `level.cvp_ammo_price_...` in `src/economy/cursed_vanilla_plus_ammo_crate_prices.gsc` | see Ammo crate prices | Ammo prices, one set for Mister Peeks Mayhem and one for the other Cursed modes |
| `ONLY_WITH_AETHERIUM` in `src/hud/ui/cursed_vanilla_plus_hud_changes_allowed_post.lua` | `true` | `false` shows our HUD changes with every HUD theme |
| `CIRCLE_MIDDLE`, `FIRE_MODE_LEFT`, `SCORESTREAK_MOVE` in `src/hud/ui/cursed_vanilla_plus_ammo_in_weapon_circle_post.lua` | see the file | Where the ammo numbers and the fire mode icons go (confirmed centred by hand: see `docs/NOTES.md` before changing them), and how far the scorestreak box moves from the game's place |
| `AMMO_MOD_MIDDLE`, `PAP_TIER_MIDDLE` in the same file | see the file | Where the ammo mod icon and the Pack-a-Punch tier sit on the circle's edge |
| `PAP_TIER_MIDDLE_GAME_LOOK` in the same file | `266, 195` | Where the Pack-a-Punch tier sits while the corner has the game's look |
| `MELEE_WITH_AMMO` in the same file | `ballisticknife` | Melee weapons that show their ammo in the circle instead of their icon |
| `SECONDS_HIDDEN_AT_SWITCH`, `SECONDS_HIDDEN_AT_SELECT_FIRE`, `FADE_IN_MS` in the same file | `0.5`, `0.25`, `150` | How long the ammo count stays hidden after a weapon switch, and after select fire with akimbo guns (exact to about 0.1 second; `0` = never hidden), and how softly it comes back (1000 = one second) |
| `SECONDS_VISIBLE` in `src/hud/ui/cursed_vanilla_plus_area_name_without_compass_post.lua` | `5` | How long the area name stays; `0` = always |
| `DISTANCE_FROM_TOP` in the same file | `33` | How far the area name is from the top, on a screen 1080 high |
| `THEME_EFFECT_SIZE` in the same file | `0.75` | Size of the HUD theme's effect behind the area name; `0` = none |
| `MAP_NAME_ORDER`, `SURVIVAL_CARD_ORDER`, `ROGUE_RUN_CARD_ORDER` in `src/menus/lobby/cursed_vanilla_plus_map_selection_order_post.lua` | see Menus | The order of the maps |
| `HIDDEN_OPERATORS` in `src/menus/operators/cursed_vanilla_plus_operator_order_post.lua` | 8 operators | Operators that are not shown. Remove a line to bring one back |
| `OPERATOR_ORDER` in the same file | 52 operators | The order of the screen, by loot id; see `docs/OPERATOR_ORDER.md` |
| `BO6_OPERATOR_ORDER` in the same file | see `docs/OPERATOR_ORDER.md` | The order of the BO6 tab, by English name |
| `HIDDEN_BO6_OPERATORS` in the same file | 4 operators | BO6 operators that are not shown, by English name |
| `SORT_OTHER_OPERATORS` in the same file | `true` | For operators in neither order list: `true` puts them in order of their names, BlackCell last; `false` keeps the game's order |
| `LOG_OPERATOR_LIST` in the same file | `false` | `true` writes all operators as the screen shows them, with place, name and id, to find the id of one |
| `HEADER_PLACE` in `src/menus/operators/cursed_vanilla_plus_operator_tabs_post.lua` and in `src/menus/weapons/cursed_vanilla_plus_weapon_tabs_post.lua` | see the files | Where the BO7 / BO6 header sits and its size, in the screen's units (1920 x 1080) |
| `TAB_PICTURES` in the same two files | `cvp_tab_bo7`, `cvp_tab_bo6` | The tab pictures in `images/`; without them the tabs show "BO" and the number in its colour (`NUMBER_COLORS`) |
| `STICK_PUSHED`, `STICK_CENTERED` in the same two files | `0.6`, `0.3` | How far the right stick must go to switch tabs, and come back before the next switch |
| `NAME_STARTS` in `src/menus/weapons/cursed_vanilla_plus_weapon_tabs_post.lua` | `sat_`, `t10_` | How a weapon's game name tells BO7 from BO6 |
| `SWITCH_PANEL_EVERY_MS` in the same file | `10000` | How often the STATS / MASTERY panel switches by itself while the tabs are shown, in milliseconds; `0` = never |
| `LOG_WEAPON_LIST` in the same file | `false` | `true` writes each weapon list to the log, weapon by weapon |
| `HIDE_IN_SURVIVAL` in `src/menus/lobby/cursed_vanilla_plus_map_rewards_box_post.lua` | `true` | `false`: the three Survival maps that have a rewards box in Kronos show it again |
| `HIDE_CHALLENGES_PAGE` in the same file | `true` | `false` brings the page CHALLENGES of Astra Malorum back |
| `BACKGROUND_OPERATORS` in `src/menus/operators/cursed_vanilla_plus_operator_backgrounds_post.lua` | THE WARDEN, T.E.D.D. (`crew`) | Operators with a crew background: `crew` (the game's crew image, with its effect) or `plain` (only a colour of ours) |
| `BACKGROUND_BO6_OPERATORS` in the same file | KLAUS, BRUTUS (`crew`) | The same for BO6 operators, by English name |
| `PLAIN_BACKGROUND_COLOR` in the same file | crew purple | The colour of the `plain` background, red, green and blue from 0 to 1 |
| `HIDE_WEEKLY_PAGE` in `src/menus/lobby/cursed_vanilla_plus_lobby_challenges_panel_post.lua` | `true` | `false` brings the weekly challenges page back |
| `FIT_BOX_TO_DAILY_ROWS` in `src/menus/lobby/cursed_vanilla_plus_lobby_challenges_panel_post.lua` | `true` | `false` leaves the box of the daily challenges as high as the game has it |
| `TILE_ORDER` in `src/menus/weapons/cursed_vanilla_plus_camo_category_order_post.lua` | see Menus | The order of the camo categories after Unlocked, as you read the screen. Categories not in it come after |
| `READ_ACROSS_ROWS` in the same file | `true` | `false`: the order goes down each column instead (the screen fills its two rows column by column) |
| `PAP_CAMO_NAMES` in the same file | `sat_camo_pap_`, `sat_camo_relic_` | Which camos of Kronos's BO7 Cut Content go to BO7 PAP; the rest stays in BO7 Cut |
| `LAST_PAP_CAMO_NAMES` in the same file | `sat_camo_pap_global_` | BO7 PAP camos shown last |
| `LOG_CAMO_TILES` in the same file | `false` | `true` writes the tile order and the split to the log |
| `TILE_ORDER_ON_BO6` in the same file | see Menus | The camo category order on a BO6 weapon |
| `HIDE_UNLOCKED_ON_BO6` in the same file | `true` | `false` keeps the Unlocked tile on BO6 weapons |
| `CUT_TILE_NAME_ON_BO6` in the same file | `BO7` | The name of the BO7 Cut tile on a BO6 weapon |
| `HIDDEN_PARTS` in `src/menus/general/cursed_vanilla_plus_menu_hide_parts_post.lua` | top bar level, main menu mode box, Zombies lobby tokens, challenges of the match lobby, season and arrow in Call of Duty HQ | Menu parts that are hidden. Remove a line to bring one back |
| `ONLY_BLACK_OPS_7` in `src/menus/general/cursed_vanilla_plus_cod_hq_home_only_games_post.lua` | `true` | Only Black Ops 7 under GAMES in Call of Duty HQ. `false` brings Warzone back |
| `GAMES_TOP` in `src/menus/general/cursed_vanilla_plus_cod_hq_home_only_games_post.lua` | `290` | How far down the games stand on the home page of Call of Duty HQ; the game's own place is 190 |
| `HIDE_EMPTY_SLOTS` in `src/gobblegums/ui/cursed_vanilla_plus_gobblegum_hud_fixes_post.lua` | `true` | `false` shows used GobbleGums as empty circles again |
| `HIDE_OPEN_PROMPT_WHEN_ALL_EMPTY` in the same file | `true` | `false` keeps the "Open" prompt when all GobbleGum slots are empty |
| `BLOCK_OPEN_WHEN_ALL_EMPTY` in the same file | `true` | `false` lets D-pad left open the GobbleGum menu with no GobbleGums (then your second press reaches the weapon) |
| `CENTRE_FRAME_ON_FIRST_THREE` in the same file | `true` | `false` leaves the START :: EQUIPPED frame where the game puts it |
| `CENTRE_LABEL_ON_FIRST_THREE` in the same file | `true` | `false` leaves the START :: EQUIPPED text where the game puts it |
| `KEEP_PACK_BELOW_SAVING` in the same file | `true` | `false` leaves the GobbleGum pack over "Saving..." while you leave a match |
| `GAP_BELOW_SAVING` in the same file | `8` | Pixels between "Saving..." and the pack |
| `LABEL_GAP_ABOVE_FRAME` in the same file | `5` | Pixels (on a screen 1080 high) between that text and the frame |
| `OPTION_ROWS` in `src/menus/lobby/cursed_vanilla_plus_lobby_cvp_options_post.lua` | 3 options | The rows of the CVP OPTIONS page: name, description, and the name each is remembered under |
| `BUTTON_TEXT`, `PAGE_TITLE`, `ROWS_HEADING` in the same file | see the file | The texts of the button and the page |
| `MENU_ORDER`, `MATCH_LOBBY_ORDER` and the places in `src/menus/lobby/cursed_vanilla_plus_lobby_button_list_post.lua` | see the file | The buttons of the two Zombies lobbies from top to bottom, and where they and the challenges sit |
| `DEBUG_LOG` in `src/core/ui/cursed_vanilla_plus_debug_log_menu_post.lua` | `true` | Writes `[cvp]` lines about the menus and the HUD to `cod25/poi_reg.log` |

## Repository layout

| Path | What |
|---|---|
| `src/` | The mod, one folder per feature. [src/README.md](src/README.md) lists the folders; each has a README of its own |
| `tools/` | Small mods that help us test and look inside the game. Not part of the mod. [tools/README.md](tools/README.md) explains each |
| `docs/FEATURES.md` | Every change in one line, grouped by the modes it works in |
| `docs/release_notes/` | What each version changes, for players. One file per version |
| `docs/DECISIONS.md` | Which mode gets what, and what must stay as it is |
| `docs/NOTES.md` | Engine facts: hooks, loadout fields, Zombie Builds, weapon names, test results |
| `docs/CODE_GUIDE.md` | What all files share: naming, the timeline of a match, the variables, and the rules the code must keep |
| `docs/DEVLOG.md` | How the mod was built, and the pitfalls on the way |
| `docs/OPERATOR_ORDER.md` | The order of the operator screen, BO7 and BO6 |
| `docs/TESTING.md` | What is tested in the game and what is not yet, by feature |
| `openspec/` | Specs of the features, and the archived plans behind them |
| `CLAUDE.md`, `.claude/skills/` | Project guide for coding agents, and their step-by-step instructions: check, deploy and read the logs, add a feature, open a pull request with a style review, release |
| `build.ps1` | Puts the mod together from `src/`, as Kronos wants it, in `build/` |
| `check.ps1` | Checks the mod without the game: compiles the scripts, looks for calls to functions that do not exist, runs the Lua tests, and looks if the description in `mod.json` is too long |
| `tests/` | The Lua tests, one per menu or HUD file, in the same feature folders as `src/` ([how they work](tests/README.md)) |
| `deploy.ps1` | Builds the mod and copies it into the Kronos mods folder |

## License

[MIT](LICENSE). Use it, change it, build something better on top of it: just
keep the copyright notice so the credit stays with the code.

## Credits

- Kronos and its built-in scripts for the loadout callback and the storage API.
