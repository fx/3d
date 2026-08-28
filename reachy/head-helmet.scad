// Reachy Mini - cosmetic head helmet.  See reachy/README.md.
//
// Purely cosmetic: a thin flimsy shell that slips over the assembled head
// from above, open at the bottom. No load is carried, nothing is fastened.
// The two rear antennas keep full 360 deg rotation: the volume each one
// sweeps is subtracted from the shell, which opens a slot around each
// antenna base.
//
// Geometry derived from pollen-robotics/reachy_mini MJCF assets
// (head_front/head_back/head_mic/antenna_holder_* + the two antenna hinge
// frames), expressed in the neck_reference_3dprint local frame:
//   +X = robot left/right, +Y = rear, +Z = up, origin = head centre.
// Head outer shell fits |x/75.7|^6 + |y/46.9|^6 + |z/47.4|^6 = 1 (mm).

$fn = 128;

/* [Fit] */
HEAD_A    = 75.7;   // head superellipsoid semi-axis, X
HEAD_B    = 46.9;   // ... Y
HEAD_C    = 47.4;   // ... Z
HEAD_N    = 6;      // superellipsoid exponent (6 = rounded box, matches shell)
CLEAR     = -0.8;   // gap between head and helmet inner face. Negative: the
                    // tightest patch of the fit becomes a 0.43 mm interference
                    // and the thin wall flexes over it. That friction is the
                    // only thing holding the helmet on. Use +0.3 to drop free.
WALL      = 0.6;    // helmet wall thickness
RIM_Z     = -10;    // bottom rim height. Set by clearance to body_top when the
                    // head rolls: at -20 the rim hits the body at 16 deg, well
                    // before the bare head does (24 deg). At -10 the helmet is
                    // no longer the first thing to touch, in any direction.

/* [Retention] */
RIM_LIP   = 0;      // inward snap lip at the rim, 0 = none
RIM_LIP_H = 2.5;

/* [Antenna clearance] */
// hinge frames in head coords: origin + rotation axis (right / left)
ANT_O_R   = [-52.19, 31.76, 19.52];
ANT_AX_R  = [ 0.4973, -0.8613, -0.1045];
ANT_O_L   = [ 52.19, 31.76, 19.52];
ANT_AX_L  = [-0.4973, -0.8613, -0.1045];
// Envelope of one antenna swept through a full turn, measured in its hinge
// frame from the MJCF assets. The arm is a flat disc; only the base boss is
// tall. The head shell itself grazes the disc at z = -4.51.
ANT_ARM_Z  = [-15.0, -5.6];  // arm slab, for r > ANT_BASE_R
ANT_ARM_R  = 180;            // arm reach 168.7 mm, rounded up
ANT_BASE_R = 12;             // base boss radius
ANT_BASE_Z = [-16.0, 5.6];   // base boss along the hinge axis
ANT_GAP    = 1.3;            // clearance left around the sweeping antenna
// The disc also slices a corner patch off the shell behind each antenna.
// That patch would be a loose part, so it is removed with it: everything
// under the disc within this radius of the hinge axis goes away, which turns
// each antenna hole into an open scallop. Measured patch reach is 37.6 mm.
ANT_EAR_R  = 45;

/* [Options] */
CAMERA_WINDOW = false; // opening in front for the camera / fisheye
VENT          = false; // slot over the mic array

// ---------------------------------------------------------------- helpers

function sgnpow(x, p) = (x < 0 ? -1 : 1) * pow(abs(x), p);

function se_pt(u, v, a, b, c, p) = [
    a * sgnpow(cos(u), p) * sgnpow(cos(v), p),
    b * sgnpow(cos(u), p) * sgnpow(sin(v), p),
    c * sgnpow(sin(u), p)
];

// Superellipsoid |x/a|^n + |y/b|^n + |z/c|^n = 1 as a closed polyhedron.
module superellipsoid(a, b, c, n, su = 56, sv = 112) {
    p = 2 / n;
    pts = concat(
        [[0, 0, -c]],
        [ for (i = [1 : su - 1], j = [0 : sv - 1])
            se_pt(-90 + 180 * i / su, -180 + 360 * j / sv, a, b, c, p) ],
        [[0, 0, c]]
    );
    np = len(pts);
    ring = function (i, j) 1 + (i - 1) * sv + (j % sv);
    faces = concat(
        // south cap
        [ for (j = [0 : sv - 1]) [0, ring(1, j + 1), ring(1, j)] ],
        // bands
        [ for (i = [1 : su - 2], j = [0 : sv - 1])
            [ring(i, j), ring(i, j + 1), ring(i + 1, j + 1), ring(i + 1, j)] ],
        // north cap
        [ for (j = [0 : sv - 1]) [np - 1, ring(su - 1, j), ring(su - 1, j + 1)] ]
    );
    polyhedron(points = pts, faces = faces, convexity = 4);
}

function unit(v) = v / norm(v);

// orthonormal basis with +Z along w
function basis(w) =
    let (w1 = unit(w),
         t  = abs(w1[0]) < 0.9 ? [1, 0, 0] : [0, 1, 0],
         u  = unit(cross(t, w1)),
         v  = cross(w1, u))
    [u, v, w1];

module at_frame(o, ax) {
    B = basis(ax);
    multmatrix([[B[0][0], B[1][0], B[2][0], o[0]],
                [B[0][1], B[1][1], B[2][1], o[1]],
                [B[0][2], B[1][2], B[2][2], o[2]],
                [0, 0, 0, 1]]) children();
}

// Volume swept by one antenna over a full 360 deg turn, plus clearance.
// A slab, not a half-space: the far side of the head passes well below it.
module antenna_cut(o, ax) {
    g = ANT_GAP;
    at_frame(o, ax) {
        translate([0, 0, ANT_ARM_Z[0] - g])
            cylinder(h = ANT_ARM_Z[1] - ANT_ARM_Z[0] + 2 * g, r = ANT_ARM_R);
        translate([0, 0, ANT_BASE_Z[0] - g])
            cylinder(h = ANT_BASE_Z[1] - ANT_BASE_Z[0] + 2 * g,
                     r = ANT_BASE_R + g);
        translate([0, 0, ANT_ARM_Z[0] - g - 300])
            cylinder(h = 300, r = ANT_EAR_R);
    }
}

// ---------------------------------------------------------------- helmet

module helmet() {
    ci = CLEAR;
    co = CLEAR + WALL;
    difference() {
        union() {
            difference() {
                superellipsoid(HEAD_A + co, HEAD_B + co, HEAD_C + co, HEAD_N);
                superellipsoid(HEAD_A + ci, HEAD_B + ci, HEAD_C + ci, HEAD_N);
            }
            if (RIM_LIP > 0)
                intersection() {
                    difference() {
                        superellipsoid(HEAD_A + ci, HEAD_B + ci,
                                       HEAD_C + ci, HEAD_N);
                        superellipsoid(HEAD_A + ci - RIM_LIP,
                                       HEAD_B + ci - RIM_LIP,
                                       HEAD_C + ci - RIM_LIP, HEAD_N);
                    }
                    translate([0, 0, RIM_Z]) cube([400, 400, 2 * RIM_LIP_H],
                                                  center = true);
                }
        }
        // open bottom
        translate([0, 0, RIM_Z - 200]) cube([400, 400, 400], center = true);
        antenna_cut(ANT_O_R, ANT_AX_R);
        antenna_cut(ANT_O_L, ANT_AX_L);
        if (CAMERA_WINDOW)
            translate([0, -HEAD_B - co, -6]) rotate([90, 0, 0])
                cylinder(h = 40, d = 34, center = true);
        if (VENT)
            translate([0, -HEAD_B - co, 26]) rotate([90, 0, 0])
                cylinder(h = 40, d = 18, center = true);
    }
}

helmet();
