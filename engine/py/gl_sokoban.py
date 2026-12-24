import ge_sokoban

SPECS = [
    dict(name='crate-shove', title='CRATE SHOVE', tagline='PUSH THE CRATES ONTO THE GOALS', pal='night', seed=1,
         desc='Warehouse puzzle: push the crates onto the goal spots. Eight generated levels that grow.'),
    dict(name='barrel-roll', title='BARREL ROLL', tagline='ROLL EVERY BARREL TO ITS SPOT', pal='desert', box='barrel', wall='stone', wallcol=2, seed=2, boxcol=2, floorcol=2,
         desc='The same puzzle in a cellar full of barrels.'),
    dict(name='gem-shuffle', title='GEM SHUFFLE', tagline='PUSH THE GEMS INTO THEIR SETTINGS', pal='violet', box='gem', wall='plate', wallcol=3, seed=3, boxcol=3, boxgcol=7,
         desc='Push gems into their settings.'),
    dict(name='chest-quest', title='CHEST QUEST', tagline='MOVE THE TREASURE CHESTS', pal='gold', box='chest', wall='block', wallcol=2, seed=4, boxcol=7, boxgcol=5,
         desc='Treasure chests to push into the vault.'),
    dict(name='ball-bounds', title='BALL BOUNDS', tagline='ROLL THE BALLS INTO THE HOLES', pal='sea', box='ball', wall='ice', wallcol=3, seed=5, boxcol=2, boxgcol=7,
         desc='Push balls into the holes.'),
    dict(name='open-plan', title='OPEN PLAN', tagline='A BIG ROOM WITH FEW WALLS', pal='mint', walls=0.02, w0=11, h0=8, bmax=7, seed=6, wall='hedge', wallcol=5,
         desc='Large open rooms with only a few walls, and more boxes to move.'),
    dict(name='pillar-hall', title='PILLAR HALL', tagline='PILLARS EVERYWHERE', pal='plum', walls=0.2, seed=7, wall='lattice', wallcol=4, bmax=4,
         desc='Rooms with a lot of pillars to push around.'),
    dict(name='tiny-store', title='TINY STORE', tagline='SMALL ROOMS BIG THOUGHTS', pal='toxic', w0=7, h0=6, wmax=10, hmax=8, bmax=4, seed=8, wall='circuit', wallcol=5,
         desc='Small rooms where every push matters.'),
    dict(name='box-train', title='BOX TRAIN', tagline='MANY BOXES TO MOVE', pal='lava', b0=2, bmax=8, bstep=8, wmax=15, hmax=11, seed=9, wall='brick', wallcol=2,
         desc='Lots of boxes. Build them in lines.'),
    dict(name='ice-warehouse', title='ICE WAREHOUSE', tagline='A FROZEN STORE ROOM', pal='ice', wall='ice', wallcol=3, floorcol=3, seed=10, box='crate', boxcol=7, boxgcol=3,
         desc='Frozen floors, same rules.'),
    dict(name='long-haul', title='LONG HAUL', tagline='LONG ROOMS NEED LONG PUSHES', pal='ember', w0=10, h0=5, wmax=17, hmax=7, bmax=5, steps=140, seed=11, wall='stone', wallcol=2,
         desc='Long thin rooms with long pushes.'),
    dict(name='dock-work', title='DOCK WORK', tagline='UNLOAD THE SHIP BEFORE DARK', pal='dusk', box='barrel', wall='plate', wallcol=7, seed=12, nlev=10, bstep=4, boxcol=7, boxgcol=5,
         desc='Ten levels of slowly growing difficulty.'),
]


def games():
    return [ge_sokoban.build(s) for s in SPECS]
