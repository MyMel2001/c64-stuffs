import ge_invaders

SPECS = [
    dict(name='star-invaders', title='STAR INVADERS', tagline='THE ALIENS ARE COMING AGAIN', pal='night', seed=1, rows=5, cols=9,
         desc='Classic alien invaders: rows of aliens march across the screen dropping bombs on you.'),
    dict(name='crab-assault', title='CRAB ASSAULT', tagline='A WALL OF ARMOURED CRABS', pal='sea', seed=2, rows=4, cols=10, speed=22, alcols=[2, 7, 5],
         desc='Ten crabs across, four rows deep. They move quickly and bombs come often.', fire=38),
    dict(name='bug-blitz', title='BUG BLITZ', tagline='A SWARM OF GLOWING BUGS', pal='toxic', seed=3, rows=6, cols=7, speed=26, alcols=[5, 7, 3], shields=[6, 18, 30],
         desc='Six rows of bugs and only three shields to hide behind.'),
    dict(name='rapid-fire', title='RAPID FIRE', tagline='HOLD FIRE AND NEVER LET GO', pal='ember', seed=4, rows=5, cols=8, rapid=True, cool=7, fire=30, alcols=[7, 2, 4],
         desc='Hold the fire button for rapid fire against a faster swarm that fires back more often.', rule='HOLD FIRE FOR RAPID FIRE.'),
    dict(name='shield-wall', title='SHIELD WALL', tagline='FOUR STRONG SHIELDS TO HIDE BEHIND', pal='steel', seed=5, rows=4, cols=8, speed=30, shields=[3, 11, 19, 27], shieldcol=3, fire=60,
         desc='A slow, careful invasion: four shields and slow bombs. Fight smart.'),
    dict(name='ufo-hunter', title='UFO HUNTER', tagline='THE BONUS SHIP IS WORTH A FORTUNE', pal='violet', seed=6, rows=3, cols=9, speed=20, ufo=True, alcols=[4, 3, 5],
         desc='Fewer aliens, but the bonus ship comes by often and pays a lot.'),
    dict(name='deep-dive', title='DEEP DIVE', tagline='SEVEN ROWS OF ALIENS', pal='forest', seed=7, rows=6, cols=6, speed=28, minstep=3, alcols=[3, 5, 7], types=[0, 0, 1, 1, 2, 2],
         desc='A tall, narrow block of aliens that drops quickly.', shields=[8, 16, 24]),
    dict(name='bomb-run', title='BOMB RUN', tagline='THE BOMBS RAIN DOWN', pal='lava', seed=8, rows=5, cols=9, fire=18, bspeed=2, speed=26, alcols=[2, 7, 1],
         desc='Bombs fall constantly but slowly. Dodge, shoot and hide.'),
    dict(name='fast-swarm', title='FAST SWARM', tagline='THEY MOVE BEFORE YOU BLINK', pal='candy', seed=9, rows=4, cols=8, speed=12, minstep=1, fire=50, alcols=[4, 2, 7],
         desc='The swarm steps very fast from the start.', rule='THEY ARE FAST.'),
    dict(name='mini-invaders', title='MINI INVADERS', tagline='A SMALL FORCE WITH BIG TEETH', pal='gold', seed=10, rows=3, cols=6, speed=20, fire=28, alcols=[7, 2, 5], shields=[7, 17, 27],
         desc='Just eighteen aliens, but they shoot back hard.'),
    dict(name='mother-ship', title='MOTHER SHIP', tagline='HUGE FLEET BIG REWARDS', pal='mono', seed=11, rows=6, cols=10, speed=32, minstep=3, alcols=[1, 3, 5],
         desc='Sixty aliens in a huge fleet. It takes a long time to clear.', types=[0, 1, 1, 2, 2, 2]),
    dict(name='night-raid', title='NIGHT RAID', tagline='ALIENS COME IN THE DARK', pal='dusk', seed=12, rows=5, cols=7, speed=24, alcols=[4, 6, 7], shields=[4, 12, 20, 28], bspeed=4,
         desc='Faster bombs, but you have four shields to help.'),
]


def games():
    return [ge_invaders.build(s) for s in SPECS]
