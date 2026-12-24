"""Contact sheets: sheet.py out.png cols scale a.png b.png ...   (PNG files from the emulator or artprev)"""
import sys
from pngread import read_png
from artprev import to_png

def make_sheet(paths, out, cols=3, scale=0.5, crop=None):
    tiles=[]
    for p in paths:
        w,h,rows=read_png(p)
        if crop:
            x0,y0,x1,y1=crop
            rows=[r[x0:x1] for r in rows[y0:y1]]
            w,h=x1-x0,y1-y0
        step=int(round(1/scale)) if scale<1 else 1
        if scale<1:
            rows=[[ tuple(sum(rows[y+j][x+i][k] for j in range(step) for i in range(step))//(step*step) for k in range(3)) for x in range(0,w-step+1,step)] for y in range(0,h-step+1,step)]
        tiles.append(rows)
    th=max(len(t) for t in tiles); tw=max(len(t[0]) for t in tiles)
    nrows=(len(tiles)+cols-1)//cols
    sheet=[[(40,40,40)]*(cols*(tw+2)) for _ in range(nrows*(th+2))]
    for i,t in enumerate(tiles):
        ox=(i%cols)*(tw+2); oy=(i//cols)*(th+2)
        for y,r in enumerate(t):
            sheet[oy+y][ox:ox+len(r)]=r
    to_png(out,sheet)

if __name__=='__main__':
    out=sys.argv[1]; cols=int(sys.argv[2]); scale=float(sys.argv[3])
    make_sheet(sys.argv[4:],out,cols,scale)
