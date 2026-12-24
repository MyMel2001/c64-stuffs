import ge_maze

SPECS = [
    dict(name='maze-muncher', title='MAZE MUNCHER', tagline='EAT ALL THE DOTS AND DODGE THE GHOSTS', pal='night', mazes=[1, 2, 3], wall='block', wallcol=6,
         desc='The classic maze chase: four ghosts with four different personalities, power pills and a tunnel.'),
    dict(name='ghost-grabber', title='GHOST GRABBER', tagline='THE POWER PILLS LAST A LONG TIME', pal='violet', mazes=[11, 12], wall='plate', wallcol=3, fright=700, ghosts=4,
         desc='Power pills last twice as long, so go ghost hunting.', rule='PILLS LAST LONGER.', gcols=[10, 3, 7, 2]),
    dict(name='pill-panic', title='PILL PANIC', tagline='THE GHOSTS ARE QUICK AT THE START', pal='lava', mazes=[21, 22, 23], wall='brick', wallcol=7, spd=[255, 255, 255, 255, 255], fright=300,
         desc='The ghosts are at full speed from the first level. Short power pills.', rule='FAST GHOSTS.', gcols=[2, 10, 7, 3]),
    dict(name='phantom-chase', title='PHANTOM CHASE', tagline='TWO HUNTERS AND TWO RANDOM WANDERERS', pal='mint', mazes=[31, 32, 33], wall='stone', wallcol=5, types=[0, 0, 1, 1],
         desc='Two ghosts always chase you; the other two wander at random.', gcols=[2, 2, 3, 3]),
    dict(name='crunch-corridor', title='CRUNCH CORRIDOR', tagline='A MAZE FULL OF SHORT CORRIDORS', pal='desert', mazes=[41, 42], wall='rock', wallcol=2, loops=0.3,
         desc='Plenty of loops and shortcuts make this maze open and fast.', rule='LOTS OF SHORTCUTS.'),
    dict(name='dot-dungeon', title='DOT DUNGEON', tagline='DEAD ENDS AND LONG TUNNELS', pal='coal', mazes=[51, 52, 53, 54], wall='hedge', wallcol=5, loops=0.02,
         desc='Few loops, so the maze is twisty and every corner counts. Four different mazes.', rule='A TWISTY MAZE.'),
    dict(name='lone-hunter', title='LONE HUNTER', tagline='ONE GHOST ONE VERY SMART ONE', pal='sea', mazes=[61, 62, 63], ghosts=1, types=[2], wall='ice', wallcol=3, spd=[255, 255, 255, 255, 255],
         desc='Only one ghost, but it is quick and it tries to ambush you.', rule='ONE FAST GHOST.', gcols=[2]),
    dict(name='ghost-swarm', title='GHOST SWARM', tagline='FOUR GHOSTS THAT NEVER REST', pal='toxic', mazes=[71, 72, 73], types=[0, 0, 2, 0], wall='circuit', wallcol=5, fright=250,
         desc='All the ghosts hunt you down, and the power pills are short.', rule='THEY HUNT AS A PACK.'),
    dict(name='fruit-frenzy', title='FRUIT FRENZY', tagline='BONUS FRUIT FOR THE BRAVE', pal='candy', mazes=[81, 82], fruit='apple', wall='dots', wallcol=2, dotcol=3, fright=450,
         desc='A bonus fruit appears when half the dots are eaten and is worth 100 points.', rule='EAT THE FRUIT.'),
    dict(name='duo-ghosts', title='DUO GHOSTS', tagline='JUST TWO GHOSTS A BIG EMPTY MAZE', pal='gold', mazes=[91, 92, 93], ghosts=2, types=[0, 2], wall='lattice', wallcol=7, fright=500,
         desc='Two ghosts and a wide maze with lots of loops.', gcols=[2, 3], loops=0.2),
    dict(name='night-maze', title='NIGHT MAZE', tagline='THE MAZE GETS FASTER EVERY LEVEL', pal='plum', mazes=[101, 102, 103, 104], wall='circuit', wallcol=4, spd=[3, 7, 255, 255, 255], fright=400,
         desc='Four mazes and ghosts that speed up with every level.', rule='GHOSTS SPEED UP.'),
    dict(name='ice-maze', title='ICE MAZE', tagline='SLIDE THROUGH THE FROZEN CORRIDORS', pal='ice', mazes=[111, 112, 113], wall='ice', wallcol=1, dotcol=3, pillcol=7, fright=380, types=[0, 3, 2, 1],
         desc='A frozen maze where ghosts take turns scattering to their corners.', gcols=[3, 14, 10, 7]),
]


def games():
    return [ge_maze.build(s) for s in SPECS]
