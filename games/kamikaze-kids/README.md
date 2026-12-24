# KAMIKAZE KIDS

THEY DIVE AT YOUR SHIP

Enemies dive straight at your ship. Dont stay still.

A Commodore 64 machine code game with 3 lives, music and sound effects. It is built from the shared game engine in `engine/asm` with `xa`.

## How to play

```
MOVE YOUR SHIP WITH THE JOYSTICK.
FIRE TO SHOOT. CLEAR THE ENEMY WAVES.
THEY HOME IN ON YOU.
```

Fly your ship with the joystick and hold fire to shoot. Each wave brings enemies that fly in patterns and shoot back; destroy enough of them to clear the level. Later levels are faster and bring more enemies.

Keys: the joystick in port 2 or W A S D and SPACE move and fire; with a second player, port 1 or I J K L and RETURN. **M** switches the music off and on, **P** pauses and **RUN/STOP** or **Q** returns to the title screen.

Music: A major, tempo 5, pluck.

## To run

Run `./build-and-run.sh` (needs VICE and `xa`), or `../build.sh kamikaze-kids` and mount `../build/kamikaze-kids/kamikaze-kids.d64`. On a C64:

```
LOAD"*",8
RUN
```

## AI Disclosure

Written with Claude.
