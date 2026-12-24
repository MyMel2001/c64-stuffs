# DUEL PONG

TWO PLAYERS - THREE LIVES EACH

Two player pong: player one uses port 2 (or W and S), player two port 1 (or I and K). Three lives each.

A Commodore 64 machine code game with 3 lives, music and sound effects. It is built from the shared game engine in `engine/asm` with `xa`.

## How to play

```
PLAYER 1: JOYSTICK PORT 2 OR W S.
PLAYER 2: JOYSTICK PORT 1 OR I K.
THREE LIVES EACH. A MISS LOSES ONE.
```

Two players share the keyboard or two joysticks. Player 1 is on the left, player 2 on the right. Each time you miss you lose a life.

Keys: the joystick in port 2 or W A S D and SPACE move and fire; with a second player, port 1 or I J K L and RETURN. **M** switches the music off and on, **P** pauses and **RUN/STOP** or **Q** returns to the title screen.

Music: A major, tempo 5, pluck.

## To run

Run `./build-and-run.sh` (needs VICE and `xa`), or `../build.sh duel-pong` and mount `../build/duel-pong/duel-pong.d64`. On a C64:

```
LOAD"*",8
RUN
```

## AI Disclosure

Written with Claude.
