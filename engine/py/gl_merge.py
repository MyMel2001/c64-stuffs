import ge_merge

SPECS = [
    dict(name='tile-merge', title='TILE MERGE', tagline='SLIDE AND MERGE TO REACH 2048', n=4, goal=11, pal='night', desc='The famous sliding-number puzzle on a 4x4 board: reach 2048.'),
    dict(name='mini-merge', title='MINI MERGE', tagline='A SMALL BOARD AND A SMALL GOAL', n=3, goal=7, start=2, pal='sea', desc='A tiny 3x3 board with a goal of 128; every move counts.'),
    dict(name='big-merge', title='BIG MERGE', tagline='A WIDE 5X5 BOARD', n=5, goal=12, pal='forest', desc='A 5x5 board with a goal of 4096.'),
    dict(name='huge-merge', title='HUGE MERGE', tagline='SIX BY SIX AND A BIG GOAL', n=6, goal=13, spawn=2, pal='violet', desc='A 6x6 board where two tiles appear every move.'),
    dict(name='wall-merge', title='WALL MERGE', tagline='SOLID BLOCKS GET IN THE WAY', n=4, goal=9, walls=[(1, 1), (2, 2)], pal='desert', desc='Two solid blocks stop the tiles from sliding through.', how=' Solid blocks never move.'),
    dict(name='maze-merge', title='MAZE MERGE', tagline='A BOARD FULL OF OBSTACLES', n=5, goal=9, walls=[(1, 1), (1, 3), (3, 1), (3, 3)], pal='toxic', desc='Four pillars split the 5x5 board.', how=' Solid blocks never move.'),
    dict(name='double-merge', title='DOUBLE MERGE', tagline='TWO NEW TILES EVERY MOVE', n=5, goal=10, spawn=2, pal='plum', desc='Two new tiles appear after each move on a 5x5 board.'),
    dict(name='sprint-merge', title='SPRINT MERGE', tagline='REACH 256 IN SIXTY MOVES', n=4, goal=8, moves=60, pal='lava', desc='You only get sixty moves per board.', rule='MOVES ARE LIMITED.'),
    dict(name='head-start', title='HEAD START', tagline='THE BOARD STARTS HALF FULL', n=4, goal=10, start=7, pal='gold', desc='Seven tiles to begin with, so there is no room for mistakes.'),
    dict(name='merge-rush', title='MERGE RUSH', tagline='SHORT GOALS BUT MANY LEVELS', n=4, goal=6, start=3, pal='candy', desc='A goal of 64 on level one, rising by one step per level.'),
]


def games():
    return [ge_merge.build(s) for s in SPECS]
