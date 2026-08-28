// VESA mount for the Adafruit MacroPad RP2040.
//
// Hangs off the bottom two VESA screws, drops past the monitor's bottom edge,
// and holds the MacroPad vertically (landscape), keys facing the user.
// Flat part: print back-face down, bosses up. No supports.
//
// PCB numbers taken from Adafruit's Eagle board file (rev D):
//   outline 59.69 x 104.14, four M3 SMT nuts at
//   (3.81|55.88, 19.05|100.33) -> 52.07 x 81.28, asymmetric along the length.

$fn = 128;

// ---- MacroPad RP2040 ----
pcb_l = 104.14;             // long axis
pcb_w = 59.69;
nut_u = [19.05, 100.33];    // nut positions along the length
nut_v = [3.81, 55.88];      // nut positions across the width

encoder_right = true;       // encoder / OLED / USB-C end on the right

// ---- VESA ----
vesa      = 75;             // horizontal spacing of the bottom two holes
vesa_hole = 4.5;            // M4 clearance

// ---- bracket ----
drop    = 56;               // VESA hole centres -> top edge of the pad plate
plate_t = 4;
boss_h  = 4;                // clears USB-C, STEMMA QT and the boot switch
boss_d  = 11;
margin  = 3;                // plate overhang past the PCB (sides + bottom)

screw_d   = 3.4;            // M3 clearance
head_d    = 6.4;            // socket cap clearance
screw_len = 6;              // M3x6 from the Adafruit hardware pack
engage    = 3;              // thread engagement wanted in the SMT nut
cb_depth  = plate_t + boss_h - (screw_len - engage);

tab_w     = 95;
tab_top   = 12;
tab_bot   = -12;
arm_w_top = 95;
arm_w_bot = 76;
fillet    = 6;

plate_w  = pcb_l + 2 * margin;
plate_h  = pcb_w + 2 * margin;
plate_y0 = -drop;           // top edge, i.e. the monitor's bottom edge
plate_y1 = plate_y0 - plate_h;

function hx(u) = encoder_right ? u - pcb_l / 2 : pcb_l / 2 - u;
function hy(v) = plate_y0 - margin - (encoder_right ? v : pcb_w - v);
holes = [for (u = nut_u, v = nut_v) [hx(u), hy(v)]];

module rrect(w, h, r) {
    offset(r = r) square([w - 2 * r, h - 2 * r], center = true);
}

module profile2d() {
    offset(r = -fillet) offset(r = fillet) union() {
        translate([0, (tab_top + tab_bot) / 2]) rrect(tab_w, tab_top - tab_bot, 6);
        polygon([[-arm_w_top / 2, tab_top], [arm_w_top / 2, tab_top],
                 [arm_w_bot / 2, plate_y0], [-arm_w_bot / 2, plate_y0]]);
        translate([0, (plate_y0 + plate_y1) / 2]) rrect(plate_w, plate_h, 4);
    }
}

module windows2d() {
    translate([0, -33]) rrect(44, 30, 6);       // arm
    translate([7, (plate_y0 + plate_y1) / 2]) rrect(64, 43, 6);   // pad plate
}

module bracket() {
    difference() {
        union() {
            linear_extrude(plate_t) difference() {
                profile2d();
                windows2d();
            }
            intersection() {   // bosses, clipped to the outline at the top edge
                linear_extrude(plate_t + boss_h) profile2d();
                for (p = holes)
                    translate([p[0], p[1], 0]) cylinder(d = boss_d, h = plate_t + boss_h);
            }
        }
        for (p = holes) translate([p[0], p[1], 0]) {
            translate([0, 0, -1]) cylinder(d = screw_d, h = plate_t + boss_h + 2);
            translate([0, 0, -0.01]) cylinder(d = head_d, h = cb_depth + 0.01);
        }
        for (x = [-vesa / 2, vesa / 2])
            translate([x, 0, -1]) cylinder(d = vesa_hole, h = plate_t + 2);
    }
}

bracket();
