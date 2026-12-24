import ge_pong

SPECS = [
    dict(name='pat-a-ball', title='PAT A BALL', tagline='THE ORIGINAL BAT AND BALL GAME', pal='mono', target=5, desc='Plain old bat and ball against the computer.'),
    dict(name='hard-court', title='HARD COURT', tagline='A FAST BALL AND A SMART OPPONENT', pal='sea', sp0=3, spmax=6, cpu=3, target=7, ball='diamond', c2=7,
         desc='A faster ball and a smarter opponent.'),
    dict(name='big-bat', title='BIG BAT', tagline='GIANT PADDLES SLOW BALL', pal='desert', ph=42, sp0=2, spmax=4, cpu=2, pad='round', target=5, c1=7, c2=2,
         desc='Giant paddles make for long rallies.'),
    dict(name='squash-court', title='SQUASH COURT', tagline='HIT THE WALL AS MANY TIMES AS YOU CAN', pal='toxic', squash=True, acc=True, sp0=2, spmax=6, target=15, pad='stripe',
         desc='Just you and a wall: return the ball thirty times to move on.', controls=['MOVE YOUR RACKET UP AND DOWN.', 'THE BALL BOUNCES OFF THE FAR WALL.', 'DONT MISS. EVERY RETURN SCORES.']),
    dict(name='bumper-pong', title='BUMPER PONG', tagline='PINBALL BUMPERS IN THE MIDDLE', pal='violet', bump=True, target=5, sp0=2, spmax=5, cpu=2, desc='Bumpers in the middle of the court send the ball in odd directions.',
         rule2='BOUNCE OFF THE BUMPERS.'),
    dict(name='gravity-pong', title='GRAVITY PONG', tagline='THE BALL FALLS AS IT FLIES', pal='sky', grav=True, target=5, sp0=2, spmax=4, cpu=2, ball='ring',
         desc='Gravity pulls the ball down, so it arcs through the court.', rule2='MIND THE GRAVITY.'),
    dict(name='speed-pong', title='SPEED PONG', tagline='THE BALL GETS FASTER EVERY HIT', pal='lava', acc=True, sp0=2, spmax=7, cpu=3, target=6, ball='square',
         desc='Every few hits the ball goes faster.'),
    dict(name='duel-pong', title='DUEL PONG', tagline='TWO PLAYERS - THREE LIVES EACH', pal='forest', two=True, target=99, sp0=3, spmax=5, acc=True, c1=5, c2=2,
         controls=['PLAYER 1: JOYSTICK PORT 2 OR W S.', 'PLAYER 2: JOYSTICK PORT 1 OR I K.', 'THREE LIVES EACH. A MISS LOSES ONE.'],
         desc='Two player pong: player one uses port 2 (or W and S), player two port 1 (or I and K). Three lives each.',
         how='Two players share the keyboard or two joysticks. Player 1 is on the left, player 2 on the right. Each time you miss you lose a life.'),
    dict(name='pinball-bumps', title='PINBALL BUMPS', tagline='GRAVITY AND BUMPERS TOGETHER', pal='night', grav=True, bump=True, target=4, sp0=2, spmax=4, cpu=2, ball='ring', c2=7,
         desc='Gravity and bumpers at the same time.'),
    dict(name='giant-squash', title='GIANT SQUASH', tagline='SQUASH WITH A HUGE RACKET', pal='mint', squash=True, ph=42, sp0=3, spmax=6, acc=True, target=20, pad='rails',
         desc='A giant racket and a fast ball.', controls=['MOVE YOUR RACKET UP AND DOWN.', 'THE BALL BOUNCES OFF THE FAR WALL.', 'DONT MISS. EVERY RETURN SCORES.']),
    dict(name='slow-motion-pong', title='SLOW MOTION', tagline='A SLOW BALL AND A STUBBORN OPPONENT', pal='plum', sp0=1, spmax=3, cpu=3, target=4, ph=21, c2=7,
         desc='Everything is slow, but the opponent barely ever misses.', rule2='THE COMPUTER IS TOUGH.'),
]


def games():
    return [ge_pong.build(s) for s in SPECS]
