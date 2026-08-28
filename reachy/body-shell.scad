// Reachy Mini - body shell, variant B: static, the robot sits inside it.
//
// The bore only has to let the turning assembly SPIN inside it, so the cross
// section must be circular at every height -- but the profile up the Z axis can
// follow the body: flared-in skirt at the bottom, bulge at z = 67, taper over
// the shoulder. That is what BODY_SWEPT_R gives.
//
// SPLIT = true (default) is what makes that possible. A one-piece shell has to
// be lowered over the robot, and every station of its bore then sweeps through
// everything above it, so the bore can never be smaller than the widest thing
// higher up -- ENV_R. With the head on that is 82.21 at the bottom and 81.58 at
// the top: 0.6 mm of tuck over the whole height, i.e. a plain tube. SPLIT = false
// gives you exactly that tube if you want tool-free assembly instead of shape.
//
// Height is set by the scoops in the body's top edge, not by the head: the
// shell stops at BODY_TOP_MIN - TOP_MARGIN so that no yaw angle leaves it
// sticking up past the body. That is well below where the head's skirt would
// reach it (first contact at TOP_Z = 170 over +-24 deg of tilt).
//
// WORLD frame, millimetres. +Z up, +X is the robot's front. See README.md.

include <body-envelope.scad>
include <body-outline.scad>

$fn = 256;

/* [Fit] */
GAP       = 1.5;    // running clearance to the turning assembly
WALL      = 0.8;
// The body's top edge is a saddle scooped down to BODY_TOP_MIN = 136.9 at the
// sides. That contour turns with the body, so a static shell cannot follow it --
// it would have to match a moving edge. All it can do is stay below the deepest
// point of the scoops, so it never stands proud of the body at any yaw angle.
TOP_MARGIN = 4;
TOP_Z     = BODY_TOP_MIN - TOP_MARGIN;
SPLIT     = true;   // false = one piece, bore forced to ENV_R, i.e. a tube

/* [Base and rim] */
FLANGE    = 2.5;    // outward lip at the bottom: stiffness and a footprint
FLANGE_H  = 3.0;
FLANGE_TR = 4.0;    // rise over which the lip tapers back to the wall
RIM       = 0;      // outward bead at the top edge. Off: the rim tucks in under
RIM_H     = 3.0;    // the head, and following the shoulder makes the shell
RIM_TR    = 3.0;    // doubly curved, so it does not need the stiffener.

/* [Power cutout] */
// Barrel jack on the back, in the ~17 mm tall base. A notch open at the bottom,
// so the plug and its cable pass under the shell instead of through a hole. The
// roof is a 45 deg gable so it prints without support.
NOTCH_W   = 26;     // chord width; the jack is ~11 mm at its widest
NOTCH_H   = 20;     // height of the full-width part, over the ~17 mm base
NOTCH_AZ  = 180;

/* [Halves] */
HALF      = "front";  // "front" (x >= 0), "back" (x <= 0), or "both"

/* [Seam ears] */
SEAM_EARS = true;
EAR_Z     = [40, 110];
EAR_W     = 12;     // along x, so 6 mm per half
EAR_H     = 12;
EAR_OUT   = 4.5;
EAR_HOLE  = 2.2;

// ------------------------------------------------------------------ helpers

DZ = ENV_Z[1] - ENV_Z[0];

function rows() = [for (i = [0 : len(ENV_Z) - 1]) if (ENV_Z[i] <= TOP_Z) i];
function bore(i) = (SPLIT ? BODY_SWEPT_R[i] : ENV_R[i]) + GAP;
function outer(i) = bore(i) + WALL;
function idx_at(z) = max(0, min(len(ENV_Z) - 1, floor((z - ENV_Z[0]) / DZ + 0.5)));

module shell() {
    R = rows();
    n = len(R);
    zf = FLANGE_H + FLANGE_TR;
    ib = idx_at(0);
    ir = idx_at(TOP_Z - RIM_H);
    it = R[n - 1];
    profile = concat(
        [[bore(ib), 0],
         [outer(ib) + FLANGE, 0],
         [outer(ib) + FLANGE, FLANGE_H],
         [outer(idx_at(zf)), zf]],
        [for (i = R) if (ENV_Z[i] > zf && ENV_Z[i] <= TOP_Z - RIM_H - RIM_TR)
             [outer(i), ENV_Z[i]]],
        [[outer(ir) + RIM, TOP_Z - RIM_H],
         [outer(it) + RIM, TOP_Z],
         [bore(it), TOP_Z]],
        [for (k = [0 : n - 1]) let (i = R[n - 1 - k])
             if (ENV_Z[i] < TOP_Z && ENV_Z[i] > 0) [bore(i), ENV_Z[i]]]
    );
    rotate_extrude() polygon(profile);
}

// notch: full width to NOTCH_H, then a 45 deg gable to an apex NOTCH_W/2 higher
module notch() {
    big = 200;
    rotate([0, 0, NOTCH_AZ]) {
        translate([-big, -NOTCH_W / 2, -1]) cube([big, NOTCH_W, NOTCH_H + 1]);
        hull() {
            translate([-big, -NOTCH_W / 2, NOTCH_H - 0.01])
                cube([big, NOTCH_W, 0.01]);
            translate([-big, -0.01, NOTCH_H + NOTCH_W / 2 - 0.01])
                cube([big, 0.02, 0.01]);
        }
    }
}

module ears() {
    for (z = EAR_Z, az = [90, 270]) {
        r0 = outer(idx_at(z)) - 1.0;
        run = EAR_OUT + 1.0;
        rise = run + 0.5;                  // underside at 45 deg or shallower
        taper = max(1.0, EAR_H - rise);
        ztop = z + EAR_H / 2;
        rotate([0, 0, az]) difference() {
            hull() {
                translate([r0, -EAR_W / 2, ztop - taper])
                    cube([run, EAR_W, taper]);
                translate([r0, -EAR_W / 2, ztop - taper - rise])
                    cube([0.02, EAR_W, 0.01]);
            }
            // teardrop bore: 45 deg flanks, so it bridges without support
            translate([r0 + run * 0.55, EAR_W / 2 + 1, ztop - taper / 2])
                rotate([90, 0, 0]) linear_extrude(EAR_W + 2)
                    hull() {
                        circle(d = EAR_HOLE, $fn = 32);
                        translate([0, EAR_HOLE / 2 * sqrt(2)])
                            circle(d = 0.01, $fn = 8);
                    }
        }
    }
}

module body_shell() {
    difference() {
        if (SPLIT && SEAM_EARS) union() { shell(); ears(); }
        else shell();
        notch();
    }
}

if (!SPLIT || HALF == "both") body_shell();
else intersection() {
    body_shell();
    if (HALF == "front") translate([0, -200, -50]) cube([200, 400, 300]);
    else translate([-200, -200, -50]) cube([200, 400, 300]);
}
