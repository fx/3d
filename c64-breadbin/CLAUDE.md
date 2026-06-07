# C64 Breadbin Wall Mount

Wall-mount cradle for a Commodore 64 "breadbin" case, split into left and right side pieces.

## Source Files

- `breadbin-left_side.step` / `breadbin-right_side.step` — original STEP models
- `breadbin-left_side.stl` / `breadbin-right_side.stl` — original STL exports
- `generate_mounts.py` — FreeCAD script that produces all STL variants
- `honeycomb_mount.scad` — OpenSCAD reference (documentation only; FreeCAD is used for actual generation because OpenSCAD can't boolean the FreeCAD-exported meshes)

## Generated STLs

Run `freecadcmd generate_mounts.py` from this directory to regenerate all outputs:

| File | Description |
|------|-------------|
| `breadbin-{left,right}-honeycomb.stl` | Hex wall mount: M3 holes + hex indent (outside) + M3 nut pocket (inside) |
| `breadbin-{left,right}-plain.stl` | Generic mount: M3 holes + tapered counterbore (inside) |
| `breadbin-{left,right}-clean.stl` | Intermediate: old holes filled, no new features (produced by earlier scripts, not by generate_mounts.py) |
| `hex-insert-m3.stl` | Honeycomb wall insert: hex plug with M3 through-hole and nut pocket |

## Piece Geometry

Coordinate system (both pieces share the same global coords):

- **X**: along the length of the piece (~153mm per side)
- **Y**: depth from mounting face to cradle interior (~78mm)
- **Z**: height of the piece (0–35.35mm)

Key surfaces:

| Surface | Y position | Description |
|---------|-----------|-------------|
| Mounting face (outside) | -5.289 | Flat face that goes against the wall |
| Inside plate face | -0.648 | Interior surface of bottom plate |
| Plate thickness | 4.64mm | Between the two faces above |

Flat plate zone: Z = 3–25mm (below Z=3 is thick cradle material, above Z=25 is open).

### Original Mounting Holes (filled by the script)

3 holes per side, all at Z = 13.89:

| | Left X | Right X |
|--|--------|---------|
| Hole 1 | 12.99 | 182.11 |
| Hole 2 | 58.44 | 227.56 |
| Hole 3 | 103.89 | 273.01 |

Each hole: 4.242mm through-hole + 8.586mm counterbore, axis along Y.
Filled with cylinders at r = 4.303mm (counterbore + 0.01mm), depth = plate thickness.

## Mount Versions

### Honeycomb (vertical wall mount)

Pieces mount **vertically** on the hex storage wall: piece X = wall vertical, piece Z = wall horizontal. The C64 slides into the cradle from above.

Hex wall parameters: 20mm hex holes, 1.8mm walls → 23.6mm cell pitch.

3 holes per side in the **same hex column**, spaced by `row_spacing` (23.6mm) in X, all at Z = 14.0:

| | Left X | Right X |
|--|--------|---------|
| Hole 1 | 36.4 | 203.96 |
| Hole 2 | 60.0 | 227.56 |
| Hole 3 | 83.6 | 251.16 |

Features per hole:
- **Outside face**: M3 clearance hole (3.4mm) + hex anti-rotation indent (22.8mm AF, 1.5mm deep)
- **Inside face**: M3 hex nut pocket (5.7mm AF, 2.5mm deep)

Hex orientation: 30° vertex offset → flat edges along X (vertical on wall), tips along Z (horizontal), matching wall cells:
```
 __
/  \
\__/
```

The hex indent (26.3mm point-to-point) is slightly wider than the flat plate zone (22mm in Z). The bottom tip extends into thick cradle material (fine structurally); the top tip extends ~2mm past the plate edge into open air (just doesn't cut anything, flat edges still fully engage).

### Plain (generic mount)

3 M3 holes at 50mm spacing, centered on each piece, all at Z = 14.0:

| | Left X | Right X |
|--|--------|---------|
| Hole 1 | 10.0 | 177.56 |
| Hole 2 | 60.0 | 227.56 |
| Hole 3 | 110.0 | 277.56 |

Features per hole:
- **Outside face**: M3 clearance hole (3.4mm)
- **Inside face**: tapered counterbore, 8.2mm dia at surface → 3.4mm at 3mm depth

### Hex Insert

Plugs into a honeycomb wall cell, provides an M3 attachment point.

- Body: 19.5mm AF hex, 8mm deep (fits 20mm hex cell)
- Lip: 22.5mm AF hex, 3mm tall (rests on cell rim, mates with the 22.8mm indent on the breadbin)
- M3 through-hole + hex nut pocket (5.7mm AF, 2.5mm deep) in the lip face
- Same 30° hex orientation as the indent

### Plain (WallControl mount)

WallControl grid: 25.4mm (1 inch) center-to-center, 6.35mm round holes, slots at 50.8mm vertical pitch.

**Mounting formula** (pieces mounted vertically, 15 WallControl columns between bolts = 381mm):
```
Width = 15 × 25.4 + 2 × (35.35 - Z_hole) = 451.7 - 2 × Z_hole
```
For C64 breadbin width (~404mm): Z_hole = 24.0mm → width = 403.7mm.

Both pieces use the **same** Z value (24.0mm). Adjust `plain_z` in the script ±1mm for fit.
Do NOT use opposite offsets (e.g., left +8, right -8) — that shifts both pieces sideways without changing the gap.

## Technical Notes

- **Pipeline**: FreeCAD (BREP booleans) → STEP export → **gmsh** (surface mesh) → STL. FreeCAD's built-in `MeshPart.meshFromShape` produces non-manifold meshes that crash slicers (BambuStudio). gmsh produces clean, watertight STLs.
- **Dependencies**: `freecadcmd` for BREP operations, `gmsh` Python package for meshing (`pip install gmsh`), `trimesh` for verification.
- Old holes are filled by fusing cylinders matching the counterbore diameter. The fill starts 0.01mm below the outside face to avoid tangent-only boolean contact (which can fail to merge). This gives a 5–10 micron protrusion, invisible in practice.
- Fill depth is exactly the plate thickness (4.66mm) to avoid protruding on the inside face.
- gmsh mesh parameters: `MeshSizeMax=1.0, MeshSizeMin=0.2` for pieces, `0.5/0.1` for the insert.
