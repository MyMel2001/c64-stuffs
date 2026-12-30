import math
def emit(name, vals):
    print(name)
    for i in range(0, len(vals), 16):
        print(' .byt ' + ','.join(f'${v:02x}' for v in vals[i:i+16]))
# sin256: signed sine, same convention as demos/lissajous-scope (0..255 -> -128..127, stored unsigned)
emit('sin256', [round(math.sin(a*2*math.pi/256)*127) & 0xff for a in range(256)])
