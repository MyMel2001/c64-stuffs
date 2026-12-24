"""Build demo folders into build/<name>/ the way demos/build.sh does, but quicker, and test them."""
import os, sys
import c64build

def build_folder(folder, name, outdir):
    os.makedirs(outdir, exist_ok=True)
    prg = os.path.join(outdir, name + '.prg')
    c64build.assemble(os.path.join(folder, name + '.s'), prg)
    d64 = os.path.join(outdir, name + '.d64')
    c64build.make_d64(prg, name, d64, keep=False)
    return prg, d64
