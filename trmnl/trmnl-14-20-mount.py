#!/usr/bin/env freecadcmd
# TRMNL 1/4-20 camera-mount adapter.
#
# A small puck that threads onto a standard 1/4"-20 camera/tripod stud and
# carries the exact TRMNL triangular retention hook on the opposite face, so a
# TRMNL device can hang on it from any 1/4-20 mount.
#
# The hook is NOT re-modelled: it is cut verbatim out of the original
# trmnl-mount.step so the fit against the device is identical. The 1/4-20 UNC
# internal thread is generated as a ruled loft of the axial thread profile
# stepped along its helix.
#
# Build:  freecadcmd trmnl-14-20-mount.py
# Outputs (next to this script): trmnl-14-20-mount.step, trmnl-14-20-mount.stl
import os, math
import Part, MeshPart
from FreeCAD import Vector

HERE = os.path.dirname(os.path.abspath(__file__)) if "__file__" in globals() else "."
SRC  = os.path.join(HERE, "trmnl-mount.step")

# ---------------- parameters ----------------
PUCK_D        = 20.0    # base diameter
PUCK_H        = 9.0     # base thickness (holds the thread + a solid ceiling)
TOP_CHAMFER   = 0.8     # rounding on the top rim
THREAD_LEN    = 7.0     # 1/4-20 engagement depth from the bottom face
COUNTERBORE_D = 7.0     # lead-in mouth diameter at the bottom
COUNTERBORE_H = 1.0

# 1/4"-20 UNC
PITCH = 25.4 / 20.0     # 1.27 mm
DMAJ  = 6.35            # 1/4"
CLR   = 0.20            # radial clearance so a steel screw runs freely
R_MAJ = DMAJ / 2.0 + CLR
DEPTH = 0.62 * PITCH    # thread depth (~60 deg profile)
R_MIN = R_MAJ - DEPTH

# ---------------- exact hook from the STEP ----------------
src = Part.Shape(); src.read(SRC)
# The hook is the protrusion above the mount's plate (plate top = z 2.3),
# in the central region. Grab it, drop its base to z0 and centre it in XY.
hook = src.common(Part.makeBox(16, 18, 6.0, Vector(-8, -4, 2.3)))
hb = hook.BoundBox
hook.translate(Vector(0, -(hb.YMin + hb.YMax) / 2.0, -2.3))
hook.translate(Vector(0, 0, PUCK_H))            # sit on top of the puck

# ---------------- base puck ----------------
puck = Part.makeCylinder(PUCK_D / 2.0, PUCK_H)
top_edges = [e for e in puck.Edges
             if abs(e.BoundBox.ZMax - PUCK_H) < 1e-6 and abs(e.BoundBox.ZMin - PUCK_H) < 1e-6]
puck = puck.makeFillet(TOP_CHAMFER, top_edges)

body = puck.fuse(hook)

# ---------------- 1/4-20 internal thread cutter ----------------
prof = [(R_MIN, -PITCH / 2), (R_MAJ, -PITCH / 8),
        (R_MAJ,  PITCH / 8), (R_MIN,  PITCH / 2)]
N = 40                                           # sections per turn
turns = (THREAD_LEN + 2 * PITCH) / PITCH
sections = []
for k in range(int(turns * N) + 1):
    a = 2 * math.pi * k / N
    h = PITCH * k / N - PITCH
    ca, sa = math.cos(a), math.sin(a)
    pts = [Vector(r * ca, r * sa, z + h) for (r, z) in prof]
    pts.append(pts[0])
    sections.append(Part.Wire(Part.makePolygon(pts)))
thread = Part.makeLoft(sections, True, True)     # solid, ruled
cutter = thread.fuse(Part.makeCylinder(R_MIN + 0.01, THREAD_LEN + 6 * PITCH,
                                       Vector(0, 0, -3 * PITCH)))
cutter = cutter.common(Part.makeCylinder(R_MAJ + 1, THREAD_LEN))
cutter = cutter.fuse(Part.makeCone(COUNTERBORE_D / 2.0, R_MIN, COUNTERBORE_H))  # lead-in

part = body.cut(cutter)

# ---------------- export ----------------
part.exportStep(os.path.join(HERE, "trmnl-14-20-mount.step"))
mesh = MeshPart.meshFromShape(Shape=part, LinearDeflection=0.03, AngularDeflection=0.1)
mesh.write(os.path.join(HERE, "trmnl-14-20-mount.stl"))
print("done: valid=%s  tris=%d  bbox=%s" % (part.isValid(), mesh.CountFacets, part.BoundBox))
