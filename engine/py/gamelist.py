"""Writes the new games. python3 gamelist.py [names]   (no names = all). python3 gamelist.py --list"""
import os, subprocess, sys, zlib
import gamegen

MODULES = ['gl_snake', 'gl_blocks', 'gl_breakout', 'gl_invaders', 'gl_maze', 'gl_boulder', 'gl_lights', 'gl_sokoban', 'gl_frog', 'gl_pong', 'gl_shooter', 'gl_merge', 'gl_racer']


def tracked():
    try:
        out = subprocess.run(['git', 'ls-files', 'games'], cwd=gamegen.ROOT, capture_output=True, text=True).stdout
        names = {p.split('/')[1] for p in out.split('\n') if p.count('/') >= 2}
        # folders made by this generator (machine code with an <name>.s) may be written again
        return {n for n in names if not os.path.isfile(os.path.join(gamegen.GAMES, n, n + '.s'))}
    except Exception:
        return set()


def all_games():
    import importlib
    out, seen = [], set()
    used = tracked()
    for m in MODULES:
        for g in importlib.import_module(m).games():
            assert g.name not in seen, 'duplicate ' + g.name
            assert g.name not in used, 'name taken by an existing game: ' + g.name
            assert len(g.name) <= 24, g.name
            seen.add(g.name)
            if 'seed' not in g.song:
                g.song = dict(g.song, seed=zlib.crc32(g.name.encode()) % 9973)
            out.append(g)
    return out


if __name__ == '__main__':
    args = sys.argv[1:]
    games = all_games()
    if args and args[0] == '--list':
        print(len(games))
        for g in games:
            print(g.name)
        sys.exit(0)
    out = None
    if args and args[0] == '--out':
        out, args = args[1], args[2:]
    if args:
        games = [g for g in games if g.name in args]
    for g in games:
        gamegen.write_game(g, out)
    print('wrote', len(games))
