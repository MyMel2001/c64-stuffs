# CASTLE SIEGE

STORM THE BRICK CASTLE

Break down the towers and walls of a brick castle with a few unbreakable stones.

A Commodore 64 machine code game with 3 lives, music and sound effects. It is built from the shared game engine in `engine/asm` with `xa`.

## How to play

```
LEFT RIGHT MOVE THE PADDLE.
FIRE SERVES THE BALL.
STORM THE CASTLE.
```

Bounce the ball off the paddle to break every brick. Where the ball hits the paddle decides the angle. Falling bricks of power: the W brick widens the paddle, the heart gives a life and the S brick slows the ball.

Keys: the joystick in port 2 or W A S D and SPACE move and fire; with a second player, port 1 or I J K L and RETURN. **M** switches the music off and on, **P** pauses and **RUN/STOP** or **Q** returns to the title screen.

Music: A major, tempo 5, pluck.

## To run

Run `./build-and-run.sh` (needs VICE and `xa`), or `../build.sh castle-siege` and mount `../build/castle-siege/castle-siege.d64`. On a C64:

```
LOAD"*",8
RUN
```

## AI Disclosure

Written with Claude.
