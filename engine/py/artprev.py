"""Render art to PNG previews via the converter (for checking the pictures)"""
import sys, time, zlib, struct
import artgen, c64gfx

def to_png(path, rows, scale=1):
    h=len(rows); w=len(rows[0])
    raw=bytearray()
    for r in rows:
        raw.append(0)
        for c in r: raw+=bytes(c)
    def chunk(t,d):
        c=struct.pack('>I',len(d))+t+d
        return c+struct.pack('>I',zlib.crc32(t+d)&0xffffffff)
    open(path,'wb').write(b'\x89PNG\r\n\x1a\n'+chunk(b'IHDR',struct.pack('>IIBBBBB',w,h,8,2,0,0,0))+chunk(b'IDAT',zlib.compress(bytes(raw)))+chunk(b'IEND',b''))

def render_c64(bitmap, screen, color, bg, w=160, h=200):
    rows=[]
    for y in range(h):
        row=[]
        for x in range(w):
            cx,cy=x//4,y//8
            b=bitmap[(cy*40+cx)*8+(y&7)]
            v=(b>>(6-2*(x&3)))&3
            s=screen[cy*40+cx]
            col={0:bg,1:s>>4,2:s&15,3:color[cy*40+cx]}[v]
            row.append(c64gfx.PAL[col]); row.append(c64gfx.PAL[col])
        rows.append(row)
    return rows

if __name__=='__main__':
    name=sys.argv[1]; seed=int(sys.argv[2]); out=sys.argv[3]
    t=time.time()
    img=artgen.ART[name](seed,160,200)
    t1=time.time()
    bm,sc,co,bg=c64gfx.to_multicolor(img)
    print(name,seed,'render %.1fs conv %.1fs bg=%d'%(t1-t,time.time()-t1,bg))
    to_png(out,render_c64(bm,sc,co,bg))
