import ge_snake

SPECS = [
    dict(name='viper-pit', title='VIPER PIT', tagline='A CLASSIC SNAKE WITH ROOMS TO NAVIGATE', pal='forest', wall='stone', maps=['open', 'pillars', 'bars', 'box'],
         desc='A classic snake game: eat, grow and clear every level of its walls and pillars.', delay0=9, song=dict(scale='dorian')),
    dict(name='wrap-worm', title='WRAP WORM', tagline='THE BORDER IS A DOOR NOT A WALL', pal='sea', wall='dots', wrap=True, maps=['open', 'pillars', 'steps'], obst=2, obstinc=3,
         desc='The edges of the screen wrap around, but every level adds more rocks to dodge.', rule='THE EDGES WRAP AROUND.', delay0=9, cols=(7, 5, 7, 2, 1, 4)),
    dict(name='hungry-hydra', title='HUNGRY HYDRA', tagline='EAT OR SHRINK AWAY', pal='lava', wall='rock', hunger=45, maps=['open', 'cross', 'frame'],
         desc='Your snake keeps shrinking. Eat before it is too short to survive.', rule='NO FOOD? THE TAIL ROTS AWAY.', cols=(2, 7, 7, 3, 1, 4), body='scale', foods=14),
    dict(name='toxic-tail', title='TOXIC TAIL', tagline='SKULLS ARE POISON. APPLES ARE FINE', pal='toxic', wall='hedge', poison=8, maps=['open', 'bars', 'comb'],
         desc='Poison skulls are scattered over the field. Touch one and it is over.', rule='AVOID THE SKULLS.', cols=(5, 7, 7, 2, 3, 4), head='fang'),
    dict(name='bonus-boa', title='BONUS BOA', tagline='CATCH THE STARS FOR A BIG SCORE', pal='violet', wall='plate', bonus=True, maps=['steps', 'rooms', 'open'],
         desc='Every few bites a star appears for a few seconds. Catch it for 50 points and a longer snake.', rule='STARS GIVE BONUS POINTS.', cols=(4, 3, 3, 2, 7, 5), bonusitem='star', foods=15),
    dict(name='maze-mamba', title='MAZE MAMBA', tagline='FIND YOUR WAY THROUGH THE WALLS', pal='coal', wall='brick', maps=['rooms', 'comb', 'spiral', 'frame', 'cross'], foods=10,
         desc='Five maze layouts of walls and corridors to eat your way through.', rule='MIND THE MAZE WALLS.', cols=(7, 5, 5, 2, 7, 4), body='block', head='robot'),
    dict(name='turbo-cobra', title='TURBO COBRA', tagline='THE FASTEST SNAKE IN TOWN', pal='ember', wall='circuit', maps=['open', 'bars'], delay0=5, mindelay=2, everymask=3, grow=2, lives=3,
         desc='A very fast snake. Level one is already quick and it only gets faster.', rule='THIS ONE IS FAST.', cols=(7, 2, 7, 3, 1, 4), head='fang', foods=16),
    dict(name='lazy-python', title='LAZY PYTHON', tagline='SLOW AND STEADY GROWS THE SNAKE', pal='desert', wall='wood', maps=['open', 'pillars'], delay0=12, mindelay=5, grow=1, foods=20,
         desc='A slow, relaxing snake that grows one piece at a time. Twenty bites a level.', rule='TAKE YOUR TIME.', cols=(6, 5, 5, 2, 1, 4), body='stripe'),
    dict(name='mega-anaconda', title='MEGA ANACONDA', tagline='EVERY BITE ADDS SIX SEGMENTS', pal='moss', wall='scale', wrap=True, grow=6, maps=['open', 'steps', 'pillars'], obst=3, obstinc=2, foods=8,
         desc='Every bite makes the snake six segments longer. It wraps around the screen so you can circle forever, until you run out of room.', rule='YOU GROW FAST. THE EDGES WRAP.', cols=(5, 7, 5, 2, 7, 4), body='ring'),
    dict(name='ice-adder', title='ICE ADDER', tagline='SLIDE THROUGH THE FROZEN CAVES', pal='ice', wall='ice', poison=3, maps=['cross', 'box', 'rooms'], foods=12,
         desc='A frozen maze with a few poisoned fish skulls scattered around.', rule='POISON SKULLS ARE DEADLY.', cols=(3, 1, 1, 2, 7, 4), food='fish', body='round'),
    dict(name='neon-asp', title='NEON ASP', tagline='A GLOWING SNAKE IN A CIRCUIT MAZE', pal='plum', wall='circuit', bonus=True, maps=['frame', 'cross', 'comb'], foods=12,
         desc='Eat the glowing bits and chase the bolts that appear for bonus points.', rule='BOLTS GIVE BONUS POINTS.', cols=(3, 7, 3, 7, 1, 4), food='diamond', bonusitem='bolt', head='robot', body='block'),
    dict(name='desert-rattler', title='DESERT RATTLER', tagline='THE SUN IS HOT AND FOOD IS SCARCE', pal='desert', wall='rock', hunger=60, obst=4, obstinc=3, maps=['open', 'steps', 'bars'],
         desc='Rocks appear over the dunes and the snake shrinks if it goes hungry.', rule='DO NOT STARVE.', cols=(2, 5, 5, 2, 7, 4), food='mushroom', body='scale', foods=12),
]


def games():
    return [ge_snake.build(s) for s in SPECS]
