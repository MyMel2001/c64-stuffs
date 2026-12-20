# Candy Chase

Grab the peanut butter candy before the alien does. Whoever eats the most pieces wins the round.

A Commodore 64 BASIC V2 game. Note that the LICENSE file in the root of this repository applies to it.

## How to play

There are 31 pieces in an open field. Against the computer, the alien waits for your first move. Tap a direction and you keep moving that way until you pick another or reach the edge.

| Who | Keyboard | Joystick |
|---|---|---|
| You, player 1 (`@`) | `W` `A` `S` `D` | port 2 |
| Alien, player 2 (club shape) | `I` `J` `K` `L` | port 1 |

If the alien catches you, you drop 3 pieces back onto the field and the alien is thrown to a far corner. `Q` leaves a round.

On the title screen:

- **1**: play against the computer's alien.
- **2**: two players, one as the alien. Rounds won are counted until you return to the title.

## Levels and passwords

Against the computer there are 20 levels and 3 lives. The alien gets faster and notices you from further away. An 8-letter password stores your level and score: press **P** on the title screen to use it. Two-player games have no password.

## To load

Run `./build-and-run.sh` (needs VICE), or put the program on a disk and type:

```
LOAD"CANDY-CHASE",8
RUN
```

## AI Disclosure

Written with Claude.
