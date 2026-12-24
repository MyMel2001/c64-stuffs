import ge_frog

SPECS = [
    dict(name='hop-across', title='HOP ACROSS', tagline='CROSS THE ROAD THEN THE RIVER', pal='night', seed=1, desc='A road, a river, five home slots and a clock.'),
    dict(name='motorway-mayhem', title='MOTORWAY MAYHEM', tagline='SEVEN LANES OF TRAFFIC NO RIVER', pal='coal', road=12, river=2, seed=2, veh='car', pmin=2, pmax=6, vehcol=[2, 7, 3, 4, 6],
         desc='A long motorway and only a short stream.', rule='THE ROAD IS LONG.'),
    dict(name='river-rapids', title='RIVER RAPIDS', tagline='ALL RIVER AND NO ROAD', pal='sea', road=1, river=10, seed=3, turtles=True, desc='Almost no road: ride the logs and turtles up a long river.', rule='RIDE THE LOGS AND TURTLES.'),
    dict(name='tank-trap', title='TANK TRAP', tagline='DODGE THE TANKS ON THE BATTLEFIELD', pal='moss', veh='tank', vehcol=[5, 7, 3], road=7, river=3, seed=4, roadcol=2, grasscol=5, desc='The road is a battlefield full of tanks.'),
    dict(name='ufo-lanes', title='UFO LANES', tagline='ALIEN SAUCERS RACE ACROSS THE SKY', pal='violet', veh='ufo', vehcol=[5, 3, 7], road=6, river=4, seed=5, roadcol=4, watercol=4, desc='Alien saucers fly across the lanes.'),
    dict(name='bike-street', title='BIKE STREET', tagline='BIKES ON A QUIET STREET', pal='dusk', veh='bike', vehcol=[7, 2, 3], road=8, river=4, vlens=[2], seed=6, gapmin=6, gapmax=11, pmin=7, pmax=13, desc='Bikes cruising along a quieter street, with plenty of gaps.'),
    dict(name='lava-leap', title='LAVA LEAP', tagline='STONE ISLANDS IN A LAVA RIVER', pal='lava', river=7, road=3, seed=7, watercol=2, logcol=1, turtles=True, grasscol=2, bushcol=2, desc='The river is lava. Ride the stone slabs.', rule='THE RIVER IS LAVA.'),
    dict(name='ice-crossing', title='ICE CROSSING', tagline='FLOATING ICE ON A FROZEN SEA', pal='ice', river=8, road=3, seed=8, watercol=6, logcol=1, grasscol=3, turcol=3, desc='Floating ice blocks in a frozen sea.'),
    dict(name='boat-dash', title='BOAT DASH', tagline='SPEEDBOATS RACE ACROSS THE BAY', pal='sea', veh='boat', vehcol=[2, 7, 3], road=7, river=5, seed=9, watercol=6, desc='Speedboats everywhere: dodge them before the river.'),
    dict(name='rush-hour', title='RUSH HOUR', tagline='THE STREETS ARE PACKED', pal='desert', road=10, river=3, gapmin=2, gapmax=4, pmin=3, pmax=6, seed=10, desc='Packed streets, tiny gaps.', rule='GAPS ARE SMALL.'),
    dict(name='dark-crossing', title='DARK CROSSING', tagline='LONG LANES AND VERY LONG TRUCKS', pal='plum', vlens=[3, 4, 5], road=6, river=5, seed=11, gapmin=4, gapmax=9, desc='Long trucks and long logs in the dark.'),
    dict(name='swamp-hop', title='SWAMP HOP', tagline='TURTLES LOGS AND A MUDDY ROAD', pal='toxic', turtles=True, road=4, river=8, seed=12, grasscol=5, bushcol=5, logcol=2, turcol=5, watercol=5, desc='Turtles and logs in a muddy swamp.'),
]


def games():
    return [ge_frog.build(s) for s in SPECS]
