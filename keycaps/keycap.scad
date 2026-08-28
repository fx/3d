// Cherry MX / Kailh BOX compatible keycap  --  FLAT slab profile, parametric
//
// This is the reference cap. Everything else in keycaps/ should `use <keycap.scad>`
// and call keycap_body() / keycap_legend(), or copy the parameter block.
//
// Goal: maximum flat top area, minimum height. The cap is a hollow slab with
// vertical walls, a flat top and one cross socket hanging from the roof.
//
// ---------------------------------------------------------------- geometry --
//
//   side view, cap seated on a switch (mm, not to scale)
//
//        <------------- cap_w = 19.05*u - cap_gap ------------->
//        +======================================================+  <- top face
//        |                     roof = 1.5                       |     (flat)
//        +-----------+--------------------------+---------------+
//        |           |      +----------+        |               |  ^
//        |  cavity   |      | cross    |        |               |  | stem_throw
//        |           |      | socket   |        |               |  v = 4.0
//   wall |           +------+ 4.0 deep +--------+               |
//   1.0 ||           |  stem tube, ROUND, d5.4  |               |
//        |           +--------------------------+               |
//        +------+                                      +--------+  <- rim
//               |                                      |            (cap_h)
//        - - - -|- - - - - - - -  ^  - - - - - - - - - |- - - - -
//               |          stem cross ~4.0 tall        |
//               |          (BOX: inside a shroud)      |
//          +----+--------------------------------------+----+
//          |          top housing, 15.6 sq                  |    switch
//          |          (cavity must clear this over the      |
//          |           full 4.0 mm of travel)               |
//        --+-----------------------------------------------+--   plate
//
// Two things drive the design, and both differ from a normal-height cap:
//
//   * The rim sits ~0.2 mm BELOW the top of the switch housing at rest and
//     4.2 mm below it when bottomed out -- the skirt swallows the housing. So
//     the cavity must stay wider than 15.6 mm all the way down (caps `wall` at
//     ~1.1), and there can be no internal ribs: a rib would hit the housing
//     before the switch bottoms out.
//   * The stem tube is a ROUND d5.4 boss, not the fatter 7.2 x 5.5 rectangle
//     used by MX-only caps. Kailh BOX switches put the cross inside a cylinder
//     (bore ~6 mm); a rectangular boss lands on that shroud and the cap never
//     seats. Round d5.4 drops into the BOX shroud AND into the MX housing
//     mouth, and matches the Signature Plastics / PMK cap mount (d5.512).
//
// ------------------------------------------------------------------ mount --
//
// BOX cross arms are thicker than MX: 1.32 / 1.10 (Kailh spec) vs ~1.26 / 1.08
// (measured MX). A socket cut for MX splits on a BOX switch; a socket cut for
// BOX rattles slightly on MX. There is no size that is tight on both.
//
//   mount = "box"  socket +0.07 / +0.03 -> fits both, snug on BOX, MX has play
//   mount = "mx"   Cherry only
//
// ---------------------------------------------------------------- printing --
//
// Print UPSIDE DOWN: top face on the build plate.
//   * no supports, no overhangs, no bridging
//   * the legend face gets the plate texture (use a smooth/textured PEI plate)
//   * two-colour legends: export part="body" and part="legend", import both
//     STLs into the slicer as ONE object with two parts, assign filaments
//
//   openscad -o keycap-1u-blank.stl                        keycap.scad
//   openscad -D 'legend="A"' -D 'part="body"'   -o a-body.stl   keycap.scad
//   openscad -D 'legend="A"' -D 'part="legend"' -o a-legend.stl keycap.scad
//
// Tune socket_slop with fit-test.scad BEFORE printing a whole set.
//
// ------------------------------------------------------------------ sources --
//
// Cherry keycap spec: cross 4.1 +0.05 wide, arms 1.17 +/-0.02 (Deskthority wiki,
//   "Keycap mount"). Per-tine numbers are KeyV2's -- the same spec split into two
//   rectangles, proven over thousands of prints.
// Stem tube d5.512 ("cruciform diameter"), socket depth 4.0: Signature Plastics /
//   PMK cap mount spec, quoted on KeebTalk.
// BOX arm thickness 1.32 +/-0.02 (X) and 1.10 +/-0.02 (Y), vs MX measured
//   1.25-1.27 / 1.07-1.09: KeebTalk "Kailh BOX switch stem measurements".
// Switch geometry (15.60 housing, 4.20 shroud / 4.00 cross above the housing,
//   11.20 body, 13.95 plate section, 4.0 travel): Kailh PG1511F datasheet
//   KH-PS2206-11 (BOX Cream Pro), section 5 "Profile Dimensions".
// Plate pitch 19.05 (0.75"), plate cutout 14.0 sq.
//
// All dimensions in millimetres.

$fn = 128;

/* ---------- What to render ---------- */
part = "body";        // "body" | "legend" | "cap" (no legend cut) | "preview" | "switch"

/* ---------- Mount ---------- */
mount = "box";        // "box" = MX + Kailh BOX (default) | "mx" = Cherry MX only

/* ---------- Cap body ---------- */
key_u       = 1;      // key size in units (1 = 1u). 19.05 mm pitch per unit.
pitch       = 19.05;  // switch spacing
cap_gap     = 0.85;   // total gap to the neighbouring cap (0.65 = tightest sane)
skirt       = true;   // false = bare plate + boss, no walls (see note below)
cap_h       = 6.0;    // rim -> top face, skirted only. 5.5 is the floor (roof+throw).
wall        = 1.0;    // skirt thickness. Do not raise without checking clearance.
roof        = 1.5;    // top wall. >= 1.2 so legends have material to sit in.
corner_r    = 1.2;    // outer corner radius (plan view)
top_chamfer = 0.5;    // 45 deg break on the top edge; also kills elephant foot

/* ---------- Stem ---------- */
stem_throw  = 4.0;    // socket depth = how far the cross goes in
stem_od     = 5.4;    // ROUND boss. 5.512 is the SP/PMK spec; 5.4 leaves
                      // clearance inside the Kailh BOX shroud bore (~6).
socket_slop = -0.05;  // growth of the cross socket -- THE fit parameter.
                      // Calibrated on SKIRTED caps (cap-fit-test.scad, round 3).
                      // At this size the number no longer describes the stem, it
                      // compensates the printer: recalibrate after a nozzle,
                      // filament or profile change.
skirtless_slop = 0.10; // a skirtless cap prints ~0.10 tighter than a skirted one
                       // at the same nominal size (the enclosed boss in a skirted
                       // cap cools differently), so add it back automatically.
stem_bevel  = 0.5;    // lead-in flare at the socket mouth (eases insertion)

/* ---------- Stabiliser stems (>= 2u; untested) ---------- */
stab_stems  = false;
stab_offset = 11.938; // Cherry stabiliser spacing for 2u, half-distance

/* ---------- Legend ---------- */
legend       = "";    // text legend
legend_size  = 9;
legend_font  = "Liberation Sans:style=Bold";
legend_svg   = "";    // path to a monochrome single-path SVG; wins over `legend`
legend_svg_box  = 24; // the SVG's viewBox size in user units (simple-icons: 24)
legend_svg_size = 11; // target width of the icon in mm
legend_depth = 0.8;   // < roof. Depth of the second-colour inlay.
legend_dx    = 0;
legend_dy    = 0;

// OpenSCAD 2021.01 imports SVG user units at 72 dpi.
SVG_UNIT = 25.4 / 72;

/* ---------- Cross geometry (do not edit) ---------- */
CROSS_LEN  = [4.03, 4.23];  // arm lengths: along X, along Y
ARM_MX     = [1.25, 1.15];  // arm thicknesses for Cherry MX (KeyV2)
ARM_BOX    = [1.32, 1.18];  // ... plus the Kailh BOX delta (+0.07 / +0.03)
CROSS_H    = 4.00;          // stem height above the housing top face
SHROUD_OD  = 7.4;           // BOX shroud outside dia (scaled off the datasheet)
SHROUD_H   = 4.20;
MX_HOUSING = 15.6;          // top housing, square
MX_TRAVEL  = 4.0;
HOUSING_H  = 6.2;           // plate top -> housing top face (11.20 body minus
                            // the 5.00 below-plate section). Bounds how tall a
                            // cap may get before the skirt reaches the plate.

/* ================================================================ derived == */

arm    = (mount == "mx") ? ARM_MX : ARM_BOX;
cap_w  = pitch * key_u - cap_gap;
cap_d  = pitch - cap_gap;
cav_w  = cap_w - 2 * wall;
cav_d  = cap_d - 2 * wall;
body_h = skirt ? cap_h : roof;   // skirtless: the cap IS the top plate
slop   = socket_slop + (skirt ? 0 : skirtless_slop);
eps    = 0.01;

assert(mount == "box" || mount == "mx", "mount must be \"box\" or \"mx\"");
assert(legend_depth < roof, "legend_depth must be less than roof");
assert(!skirt || cap_h >= roof + stem_throw,
       "cap_h too small: needs roof + stem_throw of material");
assert(!skirt || cav_d >= MX_HOUSING + 0.4,
       "cavity too narrow: the skirt will bind on the switch housing");
assert(!skirt || cap_h <= HOUSING_H + CROSS_H - MX_TRAVEL + roof,
       "cap_h too tall: the skirt would reach the plate before the switch bottoms out");

/* ================================================================= 2D ===== */

module rsq(w, d, r) {
  offset(r = r) square([w - 2 * r, d - 2 * r], center = true);
}

/* ================================================================= cap ==== */

module cap_outer() {
  hull() {
    linear_extrude(body_h - top_chamfer) rsq(cap_w, cap_d, corner_r);
    translate([0, 0, body_h - eps])
      linear_extrude(eps)
        rsq(cap_w - 2 * top_chamfer, cap_d - 2 * top_chamfer, corner_r);
  }
}

module cap_cavity() {
  translate([0, 0, -1])
    linear_extrude(body_h - roof + 1)
      rsq(cav_w, cav_d, max(0.5, corner_r - wall));
}

module cap_shell() {
  if (skirt) difference() { cap_outer(); cap_cavity(); }
  else cap_outer();
}

/* ================================================================= stem === */

// Cross-section of the socket void: arm lengths grown by s, thicknesses by s/3.
module cross_2d(s, a = undef) {
  t = (a == undef) ? arm : a;
  square([CROSS_LEN[0] + s, t[0] + s / 3], center = true);
  square([t[1] + s / 3, CROSS_LEN[1] + s / 3], center = true);
}

// Socket void, mouth at z=0 opening downward, blind at z=stem_throw.
module socket_void(s, a = undef) {
  translate([0, 0, -eps]) linear_extrude(stem_throw + eps) cross_2d(s, a);
  if (stem_bevel > 0)
    hull() {
      translate([0, 0, -eps]) linear_extrude(eps) offset(delta = 0.4) cross_2d(s, a);
      translate([0, 0, stem_bevel]) linear_extrude(eps) cross_2d(s, a);
    }
}

// Round boss with the cross socket in it. Round is what makes the cap fit both
// an MX housing mouth and a Kailh BOX shroud bore.
module stem(od = undef, s = undef, a = undef) {
  d = (od == undef) ? stem_od : od;
  difference() {
    cylinder(h = stem_throw, d = d);
    socket_void((s == undef) ? slop : s, a);
  }
}

module stems() {
  z = body_h - roof - stem_throw;   // = -stem_throw when skirtless
  translate([0, 0, z]) stem();
  if (stab_stems && key_u >= 2)
    for (x = [-stab_offset, stab_offset]) translate([x, 0, z]) stem();
}

/* ================================================================ legend == */

module legend_solid(over = 0) {
  s = legend_svg_size / (legend_svg_box * SVG_UNIT);
  translate([legend_dx, legend_dy, body_h - legend_depth])
    linear_extrude(legend_depth + over) {
      if (legend_svg != "")
        translate(-[1, 1] * legend_svg_box * SVG_UNIT * s / 2)
          scale(s) import(legend_svg);
      else if (legend != "")
        text(legend, size = legend_size, font = legend_font,
             halign = "center", valign = "center");
    }
}

/* ================================================================= parts == */

module keycap_cap() { union() { cap_shell(); stems(); } }

module keycap_body() { difference() { keycap_cap(); legend_solid(eps); } }

module keycap_legend() { legend_solid(0); }

/* ========================================================= switch mock ==== */
// Housing outline is APPROXIMATE (the taper is eyeballed); the numbers that
// matter -- 15.6 housing, 6.2 housing height, 4.0 cross, 4.2 shroud, 4.0 travel
// -- are from the Kailh datasheet. For visual clearance checks only.

module switch_mock(pressed = 0, box = true) {
  color("dimgray") {
    difference() {
      hull() {
        linear_extrude(eps) rsq(MX_HOUSING, MX_HOUSING, 0.6);
        translate([0, 0, HOUSING_H - eps])
          linear_extrude(eps) rsq(MX_HOUSING - 1.7, MX_HOUSING - 1.7, 0.6);
      }
      // slider mouth: the stem boss descends in here as the key is pressed
      translate([0, 0, HOUSING_H - 5]) cylinder(h = 5 + eps, d = SHROUD_OD + 0.3);
    }
    translate([0, 0, -3]) linear_extrude(3.01) square([13.95, 13.95], center = true);
  }
  translate([0, 0, HOUSING_H - pressed]) {
    if (box)
      color("silver")
        difference() {
          cylinder(h = SHROUD_H, d = SHROUD_OD);
          translate([0, 0, -eps]) cylinder(h = SHROUD_H + 2 * eps, d = SHROUD_OD - 0.9);
        }
    color("gold") linear_extrude(CROSS_H) cross_2d(0, ARM_BOX);
  }
}

// Cap seated on the mock: socket floor rests on the top of the cross.
module seated(pressed = 0) {
  translate([0, 0, HOUSING_H + CROSS_H - pressed - (body_h - roof)]) children();
}

/* ================================================================ render == */

if (part == "body")         keycap_body();
else if (part == "legend")  keycap_legend();
else if (part == "cap")     keycap_cap();
else if (part == "switch")  switch_mock();
else if (part == "preview") {
  switch_mock(0);
  seated(0) { color("silver") keycap_body(); color("red") keycap_legend(); }
}
