"""Run while building the image: makes the title bar's buttons from the font's own
"+" and "x", so c64desk.py can recognise them like any other character."""
import gzip
import io

from PIL import PcfFontFile

FONT = "/usr/share/fonts/X11/misc/ter-u16b_iso-8859-1.pcf.gz"
THEME = "/usr/share/themes/C64/openbox-3/"
with gzip.open(FONT) as f:
    glyphs = PcfFontFile.PcfFontFile(io.BytesIO(f.read())).glyph
for names, char in ((("max", "max_toggled"), "+"), (("close",), "x")):
    image = glyphs[ord(char)][3]
    w, h = image.size
    rows = [sum(1 << x for x in range(w) if image.getpixel((x, y))) for y in range(h)]
    for name in names:
        with open(f"{THEME}{name}.xbm", "w") as out:
            out.write(f"#define b_width {w}\n#define b_height {h}\nstatic unsigned char b_bits[] = {{\n"
                      + ", ".join(f"0x{r:02x}" for r in rows) + "};\n")
