import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from play import *
L = Labels(os.path.join(ROOT, "gen", "labels.txt"))
PATCH = {"fastmode": b"\x01"} if os.environ.get("FAST") else None
names = ["input","pupdate","logic","render","pick+place","wait+present","hud","projection","select"]
SD = "/tmp/claude-1000/s/781053193644/scratchpad/"
for pos, sk in [((3, 27, 0), 5), ((12, 27, 3), 1), ((15, 12, 0), 1), ((15, 12, 1), 1), ((26, 25, 0), 1)]:
    res, a = inspect(["40:"], pos=pos, skill=sk, extra_patches=PATCH, extra_dumps=[(L['perf'], 48, SD + "pf.bin"), (L['tfr'], 2, SD + "gt.bin")])
    pf = res[SD + "pf.bin"]
    gt = res[SD + "gt.bin"]
    out = []
    for i in range(9):
        v = pf[i * 4] + pf[i * 4 + 1] * 256 + pf[i * 4 + 2] * 65536 + pf[i * 4 + 3] * 16777216
        out.append("%s=%d" % (names[i], v // 40))
    print(pos, "frames/render %.2f" % ((gt[0] + 256 * gt[1]) / 40.0), " ".join(out))
