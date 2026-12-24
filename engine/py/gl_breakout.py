import ge_breakout

SPECS = [
    dict(name='brick-bash', title='BRICK BASH', tagline='SMASH THE WALL OF BRICKS', pal='night', layouts=['rows', 'stripes', 'checker'], rows=7,
         desc='Classic bat and ball: rows of colourful bricks, a few power bricks, and a ball that speeds up each level.'),
    dict(name='wide-smash', title='WIDE SMASH', tagline='A PADDLE TWICE THE USUAL SIZE', pal='sea', layouts=['pyramid', 'diamond', 'columns'], wide=True, speed=34,
         desc='Your paddle is extra wide, but the ball is quicker and the bricks are in trickier shapes.', rule='A BIG PADDLE.'),
    dict(name='steel-wall', title='STEEL WALL', tagline='SOME BRICKS NEVER BREAK', pal='coal', layouts=['frame', 'zigzag', 'rows'], hard=True, steel=True, rows=8,
         desc='Steel bricks cannot be broken and the top row takes two hits. Find a way around them.', rule='STEEL BRICKS STAY.'),
    dict(name='gravity-ball', title='GRAVITY BALL', tagline='THE BALL CURVES DOWN AS IT FLIES', pal='sky', layouts=['waves', 'rows'], grav=True, speed=24,
         desc='Gravity pulls the ball down, so every shot is an arc. Catch it before it drops.', rule='THE BALL FALLS IN ARCS.'),
    dict(name='mirror-smash', title='MIRROR SMASH', tagline='LEFT IS RIGHT AND RIGHT IS LEFT', pal='violet', layouts=['checker', 'diamond'], invert=True,
         desc='The controls are reversed. Your hands will hate you.', rule='CONTROLS ARE MIRRORED.'),
    dict(name='speed-ball', title='SPEED BALL', tagline='A BALL THAT NEVER SLOWS DOWN', pal='ember', layouts=['rows', 'waves', 'stripes', 'zigzag'], speed=44, rows=6, pspeed=5,
         desc='The ball is fast from the first serve. Quick reflexes needed.', rule='FAST BALL, FAST PADDLE.'),
    dict(name='alien-wall', title='ALIEN WALL', tagline='A PIXEL ALIEN MADE OF BRICKS', pal='toxic', layouts=['invader', 'invader', 'castle'], rows=8,
         desc='Break the bricks of an old arcade invader before it breaks you.'),
    dict(name='frame-fight', title='FRAME FIGHT', tagline='BREAK INTO THE STEEL FRAME', pal='steel', layouts=['frame', 'frame', 'diamond'], steel=True, hard=True, rows=9, seed=7,
         desc='A frame of bricks guards the middle of the field.', rule='CRACK THE FRAME.'),
    dict(name='rainbow-rows', title='RAINBOW ROWS', tagline='SEVEN COLOURS TEN ROWS', pal='candy', layouts=['rows', 'stripes'], rows=10, speed=30, seed=3,
         desc='Ten rows of every colour, topped by hard bricks that need two hits.', hard=True),
    dict(name='zigzag-zone', title='ZIGZAG ZONE', tagline='BRICKS IN ZIGZAGS AND COLUMNS', pal='lava', layouts=['zigzag', 'columns', 'waves'], rows=9, seed=5,
         desc='Zigzag walls and columns of bricks, with slow-down bricks hidden in the pattern.'),
    dict(name='castle-siege', title='CASTLE SIEGE', tagline='STORM THE BRICK CASTLE', pal='desert', layouts=['castle', 'castle', 'pyramid'], steel=True, rows=9, seed=11,
         desc='Break down the towers and walls of a brick castle with a few unbreakable stones.', rule='STORM THE CASTLE.'),
    dict(name='ball-drop', title='BALL DROP', tagline='WIDE PADDLE GRAVITY AND FAST BALL', pal='mint', layouts=['diamond', 'waves', 'checker'], grav=True, wide=True, speed=36, rows=8, seed=9,
         desc='A wide paddle to catch a ball that curves in a heavy arc.'),
]


def games():
    return [ge_breakout.build(s) for s in SPECS]
