// Plain / WallControl mount for C64 Breadbin side pieces
//
// Fills old mounting holes, cuts new M3 holes + tapered counterbores.
// All-in-one OpenSCAD boolean on original watertight STLs.
//
// Usage:
//   openscad -o breadbin-left-plain.stl  -D 'part="left"'  plain_mount.scad
//   openscad -o breadbin-right-plain.stl -D 'part="right"' plain_mount.scad

part = "left"; // ["left", "right"]

// ── Mounting face geometry ──────────────────────────────────────
y_face    = -5.29;   // outside (mounting) face Y
y_inside  = -0.65;   // inside plate face Y
plate_t   = 4.64;    // plate thickness

// ── Old holes to fill ──────────────────────────────────────────
old_z         = 13.89;
old_cbore_r   = 4.293 + 0.01;  // slightly over counterbore radius
old_left_x    = [12.99, 58.44, 103.89];
old_right_x   = [182.11, 227.56, 273.01];

// ── New M3 holes ───────────────────────────────────────────────
// WallControl: 25.4mm grid. Mount with 15 columns between bolts (381mm).
// Width = 381 + 2 × (35.35 - plain_z) = 404mm for C64 breadbin.
m3_r          = 1.7;
hole_depth    = 8;
plain_z       = 11.5;           // (404mm C64 - 381mm bolt span) / 2 = 11.5mm
plain_spacing = 25.4 * 2;      // 50.8mm = exactly 2 WallControl columns
center_left   = 60.0;
center_right  = 227.56;

new_left_x    = [center_left - plain_spacing, center_left, center_left + plain_spacing];
new_right_x   = [center_right - plain_spacing, center_right, center_right + plain_spacing];

// ── Tapered counterbore on inside face ─────────────────────────
cbore_r       = 4.1;    // 8.2mm dia at surface
cbore_taper   = 3.0;    // taper depth

// ── Modules ────────────────────────────────────────────────────

module fill_old_holes(x_positions) {
    for (x = x_positions) {
        translate([x, y_face - 0.01, old_z])
            rotate([-90, 0, 0])
                cylinder(r = old_cbore_r, h = plate_t, $fn = 32);
    }
}

module cut_m3_holes(x_positions) {
    for (x = x_positions) {
        translate([x, y_face - 1, plain_z])
            rotate([-90, 0, 0])
                cylinder(r = m3_r, h = hole_depth, $fn = 24);
    }
}

module cut_counterbores(x_positions) {
    for (x = x_positions) {
        // Tapered cone: cbore_r at inside surface → m3_r at depth
        translate([x, y_inside + 0.1, plain_z])
            rotate([90, 0, 0])
                cylinder(r1 = cbore_r, r2 = m3_r, h = cbore_taper + 0.1, $fn = 32);
    }
}

module modify_piece(stl_file, old_x, new_x) {
    difference() {
        union() {
            import(stl_file);
            fill_old_holes(old_x);
        }
        cut_m3_holes(new_x);
        cut_counterbores(new_x);
    }
}

// ── Render ─────────────────────────────────────────────────────

if (part == "left") {
    modify_piece("breadbin-left_side.stl", old_left_x, new_left_x);
} else if (part == "right") {
    modify_piece("breadbin-right_side.stl", old_right_x, new_right_x);
}
