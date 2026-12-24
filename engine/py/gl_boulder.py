import ge_boulder

SPECS = [
    dict(name='cave-digger', title='CAVE DIGGER', tagline='DIG FOR GEMS BEFORE TIME RUNS OUT', pal='night',
         desc='The classic dig-and-dodge cave game: gems, rocks, creatures and a clock.'),
    dict(name='gem-hunter', title='GEM HUNTER', tagline='THE CAVE IS FULL OF SPARKLING GEMS', pal='violet', gem='gem', gemcol=3, dens=dict(gem=10, boulder=12, brick=3, empty=8), enemies=3,
         desc='A gem-rich cave with fewer rocks.', rule='GEMS EVERYWHERE.'),
    dict(name='rock-slide', title='ROCK SLIDE', tagline='SO MANY ROCKS SO LITTLE ROOM', pal='desert', dens=dict(gem=5, boulder=26, brick=3, empty=6), tick=5, enemies=3, rockcol=2, dirtcol=7,
         desc='Rocks everywhere. Think before you dig.', rule='MIND THE ROCK SLIDES.'),
    dict(name='deep-mine', title='DEEP MINE', tagline='A LONG MINE WITH LOTS OF WALLS', pal='ice', dens=dict(gem=6, boulder=14, brick=10, empty=12), time=240, enemies=5,
         desc='Brick walls split the mine into rooms and tunnels.', dirtcol=5, gemcol=7),
    dict(name='crystal-cavern', title='CRYSTAL CAVERN', tagline='GLOWING CRYSTALS IN THE DARK', pal='night', gem='star', gemcol=7, dens=dict(gem=7, boulder=14, brick=4, empty=10), enemies=4, seed=41, dirtcol=6,
         desc='Dark cave, glowing crystals.'),
    dict(name='lava-tunnels', title='LAVA TUNNELS', tagline='THE FIRE CREATURES ARE EVERYWHERE', pal='lava', enemies=9, time=230, tick=7, seed=63, encol=2, gem='coin', gemcol=7, rockcol=1,
         desc='Nine fire creatures patrol these tunnels.', rule='AVOID THE FIRE CREATURES.'),
    dict(name='quick-quarry', title='QUICK QUARRY', tagline='FAST ROCKS FAST DIGGING', pal='sea', tick=3, enemies=2, time=150, seed=77, dens=dict(gem=7, boulder=16, brick=2, empty=8),
         desc='Rocks fall quickly and the clock is short.', rule='MOVE FAST.'),
    dict(name='slow-slabs', title='SLOW SLABS', tagline='TAKE YOUR TIME THINK IT THROUGH', pal='mint', tick=12, enemies=4, time=255, seed=91, dens=dict(gem=5, boulder=18, brick=6, empty=6),
         desc='Everything happens slowly: a puzzle cave.', rule='A SLOW PUZZLE.'),
    dict(name='ruby-run', title='RUBY RUN', tagline='RED GEMS AND RED DIRT', pal='ember', dirtcol=2, gemcol=2, gem='heart', rockcol=1, enemies=5, seed=29, encol=7,
         desc='A red cave filled with rubies.'),
    dict(name='gold-diggers', title='GOLD DIGGERS', tagline='STRIKE IT RICH DEEP DOWN', pal='gold', gem='coin', gemcol=7, dirtcol=2, dens=dict(gem=8, boulder=13, brick=3, empty=9), enemies=4, seed=53, time=220,
         desc='Dig out the gold coins.'),
    dict(name='emerald-pit', title='EMERALD PIT', tagline='GREEN EMERALDS IN A GREEN PIT', pal='toxic', gemcol=5, dirtcol=5, rockcol=1, enemies=6, seed=5, tick=5,
         desc='A mossy pit with six patrolling creatures.'),
    dict(name='crumble-cave', title='CRUMBLE CAVE', tagline='LOOSE ROCKS AND OPEN SPACES', pal='plum', dens=dict(gem=7, boulder=20, brick=2, empty=22), enemies=4, seed=99, tick=5,
         desc='Open caverns with many loose rocks.', rule='THE CEILING IS LOOSE.'),
]


def games():
    return [ge_boulder.build(s) for s in SPECS]
