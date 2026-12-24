import ge_racer

SPECS = [
    dict(name='road-runner', title='ROAD RUNNER', tagline='RACE THE CLOCK DOWN A WINDING ROAD', pal='rc_green', desc='Top-down racing on a winding road: dodge the cones and cars, grab the coins, beat the clock.'),
    dict(name='desert-dash', title='DESERT DASH', tagline='A WIDE ROAD IN THE HOT DESERT', pal='rc_sand', w=16, curve=15, obs=7, nen=1, time=70, dist=110, seed=2, pcol=2, col=1,
         desc='A wide and gentle desert road with few obstacles.', mix=['cone', 'coin', 'hole', 'coin', 'cone', 'barrier', 'coin', 'cone']),
    dict(name='snow-rally', title='SNOW RALLY', tagline='WINDING ICY ROADS THROUGH THE SNOW', pal='rc_snow', w=12, curve=3, obs=7, nen=3, time=60, dist=110, seed=3, col=2, pcol=6,
         desc='A twisting road through the snow.', rule='THE ROAD TWISTS A LOT.'),
    dict(name='night-drive', title='NIGHT DRIVE', tagline='A NARROW ROAD AND LOTS OF DANGER', pal='rc_night', w=11, curve=7, obs=1, nen=1, time=60, dist=100, seed=4, col=7, pcol=7,
         desc='A narrow road at night, full of obstacles.', rule='LOTS OF OBSTACLES.'),
    dict(name='lava-lane', title='LAVA LANE', tagline='SPEED ACROSS THE VOLCANO ROAD', pal='rc_lava', w=13, curve=7, obs=3, nen=3, time=55, dist=120, seed=5, col=7, pcol=7, e1=2, e2=2,
         desc='A volcano road with holes in it.', mix=['hole', 'coin', 'hole', 'cone', 'coin', 'hole', 'barrier', 'coin']),
    dict(name='moon-buggy', title='MOON BUGGY', tagline='CRATERS EVERYWHERE ON THE MOON', pal='rc_moon', w=14, curve=15, obs=1, nen=7, time=70, dist=110, seed=6, col=1, pcol=3,
         desc='Craters all over the road and few other cars.', mix=['hole', 'hole', 'coin', 'hole', 'hole', 'coin', 'hole', 'cone'], rule='MIND THE CRATERS.'),
    dict(name='candy-cruise', title='CANDY CRUISE', tagline='COLLECT THE COINS ON THE SWEET ROAD', pal='rc_candy', w=15, curve=7, obs=1, nen=3, time=45, dist=100, seed=7, col=1, pcol=2,
         desc='Lots of coins and not much time.', mix=['coin', 'coin', 'cone', 'coin', 'coin', 'barrier', 'coin', 'coin'], rule='COINS GIVE EXTRA TIME.'),
    dict(name='speed-trial', title='SPEED TRIAL', tagline='A STRAIGHT ROAD AND A SHORT CLOCK', pal='rc_sea', w=15, curve=31, obs=7, nen=1, time=40, dist=130, seed=8, col=1, pcol=2,
         desc='A long straight road and a short clock.', rule='THE CLOCK IS SHORT.'),
    dict(name='bumper-lane', title='BUMPER LANE', tagline='THE ROAD IS FULL OF OTHER CARS', pal='rc_green', w=16, curve=15, obs=15, nen=0, time=70, dist=110, seed=9, col=1, e1=7, e2=3,
         desc='Other cars everywhere. Weave through them.', rule='WEAVE THROUGH THE TRAFFIC.'),
    dict(name='twisty-turns', title='TWISTY TURNS', tagline='HAIRPINS AND BENDS ALL THE WAY', pal='rc_sand', w=13, curve=1, obs=7, nen=3, time=70, dist=100, seed=10, col=2, pcol=6,
         desc='The road bends every few metres.'),
    dict(name='coin-chase', title='COIN CHASE', tagline='GRAB EVERY COIN YOU CAN', pal='rc_night', w=14, curve=7, obs=1, nen=3, time=30, dist=100, seed=11, col=7, pcol=7,
         mix=['coin', 'coin', 'coin', 'cone', 'coin', 'coin', 'hole', 'coin'], desc='Coins, coins and a very short clock.', rule='COINS BUY YOU TIME.'),
]


def games():
    return [ge_racer.build(s) for s in SPECS]
