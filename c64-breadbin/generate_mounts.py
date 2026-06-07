#!/usr/bin/env python3
"""
Generate C64 breadbin side piece mounting variants.

Reads the original STEP files, fills the 3 old mounting holes, then
produces two STL variants per side:

  -honeycomb : hex-wall mount (M3 + hex indent + nut pocket, 23.6mm spacing)
  -plain     : WallControl mount (M3 + tapered counterbore, 50mm spacing, Z offset)

Also generates the hex-insert-m3.stl (honeycomb wall insert with M3 nut pocket).

Pipeline: FreeCAD (BREP booleans) → STEP export → gmsh (watertight STL meshing).
FreeCAD's built-in mesher produces non-manifold meshes; gmsh does not.

Usage:
    freecadcmd generate_mounts.py

Requires: FreeCAD (freecadcmd), gmsh (pip install gmsh), trimesh (pip install trimesh)
"""

import sys, math, os, tempfile

sys.path.insert(0, '/usr/lib/freecad/lib')
import FreeCAD
import Part

HERE = os.path.dirname(os.path.abspath(__file__))

# ── Shared ───────────────────────────────────────────────────────
m3_r = 1.7           # M3 clearance hole radius (3.4mm dia)
hole_depth = 8.0     # M3 hole depth (through 4.64mm plate + margin)
plate_thickness = 4.66
old_z = 13.89        # Z position of original 3 holes
fill_r = 4.293 + 0.01  # slightly over counterbore radius for clean fill

# ── Hex wall version params ──────────────────────────────────────
# Honeycomb wall: 20mm hex holes, 1.8mm walls, 8mm deep
hex_h = 20 + 2 * 1.8       # 23.6mm cell pitch (flat-to-flat + walls)
row_spacing = hex_h         # vertical spacing between rows
indent_af = 22.8            # hex indent across-flats (insert lip + 0.3mm clearance)
indent_depth = 1.5          # hex indent depth into mounting face
m3_nut_af = 5.7             # M3 nut across-flats
m3_nut_depth = 2.5          # M3 nut height

# Piece mounts VERTICALLY on wall: X→vertical, Z→horizontal
# 3 holes in same hex column, spaced by row_spacing in X
# Hex orientation: 30° offset → flat edges ‖ X (vertical on wall),
# tips ‖ Z (horizontal) matching wall cells:  __
#                                             /  \
#                                             \__/

# ── Plain / WallControl version params ───────────────────────────
# WallControl grid: 25.4mm (1") center-to-center, 6.35mm round holes
wc_grid = 25.4
plain_spacing = 25.4 * 2    # 50.8mm = exactly 2 WallControl columns
cbore_r = 8.2 / 2           # tapered counterbore outer radius
cbore_taper_depth = 3.0     # countersink taper depth

# Hole Z position for plain/WallControl mount.
# Must keep counterbore (r=4.1mm) within the plate (Z=3 to Z=25):
#   Z + 4.1 < 25  →  Z ≤ 20.9
# Adjust to tune C64 fit on the wall.
plain_z = 20.0

# ── Piece definitions ───────────────────────────────────────────
pieces = {
    'left': {
        'step': os.path.join(HERE, 'breadbin-left_side.step'),
        'old_x': [12.99, 58.44, 103.89],
        'center_x': 60.0,
    },
    'right': {
        'step': os.path.join(HERE, 'breadbin-right_side.step'),
        'old_x': [182.11, 227.56, 273.01],
        'center_x': 227.56,
    },
}

# ── Geometry helpers ─────────────────────────────────────────────

def find_faces(shape):
    """Find outside (mounting) and inside plate face Y positions."""
    face_y = inside_y = None
    best_out = best_in = 0
    for face in shape.Faces:
        s = face.Surface
        if s.TypeId == 'Part::GeomPlane':
            if s.Axis.y < -0.9 and face.Area > best_out:
                best_out = face.Area
                face_y = s.Position.y
            elif s.Axis.y > 0.9 and s.Position.y < (face_y or 0) + 10 and face.Area > best_in:
                best_in = face.Area
                inside_y = s.Position.y
    return face_y, inside_y


def fill_old_holes(shape, old_x, face_y):
    """Fill original 3 mounting holes with cylinders matching the counterbore diameter."""
    plugs = []
    for x in old_x:
        plug = Part.makeCylinder(fill_r, plate_thickness,
            FreeCAD.Vector(x, face_y - 0.01, old_z),
            FreeCAD.Vector(0, 1, 0))
        plugs.append(plug)
    compound = plugs[0]
    for p in plugs[1:]:
        compound = compound.fuse(p)
    return shape.fuse(compound)


def make_hex_polygon(x, z, y, r, angle_offset=30):
    """Create a hex polygon in the XZ plane at given Y."""
    pts = []
    for i in range(6):
        a = math.radians(60 * i + angle_offset)
        pts.append(FreeCAD.Vector(x + r * math.cos(a), y, z + r * math.sin(a)))
    pts.append(pts[0])
    return Part.makePolygon(pts)


def hex_indent_cut(x, z, face_y):
    """Hex anti-rotation indent on the outside (mounting) face."""
    r = indent_af / (2 * math.cos(math.radians(30)))
    wire = make_hex_polygon(x, z, face_y - 0.1, r)
    face_obj = Part.Face(wire)
    return face_obj.extrude(FreeCAD.Vector(0, indent_depth + 0.2, 0))


def hex_nut_pocket_cut(x, z, inside_y):
    """M3 hex nut pocket on the inside face."""
    r = m3_nut_af / (2 * math.cos(math.radians(30)))
    wire = make_hex_polygon(x, z, inside_y + 0.1, r)
    face_obj = Part.Face(wire)
    return face_obj.extrude(FreeCAD.Vector(0, -(m3_nut_depth + 0.1), 0))


def hex_prism_r30(af, h):
    """Hex prism in XY plane with 30° rotation, extruded along Z."""
    r = af / (2 * math.cos(math.radians(30)))
    pts = []
    for i in range(6):
        a = math.radians(60 * i + 30)
        pts.append(FreeCAD.Vector(r * math.cos(a), r * math.sin(a), 0))
    pts.append(pts[0])
    wire = Part.makePolygon(pts)
    face = Part.Face(wire)
    return face.extrude(FreeCAD.Vector(0, 0, h))


def fuse_all(shapes):
    """Boolean-fuse a list of shapes into one."""
    result = shapes[0]
    for s in shapes[1:]:
        result = result.fuse(s)
    return result


def export_stl(shape, path, mesh_size_max=1.0, mesh_size_min=0.2):
    """Export a BREP shape to watertight STL via STEP → gmsh pipeline.

    FreeCAD's mesher produces non-manifold meshes; gmsh does not.
    Exports STEP to a temp file, then calls gmsh in a subprocess.
    """
    import subprocess
    with tempfile.NamedTemporaryFile(suffix='.step', delete=False) as f:
        tmp_step = f.name
    try:
        shape.exportStep(tmp_step)
        # Find a python with gmsh installed
        # Find a python with gmsh: check venv, system, freecad's own
        candidates = [
            os.path.join(os.path.dirname(os.path.dirname(sys.executable)), 'bin', 'python3'),
            '/tmp/cad_env/bin/python3',
            sys.executable,
            'python3',
        ]
        python = None
        for p in candidates:
            try:
                subprocess.run([p, '-c', 'import gmsh'], capture_output=True, check=True)
                python = p
                break
            except (subprocess.CalledProcessError, FileNotFoundError):
                continue
        if python is None:
            raise RuntimeError("gmsh not found. Install with: pip install gmsh")

        result = subprocess.run([python, '-c', f'''
import gmsh, trimesh
gmsh.initialize()
gmsh.option.setNumber("General.Verbosity", 0)
gmsh.model.occ.importShapes("{tmp_step}")
gmsh.model.occ.synchronize()
gmsh.option.setNumber("Mesh.MeshSizeMax", {mesh_size_max})
gmsh.option.setNumber("Mesh.MeshSizeMin", {mesh_size_min})
gmsh.model.mesh.generate(2)
gmsh.option.setNumber("Mesh.Binary", 1)
gmsh.write("{path}")
_, _, nt = gmsh.model.mesh.getElements(2)
n = sum(len(t)//3 for t in nt)
gmsh.finalize()
# Re-export through trimesh for maximum slicer compatibility
m = trimesh.load("{path}")
m.export("{path}", file_type="stl")
print(n)
'''], capture_output=True, text=True, check=True)
        return int(result.stdout.strip())
    finally:
        os.unlink(tmp_step)


# ═══════════════════════════════════════════════════════════════════

for side, cfg in pieces.items():
    shape = Part.read(cfg['step'])
    face_y, inside_y = find_faces(shape)
    print(f"\n{'='*60}")
    print(f"{side}: face_y={face_y:.4f}, inside_y={inside_y:.4f}")

    filled = fill_old_holes(shape, cfg['old_x'], face_y)

    # ── Honeycomb version ────────────────────────────────────────
    new_z = 14.0
    hex_xs = [cfg['center_x'] + d * row_spacing for d in (-1, 0, 1)]

    cuts = []
    for x in hex_xs:
        cuts.append(Part.makeCylinder(m3_r, hole_depth,
            FreeCAD.Vector(x, face_y - 1, new_z), FreeCAD.Vector(0, 1, 0)))
        cuts.append(hex_indent_cut(x, new_z, face_y))
        cuts.append(hex_nut_pocket_cut(x, new_z, inside_y))

    hex_result = filled.cut(fuse_all(cuts))
    stl = os.path.join(HERE, f'breadbin-{side}-honeycomb.stl')
    n = export_stl(hex_result, stl)
    print(f"  HONEYCOMB: X={[f'{x:.1f}' for x in hex_xs]}, Z={new_z}")
    print(f"    {len(hex_result.Solids)} solid, vol={hex_result.Volume:.1f}, {n} tri → {stl}")

    # ── Plain / WallControl version ─────────────────────────────
    plain_xs = [cfg['center_x'] + d * plain_spacing for d in (-1, 0, 1)]

    cuts = []
    for x in plain_xs:
        cuts.append(Part.makeCylinder(m3_r, hole_depth,
            FreeCAD.Vector(x, face_y - 1, plain_z), FreeCAD.Vector(0, 1, 0)))
        cuts.append(Part.makeCone(cbore_r, m3_r, cbore_taper_depth + 0.1,
            FreeCAD.Vector(x, inside_y + 0.1, plain_z), FreeCAD.Vector(0, -1, 0)))

    plain_result = filled.cut(fuse_all(cuts))
    stl = os.path.join(HERE, f'breadbin-{side}-plain.stl')
    n = export_stl(plain_result, stl)
    print(f"  PLAIN:     X={[f'{x:.1f}' for x in plain_xs]}, Z={plain_z}")
    print(f"    {len(plain_result.Solids)} solid, vol={plain_result.Volume:.1f}, {n} tri → {stl}")

# ── Hex insert ───────────────────────────────────────────────────
print(f"\n{'='*60}")
print("INSERT:")
body = hex_prism_r30(19.5, 8)
lip = hex_prism_r30(22.5, 3)
lip.translate(FreeCAD.Vector(0, 0, 8))
insert = body.fuse(lip)
m3_hole = Part.makeCylinder(m3_r, 11.2, FreeCAD.Vector(0, 0, -0.1), FreeCAD.Vector(0, 0, 1))
nut = hex_prism_r30(5.7, 2.6)
nut.translate(FreeCAD.Vector(0, 0, 8 + 3 - 2.5))
insert = insert.cut(m3_hole.fuse(nut))
stl = os.path.join(HERE, 'hex-insert-m3.stl')
n = export_stl(insert, stl, mesh_size_max=0.5, mesh_size_min=0.1)
print(f"  {n} tri → {stl}")

print("\nDone!")
