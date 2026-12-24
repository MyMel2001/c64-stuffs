"""Specs of the fire family (and later families); demolist.all_specs() adds them."""
import demolist as dl

FIRE = [
    # title, theme, src, burn, wind, noise, gamma, pinrow
    ('Wall Of Fire', 'fire', 'flat', False, 0, 27, 1.2),
    ('Torchlight', 'gold', 'torches', False, 0, 26, 1.1),
    ('Ice Fire', 'ice', 'wave', False, 0, 28, 1.2),
    ('Toxic Flames', 'toxic', 'ridge', False, 0, 26, 1.2),
    ('Violet Blaze', 'violet', 'centre', False, 0, 25, 1.1),
    ('Sea Of Flame', 'sea', 'flat', False, 1, 28, 1.3),
    ('Rose Fire', 'rose', 'sparse', False, 0, 24, 1.0),
    ('Candle Wind', 'candy', 'torches', False, 1, 26, 1.1),
    ('Forest Fire', 'forest', 'low', False, -1, 27, 1.2),
    ('Blood Furnace', 'blood', 'edges', False, 0, 25, 1.2),
    ('Cyan Core', 'cyan', 'centre', False, 0, 25, 1.2),
    ('Amber Glow', 'amber', 'slope', False, 0, 27, 1.2),
    ('Lava Lamp Fire', 'lava', 'wave', False, 0, 27, 1.2),
    ('Mint Flames', 'mint', 'torches', False, -1, 26, 1.2),
    ('Steel Mill', 'steel', 'flat', False, 0, 28, 1.3),
    ('Burn', 'fire', 'flat', True, 0, 30, 1.2),
    ('Inferno', 'lava', 'edges', True, 0, 30, 1.2),
    ('Blaze', 'gold', 'flat', True, 1, 30, 1.2),
    ('Frozen', 'ice', 'low', True, 0, 28, 1.2),
    ('Acid', 'toxic', 'wave', True, 0, 30, 1.2),
    ('Hot Stuff', 'sunset', 'flat', True, -1, 30, 1.1),
    ('Embers', 'earth', 'sparse', False, 0, 24, 1.0),
    ('Night Fire', 'night', 'torches', False, 0, 26, 1.2),
    ('Purple Rain Fire', 'purple', 'ridge', False, 1, 27, 1.2),
    ('Rose Of Fire', 'rose', 'centre', True, 0, 30, 1.2),
]


def fire_specs():
    out = []
    for i, (t, th, src, burn, wind, noise, gamma) in enumerate(FIRE):
        out.append(dict(name=dl.slug(t), title=t, theme=th, src=src, burn=burn, wind=wind, noise=noise,
                        gamma=gamma, pinrow=7 + i % 6, seed=i + 1, song=i + 401,
                        desc='%s on a 40 by 26 heat grid%s.' % (
                            'Flames' if not burn else 'The title burns', ' with a sideways wind' if wind else '')))
    return out


def specs():
    return [('fire', s) for s in fire_specs()]
