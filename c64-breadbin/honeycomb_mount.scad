// Honeycomb Storage Wall Mount for C64 Breadbin Side Pieces
//
// Pieces mount VERTICALLY on the hex wall:
//   Piece X → wall vertical, piece Z → wall horizontal
//   3 holes per piece in the same hex column, spaced by row_spacing vertically
//
// Hex wall has flat top/bottom, pointy left/right:
//    __
//   /  \
//   \__/
//
// On the piece (30° hex offset): flat edges ‖ X (vertical), tips ‖ Z (horizontal)
//
// STL generation uses FreeCAD (STEP → fill old holes → cut new features → STL).
// This file documents the parameters. If OpenSCAD boolean works with your meshes,
// it can also be used directly with the -clean.stl files.

part = "left"; // ["left", "right", "insert"]

// ── Honeycomb Wall Parameters ───────────────────────────────────────
hex_hole_width     = 20;
hex_wall_thickness = 1.8;
wall_depth         = 8;

hex_h = hex_hole_width + 2 * hex_wall_thickness;  // 23.6mm
hex_s = hex_h / sqrt(3);                           // 13.624mm
col_spacing = 3/2 * hex_s;                         // 20.436mm (horizontal)
row_spacing = hex_h;                                // 23.6mm (vertical)

// ── M3 Hardware ─────────────────────────────────────────────────────
m3_clearance_dia = 3.4;
m3_nut_af        = 5.7;
m3_nut_depth     = 2.5;

// ── Insert Dimensions ───────────────────────────────────────────────
insert_body_af    = 19.5;
insert_body_depth = wall_depth;
insert_lip_af     = 22.5;
insert_lip_height = 3;

// ── Hex Indent (anti-rotation recess on mounting face) ──────────────
indent_af    = insert_lip_af + 0.3;  // 22.8mm
indent_depth = 1.5;

// ── Mounting Face ───────────────────────────────────────────────────
y_face = -5.29;

// ── Hole Positions (vertical mount, hex grid aligned) ───────────────
// 3 holes in same column, spaced by row_spacing in X (= vertical on wall).
// All at same Z (= one horizontal column on wall).
new_z = 14.0;  // horizontal on wall, within flat plate area

// Left piece: centered at X=60
new_left_x  = [60 - row_spacing, 60, 60 + row_spacing];
              // [36.4, 60.0, 83.6]

// Right piece: centered at X=227.56
new_right_x = [227.56 - row_spacing, 227.56, 227.56 + row_spacing];
              // [203.96, 227.56, 251.16]

// ── Modules ─────────────────────────────────────────────────────────

// Hex prism with 30° rotation (flat top/bottom on wall)
module hex_prism(across_flats, h) {
    rotate([0, 0, 30])
        cylinder(d = across_flats / cos(30), h = h, $fn = 6);
}

module drill_new_holes(x_positions) {
    for (x = x_positions) {
        translate([x, y_face - 1, new_z])
            rotate([-90, 0, 0])
                cylinder(d = m3_clearance_dia, h = 15, $fn = 24);
    }
}

module cut_hex_indents(x_positions) {
    for (x = x_positions) {
        translate([x, y_face + indent_depth, new_z])
            rotate([90, 0, 0])
                hex_prism(indent_af, indent_depth + 0.1);
    }
}

module modify_piece(stl_file, new_x) {
    difference() {
        import(stl_file);
        drill_new_holes(new_x);
        cut_hex_indents(new_x);
    }
}

module hex_insert() {
    difference() {
        union() {
            hex_prism(insert_body_af, insert_body_depth);
            translate([0, 0, insert_body_depth])
                hex_prism(insert_lip_af, insert_lip_height);
        }
        translate([0, 0, -0.1])
            cylinder(d = m3_clearance_dia,
                     h = insert_body_depth + insert_lip_height + 0.2,
                     $fn = 24);
        translate([0, 0, insert_body_depth + insert_lip_height - m3_nut_depth])
            hex_prism(m3_nut_af, m3_nut_depth + 0.1);
    }
}

// ── Render ──────────────────────────────────────────────────────────

if (part == "left") {
    modify_piece("breadbin-left-clean.stl", new_left_x);
} else if (part == "right") {
    modify_piece("breadbin-right-clean.stl", new_right_x);
} else if (part == "insert") {
    hex_insert();
}
