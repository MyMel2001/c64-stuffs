import ge_shooter

SPECS = [
    dict(name='star-strafer', title='STAR STRAFER', tagline='BLAST THE INVADERS FROM THE SKY', pal='night', seed=1, pat=0, desc='Classic vertical shooter: enemies drop straight down and shoot back.'),
    dict(name='wave-rider', title='WAVE RIDER', tagline='THE ENEMIES FLY IN WAVY LINES', pal='sea', seed=2, pat=1, kind='saucer', vy=2, ecols=[7, 3, 5, 1], desc='Enemies weave down the screen in sine waves.'),
    dict(name='zig-zag-zone', title='ZIGZAG ZONE', tagline='THE ENEMIES ZIG AND ZAG', pal='violet', seed=3, pat=2, kind='blob', vy=2, desc='Enemies zig-zag across the screen as they come down.'),
    dict(name='kamikaze-kids', title='KAMIKAZE KIDS', tagline='THEY DIVE AT YOUR SHIP', pal='lava', seed=4, pat=3, kind='ghost', vy=3, hp=1, firemask=63, desc='Enemies dive straight at your ship. Dont stay still.', rule='THEY HOME IN ON YOU.'),
    dict(name='sky-sweep', title='SKY SWEEP', tagline='ENEMIES SWEEP FROM SIDE TO SIDE', pal='sky', seed=5, pat=4, kind='saucer', vy=1, spawn=40, desc='Enemies sweep across the screen while slowly descending.'),
    dict(name='mixed-attack', title='MIXED ATTACK', tagline='EVERY KIND OF ENEMY AT ONCE', pal='dusk', seed=6, pat=5, kind='bug', desc='All five flight patterns mixed together.', ecols=[2, 3, 5, 7]),
    dict(name='spread-shot', title='SPREAD SHOT', tagline='YOUR GUN FIRES A FAN OF BULLETS', pal='forest', seed=7, pat=5, spread=True, kind='blob', shot='diamond', cool=14, desc='You fire two shots at once in a fan.'),
    dict(name='armour-plate', title='ARMOUR PLATE', tagline='TOUGH ENEMIES NEED THREE HITS', pal='steel', seed=8, pat=0, hp=3, vy=2, pts=0x30, cool=6, kind='ghost', quota=6, desc='Armoured enemies take three hits each.'),
    dict(name='sniper-alley', title='SNIPER ALLEY', tagline='ENEMY SHOTS LEAN TOWARDS YOU', pal='ember', seed=9, pat=2, aim=True, firemask=15, kind='bug', desc='Enemy shots lean towards your ship.', rule='THEIR SHOTS ARE AIMED.'),
    dict(name='swarm-fever', title='SWARM FEVER', tagline='SO MANY ENEMIES SO LITTLE TIME', pal='toxic', seed=10, pat=5, spawn=25, vy=3, quota=14, cool=5, kind='blob', desc='A constant swarm. Hold fire and survive.'),
    dict(name='cosmic-slow', title='COSMIC SLOW', tagline='SLOW AND STEADY WINS THE WAR', pal='mono', seed=11, pat=1, vy=1, spawn=90, quota=6, hp=2, cool=10, kind='saucer', desc='A slower game with tougher enemies.'),
    dict(name='nova-nova', title='NOVA NOVA', tagline='A FAST AND FURIOUS FINALE', pal='candy', seed=12, pat=5, vy=4, spawn=30, firemask=15, aim=True, spread=True, cool=12, quota=10, kind='ghost', desc='Fast enemies, aimed shots and a spread gun.'),
]


def games():
    return [ge_shooter.build(s) for s in SPECS]
