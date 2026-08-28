#!/usr/bin/env python3
"""Cross-check every printed part against everything that moves.

Checked here:
  body-shell (B)  vs the whole turning assembly, the head and the helmet, over
                  the head's tilt range. B is a solid of revolution so yaw does
                  not matter.
  body-skin  (A)  vs the static base (A turns, the base does not, so compare
                  radius profiles), and vs the head and the helmet (which turn
                  with A, so a single relative pose).
  helmet          vs both skins -- the helmet rim drops as the head tilts and is
                  the part most likely to reach down into a skin.

    python3 tools/check_clearances.py
"""
import os
import re
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import reachy_frames as rf  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
REF = os.path.join(ROOT, "reference")
TILT = 24.0          # bare head hits body_top at 24 deg, see README


def scad_num(path, name):
    m = re.search(r"^%s\s*=\s*(-?[\d.]+)" % name, open(path).read(), re.M)
    return float(m.group(1))


def verts(path, scale=1.0):
    return np.unique(np.round(rf.load_stl(path).reshape(-1, 3) * scale, 2), axis=0)


# ---------------------------------------------------------------- geometry in
rot_body = verts(os.path.join(REF, "body_rotating.stl"))
static = verts(os.path.join(REF, "body_static.stl"))
head_l = np.vstack([verts(os.path.join(REF, "head_shell.stl")),
                    verts(os.path.join(REF, "head_plate.stl"))])
helmet_l = verts(os.path.join(ROOT, "head-helmet.stl"))

SK = os.path.join(ROOT, "body-skin.scad")
SH = os.path.join(ROOT, "body-shell.scad")
A_GAP, A_WALL = scad_num(SK, "GAP"), scad_num(SK, "WALL")
A_RIM, A_TOP = scad_num(SK, "RIM_Z"), scad_num(SK, "TOP_Z")
A_TRIM = scad_num(SK, "TOP_TRIM")
B_GAP, B_WALL = scad_num(SH, "GAP"), scad_num(SH, "WALL")
B_RIM = scad_num(SH, "RIM")
B_SPLIT = "SPLIT     = true" in open(SH).read()

# body-shell's bore follows a table now, not a constant
etxt = open(os.path.join(ROOT, "body-envelope.scad")).read()


def scad_vec(txt, name):
    m = re.search(r"%s\s*=\s*\[([^\]]*)\]" % name, txt)
    return np.array([float(v) for v in m.group(1).split(",")])


EZ = scad_vec(etxt, "ENV_Z")
ER = scad_vec(etxt, "ENV_R")
BSR = scad_vec(etxt, "BODY_SWEPT_R")
otxt = open(os.path.join(ROOT, "body-outline.scad")).read()
TOPC = scad_vec(otxt, "BODY_TOP_Z")
B_TOP = TOPC.min() - scad_num(SH, "TOP_MARGIN")
B_PROF = (BSR if B_SPLIT else ER) + B_GAP

# variant A outline grid, from the generated include
txt = open(os.path.join(ROOT, "body-outline.scad")).read()
NTH = int(re.search(r"BODY_NTH\s*=\s*(\d+)", txt).group(1))
BZ = np.array([float(v) for v in
               re.search(r"BODY_Z\s*=\s*\[([^\]]*)\]", txt).group(1).split(",")])
BR = np.array([[float(v) for v in row.split(",")]
               for row in re.findall(r"^  \[([-\d.,\s]+)\],", txt, re.M)])
assert BR.shape == (len(BZ), NTH), BR.shape
rowsel = (BZ >= A_RIM) & (BZ <= A_TOP)
AZ, AR = BZ[rowsel], BR[rowsel]


def in_skin_A(P):
    """inside the variant-A wall (its rim/top are the row extremes)."""
    z, th = P[:, 2], np.arctan2(P[:, 1], P[:, 0])
    r = np.hypot(P[:, 0], P[:, 1])
    inside = (z >= AZ[0]) & (z <= AZ[-1])
    if not inside.any():
        return inside
    fz = np.clip((z - AZ[0]) / (AZ[1] - AZ[0]), 0, len(AZ) - 1)
    i0 = np.floor(fz).astype(int); i1 = np.minimum(i0 + 1, len(AZ) - 1)
    wz = fz - i0
    ft = th / (2 * np.pi / NTH) % NTH
    j0 = np.floor(ft).astype(int) % NTH; j1 = (j0 + 1) % NTH
    wt = ft - np.floor(ft)
    base = ((AR[i0, j0] * (1 - wt) + AR[i0, j1] * wt) * (1 - wz)
            + (AR[i1, j0] * (1 - wt) + AR[i1, j1] * wt) * wz)
    # the skin is trimmed to the body's own top edge contour
    ceil_ = (TOPC[j0] * (1 - wt) + TOPC[j1] * wt) - A_TRIM
    return (inside & (z <= ceil_) & (r > base + A_GAP)
            & (r < base + A_GAP + A_WALL))


def bore_B(z):
    return np.interp(z, EZ, B_PROF)


def in_shell_B(P):
    r = np.hypot(P[:, 0], P[:, 1])
    b = bore_B(P[:, 2])
    return ((P[:, 2] >= 0) & (P[:, 2] <= B_TOP) & (r > b)
            & (r < b + B_WALL + B_RIM))


def rot(ax, deg):
    t = np.radians(deg); c, s = np.cos(t), np.sin(t)
    return ({"x": np.array([[1, 0, 0], [0, c, -s], [0, s, c]]),
             "y": np.array([[c, 0, s], [0, 1, 0], [-s, 0, c]])}[ax])


ctr = rf.T_HEAD_IN_WORLD[:3, 3]


def head_poses(P_head_local):
    """the part, in WORLD, over the head's tilt range"""
    P0 = rf.apply(rf.T_HEAD_IN_WORLD, P_head_local)
    yield "home", P0
    for ax in ("x", "y"):
        for d in np.arange(-TILT, TILT + 0.1, 4.0):
            if abs(d) < 0.1:
                continue
            yield "%s%+.0f" % (ax, d), (P0 - ctr) @ rot(ax, d).T + ctr


print("variant A  body-skin   rim %.2f, top edge follows the body: %.1f .. %.1f"
      % (AZ[0], TOPC.min() - A_TRIM, TOPC.max() - A_TRIM))
print("variant B  body-shell  bore %.2f..%.2f, top %.2f, split %s"
      % (B_PROF[EZ <= B_TOP].min(), B_PROF[EZ <= B_TOP].max(), B_TOP, B_SPLIT))

fails = 0

# --- B vs everything that turns --------------------------------------------
n = in_shell_B(rot_body).sum()
m = rot_body[:, 2] <= B_TOP
marg = (bore_B(rot_body[m, 2]) - np.hypot(rot_body[m, 0], rot_body[m, 1])).min()
print("\nB vs turning assembly : %d verts inside the wall; tightest bore margin "
      "%+.2f mm" % (n, marg))
fails += n

worst = ("", 1e9)
for parts in (("head", head_l), ("helmet", helmet_l)):
    lab, local = parts
    bad = 0
    for pose, P in head_poses(local):
        k = in_shell_B(P).sum()
        bad += k
        m = P[:, 2] <= B_TOP
        if m.any():
            gap = (bore_B(P[m, 2]) - np.hypot(P[m, 0], P[m, 1])).min()
            if gap < worst[1]:
                worst = (lab + " @ " + pose, gap)
    print("B vs %-7s over +-%.0f deg tilt : %d verts inside the wall"
          % (lab, TILT, bad))
    fails += bad
if worst[1] > 1e8:
    print("   the head and helmet never reach below the shell's top (z %.0f)" % B_TOP)
else:
    print("   tightest approach to the bore: %s, %+.2f mm" % worst)

# --- A vs the static base (A turns past it) ---------------------------------
sr = np.hypot(static[:, 0], static[:, 1])
worst_a = 1e9
for i, z in enumerate(AZ):
    m = np.abs(static[:, 2] - z) < 2.5
    if m.any():
        worst_a = min(worst_a, (AR[i].min() + A_GAP) - sr[m].max())
print("\nA vs static base      : min radial clearance %+.2f mm over the overlap"
      % worst_a)
if worst_a < 0:
    fails += 1

for lab, local in (("head", head_l), ("helmet", helmet_l)):
    bad = 0
    for pose, P in head_poses(local):
        bad += in_skin_A(P).sum()
    print("A vs %-7s over +-%.0f deg tilt : %d verts inside the wall"
          % (lab, TILT, bad))
    fails += bad

# --- helmet vs the skins' top rims, worst case ------------------------------
for lab, local in (("head", head_l), ("helmet", helmet_l)):
    lo = min(P[:, 2].min() for _, P in head_poses(local))
    print("lowest point of %-6s over +-%.0f deg tilt : z = %.1f  "
          "(A top %.1f, B top %.1f)" % (lab, TILT, lo, AZ[-1], B_TOP))

print("\n%s" % ("ALL CLEAR" if fails == 0 else "%d COLLISIONS" % fails))
sys.exit(1 if fails else 0)
