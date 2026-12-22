# Grab the Auto 6.4

*Steal a car. Shoot a cop. Lose the stars. Repeat.*

A Commodore 64 BASIC V2 game (with a small machine-code engine for the traffic and cops). Note that the LICENSE file in the root of this repository applies to it.

You are a nobody in **Palm Bay**, a neon beach city built from twelve-by-six blocks of apartments, towers, a mall, a park, warehouses, sand, water and a bridge. It is a downscaled, original, sunny-and-sleazy crime playground: only the fun parts. Everything is free: **unlimited weapons, unlimited ammo, no money at all**, so nobody can take any away from you.

## How to play

| Key | Action |
|-----|--------|
| `W` `A` `S` `D` or joystick in port 2 | walk, or drive when you are in a car |
| `SHIFT` or joystick fire | shoot |
| `1` to `5` | pick a gun: fist, pistol, SMG, shotgun, rocket launcher |
| `E` | get out of your car |

* **Cars.** Walk into a parked car three times to break in. Walk into a moving car to carjack it. Cars go twice as fast as you do. Hit another car and yours is wrecked, so you lose a little health and a star goes up.
* **Buildings.** Walk into any door to go inside. The hospital has a heal pad you can stand on; the police station is just for sightseeing, and a very bad place to be wanted.
* **Wanted stars.** Crimes (jacking a car, a wreck, shooting cops, waving a big gun around) raise your wanted level, shown as up to five stars. Cops chase you on foot; from three stars up, cop cars join in and police open fire: after a second and a half in range you lose one health every 2.5 seconds at three stars, 2 seconds at four and 1.5 seconds at five. Hide: get out of sight for a while, or hide indoors (which is faster), and the stars fade away one at a time. Shooting a cop adds a star.
* **Dying.** If your health runs out: **WASTED**. You wake up right outside the hospital, healed, with the stars gone. 
* **Getting caught.** If a cop reaches you on foot and holds you for a second and a half (walk away before then): **BUSTED**. You are released right outside the jail, with the stars gone. 
* **No money.** There isn't any, so there are no fines, no hospital bills and no bribes.

The minimap on the right shows which of the 12 screens you are on; the city scrolls by flipping screens as you cross an edge. Starting up takes about a minute while the city is built; this is normal. After that, changing screens takes about a second.

## To load

Attach `build/grab-the-auto-6.4/grab-the-auto-6.4.d64` and run:

```
LOAD "GRAB-THE-AUTO-6.",8
RUN
```

Or run `./build-and-run.sh` to build and start it in VICE (needs `petcat`, `c1541` and `x64sc`).

`engine.s` and `engine.cfg` are the source of the machine code held in the program's first block of `DATA` lines (assemble with `ca65` and `ld65`).

## Related games

See the other games in this repository's `games` folder.

## AI Disclosure: Written with Claude.
