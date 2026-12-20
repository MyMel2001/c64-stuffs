# ASCII Intruders: Player's Manual

For the Commodore 64 · Version with shields · December 12, 2026

## Contents

1. About the game
2. What you need
3. Loading and starting the game
4. Controls
5. The screen
6. The aliens
7. Scoring
8. Your ship and lives
9. Shields
10. Waves
11. Game over
12. High scores and saving
13. Tips
14. Troubleshooting

## 1. About the game

ASCII Intruders is a space shooter in the style of Space Invaders. Instead of pixel sprites, the invaders are drawn with ordinary keyboard characters: M, W, and &. You command a single ship at the bottom of the screen and try to shoot down the block of aliens before they reach your shields and the ground.

The game is written in Commodore BASIC V2, so it runs on any stock Commodore 64 without extra hardware. A joystick is optional.

## 2. What you need

- A Commodore 64 (or a C64 emulator such as VICE).
- A 1541 disk drive, or a compatible drive, on device number 8. The drive is needed to save high scores. The game still plays without a disk, but scores will not be kept between sessions.
- A blank, formatted disk.
- Optional: a joystick in control port 2.

## 3. Loading and starting the game

The game is distributed as a BASIC text listing called `aint.bas`. Run `build-and-run.sh` (needs VICE), or enter it on the C64 line by line, or transfer it with a tool of your choice. Once the program is in memory:

1. Type `RUN` and press RETURN.
2. The title screen appears.
3. Press the space bar or the joystick fire button to begin.

To keep a copy on disk, type `SAVE "ASCII INTRUDERS",8` and press RETURN. To play again later, load it with `LOAD "ASCII INTRUDERS",8` and then type `RUN`.

## 4. Controls

| Action | Keyboard | Joystick (port 2) |
|---|---|---|
| Move left | Z | Push left |
| Move right | X | Push right |
| Fire | Space bar | Fire button |

You can use the keyboard and joystick at the same time. You can only have one bullet in the air at a time, so you may fire again once your last bullet has hit something, hit a shield, or left the top of the screen.

Press **P** during play to pause and get a continue password, then **SPACE** to play on or **Q** to return to the title. On the title screen press **C** and type the password (spaces are optional) to continue. It restores your score, lives, wave, aliens, shields and ship; shots in flight are not kept. Making and restoring a password takes about ten seconds.

## 5. The screen

The top line of the screen shows your status:

- **SCORE** is your current points total.
- **LIVES** is the number of ships you have left, starting at 3.
- **WAVE** is the current wave, starting at 1.

The aliens fill the upper part of the screen. Four green shields sit above your ship. Your ship is the letter A, shown in white, at the bottom of the screen. A row of equal signs along the very bottom edge marks the ground.

## 6. The aliens

The alien block has five rows of eight aliens each. The three alien types are:

| Character | Colour | Points |
|---|---|---|
| M (top row) | Yellow | 30 |
| W (second and third rows) | Light green | 20 |
| & (fourth and fifth rows) | Cyan | 10 |

The whole block moves together. It slides left and right across the screen. When any part of the block reaches the edge of the screen, the whole block drops one row and reverses direction.

The block gets faster as you destroy aliens. With fewer aliens left, it moves more often, so the last few aliens are the quickest.

Aliens fire back. From time to time, one of the aliens in a column near your ship fires a bullet, shown as a colon (:), straight down toward you. Enemy bullets are slightly more common in later waves.

## 7. Scoring

- Each alien you destroy adds points as shown in section 6.
- Clearing an entire wave adds a bonus of 100 points.
- Your score is kept for the whole game, across all waves.

## 8. Your ship and lives

You start with 3 lives. You lose a life when an enemy bullet hits your ship. The screen flashes briefly, your ship reappears in the same place, and play continues. Losing your last life ends the game.

Your ship's bullets are shown as exclamation marks (!). You may have only one bullet on the screen at a time. A bullet is removed when it hits an alien, hits a shield, or leaves the top of the screen.

## 9. Shields

Four green shields stand between your ship and the aliens. Each shield is a block of hash marks (#), six characters wide and two rows tall.

- A shield is damaged only when a bullet strikes it. The character that was hit disappears, leaving a gap.
- Both your bullets and enemy bullets damage shields. Shots from either side are stopped by the first shield cell they reach.
- Shields are not repaired during a wave. They are restored to full strength at the start of the next wave.

Because shields only change when they are hit, you can use them to plan your shots: a well-placed gap lets you fire through, and a bullet that reaches a gap continues on its way.

## 10. Waves

A wave ends when every alien in the block has been destroyed. When that happens:

- A bonus of 100 points is added to your score.
- The message WAVE CLEARED! appears briefly.
- The screen clears, the shields are restored, and a fresh alien block appears.
- The new wave starts a little faster than the last one.

Your ship's position and remaining lives carry over from wave to wave.

## 11. Game over

The game ends in either of these cases:

1. You lose your last life to an enemy bullet.
2. The alien block reaches the bottom of the playing area. When its lowest row reaches row 19, just above the shields, the aliens have overrun the defence and the game is over.

The game over message shows your final score. If your score is among the top five, you are asked to enter a name.

## 12. High scores and saving

Only high scores are saved to disk. To continue a game later, use a password (press **P**).

The game keeps the five best scores. The table is shown on the title screen.

### Entering your name

If your score makes the top five, the screen shows NEW HIGH SCORE! and asks you to ENTER YOUR NAME (3 LETTERS). Type up to three characters and press RETURN. Only the first three characters are kept. If you press RETURN without typing anything, the name is recorded as `???`.

### Where scores are stored

High scores are saved to a file called HISCORES on the disk in drive 8. The game saves the file every time a new high score is recorded, and it loads the file each time the program starts.

When no HISCORES file exists yet, the game uses five built-in starting scores (ACE, BOB, CAT, DAN, and EVE) and creates the file the first time a new score is saved.

Keep the disk you saved the program on in drive 8 while you play. If the drive is not connected, the game starts with the built-in scores and will not be able to save new ones.

## 13. Tips

- Keep your ship moving. Standing still makes you an easy target for the aliens' bullets.
- Shoot the columns the aliens are in. Enemy bullets come from the lowest alien in a column, so clearing the lower aliens first makes that column safer.
- Use the shields. Stay behind a shield whenever you can, especially when the aliens are low and firing often.
- Watch the bottom rows. As the block drops, the aliens get closer to the shields. Once the block is near the bottom, it can finish the game quickly.
- Save your bullet for a good shot. You can only have one bullet in the air, so make each one count.

## 14. Troubleshooting

**The game does not start after RUN.** Check that all the lines were entered exactly as written in the listing. A typing error in a line usually shows up as a syntax error with a line number. Correct that line and type RUN again.

**The high score file will not save.** Check that the disk is formatted, that it is not write-protected, and that the drive is connected as device 8.

**The screen looks wrong or some characters are missing.** This usually means the program was not fully entered, or a line was mistyped. Retype the affected line.

**The joystick does not respond.** Make sure the joystick is plugged into control port 2, not port 1. You can still play with the keyboard.

**The aliens seem to move slowly.** Movement speed depends on how many aliens remain, so the block is slowest at the start of each wave. The speed-up is noticeable once a good portion of the block is destroyed.

## Version notes

This manual covers the version with shields, saved as `aint.bas`. Earlier versions of the game had no shields and used a slightly lower game-over line. Scores saved by earlier versions are compatible with this one.
