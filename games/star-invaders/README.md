# STAR INVADERS

THE ALIENS ARE COMING AGAIN

Classic alien invaders: rows of aliens march across the screen dropping bombs on you.

A Commodore 64 machine code game with 3 lives, music and sound effects. It is built from the shared game engine in `engine/asm` with `xa`.

## How to play

```
LEFT RIGHT MOVE. FIRE SHOOTS.
SHOOT THE ALIENS BEFORE THEY LAND.
HIDE BEHIND THE SHIELDS.
```

Shoot all the aliens. They march sideways, drop a row at the edge and speed up as there are fewer of them. Shields protect you but crumble. If they reach the ground, it is over. The bonus ship flying across the top scores extra.

Keys: the joystick in port 2 or W A S D and SPACE move and fire; with a second player, port 1 or I J K L and RETURN. **M** switches the music off and on, **P** pauses and **RUN/STOP** or **Q** returns to the title screen.

Music: A major, tempo 5, pluck.

## To run

Run `./build-and-run.sh` (needs VICE and `xa`), or `../build.sh star-invaders` and mount `../build/star-invaders/star-invaders.d64`. On a C64:

```
LOAD"*",8
RUN
```

## AI Disclosure

Written with Claude.
