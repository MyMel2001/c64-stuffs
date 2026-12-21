# extra-door-games
Extra door games for the NodeMixaholic BBS

Copy the `.bas` files you want into the BBS `doors/` folder. They show up in the **[D] Doors** menu straight away.

## Ten puzzle doors

These are ports of games from the `games/` folder. Each one has its own core rule and 20 levels that get harder. You get three lives, a score and a thank-you screen at the end. Passwords and disk saving are left out, because a door only lives as long as the connection.

| Door | File | Idea |
|---|---|---|
| Door Keys | `door-keys.bas` | Find the shortest way to the goal, fetching keys for locked doors. |
| Liars Lane | `liars-lane.bas` | Work out who tells the truth on a street of knights and knaves. |
| Tube Sort | `tube-sort.bas` | Pour coloured balls between tubes until each tube holds one colour. |
| Skyline View | `skyline-view.bas` | Place building heights using only how many you can see from the edges. |
| Torch Crossing | `torch-crossing.bas` | Get everyone over a bridge in the dark before the torch dies. |
| Firebreak | `firebreak.bas` | Clear trees to stop a wildfire before it reaches the village. |
| Arrow Maze | `arrow-maze.bas` | Step onto arrows and get swept along to the goal. |
| Green Wave | `green-wave.bas` | Time your departure so every traffic light on the road is green. |
| Bus Hopper | `bus-hopper.bas` | Plan bus rides from the first stop to the last with few transfers. |
| Balance Beam | `balance-beam.bas` | Place weights along a beam so it sits perfectly level. |

## Playing

The BBS reads a whole line at a time, so there is no single-key input. Type the key or number the game asks for and press Enter. Type `Q` and Enter to leave a game. Lower case works too.

## Budgets

The games build a fresh puzzle for every level, and a few of them search for the best answer first. If one stops with `SYSTEM LIMIT` or `OUTPUT LIMIT EXCEEDED`, raise these in `config.env`:

- `BASIC_MAX_STEPS=20000000`
- `BASIC_MAX_OUTPUT=2000000`

## Also here

- `adv64.bas`: Adventure 64
- `intruders.bas`: ASCII Intruders

These two need larger budgets, listed in the BBS README.
