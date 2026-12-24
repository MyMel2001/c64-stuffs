"""Build game folders into a scratch directory: python3 gbuild.py <dir with game folders> <outdir> [names]"""
import os, sys
import c64build

def build_folder(folder, outdir):
    name = os.path.basename(folder.rstrip('/'))
    prg = os.path.join(outdir, name + '.prg')
    os.makedirs(outdir, exist_ok=True)
    size = c64build.assemble(os.path.join(folder, name + '.s'), prg)
    labs = c64build.labels(prg)
    d64 = os.path.join(outdir, name + '.d64')
    c64build.make_d64(prg, name[:16].rstrip('-'), d64, keep=False)
    return size, labs

if __name__ == '__main__':
    src, out = sys.argv[1], sys.argv[2]
    names = sys.argv[3:] or sorted(d for d in os.listdir(src) if os.path.exists(os.path.join(src, d, d + '.s')))
    for n in names:
        try:
            size, labs = build_folder(os.path.join(src, n), out)
            print(n, size)
        except SystemExit as e:
            print(n, 'FAILED', e)
