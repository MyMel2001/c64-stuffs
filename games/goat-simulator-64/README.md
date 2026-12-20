# GOAT SIMULATOR 64 — Player Manual

*A demake of Goat Simulator for the Commodore 64.*

---

## Overview

Goat Simulator 64 is a small, chaotic sandbox game. You play as a goat loose in a village or a seaside town. Your goal is to rack up as many points as you can by causing trouble: headbutting people, bouncing on trampolines, and getting run over by a hillbilly in a pickup truck. There are no quests. Just you, the goat, and the score.

The game has two modes. **Time Attack** gives you 120 seconds to score as much as you can. **Free Roam** has no clock, so you can wander and cause trouble for as long as you like, and it keeps its own leaderboard.

---

## Requirements

- Commodore 64 or an emulator such as VICE
- A disk drive at device 8 with a formatted disk (for high scores)
- Joystick in Control Port 2 (optional; the keyboard works too)

---

## Loading and Starting

1. Load and run the program with `LOAD"*",8,1` FOLLOWED BY `RUN`.
2. The title screen appears. Press **SPACE**.
3. Choose a mode (see Game Modes).
4. Choose a map (see Maps).
5. Play!

On the first run, the disk drive may show a file-not-found message. This is normal when no high score files exist yet. The game loads default high scores and continues.

---

## Game Modes

**1 — TIME ATTACK**
You have 120 seconds. A clock is shown at the bottom of the screen. When time runs out, the game ends and your score is checked against the Time Attack top 10.

**2 — FREE ROAM**
There is no clock. The status bar shows `Q=QUIT` in place of the time. Press **Q** at any time to end the run. Your score is checked against the Free Roam top 10, which is separate from Time Attack.

---

## Maps

**1 — GOATVILLE**
A village of houses, roads, and a hillbilly's pickup route. Good for headbutting and for running into hillbillies.

**2 — GOAT CITY BAY**
A seaside town with water, sand, and a boardwalk. Both maps have trampolines and mattresses side by side for combo points.

---

## Controls

| Action            | Joystick (Port 2)   | Keyboard          |
|-------------------|---------------------|-------------------|
| Move up           | Up                  | W                 |
| Move down         | Down                | S                 |
| Move left         | Left                | A                 |
| Move right        | Right               | D                 |
| Headbutt / Action | Fire                | SPACE             |
| Quit (Free Roam)  | —                   | Q                 |

Movement is one square at a time. If you hold a direction, you keep moving. If you move diagonally, the game uses the horizontal direction.

---

## Continue Passwords

Press **P** during play to pause and get a password, then **SPACE** to play on or **Q** to return to the menu. To continue later, choose **3** on the mode screen and type the password (spaces are optional). It restores the mode, map, score, time used and your position. Cars, people and the mattress are placed afresh.

---

## Goat Actions and Scoring

| Action                                   | Points | How to do it                                                                 |
|------------------------------------------|--------|------------------------------------------------------------------------------|
| Headbutt the farmer                      | +100   | Stand next to the farmer (the `F`) and press FIRE or SPACE. The farmer teleports to a new spot. |
| Bounce on a trampoline                   | +50    | Walk onto the trampoline.                                                    |
| Trampoline to mattress (combo)           | +500   | Land on the mattress within about 3 seconds of your last trampoline bounce.  |
| Flop onto the mattress (plain)           | +20    | Land on the mattress more than 3 seconds after a bounce.                     |
| Get run over by the hillbilly            | +350   | Let the hillbilly's pickup (the `H`) hit your goat. You return to your starting spot. |
| Get run over by a taxi, sports car or van | +200 / +400 / +250 | Stand in the way of the `T`, `S` or `V`. |
| Headbutt a pedestrian                    | +75    | Stand next to a `&` and press FIRE or SPACE. |

**Tips for points:**
- Bounce on the trampoline, then reach the mattress quickly for the big combo.
- The farmer moves around. Chase him down for repeated headbutts.
- The hillbilly drives along the road. Stand in his path to get run over and earn the bonus.

---

## Symbols on Screen

| Symbol | Meaning                                      |
|--------|----------------------------------------------|
| `G`    | Your goat                                    |
| `F`    | The farmer (headbutt target)                 |
| `H`    | The hillbilly's pickup truck                 |
| `T` `S` `V` | Taxi, sports car, van                   |
| `&`    | Pedestrian                                   |
| Blue/colored blocks | Houses, water, sand, roads, and other terrain |
| Trampoline | Bounce spot (+50)                        |
| Mattress   | Landing spot (+500 combo or +20 flop)    |

---

## Messages

Messages appear at the top of the screen when something happens:

- **BOING! +50** — You bounced on a trampoline.
- **FLOP! +20** — You landed on the mattress without a quick bounce.
- **TRAMPOLINE TO MATTRESS! +500** — The big combo.
- **HEADBUTT! +100** — You headbutted the farmer.
- **OWNED BY HILLBILLY! +350** — You got run over.
- **CLIPPED THROUGH A HOUSE** — Your goat went through a house. No points are lost, but it's funny.

---

## Glitches

This is a retro game, so it glitches on purpose. These effects are part of the charm:

- **Screen corruption:** Random characters and colors appear on the screen.
- **Tearing:** Rows of the screen occasionally slide sideways.
- **Border flashes:** The border changes color briefly after certain events.
- **Clipping:** Your goat sometimes passes through houses.
- **Fake errors:** A `?SYNTAX ERROR` message may appear. Ignore it. The game is fine.

---

## High Scores

The game has two leaderboards, each with a top 10:

- **Time Attack** saves to the disk file `GOATHI,S`.
- **Free Roam** saves to the disk file `GOATFR,S`.

If your score makes the top 10 when the game ends, you are asked to enter three initials. Use letters A through Z. Your score and initials are then saved to disk.

The default tables are:
- Time Attack: 5000 down to 500
- Free Roam: 3000 down to 300

Keep the disk in drive 8 so the scores can be saved and loaded.

---

## Troubleshooting

- **File not found on startup:** Normal on the first run. The high score files will be created when a score qualifies.
- **Scores are not saving:** Make sure the disk is in drive 8, is not write-protected, and has room.
- **Game runs slowly:** This is expected. BASIC is slow, and the game runs at a low frame rate.
- **Timer seems short:** Time Attack uses real time, so the 120 seconds pass at the same rate as the real clock.

---

## Quick Reference

- **Start:** SPACE on the title screen
- **Mode:** 1 = Time Attack, 2 = Free Roam
- **Map:** 1 = Goatville, 2 = Goat City Bay
- **Move:** Joystick or WASD
- **Headbutt:** FIRE or SPACE next to the farmer
- **Quit Free Roam:** Q

---

*Have fun, and try not to get the goat in trouble.*
