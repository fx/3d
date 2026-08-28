#!/usr/bin/env python3
"""Build the spider web tiles from spider-web.scad.

OpenSCAD does the modelling; this only exports every tile and then drops the
stray splinters the tile cut leaves behind - short bits of thread that the seam
isolates from the rest of their tile and that would otherwise print as loose
crumbs.  Anything smaller than MIN_DIAG across is a splinter; a real tile is
always the size of the whole tile.

    ./build.py            export + clean all tiles
    ./build.py --check    verify neighbouring tiles do not overlap
"""

import struct
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).parent
SCAD = HERE / "spider-web.scad"
TILES = 3
MIN_DIAG = 40.0  # mm


def openscad(out, defs):
    cmd = ["openscad", "--export-format", "binstl", "-o", str(out)]
    for k, v in defs.items():
        cmd += ["-D", f"{k}={v}"]
    cmd.append(str(SCAD))
    subprocess.run(cmd, check=True, capture_output=True)


def read_stl(path):
    b = path.read_bytes()
    n = struct.unpack("<I", b[80:84])[0]
    if 84 + n * 50 != len(b):
        raise SystemExit(f"{path}: expected a binary STL")
    return [b[84 + i * 50: 84 + (i + 1) * 50] for i in range(n)]


def write_stl(path, tris):
    path.write_bytes(b"\0" * 80 + struct.pack("<I", len(tris)) + b"".join(tris))


def tri_points(t):
    return [struct.unpack("<3f", t[12 + k * 12: 24 + k * 12]) for k in range(3)]


def volume(tris):
    total = 0.0
    for t in tris:
        a, b, c = tri_points(t)
        total += (a[0] * (b[1] * c[2] - b[2] * c[1])
                  - a[1] * (b[0] * c[2] - b[2] * c[0])
                  + a[2] * (b[0] * c[1] - b[1] * c[0]))
    return total / 6.0


def shells(tris):
    """Group triangles into connected components by shared vertices."""
    ids, parent = {}, []

    def vid(p):
        key = tuple(round(v * 1000) for v in p)
        if key not in ids:
            ids[key] = len(parent)
            parent.append(len(parent))
        return ids[key]

    def find(x):
        while parent[x] != x:
            parent[x] = parent[parent[x]]
            x = parent[x]
        return x

    tri_ids = []
    for t in tris:
        v = [vid(p) for p in tri_points(t)]
        for a, b in ((v[0], v[1]), (v[1], v[2])):
            ra, rb = find(a), find(b)
            if ra != rb:
                parent[ra] = rb
        tri_ids.append(v)

    groups = {}
    for t, v in zip(tris, tri_ids):
        groups.setdefault(find(v[0]), []).append(t)
    return list(groups.values())


def diag(tris):
    pts = [p for t in tris for p in tri_points(t)]
    lo = [min(p[k] for p in pts) for k in range(3)]
    hi = [max(p[k] for p in pts) for k in range(3)]
    return sum((hi[k] - lo[k]) ** 2 for k in range(3)) ** 0.5


def check():
    ok = True
    for fit, seam in ((1, "vertical"), (2, "horizontal")):
        out = HERE / f".fit{fit}.stl"
        openscad(out, {"FIT": fit})
        v = abs(volume(read_stl(out)))
        out.unlink()
        print(f"{seam:10s} seam: neighbour overlap {v:.4f} mm^3 "
              f"{'ok' if v < 1e-6 else 'INTERFERENCE'}")
        ok &= v < 1e-6
    return ok


def build():
    for j in range(TILES):
        for i in range(TILES):
            out = HERE / f"spider-web-r{j}c{i}.stl"
            openscad(out, {"TI": i, "TJ": j})
            tris = read_stl(out)
            parts = sorted(shells(tris), key=diag, reverse=True)
            keep = [p for p in parts if diag(p) >= MIN_DIAG]
            dropped = [p for p in parts if diag(p) < MIN_DIAG]
            if dropped:
                write_stl(out, [t for p in keep for t in p])
            note = f", dropped {len(dropped)} splinter(s)" if dropped else ""
            print(f"{out.name}: {len(keep)} shell(s), {len(tris)} facets{note}")
            if len(keep) != 1:
                print(f"  !! expected a single shell in {out.name}")


if __name__ == "__main__":
    sys.exit(0 if (check() if "--check" in sys.argv else build()) is not False else 1)
