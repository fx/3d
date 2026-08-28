// Halloween spider web - flat wall/window decoration, printed as puzzle tiles.
//
// The full web is WEB_SIZE x WEB_SIZE mm and is cut into TILES x TILES pieces
// that each fit the print bed.  Every so often along a cut line, a thread that
// crosses it steeply enough swells into a spindle - a taper that runs along the
// thread and dies back into it at both ends - and that swelling is the joint:
//
//   * the left/lower tile gets a LOWER-half tongue reaching past the seam,
//     carrying a peg that rises to full height
//   * the right/upper tile is hollowed to its UPPER half there, with a matching
//     hole
//
// so tiles are just dropped down onto their neighbours - no flexing needed -
// and once seated the pegs lock them in the plane.  Overall height stays
// PLATE_H everywhere, including at the seams.  Shaping the joint along the
// thread rather than as a pad on top of it is what keeps the seams from reading
// as a row of dots.
//
// Render one tile:   openscad -o spider-web-r0c0.stl -D TI=0 -D TJ=0 spider-web.scad
// Preview the lot:   openscad spider-web.scad          (TI < 0 -> full assembly)

$fn = 128;

/* [Web] */
WEB_SIZE    = 600;   // overall size of the finished web (mm)
TILES       = 3;     // grid of pieces, 3 -> 200 mm tiles
PLATE_H     = 2.4;   // total height of the print - keep it low, it is a decoration
SPOKES      = 20;    // radial threads
RINGS       = 16;    // capture spirals
SEED        = 7;     // change for a different (still symmetric-ish) web

SPOKE_W_IN  = 4.0;   // radial thread width at the hub
SPOKE_W_OUT = 3.0;   // ... and at the tip
RING_W      = 2.4;   // spiral thread width
HUB_R       = 5.0;
ARCSEG      = 14;    // samples per spiral segment

/* [Joints] */
// A joint is a spindle-shaped swelling of the thread itself, running along the
// thread rather than sitting on it as a blob.  Lengths below are measured along
// the thread from the crossing point; radii are half-widths across it.
NODE_W      = 1.9;   // plain seam crossing: swelling half-width ...
NODE_LEN    = 8.0;   // ... and how far it tapers out either way
PAD_W       = 4.5;   // load-bearing joint: half-width at the belly ...
PAD_BACK    = 11.0;  // ... taper length back into the male tile ...
PAD_FWD     = 12.0;  // ... and forward into the female one
TIP_W       = 0.8;   // both tapers end this thin, so they melt into the thread
PEG_R       = 1.5;   // peg radius
PEG_D       = 5.0;   // peg centre, along the thread past the seam
LAP_DEPTH   = 8.5;   // how far the tongue reaches past the seam
CLR         = 0.25;  // in-plane fit clearance
LAP_H       = 1.1;   // tongue height (lower half)
FEM_Z       = 1.2;   // socket ceiling (upper half starts here)
TILT_MIN    = 0.75;  // only joint threads meeting the seam within ~41 deg
JOINT_SEP   = 34;    // minimum spacing between joints along a seam
KEEPOUT     = 16;    // keep joints this far from tile corners / outer edge

/* [Output] */
TI = -1;             // tile column, -1 renders the whole assembly
TJ = -1;             // tile row

// ---------------------------------------------------------------- helpers ---
HALF = WEB_SIZE / 2;
TS   = WEB_SIZE / TILES;

function unit(v) = v / norm(v);
function perp(v) = [-v[1], v[0]];
function pol(r, a) = [r * cos(a), r * sin(a)];
function suml(L, i = 0) = i >= len(L) ? 0 : L[i] + suml(L, i + 1);

// distance from the centre out to the square outline along angle a
function rect_r(a) = min(HALF / max(abs(cos(a)), 0.000001),
                         HALF / max(abs(sin(a)), 0.000001));

// ------------------------------------------------------------- web layout ---
JA = rands(-1, 1, SPOKES, SEED);              // spoke angle jitter
JL = rands( 0, 1, SPOKES, SEED + 1);          // spoke length jitter
JR = rands(-1, 1, RINGS,  SEED + 2);          // ring radius jitter
JS = rands( 0, 1, SPOKES * RINGS, SEED + 3);  // per-segment sag

function sang(k) = k * 360 / SPOKES + JA[k % SPOKES] * (360 / SPOKES) * 0.20;

// ~1/3 of the threads are anchor lines and run all the way to the outline
function slen(k) = rect_r(sang(k)) *
                   (JL[k % SPOKES] < 0.35 ? 1.0 : 0.70 + 0.22 * JL[k % SPOKES]);

function ringf(m) = let (t = (m + 1) / (RINGS + 1))
                    0.10 + 0.82 * pow(t, 1.25) + JR[m] * 0.012;
function ringr(m, k) = ringf(m) * slen(k);
function sagf(m, k) = 0.045 + 0.055 * JS[(m * SPOKES + k) % (SPOKES * RINGS)];

// one spiral span, sagging inwards between two neighbouring spokes
function ringseg(m, k) = [
  for (i = [0 : ARCSEG])
    let (t = i / ARCSEG,
         a = sang(k) + (sang(k + 1) - sang(k)) * t,
         r = (ringr(m, k) * (1 - t) + ringr(m, k + 1) * t)
             * (1 - sagf(m, k) * sin(180 * t)))
    pol(r, a)
];

function spoke(k) = [
  for (i = [0 : 6]) pol(HUB_R * 0.5 + (slen(k) - HUB_R * 0.5) * i / 6, sang(k))
];

// every thread as [points, half-widths] so crossings and outlines share one form
SPOKE_PL = [
  for (k = [0 : SPOKES - 1]) let (P = spoke(k))
    [P, [for (i = [0 : len(P) - 1])
           (SPOKE_W_IN + (SPOKE_W_OUT - SPOKE_W_IN) * i / (len(P) - 1)) / 2]]
];
RING_PL = [
  for (m = [0 : RINGS - 1]) for (k = [0 : SPOKES - 1]) let (P = ringseg(m, k))
    [P, [for (i = [0 : len(P) - 1]) RING_W / 2]]
];
STRANDS = concat(SPOKE_PL, RING_PL);

// polyline -> ribbon outline, mitred with the averaged vertex normal
function tangents(P) = [
  for (i = [0 : len(P) - 1])
    i == 0            ? unit(P[1] - P[0]) :
    i == len(P) - 1   ? unit(P[i] - P[i - 1]) :
                        unit(unit(P[i] - P[i - 1]) + unit(P[i + 1] - P[i]))
];

module ribbon(P, W) {
  N = [for (t = tangents(P)) perp(t)];
  polygon(concat([for (i = [0 : len(P) - 1])           P[i] + N[i] * W[i]],
                 [for (i = [len(P) - 1 : -1 : 0])      P[i] - N[i] * W[i]]));
}

// ------------------------------------------------------------ cut lines -----
BOUND = [for (t = [1 : TILES - 1]) -HALF + TS * t];
function lo(n) = -HALF + TS * n;
function hi(n) = -HALF + TS * (n + 1);

// Every point where a thread crosses the line coord[ax] == V, kept as
// [point, direction] - the joint is shaped along the thread, so which way the
// thread runs matters as much as where it lands.
function cross_ax(V, ax) = [
  for (s = STRANDS) for (i = [0 : len(s[0]) - 2])
    let (p = s[0][i], q = s[0][i + 1])
    if ((p[ax] - V) * (q[ax] - V) < 0)
      [p + (q - p) * ((V - p[ax]) / (q[ax] - p[ax])), unit(q - p)]
];

function srt(L, ax) =
  len(L) <= 1 ? L :
  let (p = L[0], R = [for (i = [1 : len(L) - 1]) L[i]])
    concat(srt([for (x = R) if (x[0][ax] <  p[0][ax]) x], ax), [p],
           srt([for (x = R) if (x[0][ax] >= p[0][ax]) x], ax));

XS = [for (V = BOUND) srt(cross_ax(V, 0), 1)];  // crossings on the vertical cuts
YS = [for (V = BOUND) srt(cross_ax(V, 1), 0)];  // ... and the horizontal ones

// Pick the crossings that carry a joint, for the stretch of seam facing tile n.
// A thread only qualifies if it meets the seam steeply enough that its swelling
// reaches across, and joints are spaced out so the seam stays quiet.
function pick(L, ax, n, i = 0, lastv = -1e9, acc = []) =
  i >= len(L) ? acc
  : let (o = L[i][0][1 - ax])
    (abs(L[i][1][ax]) >= TILT_MIN && o - lastv >= JOINT_SEP
     && o > lo(n) + KEEPOUT && o < hi(n) - KEEPOUT)
      ? pick(L, ax, n, i + 1, o, concat(acc, [L[i]]))
      : pick(L, ax, n, i + 1, lastv, acc);

JX = [for (t = [0 : len(BOUND) - 1]) [for (n = [0 : TILES - 1]) pick(XS[t], 0, n)]];
JY = [for (t = [0 : len(BOUND) - 1]) [for (n = [0 : TILES - 1]) pick(YS[t], 1, n)]];

// -------------------------------------------------------------- 2D shapes ---
// the way the thread runs on into the neighbouring tile
function outdir(c, ax) = c[1][ax] < 0 ? -c[1] : c[1];

// A swelling of the thread: widest `bulge` along from the crossing, tapering to
// TIP_W both ways so it melts back into the thread instead of sitting on it.
module spindle(c, ax, w, back, fwd, bulge = 0, grow = 0) {
  d = outdir(c, ax);
  hull() {
    translate(c[0] + d * bulge) circle(w + grow, $fn = 64);
    translate(c[0] - d * back)  circle(TIP_W + grow, $fn = 16);
    translate(c[0] + d * fwd)   circle(TIP_W + grow, $fn = 16);
  }
}

module joint_pad(c, ax, grow = 0) {
  spindle(c, ax, PAD_W, PAD_BACK, PAD_FWD, PEG_D / 2, grow);
}

// the lap footprint: the part of the joint pad that lies past the seam.  It
// reaches LAP_BACK back across as well, so the tongue fuses with its own tile
// instead of only touching it on a coplanar face.
LAP_BACK = 1.2;
module lapzone(c, ax, grow = 0) {
  offset(r = grow) intersection() {
    joint_pad(c, ax);
    translate(c[0]) rotate(ax == 0 ? 0 : 90)
      translate([-LAP_BACK, -60]) square([LAP_BACK + LAP_DEPTH, 120]);
  }
}

module peg2d(c, ax, grow = 0) {
  translate(c[0] + outdir(c, ax) * PEG_D) circle(PEG_R + grow, $fn = 32);
}

module web2d() {
  union() {
    for (s = STRANDS) ribbon(s[0], s[1]);
    circle(HUB_R, $fn = 64);
    for (t = [0 : len(BOUND) - 1]) {
      for (c = XS[t]) spindle(c, 0, NODE_W, NODE_LEN, NODE_LEN);
      for (c = YS[t]) spindle(c, 1, NODE_W, NODE_LEN, NODE_LEN);
      for (n = [0 : TILES - 1]) {
        for (c = JX[t][n]) joint_pad(c, 0);
        for (c = JY[t][n]) joint_pad(c, 1);
      }
    }
  }
}

module tsq(i, j) { translate([-HALF + TS * i, -HALF + TS * j]) square([TS, TS]); }

// joints this tile owns: male across its right / top seam, female across the
// left / bottom one
function maleX(i, j)   = i < TILES - 1 ? JX[i][j]     : [];
function maleY(i, j)   = j < TILES - 1 ? JY[j][i]     : [];
function femaleX(i, j) = i > 0         ? JX[i - 1][j] : [];
function femaleY(i, j) = j > 0         ? JY[j - 1][i] : [];

module tongues(i, j) {
  for (c = maleX(i, j)) lapzone(c, 0);
  for (c = maleY(i, j)) lapzone(c, 1);
}
module pegs(i, j) {
  for (c = maleX(i, j)) peg2d(c, 0);
  for (c = maleY(i, j)) peg2d(c, 1);
}
module pockets(i, j) {
  for (c = femaleX(i, j)) lapzone(c, 0, CLR);
  for (c = femaleY(i, j)) lapzone(c, 1, CLR);
}
module pegholes(i, j) {
  for (c = femaleX(i, j)) peg2d(c, 0, CLR);
  for (c = femaleY(i, j)) peg2d(c, 1, CLR);
}

function nmale(i, j)   = len(maleX(i, j)) + len(maleY(i, j));
function nfemale(i, j) = len(femaleX(i, j)) + len(femaleY(i, j));

// every tile pair needs at least a couple of joints holding it together
echo(joints_per_seam = [for (t = [0 : len(BOUND) - 1])
                          [for (n = [0 : TILES - 1]) [len(JX[t][n]), len(JY[t][n])]]]);

// ------------------------------------------------------------------ parts ---
// One solid with the pockets carved out of it - never a union of solids that
// merely touch on a face, which CGAL would happily leave as separate shells.
module part(i, j) {
  difference() {
    union() {
      linear_extrude(PLATE_H) intersection() { web2d(); tsq(i, j); }
      if (nmale(i, j) > 0) {
        linear_extrude(LAP_H) intersection() { web2d(); tongues(i, j); }
        linear_extrude(PLATE_H) pegs(i, j);
      }
    }
    if (nfemale(i, j) > 0) {
      translate([0, 0, -0.5]) linear_extrude(FEM_Z + 0.5) pockets(i, j);
      translate([0, 0, -0.5]) linear_extrude(PLATE_H + 1) pegholes(i, j);
    }
  }
}

module assembly() {
  for (i = [0 : TILES - 1]) for (j = [0 : TILES - 1]) part(i, j);
}

// Clearance self-check: two neighbouring tiles may touch on the seam plane but
// must not overlap.  FIT=1 tests a vertical seam, FIT=2 a horizontal one;
// export and confirm the result encloses zero volume (build.py --check).
FIT = 0;

if (FIT == 1)      intersection() { part(0, 1); part(1, 1); }
else if (FIT == 2) intersection() { part(1, 0); part(1, 1); }
else if (TI < 0 || TJ < 0) assembly();
else part(TI, TJ);
