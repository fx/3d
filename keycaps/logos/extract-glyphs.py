#!/usr/bin/env python3
"""Extract icon glyphs from a Nerd Font into 24x24 SVGs for OpenSCAD.

Why not simple-icons SVGs: OpenSCAD 2021.01's SVG importer mishandles their path
data (fills come out inverted -- the YouTube mark imports as just the play
triangle). Glyph outlines from a font import correctly, so we go via fontTools.

    python3 extract-glyphs.py

Sources: Material Design Icons (Pictogrammers, Apache-2.0) and Font Awesome Free
(CC BY 4.0), both bundled in Nerd Fonts. The marks remain trademarks of their
owners; this is personal use.
"""

from fontTools.ttLib import TTFont
from fontTools.pens.svgPathPen import SVGPathPen
from fontTools.pens.transformPen import TransformPen
from fontTools.pens.recordingPen import RecordingPen
from fontTools.pens.boundsPen import BoundsPen
from fontTools.misc.transform import Transform

FONT = "/usr/share/fonts/TTF/HackNerdFontMono-Bold.ttf"
BOX = 24.0

# strip_outer: the glyph is drawn reversed out of a tile (md-plex is a chevron
# knocked out of a rounded square). Dropping the outermost contour leaves the
# mark itself, so all three caps carry a positive logo.
GLYPHS = {
    "plex":    (0xF06BA, "md-plex, chevron only", True),
    "youtube": (0xF05C3, "md-youtube", False),
    "chrome":  (0xF268,  "fa-chrome, solid version", False),
    "keypad":  (0xF003B, "md-apps, 3x3 of squares", False),
}


def contours(recording):
    """Split a RecordingPen's value into per-contour recordings."""
    out = []
    for op, args in recording:
        if op == "moveTo":
            out.append([])
        if out:
            out[-1].append((op, args))
    return out


def bbox(contour, gs):
    pen = BoundsPen(gs)
    for op, args in contour:
        getattr(pen, op)(*args)
    return pen.bounds


def drop_outer(recording, gs):
    cs = contours(recording)
    if len(cs) < 2:
        return recording
    outer = max(cs, key=lambda c: (lambda b: (b[2] - b[0]) * (b[3] - b[1]))(bbox(c, gs)))
    kept = [c for c in cs if c is not outer]
    return [seg for c in kept for seg in c]


def extract(font, cp, path, strip_outer=False):
    gs = font.getGlyphSet()
    rec = RecordingPen()
    gs[font.getBestCmap()[cp]].draw(rec)
    value = drop_outer(rec.value, gs) if strip_outer else rec.value

    class Outline:
        def draw(self, pen):
            for op, args in value:
                getattr(pen, op)(*args)

    glyph = Outline()
    bounds = BoundsPen(gs)
    glyph.draw(bounds)
    x0, y0, x1, y1 = bounds.bounds
    w, h = x1 - x0, y1 - y0
    s = BOX / max(w, h)
    # font y is up, SVG y is down; scale to fit BOX and centre in it
    t = (Transform()
         .translate((BOX - w * s) / 2, (BOX + h * s) / 2)
         .scale(s, -s)
         .translate(-x0, -y0))
    pen = SVGPathPen(gs)
    glyph.draw(TransformPen(pen, t))
    with open(path, "w") as f:
        f.write('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 %g %g">'
                '<path d="%s"/></svg>' % (BOX, BOX, pen.getCommands()))
    return w * s, h * s


if __name__ == "__main__":
    font = TTFont(FONT)
    for name, (cp, note, strip) in GLYPHS.items():
        w, h = extract(font, cp, name + ".svg", strip)
        print("%-8s U+%05X  %-24s %.1f x %.1f units" % (name, cp, note, w, h))
