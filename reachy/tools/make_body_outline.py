#!/usr/bin/env python3
"""Extract the outer outline of the turning assembly as a (z, azimuth) radius grid.

The upstream visual meshes are decimated and perforated, so a raw per-azimuth
max radius has holes where the ray only sees internal parts. This takes the
per-cell maximum, repairs holes and dropouts by dilating from neighbours, then
verifies the result actually encloses every vertex of body_rotating.stl.

Writes:
  body-outline.scad             vectors consumed by body-skin.scad
  reference/body_outline.csv    same grid, for inspection

    python3 tools/make_body_outline.py
"""
import os
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import reachy_frames as rf  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
REF = os.path.join(ROOT, "reference")

DZ = 2.5          # height band
NTH = 72          # azimuth bins, 5 deg each
Z0, Z1 = 15.0, 190.0
DROP = 6.0        # a cell this far below its neighbourhood is a mesh dropout

SPACING = 0.7     # sample the mesh this densely, mm

T = rf.load_stl(os.path.join(REF, "body_rotating.stl"))
V = np.vstack([T.reshape(-1, 3), rf.sample_triangles(T, SPACING)])
V = V[(V[:, 2] >= Z0) & (V[:, 2] < Z1)]
print("mesh sampled to %d points (%d triangles)" % (len(V), len(T)))
r = np.hypot(V[:, 0], V[:, 1])
th = np.arctan2(V[:, 1], V[:, 0])

nz = int(round((Z1 - Z0) / DZ))
zb = np.clip(((V[:, 2] - Z0) / DZ).astype(int), 0, nz - 1)
# bins centred on j * 360/NTH measured from world +X, so index j in the
# emitted table is exactly the azimuth body-skin.scad places it at.
DTH = 2 * np.pi / NTH
tb = np.round(th / DTH).astype(int) % NTH

G = np.full((nz, NTH), -np.inf)
np.maximum.at(G, (zb, tb), r)
G[~np.isfinite(G)] = np.nan
print("raw grid: %d of %d cells populated" % (np.isfinite(G).sum(), G.size))


def neigh_max(A):
    """max over the 8 neighbours, wrapping in azimuth, clamping in z."""
    out = np.full_like(A, np.nan)
    for dz in (-1, 0, 1):
        for dt in (-1, 0, 1):
            if dz == 0 and dt == 0:
                continue
            B = np.roll(A, dt, axis=1)
            B = np.roll(B, dz, axis=0)
            if dz == 1:
                B[0] = np.nan
            elif dz == -1:
                B[-1] = np.nan
            out = np.fmax(out, B)
    return out


# fill holes
for _ in range(30):
    if np.isfinite(G).all():
        break
    nm = neigh_max(G)
    G = np.where(np.isnan(G) & np.isfinite(nm), nm, G)
if not np.isfinite(G).all():
    G = np.where(np.isnan(G), np.nanmax(G), G)

# pull up dropouts: cells far below the local envelope
for _ in range(4):
    nm = neigh_max(G)
    G = np.where(G < nm - DROP, nm, G)

prefill = G.copy()

# light circular smoothing so the surface is not faceted by mesh noise, then
# clamp back up: the outline may only ever be inflated, never pulled inside a
# cell maximum.
K = np.array([1, 2, 3, 2, 1], float)
K /= K.sum()
G = np.stack([np.convolve(np.r_[row[-2:], row, row[:2]], K, "valid")
              for row in G])
G = np.fmax(G, prefill)

# --- verify against the real mesh -------------------------------------------
zc = Z0 + (np.arange(nz) + 0.5) * DZ
tc = np.arange(NTH) * DTH


def interp(z, t):
    """bilinear sample of G, matching how the polyhedron interpolates."""
    fz = np.clip((z - zc[0]) / DZ, 0, nz - 1)
    i0 = np.floor(fz).astype(int)
    i1 = np.minimum(i0 + 1, nz - 1)
    wz = fz - i0
    ft = t / DTH
    j0 = np.floor(ft).astype(int) % NTH
    j1 = (j0 + 1) % NTH
    wt = ft - np.floor(ft)
    return ((G[i0, j0] * (1 - wt) + G[i0, j1] * wt) * (1 - wz)
            + (G[i1, j0] * (1 - wt) + G[i1, j1] * wt) * wz)


def bracket(z, t):
    fz = np.clip((z - zc[0]) / DZ, 0, nz - 1)
    i0 = np.floor(fz).astype(int)
    ft = t / DTH
    j0 = np.floor(ft).astype(int) % NTH
    return i0, np.minimum(i0 + 1, nz - 1), j0, (j0 + 1) % NTH


# Bilinear interpolation between cell centres dips below the cell maxima, so a
# few vertices still poke through. Raise the four bracketing cells until none do.
for it in range(20):
    over = r - interp(V[:, 2], th)
    bad = over > 0.01
    if not bad.any():
        break
    i0, i1, j0, j1 = bracket(V[bad, 2], th[bad])
    for a, b in ((i0, j0), (i0, j1), (i1, j0), (i1, j1)):
        np.maximum.at(G, (a, b), r[bad])
over = r - interp(V[:, 2], th)
print("outline vs mesh after %d repair passes: worst protrusion %+.3f mm, "
      "%d of %d verts outside" % (it, over.max(), (over > 0.01).sum(), len(V)))
seen = np.isfinite(prefill) & np.isfinite(G)
infl = (G - prefill)[np.isfinite(prefill)]
print("inflation from smoothing: median %+.3f mm, max %+.3f mm"
      % (np.median(infl), infl.max()))
print("radius range: %.2f .. %.2f mm" % (G.min(), G.max()))
# how far the envelope stands off the real surface -- this is what a "tight"
# skin actually achieves on top of its nominal gap.
so = interp(V[:, 2], th) - r
skin = so < 8.0     # ignore points that are interior structure, not outer skin
print("standoff from the outer skin: median %+.2f, p95 %+.2f, max %+.2f mm"
      % (np.median(so[skin]), np.percentile(so[skin], 95), so[skin].max()))

# --- top edge contour -------------------------------------------------------
# The top of the body is a saddle, not a flat cut: high at the front, scooped
# deep at the sides where the head swings, medium at the back. A skin that turns
# with the body can follow it exactly; a static shell cannot, because the
# contour turns too.
TOPC = np.full(NTH, -1e9)
outer = r > 50.0
np.maximum.at(TOPC, tb[outer], V[outer, 2])
K3 = np.array([0.25, 0.5, 0.25])
TOPC = np.convolve(np.r_[TOPC[-1], TOPC, TOPC[0]], K3, "valid")
print("top edge contour: %.2f (az %.0f) .. %.2f (az %.0f)"
      % (TOPC.min(), np.argmin(TOPC) * 360.0 / NTH,
         TOPC.max(), np.argmax(TOPC) * 360.0 / NTH))

# --- emit -------------------------------------------------------------------
scad = os.path.join(ROOT, "body-outline.scad")
with open(scad, "w") as f:
    f.write("// GENERATED by tools/make_body_outline.py -- do not edit.\n"
            "// Outer outline of the Reachy Mini turning assembly, WORLD frame,\n"
            "// millimetres. BODY_R[i][j] is the radius at height BODY_Z[i] and\n"
            "// azimuth j * 360 / %d degrees, measured from world +X (the front).\n"
            % NTH)
    f.write("BODY_NTH = %d;\n" % NTH)
    f.write("BODY_Z = [%s];\n" % ", ".join("%.4g" % z for z in zc))
    f.write("BODY_R = [\n")
    for i in range(nz):
        f.write("  [%s],\n" % ", ".join("%.3f" % v for v in G[i]))
    f.write("];\n")
    f.write("// BODY_TOP_Z[j] is the height of the body's top edge at azimuth\n"
            "// j * 360 / %d degrees. Saddle-shaped: high at the front, scooped\n"
            "// at the sides, medium at the back.\n" % NTH)
    f.write("BODY_TOP_Z = [%s];\n" % ", ".join("%.3f" % v for v in TOPC))
    f.write("BODY_TOP_MIN = %.3f;   // deepest point of the scoops\n" % TOPC.min())
    f.write("BODY_TOP_MAX = %.3f;\n" % TOPC.max())
print("wrote", os.path.relpath(scad, ROOT))

csv = os.path.join(REF, "body_outline.csv")
with open(csv, "w") as f:
    f.write("# z_mm," + ",".join("az%.0f" % np.degrees(t) for t in tc) + "\n")
    for i in range(nz):
        f.write("%.4g," % zc[i] + ",".join("%.3f" % v for v in G[i]) + "\n")
print("wrote", os.path.relpath(csv, ROOT))
