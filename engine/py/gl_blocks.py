import ge_blocks

SPECS = [
    dict(name='blockfall', title='BLOCKFALL', tagline='THE FALLING BLOCKS CLASSIC', pal='night', set='tetro', bw=10, bh=20, wall='stone',
         desc='Seven four-block shapes fall into a well ten wide. Clear rows to speed things up.'),
    dict(name='penta-pit', title='PENTA PIT', tagline='TWELVE FIVE-BLOCK SHAPES', pal='violet', set='pento', bw=12, bh=20, wall='plate', speed0=34, lpl=6,
         desc='All twelve pentominoes tumble into a well twelve wide: a tougher puzzle than the classic.', rule='FIVE BLOCK PIECES.'),
    dict(name='tri-drop', title='TRI DROP', tagline='SMALL PIECES IN A NARROW WELL', pal='mint', set='tri', bw=8, bh=20, wall='circuit', speed0=26,
         desc='Only three little shapes fall, into a well eight wide. Quick and tidy.', rule='SMALL PIECES, NARROW WELL.'),
    dict(name='rising-tide', title='RISING TIDE', tagline='THE FLOOR KEEPS PUSHING UP', pal='sea', set='tetro', bw=10, bh=20, rise=7, wall='ice', speed0=32,
         desc='Every seven pieces a new row of junk pushes up from the floor. Keep clearing or drown.', rule='JUNK ROWS RISE FROM BELOW.'),
    dict(name='wide-load', title='WIDE LOAD', tagline='A WELL FOURTEEN CELLS WIDE', pal='forest', set='tetro', bw=14, bh=20, wall='hedge', speed0=28, lpl=10,
         desc='A very wide well. It takes a lot of pieces to fill a row, so plan ahead.', rule='A VERY WIDE WELL.'),
    dict(name='junk-yard', title='JUNK YARD', tagline='DIG YOUR WAY OUT OF THE RUBBLE', pal='coal', set='tetro', bw=10, bh=20, junk=6, goal=20, wall='rock', speed0=34,
         desc='The well starts half full of junk. Clear twenty rows to reach the next, even messier, level.', rule='CLEAR 20 ROWS A LEVEL.'),
    dict(name='speed-demon', title='SPEED DEMON', tagline='THE PIECES ALREADY FALL FAST', pal='ember', set='easy', bw=10, bh=20, speed0=12, speedstep=1, minspeed=2, wall='brick', lpl=5,
         desc='Easy shapes, but they fall at a furious pace from the start.', rule='FAST FROM THE START.'),
    dict(name='mixed-bag', title='MIXED BAG', tagline='SMALL AND BIG PIECES TOGETHER', pal='dusk', set='mixed', bw=11, bh=20, wall='scale', speed0=32,
         desc='Eight shapes of three, four and five blocks drop together into a well eleven wide.', rule='PIECES OF ALL SIZES.'),
    dict(name='slim-shaft', title='SLIM SHAFT', tagline='A SIX WIDE SHAFT FOUR BLOCK SHAPES', pal='gold', set='chunky', bw=7, bh=22, wall='lattice', speed0=30,
         desc='A narrow shaft and chunky shapes: there is very little room for mistakes.', rule='A NARROW SHAFT.'),
    dict(name='sprint-forty', title='SPRINT FORTY', tagline='CLEAR FORTY ROWS TO WIN THE LEVEL', pal='mono', set='twisty', bw=10, bh=20, goal=40, junk=2, wall='plate', speed0=30, lpl=10,
         desc='Twisting shapes and a target of forty rows. Every level adds more junk.', rule='CLEAR 40 ROWS A LEVEL.'),
]


def games():
    return [ge_blocks.build(s) for s in SPECS]
