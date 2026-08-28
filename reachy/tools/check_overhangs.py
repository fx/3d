#!/usr/bin/env python3
"""Report downward-facing surface steeper than 45 deg, i.e. what needs support.

A triangle needs support when its normal points down and is within 45 deg of
straight down. Faces sitting on the bed are excluded -- they are the first layer.

    python3 tools/check_overhangs.py [--limit 45] file.stl ...

With no files it checks every STL in the repo root, in the print orientation
noted for it below.
"""
import os
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import reachy_frames as rf  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
TOL = 5.0     # mm^2 of flagged area a part may have and still pass

# part -> (rotation to bring it into the print orientation, note)
ORIENT = {
    "head-helmet.stl": ("flip", "rim up, dome on the bed (recommended)"),
    "head-helmet.stl:asis": (None, "rim down, flat top upwards"),
    "body-shell-front.stl": (None, "upright on its flange"),
    "body-shell-back.stl": (None, "upright on its flange"),
    "body-skin-front.stl": (None, "upright on its rim"),
    "body-skin-back.stl": (None, "upright on its rim"),
}


def oriented(T, how):
    if how == "flip":
        R = np.array([[1, 0, 0], [0, -1, 0], [0, 0, -1]], float)
        return T.reshape(-1, 3) @ R.T
    return T.reshape(-1, 3)


def report(path, how, note, limit=45.0):
    T = rf.load_stl(path)
    V = oriented(T, how).reshape(-1, 3, 3)
    n = np.cross(V[:, 1] - V[:, 0], V[:, 2] - V[:, 0])
    a = np.linalg.norm(n, axis=1)
    keep = a > 1e-9
    n, a, V = n[keep] / a[keep, None], a[keep] / 2, V[keep]
    zmin = V.reshape(-1, 3)[:, 2].min()
    on_bed = V[:, :, 2].max(axis=1) < zmin + 0.05
    # inclination of the face from horizontal: 0 = flat, 90 = vertical.
    # Printable when it is at least `limit` from horizontal, i.e. a downward
    # normal no steeper than cos(limit).
    incl = np.degrees(np.arccos(np.clip(np.abs(n[:, 2]), 0, 1)))
    bad = (n[:, 2] < 0) & (incl < limit - 0.5) & ~on_bed
    tot = a.sum()
    print("%-24s %s" % (os.path.basename(path), note))
    if a[bad].sum() <= TOL:
        print("    PASS  %.1f mm^2 of %.0f under the %.0f deg limit "
              "(tolerance %.0f)" % (a[bad].sum(), tot, limit, TOL))
        return 0.0
    worst = incl[bad].min()
    print("    %.1f mm^2 of %.0f (%.2f%%) needs support; shallowest %.0f deg "
          "from horizontal, at z %.1f..%.1f"
          % (a[bad].sum(), tot, 100 * a[bad].sum() / tot, worst,
             V[bad][:, :, 2].min(), V[bad][:, :, 2].max()))
    return a[bad].sum()


if __name__ == "__main__":
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    limit = 45.0
    if "--limit" in sys.argv:
        limit = float(sys.argv[sys.argv.index("--limit") + 1])
    total = 0.0
    if args:
        for f in args:
            total += report(f, ORIENT.get(os.path.basename(f), (None, ""))[0],
                            ORIENT.get(os.path.basename(f), (None, "custom"))[1],
                            limit)
    else:
        for name, (how, note) in ORIENT.items():
            p = os.path.join(ROOT, name.split(":")[0])
            if os.path.exists(p):
                total += report(p, how, note, limit)
    sys.exit(1 if total > TOL else 0)
