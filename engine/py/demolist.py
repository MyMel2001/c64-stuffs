"""The list of demos: every spec handed to a family function in demofx.py.

    python3 demolist.py            writes every demo into ../../demos/
    python3 demolist.py name ...   only those
"""
import os
import re
import sys

import demofx
import tabgen

# ---------------------------------------------------------------- names

ART_TITLES = {
    'mandelbrot': ['Fractal Fever', 'Infinite Coast', 'Seahorse Valley', 'Bulb Of Doom', 'Escape Time'],
    'julia': ['Julia Jam', 'Crystal Snowflake', 'Dragon Dust', 'Pocket Cosmos', 'Spiral Spell'],
    'ship': ['Burning Ship', 'Harbour Lights', 'Wreck Of Pixels', 'Ghost Fleet', 'Black Sails'],
    'newton': ['Newton Basin', 'Root Of Evil', 'Three Roots', 'Gravity Lace', 'Cubic Dreams'],
    'plasma': ['Plasma Garden', 'Neon Soup', 'Liquid Light', 'Lava Planet', 'Acid Lagoon'],
    'warp': ['Hyperspace', 'Light Speed', 'Star Drive', 'Jump Gate', 'Comet Run'],
    'rings': ['Ripple Rings', 'Moire Maze', 'Pond Life', 'Echo Chamber', 'Vinyl Rings'],
    'metaballs': ['Blobby Blobs', 'Lava Drops', 'Mercury Rain', 'Cell Division', 'Soft Orbs'],
    'voronoi': ['Cell Walls', 'Stained Glass', 'Cracked Earth', 'Giraffe Skin', 'Shatter'],
    'tunnel': ['Wormhole', 'Deep Descent', 'Tube Ride', 'Endless Pipe', 'Vortex Gate'],
    'attractor': ['Strange Loops', 'Chaos Bloom', 'Butterfly Wings', 'Orbit Knots', 'Tangle Wire'],
    'rose': ['Rose Garden', 'Petal Storm', 'Spirograph', 'Flower Clock', 'Rhodonea'],
    'raytrace': ['Chrome Spheres', 'Mirror Room', 'Glass Beads', 'Ray Of Light', 'Pixel Pearls'],
    'synthwave': ['Neon Horizon', 'Sunset Drive', 'Outrun', 'Chrome Sunrise', 'Miami Nights'],
    'planet': ['Lonely Planet', 'Gas Giant', 'Ringed World', 'Red Moon', 'Blue Marble'],
    'terrain': ['Peak District', 'Mountain Pass', 'Alpine Glow', 'Fjord', 'Mesa Mirage'],
    'truchet': ['Tile Maze', 'Quarter Circles', 'Knot Garden', 'Pipe Dream', 'Weave'],
    'clouds': ['Cloud Nine', 'Storm Front', 'Sky Whale', 'Cirrus', 'Fog Machine'],
    'waves': ['Wave Rider', 'Ocean Floor', 'Tide Table', 'Surf Check', 'Deep Blue'],
    'globe': ['Spinning Globe', 'Earth Day', 'Wireframe World', 'Meridian', 'Atlas'],
}

ART_DESC = {
    'mandelbrot': 'A zoom into the Mandelbrot set',
    'julia': 'A Julia set',
    'ship': 'A burning-ship fractal',
    'newton': "Newton's method basins for a cubic",
    'plasma': 'A smooth sine plasma',
    'warp': 'Stars stretched into streaks by a jump to light speed',
    'rings': 'Interfering rings from a few point sources',
    'metaballs': 'Soft merging metaballs',
    'voronoi': 'A Voronoi cell diagram',
    'tunnel': 'A textured tunnel in perspective',
    'attractor': 'The orbit of a strange attractor',
    'rose': 'Rose curves layered over each other',
    'raytrace': 'Ray traced spheres on a checkered floor',
    'synthwave': 'A synthwave sunset over a neon grid',
    'planet': 'A shaded planet in space',
    'terrain': 'A mountain landscape',
    'truchet': 'Truchet tiles',
    'clouds': 'Fractal clouds',
    'waves': 'Rolling waves',
    'globe': 'A shaded globe',
}

BAR_TITLES = [
    'Copper Dreams', 'Raster Rain', 'Bar Fight', 'Colour Cycle', 'Rubber Bands', 'Silk Road',
    'Rainbow Bridge', 'Candy Stripes', 'Heat Wave', 'Aurora', 'Light Bender', 'Neon Rope',
    'Sunset Bars', 'Ice Bars', 'Toxic Waste', 'Gold Rush', 'Lava Flow', 'Deep Sea Bars',
    'Cherry Bomb', 'Mint Condition', 'Grape Escape', 'Silver Lining', 'Night Shift', 'Amber Alert',
    'Violet Haze', 'Steel Ribbons', 'Forest Floor', 'Blood Moon Bars', 'Hot Metal', 'Pastel Pulse',
]

TAB_TITLES = {
    'tunnel': ['Text Tunnel', 'Ring Road', 'Down The Hole', 'Spiral Pipe', 'Tube Station'],
    'ripple': ['Ripple Effect', 'Raindrop', 'Pond Skater', 'Sonar', 'Sound Waves'],
    'plasma': ['Plasma Soup', 'Text Plasma', 'Slow Burn', 'Chroma Flow', 'Liquid Sun'],
    'swirl': ['Whirlpool', 'Twister', 'Cyclone', 'Galaxy Arm', 'Drain Pipe'],
    'floor': ['Disco Floor', 'Checker Run', 'Dance Floor', 'Tile Racer', 'Horizon Line'],
    'sphere': ['Glass Orb', 'Rolling Ball', 'Planet Text', 'Crystal Ball', 'Marble'],
    'kaleido': ['Kaleido Text', 'Mirror Mirror', 'Snow Crystal', 'Prism', 'Mandala'],
    'rays': ['Sunburst', 'Light Rays', 'Searchlight', 'Star Cut', 'Fan Dance'],
    'lens': ['Magnifier', 'Fisheye', 'Lens Flare', 'Bubble Lens', 'Water Drop'],
    'flower': ['Petal Spin', 'Daisy Chain', 'Bloom', 'Flower Power', 'Sunflower'],
    'waves': ['Sine Sea', 'Wave Field', 'Cross Waves', 'Shimmer', 'Heat Haze'],
}
TAB_DESC = {
    'tunnel': 'An endless tunnel built from the ramp font',
    'ripple': 'Rings spreading from a point',
    'plasma': 'A slowly flowing plasma',
    'swirl': 'A spiral that never stops',
    'floor': 'A perspective checkerboard floor',
    'sphere': 'A rotating textured sphere',
    'kaleido': 'A kaleidoscope pattern',
    'rays': 'Rays turning around the centre',
    'lens': 'A lens warping a pattern',
    'flower': 'A turning flower shape',
    'waves': 'Crossing wave interference',
}


def slug(title):
    return re.sub(r'[^a-z0-9]+', '-', title.lower()).strip('-')


def art_specs():
    out = []
    flavors = [
        dict(),
        dict(wobble=3),
        dict(bars=1, nbars=4),
        dict(bars=2, nbars=3),
    ]
    for i, (a, titles) in enumerate(ART_TITLES.items()):
        for v in range(4):
            title = titles[v]
            sp = dict(name=slug(title), title=title, art=a, art_seed=1 + v * 3 + i, seed=i * 5 + v + 1,
                      song=i * 4 + v + 11, strip=True)
            sp.update(flavors[v])
            sp['desc'] = '%s, drawn by the program itself%s' % (
                ART_DESC[a], {0: '.', 1: ', swaying sideways line by line on a stable raster.',
                              2: ', with raster bars in the border.', 3: ', with raster bars behind it.'}[v])
            if v == 1:
                sp['wobf'] = 4 + i % 3
            out.append(sp)
    return out


def tab_specs():
    out = []
    names = list(tabgen.THEMES)
    for i, (e, titles) in enumerate(TAB_TITLES.items()):
        for v in range(5):
            title = titles[v]
            out.append(dict(name=slug(title), title=title, effect=e, eseed=1 + v * 7 + i,
                            seed=i * 7 + v + 3, song=i * 5 + v + 101, theme=names[(i * 5 + v * 3) % len(names)],
                            themes=2 + v % 2, desc=TAB_DESC[e] + (', variation %d.' % (v + 1) if v else '.')))
    return out


def bar_specs():
    out = []
    shapes = ['sine', 'tri', 'sine2', 'bounce', 'sine2']
    from demofx import BAR_NAMES
    for i, t in enumerate(BAR_TITLES):
        two = i % 3 == 2
        out.append(dict(name=slug(t), title=t, nbars=4 + i % 5, seed=i + 1, song=i + 301,
                        border_bars=two, shape=shapes[i % len(shapes)],
                        spread=['even', 'pairs', 'random'][i % 3], speed_base=2 + i % 3,
                        desc='Raster bars %s on a stable raster behind a big title.' % (
                            'in the border and the background' if two else 'in the background')))
    return out


def all_specs():
    s = []
    s += [('art', x) for x in art_specs()]
    s += [('tab', x) for x in tab_specs()]
    s += [('bars', x) for x in bar_specs()]
    try:
        import demolist2
        s += demolist2.specs()
    except ImportError:
        pass
    return s


FAMS = {'art': demofx.fam_art, 'tab': demofx.fam_tab, 'bars': demofx.fam_bars}
import demofx2
FAMS['fire'] = demofx2.fam_fire

if __name__ == '__main__':
    want = set(sys.argv[1:])
    base = os.path.join(demofx.ROOT, 'demos')
    lst = all_specs()
    names = [sp['name'] for _, sp in lst]
    assert len(names) == len(set(names)), [n for n in names if names.count(n) > 1]
    n = 0
    for fam, sp in lst:
        if want and sp['name'] not in want:
            continue
        fn = FAMS.get(fam) or getattr(demofx, 'fam_' + fam)
        d = fn(sp)
        demofx.write_demo(d, base)
        n += 1
    print('wrote', n, 'demos')
