// Bud Industries NBF-32422 -- internal mounting panel, SPLIT for Bambu X1C
//
// Drops into the enclosure and screws onto the moulded bosses in the floor.
// The middle is a tie grid -- 8 mm holes on a ~15.5 mm pitch, so a tie can be
// dropped over any rib, anywhere, in either direction.
//
// Box data taken from Bud's own drawing hb32022 (.dxf, covers NBF-32022 /
// -32122 / -32222 / -32322 / -32422).  Origin = centre of the box floor:
//
//   interior                325.60 x 225.60 x 108.40  (min, walls are drafted)
//   corner panel bosses     (+-144.395, +-94.395)  = 288.79 x 188.79, O14
//   long-wall bosses        y = +-99.0,  x = +-12.5 +-37.5 +-62.5 +-87.5 +-112.5
//   short-wall bosses       x = +-149.0, y = +-12.5 +-37.5 +-62.5
//   wall-bracket holes      (+-155, +-105) = 310 x 210  -- kept clear, see below
//
// All 36 bosses carry a O4.0 hole and are coplanar (Bud's own flat steel panel
// NBX-32924, 324 x 223 x 1.5, lies across the lot).  The -32422 is the PBT/PC
// version, so those holes hold M5 THREADED INSERTS -- use M5 machine screws,
// 8-10 mm long.  (The self-tapping-screw note on the drawing is ABS-only.)
// The panel has a hole over every one of the 36; fit as many as you care to.
// They are O6.2, not O5.5: the box is moulded to +-1 mm and the print shrinks,
// so use washers and let the slack do its job.
//
// The four plate corners are cut away so the wall-mounting bracket screws at
// 310 x 210 stay accessible with the panel fitted.
//
// Too wide for the bed, so it splits on the vertical centreline.  Once it is
// in the box each half is screwed down on all four sides, so the seam is a
// plain butt joint -- the halves are two loose parts, nothing joins them.
//
// The pattern is symmetric about the box centre, so both halves are the SAME
// part: print nbf-32422-panel-half.stl twice and turn one of them 180 degrees.
//
// Printing: flat, either face up, no supports.
//   openscad -D 'part="half"' -o nbf-32422-panel-half.stl nbf-32422-panel.scad
//
// All dimensions in millimetres.

$fn = 128;

/* ---------- What to render ---------- */
part = "both";          // "both" (preview) | "half" | "right" | "whole"

/* ---------- Plate ---------- */
plate_l    = 320;       // along the box length (325.6 interior -> 2.8 mm/side)
plate_w    = 220;       // along the box width  (225.6 interior -> 2.8 mm/side)
th         = 4;         // plate thickness
corner_cut = 16;        // quarter-round bitten out of each plate corner

/* ---------- Screw holes (M5 into the box's threaded inserts) ---------- */
screw_d = 6.2;          // M5 + slack for moulding tolerance and print shrink

screws = concat(
    // corner panel bosses
    [ for (sx = [-1, 1], sy = [-1, 1]) [sx * 144.395, sy * 94.395] ],
    // long-wall rows
    [ for (x = [12.5, 37.5, 62.5, 87.5, 112.5], sx = [-1, 1], sy = [-1, 1])
        [sx * x, sy * 99.0] ],
    // short-wall columns
    [ for (y = [12.5, 37.5, 62.5], sx = [-1, 1], sy = [-1, 1])
        [sx * 149.0, sy * y] ]
);

/* ---------- Tie grid ---------- */
// The grid stops short of the screws, so the whole perimeter stays a solid
// frame; ties loop over any rib between two holes, either direction.
field_x   = 140;        // grid reaches this far out in x
field_y   = 88;         //              ... and in y
seam_band = 6;          // solid strip either side of the seam
hole      = 8;          // square hole, side
rib       = 7;          // minimum material between holes

n_cols  = floor((field_x - seam_band + rib) / (hole + rib));
n_rows  = floor((2 * field_y + rib) / (hole + rib));
pitch_x = (field_x - seam_band - hole) / (n_cols - 1);   // spread to fill
pitch_y = (2 * field_y - hole) / (n_rows - 1);
grid_xs = [ for (k = [0 : n_cols - 1], s = [-1, 1])
              s * (seam_band + hole / 2 + k * pitch_x) ];
grid_ys = [ for (k = [0 : n_rows - 1]) -field_y + hole / 2 + k * pitch_y ];

/* ================= geometry ================= */

module rsq(w, h, r) {
    hull() for (dx = [-1, 1], dy = [-1, 1])
        translate([dx * (w / 2 - r), dy * (h / 2 - r)]) circle(r = r, $fn = 24);
}

module outline_2d() {
    difference() {
        square([plate_l, plate_w], center = true);
        for (cx = [-1, 1], cy = [-1, 1])
            translate([cx * plate_l / 2, cy * plate_w / 2]) circle(r = corner_cut);
    }
}

module holes_2d() {
    for (x = grid_xs, y = grid_ys)
        translate([x, y]) rsq(hole, hole, 1.5);
    for (s = screws) translate(s) circle(d = screw_d);
}

module half_2d(side) {   // side = -1 | +1 -- same part, turned 180 degrees
    difference() {
        intersection() {
            outline_2d();
            translate([side * plate_l / 2, 0])
                square([plate_l, plate_w * 2], center = true);
        }
        holes_2d();
    }
}

module plate(side) { linear_extrude(height = th) half_2d(side); }

module whole() {
    linear_extrude(height = th) difference() { outline_2d(); holes_2d(); }
}

if (part == "half")       plate(-1);
else if (part == "right") plate(1);
else if (part == "whole") whole();
else {
    plate(-1);
    translate([30, 0, 0]) plate(1);
}
