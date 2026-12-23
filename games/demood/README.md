# DEMOOD

*DOOMED spelled backwards: half tech demo, half serious game.*

A first-person shooter for the Commodore 64 in the spirit of DOOM (1993), written in 6502 machine code around a raycasting engine built for the C64's character mode. It has twenty-one levels in three episodes, five difficulty settings, eight kinds of monster, six weapons, keycard doors, secret rooms, a boss, and a surprise behind the boss.

Everything in it is original: the story, the names, the monsters, the maps and the art are not DOOM's. The only thing it borrows is the idea.

## Story

On Pallas-9, a moon of nothing much, the Ouroboros Concern built the ICON: a mind of iron and glass meant to run every light in the outer system. It woke up hungry instead. You are Sergeant Vex, your ship is gone, and your sidearm is not. Fight down through twenty-one levels, from Hangar Zero to the Icon's chamber, and switch it off.

What happens when you walk *behind* the Icon is a secret. Be careful how close you stand.

## Running it

Build it (see below), then load `build/demood/demood.d64` or `demood.prg` on a real C64 or in VICE:

```
LOAD"DEMOOD",8,1
RUN
```

It runs on a PAL or NTSC C64 with no extra hardware (the machine is detected at start-up, and the game logic is timed in tics so it plays at the same speed on both). The VICE command line `x64sc -autostart demood.d64` also works.

## Controls

| Key | Action |
|---|---|
| W / S | walk forward / back |
| A / D | turn left / right |
| Q / E | strafe left / right |
| cursor keys | the same as W/S/A/D (cursor down/right, SHIFT for up/left) |
| SPACE, CTRL or C= | fire |
| Z, X or RETURN | use: open doors, flip switches. Walking into a door opens it too |
| 1 to 6 | choose a weapon |
| F | switch between fast (10 frames a second) and smooth (7 frames a second) rendering |
| P | pause |
| RUN/STOP | give up and go back to the title screen |

A joystick in port 2 works too: up/down walk, left/right turn, fire is fire. The menu uses the same keys: W/S or cursors to choose a difficulty, fire to go.

Level exits are switch panels set into the wall. Walk up to one and press use.

## Difficulty

| Level | Name | Notes |
|---|---|---|
| 1 | TOURIST | few monsters, you take half damage, ammo doubled |
| 2 | ROOKIE | |
| 3 | VETERAN | the intended way to play |
| 4 | HARDENED | more monsters |
| 5 | MAYHEM | every monster, faster and quicker to shoot back, ammo doubled |

## Weapons

| # | Weapon | Ammo | Notes |
|---|---|---|---|
| 1 | Knuckles | none | for when everything else is empty |
| 2 | Sidearm | bullets | you start with it |
| 3 | Pump Gun | shells | a spread of pellets, great up close |
| 4 | Rattler | bullets | fast, and it eats ammo |
| 5 | Lobber | rockets | splash damage. Do not use it on things next to you |
| 6 | Arc Rifle | cells | energy bolts |

## Monsters

| Monster | Notes |
|---|---|
| Husk | the Concern's rank and file; fires a pistol |
| Buck | carries a shotgun |
| Cinder | burning thing that throws fireballs |
| Hog | heavy, tough, bites |
| Shade | a Hog you can barely see |
| Wisp | flying head that charges at you |
| Glare | a floating eye that fires slow balls of plasma |
| Warden | a tower of armour and bad temper |
| Barrels | explode, so shoot them from a distance. Or at a Warden |

## Levels

**Episode 1: the outpost**

1. Hangar Zero
2. Coolant Loops
3. Cargo Bays
4. Refinery Row
5. Barracks
6. Command Deck
7. Relay Tower (a Warden guards the lift)

**Episode 2: the deep**

8. Specimen Vaults
9. Flooded Tunnels
10. The Boneyard
11. Core Processing
12. The Kennels
13. Archive Stacks
14. Furnace Works (two Wardens)

**Episode 3: the Icon**

15. The Descent
16. Mirror Halls
17. Crypt of Wire
18. The Arena (three Wardens)
19. Server Cathedral
20. The Gatehouse (the Gate Wardens hold the last door)
21. The Icon's Chamber

Red, blue and yellow keycards open the matching doors. Some walls are not walls. Each level ends with a score screen: kills, items, secrets and time against par.

## How it works (the tech demo half)

* **The view** is 40 x 18 characters in multicolor character mode. Wall slices are drawn with pre-built characters (a full block, plus seven top and seven bottom edge characters for every distance and style), so a column of wall costs a handful of byte writes instead of pixel plotting. Ceiling and floor are the two background colours, shared by all columns.
* **The raycaster** steps through the 32 x 32 map with a digital differential analyser, with four unrolled copies of the inner loop (one for each ray direction). Position is 8.8 fixed point, 1024 angles make a full turn, and multiplication is done with tables of squares. Each column costs about 2,000 cycles. Fast mode casts every second column and copies it, which brings a frame from about seven PAL frames to about five.
* **Monsters and items** are hardware sprites. The nearest six get one each (taller ones are two sprites stacked and, when close, expanded), chosen every frame. A depth vote against the wall heights decides whether a sprite is drawn in front of or behind the walls.
* **The weapon** and **the face** are sprites as well, and a few characters of text in the bottom seven rows make up the status bar.
* **The sound** is a two-voice SID tune with the third voice kept for sound effects.
* **The levels**: nine are hand-drawn ASCII maps in `tools/leveldata.py`; the other twelve are made by `tools/lvgen.py`, a seeded generator that lays rooms on a grid, joins them with a spanning tree, puts key doors along the main path, hides secret closets and scales the monsters and pickups to a power setting (the same seed always gives the same level). `tools/levels.py` compiles all of them and checks that every key, monster and exit can be reached (with locked doors and gates taken into account) before it writes the run-length encoded data. The data is spread over the free gaps in memory: after the sprites, in the main data block and after the second code block.
* **The art** (every sprite and the character set) is generated by Python in `tools/gen_sprites.py` and `tools/gen_charset.py`.

## Building

You need `xa` (xa65), Python 3 and VICE's `c1541`.

```
./build.sh                 # builds ../build/demood/demood.prg and demood.d64
../build.sh demood         # the same, through the games build script
```

Everything under `gen/` is generated and ignored by git. `build-dev.sh` is a quicker build that leaves the program in `gen/demood.prg`, and `tools/play.py` runs it in VICE with scripted input and saves a screenshot, which is how the game was tested (see `tools/play.py` and `tools/perf.py`).

Layout of the source:

| File | What it holds |
|---|---|
| `src/main.s` | start-up, interrupt, input, player movement, level loader, the main loop |
| `src/cast.s`, `src/data.s` | the raycaster |
| `src/ent.s`, `src/mon.s` | entities, monsters, weapons, pickups, projectiles |
| `src/spr.s`, `src/hud.s` | sprites and the status bar |
| `src/screens.s`, `src/story.s`, `src/text.s` | title, menu, story pages, score screen |
| `src/snd.s` | sound and music |
| `tools/` | table, art and level generators and the test runner |

## License

[C42, the Creator's Semi-Open Software License](../../LICENSE), copyright Samuel Lord. Personal use is free; commercial use needs a paid license.

## AI Disclosure: Written with Claude.

All of DEMOOD was written with Claude: the engine, the game, the maps, the art, the music and the story. It is also in the story. Look behind the Icon.
