// US / California license plate frame  --  decorative overlay, SPLIT for Bambu X1C
//
// Sits ON TOP of a standard US plate (12" x 6" / 304.8 x 152.4 mm) as a flat
// decorative ring -- it does not contain the plate. Proportions follow a
// common aftermarket cover: slightly oversized (overhangs the plate edge), a
// THIN top rail so registration stickers in the top corners stay visible, and
// a WIDE bottom rail for text.
//
// Screw holes: four round holes in a rectangular pattern (177.8 mm wide x
// 120 mm tall, center-to-center). Each hole sits in a small peninsula of
// material that reaches in from the nearest rail.
//
// Too wide for the bed, so it splits down the vertical centerline. The halves
// rejoin with a HIDDEN sliding tenon (a flat tongue in the lower half slides
// under a roof on the mating half); slide them together, top stays smooth.
//
// Printing: render one half at a time, flat, top face up.
//   openscad -D 'part="left"'  -o left.stl  license-plate-frame.scad
//   openscad -D 'part="right"' -o right.stl license-plate-frame.scad
//
// All dimensions in millimetres.

$fn = 96;

/* ---------- What to render ---------- */
part = "both";          // "both" (preview), "left", "right", "whole"

/* ---------- Plate / frame size ---------- */
plate_w   = 304.8;      // 12"
plate_h   = 152.4;      // 6"
overhang  = 4.5;        // frame extends this far past the plate edge

thickness = 4.0;        // frame thickness
band_top  = 14;         // thin top rail (small -> reveals corner stickers)
band_bot  = 22;         // wide bottom rail (carries text)
band_side = 12;         // left/right rail
corner_r  = 8;          // outer corner radius
window_r  = 5;          // reveal corner radius
chamfer   = 1.2;        // top-edge chamfer (outer + window)

/* ---------- Screw holes (round) ---------- */
hole_dx      = 177.8;   // horizontal center-to-center (7")
hole_dy      = 120.65;  // vertical center-to-center (4 3/4")
hole_d       = 6.6;     // clearance for ~1/4" / M6 screws
hole_rows    = 2;       // 2 = four holes (top + bottom), 1 = two holes (top only)
pen_wall     = 6;       // material around the hole inside its peninsula
pen_margin   = 4;       // material past the hole (toward the window)
countersink  = true;

/* ---------- Text (raised on the top surface) ---------- */
top_text    = "";
bottom_text = "MERZ LECKT EIER";
text_size   = 10;
text_depth  = 0.6;
text_font   = "Liberation Sans:style=Bold";

/* ---------- Hidden sliding-tenon joint ---------- */
ten_len   = 18;
ten_w     = 10;
ten_t     = thickness/2;
clearance = 0.2;
butt_gap  = 0.1;

/* ---------- Derived ---------- */
ow = plate_w + 2*overhang;
oh = plate_h + 2*overhang;
win_top =  oh/2 - band_top;
win_bot = -(oh/2 - band_bot);
win_x   =  ow/2 - band_side;
pen_w   = hole_d + 2*pen_wall;
hole_ys = hole_rows == 2 ? [hole_dy/2, -hole_dy/2] : [hole_dy/2];
holes   = [ for (sx=[-hole_dx/2, hole_dx/2], sy=hole_ys) [sx, sy] ];
top_cy  = ( win_top + oh/2)/2;                       // top rail center (tenon)
bot_cy  = ( win_bot - oh/2)/2;                       // bottom rail center (tenon/text)

/* ---------- 2D profiles ---------- */
module rrect(w, h, r) {
    hull() for (x=[-w/2+r, w/2-r], y=[-h/2+r, h/2-r]) translate([x,y]) circle(r=r);
}
module outer_profile() { rrect(ow, oh, corner_r); }

// material peninsula reaching in from the nearest rail to surround a hole
module peninsula(h) {
    sgn   = h[1] > 0 ? 1 : -1;
    inner = h[1] - sgn*(hole_d/2 + pen_margin);   // tip, toward the window
    outer = sgn*oh/2;                             // merges into the rail/edge
    translate([h[0], (inner+outer)/2])
        rrect(pen_w, abs(outer-inner), min(window_r, pen_w/2 - 0.1));
}
module window_profile() {
    difference() {
        translate([0, (win_top+win_bot)/2]) rrect(2*win_x, win_top-win_bot, window_r);
        for (h=holes) peninsula(h);
    }
}

/* ---------- chamfered extrude helpers (handle concave window) ---------- */
steps = 6;
module cham_solid(h, c) {                  // top edge bevels inward (outer)
    linear_extrude(h - c) children();
    for (i=[0:steps-1])
        translate([0,0, h-c + c*i/steps])
            linear_extrude(c/steps + 0.05) offset(-c*(i+1)/steps) children();
}
module cham_hole(h, c) {                    // top edge bevels outward (cutter)
    translate([0,0,-1]) linear_extrude(h - c + 1) children();
    for (i=[0:steps-1])
        translate([0,0, h-c + c*i/steps])
            linear_extrude(c/steps + 0.05) offset(c*(i+1)/steps) children();
}

module band_text(txt, cy) {
    if (len(txt) > 0)
        translate([0, cy, thickness - 0.01])
            linear_extrude(text_depth + 0.01)
                text(txt, size=text_size, font=text_font, halign="center", valign="center");
}

module frame_body() {
    difference() {
        cham_solid(thickness, chamfer) outer_profile();
        cham_hole(thickness, chamfer) window_profile();
        for (h=holes) {
            translate([h[0], h[1], -1]) cylinder(h=thickness+2, d=hole_d);
            if (countersink)
                translate([h[0], h[1], thickness-1.8])
                    cylinder(h=1.81, d1=hole_d, d2=hole_d+4);
        }
    }
}

module whole_frame() {
    union() {
        frame_body();
        band_text(top_text,    top_cy);
        band_text(bottom_text, bot_cy);
    }
}

module tenon(cy) { translate([0, cy - ten_w/2, -1]) cube([ten_len, ten_w, ten_t + 1]); }

module left_half() {
    intersection() {
        whole_frame();
        union() {
            translate([0,0,-1]) linear_extrude(thickness + text_depth + 2)
                translate([-500,0]) square([1000,2000], center=true);
            tenon(top_cy); tenon(bot_cy);
        }
    }
}
module right_half() {
    intersection() {
        whole_frame();
        difference() {
            translate([butt_gap,0,-1]) linear_extrude(thickness + text_depth + 2)
                translate([500,0]) square([1000,2000], center=true);
            for (cy=[top_cy, bot_cy])
                translate([-1, cy - ten_w/2 - clearance, -1])
                    cube([ten_len + 1 + clearance, ten_w + 2*clearance, ten_t + 1 + clearance]);
        }
    }
}

if (part == "whole")      whole_frame();
else if (part == "left")  left_half();
else if (part == "right") right_half();
else {
    translate([-12,0,0]) left_half();
    translate([ 12,0,0]) right_half();
}
