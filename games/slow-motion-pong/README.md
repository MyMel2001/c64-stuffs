# SLOW MOTION

A SLOW BALL AND A STUBBORN OPPONENT

Everything is slow, but the opponent barely ever misses.

A Commodore 64 machine code game with 3 lives, music and sound effects. It is built from the shared game engine in `engine/asm` with `xa`.

## How to play

```
MOVE YOUR PADDLE UP AND DOWN.
RETURN THE BALL. DONT LET IT PAST.
THE COMPUTER IS TOUGH.
```

Move your paddle up and down to return the ball. Where the ball hits the paddle decides its angle. Beat the computer to the target score to reach the next level.

Keys: the joystick in port 2 or W A S D and SPACE move and fire; with a second player, port 1 or I J K L and RETURN. **M** switches the music off and on, **P** pauses and **RUN/STOP** or **Q** returns to the title screen.

Music: A major, tempo 5, pluck.

## To run

Run `./build-and-run.sh` (needs VICE and `xa`), or `../build.sh slow-motion-pong` and mount `../build/slow-motion-pong/slow-motion-pong.d64`. On a C64:

```
LOAD"*",8
RUN
```

## AI Disclosure

Written with Claude.
