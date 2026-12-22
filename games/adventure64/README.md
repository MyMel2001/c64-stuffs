# Adventure64
A game inspired by Atari's Adventure for the Commodore 64.

## To load

```
LOAD"ADVENTURE",8,1
```

OR:

```
LOAD"*",8,1
```

FOLLOWED BY:

```RUN```

## Controls

WASD to move, P for a password, Q to quit (you get a password first).

## Maps

A game is 5 maps. Grabbing the chalice takes you to the next map (new layout, one more life up to 5, and from map 3 on an extra dragon up to 3). A password is shown at the start of every new map. Grab the chalice on map 5 to win.

## Continue passwords

Press **P** during play to get a password, and write it down. Next time, type it at the `PASSWORD` prompt (spaces are optional), or just press RETURN there to start a new game. It restores your seed, difficulty, map, room, position, lives, key, sword and dragons. Q also shows your password before quitting (press space to exit).

## AI Disclosure

Claude and I made a clone of the Atari 2600 game "Adventure" to the Commodore 64 using BASIC but with a twist - randomized levels. If you don't like AI, this project is not for you. Here be dragons (literally)!
