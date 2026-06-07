# 3d

Models for 3D printing. Sources are OpenSCAD (`.scad`); STLs are checked-in build artifacts.

## OpenSCAD

- Generate STL: `openscad -o path/to/foo.stl path/to/foo.scad`
- Always save the `.scad` source next to the `.stl` (same basename, same directory). The `.scad` is the editable source — never leave it in `/tmp`.
- Use `$fn = 128` (or higher) for round parts so circles render smooth.
