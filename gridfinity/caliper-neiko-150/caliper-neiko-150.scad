// Gridfinity 6x2 shaped holder for a Neiko 6"/150mm digital caliper, stored closed and lying
// flat, display up. The pocket follows the caliper: a channel for the beam, a pocket for the
// slider body 2mm deeper (the slider's back plate stands proud of the beam's back face), a
// full-width bay for the jaws, tapered transitions, and a scoop to get a finger under the beam.
//
// Caliper geometry below was measured off a third-party bin for the same caliper
// (see caliper-neiko-150-donor.scad) by subtracting that design's clearance, NOT from the
// caliper itself. Verify against yours before printing; every dimension is a parameter.
//
// Render: openscad -o caliper-neiko-150.stl caliper-neiko-150.scad

include <../gridfinity-rebuilt-openscad/src/core/standard.scad>
use <../gridfinity-rebuilt-openscad/src/core/bin.scad>
use <../gridfinity-rebuilt-openscad/src/core/gridfinity-rebuilt-holes.scad>
use <../gridfinity-rebuilt-openscad/src/core/gridfinity-rebuilt-utility.scad>

$fn = 128;

/* [Bin] */
gridx = 6;
gridy = 2;
gridz = 3; // 7mm increments, excludes stacking lip

// Ø6.5 x 2mm magnet pockets in the base, with crush ribs, an insertion chamfer, and the
// supportless roof so they print without bridging.
magnet_holes = true;
screw_holes = false;
// Only put holes in the four corner bases instead of all twelve.
only_corners = false;
// How much of the base is protected from the pocket cutter. Lowering it below BASE_HEIGHT (7)
// buys pocket depth without making the bin taller, letting the caliper sit fully below the
// plane a stacked bin rests on. The base region stays solid either way - this only moves the
// boundary. Must stay clear of the magnet pockets: 2mm magnet + 0.4 chamfer + 0.6 roof.
base_thickness = 4;

/* [Caliper] */
// Overall length, jaws closed and depth rod retracted.
caliper_length = 240;
// Beam (blade) width.
caliper_beam_width = 16.8;
// External (long) jaws: reach beyond the beam's near edge.
caliper_jaw_external = 40;
// Internal (knife) jaws: reach beyond the beam's far edge.
caliper_jaw_internal = 17;
// Length of the jaw block along the beam, both jaws closed together.
caliper_jaw_length = 23;
// Slider body / display housing: length along the beam, and reach either side of the beam.
caliper_body_length = 57;
caliper_body_below = 19;
caliper_body_above = 12;
// Gap between the jaw block and the body, along the beam.
caliper_body_gap = 8;
// Thickest point of the slider body, including the thumb roller and lock screw.
caliper_body_thickness = 14;
// How far the slider's back plate stands proud of the beam's back face. Sets the step
// between the beam channel floor and the body pocket floor, so the caliper lies flat.
caliper_slider_back_step = 2;

/* [Fit] */
// Added around the caliper on every side.
clearance = 0.6;
// Body/jaw pocket depth. 0 = as deep as the infill allows (floor = top of the base).
deep_depth = 0;
// Finger scoop: an obround across the beam channel, cut to the deep floor.
scoop_length = 33;
scoop_width = 48;
// Lead-in chamfer around the top of the pocket.
chamfer = 1;
// Rounding of the pocket outline.
pocket_radius = 2;
// Rounding where the jaw bay and body pocket meet their tapers.
blend_radius = 6;

// ===== IMPLEMENTATION ===== //

bin = new_bin(
    grid_size = [gridx, gridy],
    height_mm = height(gridz, 0, false),
    fill_height = 0,
    include_lip = true,
    hole_options = bundle_hole_options(
        refined_hole = !(magnet_holes || screw_holes),
        magnet_hole = magnet_holes,
        screw_hole = screw_holes,
        crush_ribs = true,
        chamfer = true,
        supportless = true
    ),
    only_corners = only_corners,
    thumbscrew = false,
    grid_dimensions = GRID_DIMENSIONS_MM,
    base_thickness = base_thickness
);

infill = bin_get_infill_size_mm(bin);

// ===== GRIDFINITY CONFORMANCE ===== //
// height(gridz, 0, ...) is gridz * 7, so the body is a whole number of units by construction -
// but only if gridz is whole, and nothing upstream checks that. enable_zsnap would quietly
// round a fractional value up instead; failing loudly beats resizing the bin behind your back.
// Lowering base_thickness does not affect conformance: it only moves the boundary between
// protected base and cuttable infill, leaving the external profile untouched.
unit_mm = fromGridfinityUnits(1);
body_height = height(gridz, 0, false);

assert(gridx == round(gridx) && gridx > 0,
    str("gridx must be a whole number of bases; got ", gridx));
assert(gridy == round(gridy) && gridy > 0,
    str("gridy must be a whole number of bases; got ", gridy));
assert(gridz == round(gridz) && gridz > 0,
    str("gridz must be a whole number of ", unit_mm, "mm units; got ", gridz));
assert(abs(body_height - unit_mm * round(body_height / unit_mm)) < 1e-9,
    str("Body height ", body_height, "mm is not a multiple of ", unit_mm, "mm."));

echo(str("Gridfinity: ", gridx, "x", gridy, "x", gridz, " -> body ", body_height, "mm = ",
    gridz, " x ", unit_mm, ", external ", bin_get_bounding_box(bin).z,
    "mm including the stacking lip"));

// Pocket footprint.
function pocket_length() = caliper_length + 2 * clearance;
function head_width() = caliper_jaw_external + caliper_beam_width
    + caliper_jaw_internal + 2 * clearance;
function channel_width() = caliper_beam_width + 2 * clearance;
function body_width() = caliper_body_below + caliper_beam_width
    + caliper_body_above + 2 * clearance;

// Beam centreline, chosen so the widest part of the caliper - the jaw bay - is centred
// across the bin.
function beam_y() = caliper_jaw_external + caliper_beam_width / 2 - head_width() / 2
    + clearance;

// Depths. A lite base grows the infill downwards by whatever the base gives up, so the
// usable pocket depth is simply the infill height; its top face does not move.
function infill_top_z() = base_thickness + infill.z;
function max_depth() = infill.z;
function deep() = deep_depth > 0 ? deep_depth : min(caliper_body_thickness, max_depth());
function channel_depth() = deep() - caliper_slider_back_step;

// Pocket floor, and the plane a stacked bin's base rests on (the bin body's top).
function floor_z() = infill_top_z() - deep();
function stack_plane_z() = height(gridz, 0, false);

// Stations along the length, measured from the jaw end of the pocket.
function jaw_x1() = pocket_length() / 2;
function jaw_x0() = jaw_x1() - caliper_jaw_length - 2 * clearance;
function body_x1() = jaw_x0() - caliper_body_gap;
function body_x0() = body_x1() - caliper_body_length - 2 * clearance;
function channel_x0() = -pocket_length() / 2;

echo(str("Infill: ", infill, "  bounding box: ", bin_get_bounding_box(bin)));
echo(str("Pocket: ", pocket_length(), " long, jaw bay ", head_width(),
    " wide, channel ", channel_width(), " wide"));
echo(str("Depths: body/jaws ", deep(), ", beam channel ", channel_depth()));

assert(pocket_length() <= infill.x, str("Caliper is longer than the bin interior: ",
    pocket_length(), " > ", infill.x));
assert(head_width() <= infill.y, str("Jaw bay is wider than the bin interior: ",
    head_width(), " > ", infill.y));
assert(deep() <= max_depth(), str("Pocket is deeper than the bin allows: ", deep(),
    " > ", max_depth(), ". Lower base_thickness or raise gridz."));
assert(channel_depth() > 0, "Slider back step is larger than the pocket depth.");
assert(body_x0() > channel_x0(), "No room left for the beam channel.");

// Supportless roof costs three layers on top of the nominal magnet hole depth.
magnet_roof_z = MAGNET_HOLE_DEPTH + 3 * LAYER_HEIGHT;
assert(!magnet_holes || floor_z() > magnet_roof_z,
    str("Magnet pockets break through the caliper pocket floor: floor at ", floor_z(),
        ", pocket roof at ", magnet_roof_z));

echo(str("Walls: ", (infill.x - pocket_length()) / 2, "mm at the ends, ",
    (infill.y - head_width()) / 2, "mm beside the jaw bay, ",
    floor_z(), "mm of floor under the body pocket"));
echo(str(magnet_holes
    ? str("Magnet pockets: ", 4 * (only_corners ? 4 : gridx * gridy),
        " (", MAGNET_HOLE_RADIUS * 2, " x ", MAGNET_HEIGHT, "mm), ",
        floor_z() - magnet_roof_z, "mm between a pocket roof and the caliper pocket floor")
    : "No magnet pockets"));

// A stacked bin's base rests on the bin body's top face. Anything proud of that fouls it.
caliper_top_z = floor_z() + caliper_body_thickness;
echo(str("Caliper top at ", caliper_top_z, "mm; a stacked bin sits at ", stack_plane_z(),
    "mm -> ", stack_plane_z() - caliper_top_z, "mm of clearance"));
assert(caliper_top_z <= stack_plane_z(),
    str("Caliper stands ", caliper_top_z - stack_plane_z(),
        "mm above the stacking plane; a bin placed on top would rest on it."));

// enable_guards=false puts the base inside the difference. Required: with a lowered
// base_thickness the base is a shell, and its internal cell walls otherwise stand 1.18mm
// above the pocket floor on a 42mm grid - the caliper would rest on those ridges rather than
// on the floor, undoing the clearance the lowered base bought. The cutter is inset several mm
// from the bin walls, so the base's outer profile and the stacking lip are untouched.
bin_render(bin, enable_guards = false) {
    caliper_pocket();
}

// ===== CONSTRUCTION ===== //

/**
 * @brief Rounded rectangle cross-section of the pocket.
 * @param x0,x1 Extent along the bin's length.
 * @param y0,y1 Extent across the bin's width.
 * @param r Corner radius, clamped so thin stations survive.
 * @details Grows a shrunken square rather than offset(r) offset(-r), which annihilates
 *          anything thinner than 2r.
 */
module station(x0, x1, y0, y1, r = 0, g = 0) {
    length = x1 - x0 + 2 * g;
    width = y1 - y0 + 2 * g;
    radius = min((r > 0 ? r : pocket_radius) + g, length / 2 - 0.001, width / 2 - 0.001);
    translate([x0 - g + radius, y0 - g + radius])
    offset(r = radius)
    square([length - 2 * radius, width - 2 * radius]);
}

module jaw_2d(g = 0) {
    station(jaw_x0(), jaw_x1(), -head_width() / 2, head_width() / 2, blend_radius, g);
}

module body_2d(g = 0) {
    y0 = beam_y() - caliper_beam_width / 2 - caliper_body_below - clearance;
    station(body_x0(), body_x1(), y0, y0 + body_width(), blend_radius, g);
}

// The channel-width cross-section, used as the thin end of each taper.
module channel_slice_2d(x0, x1, g = 0) {
    station(x0, x1, beam_y() - channel_width() / 2, beam_y() + channel_width() / 2, 0, g);
}

module channel_2d(g = 0) {
    channel_slice_2d(channel_x0(), body_x0() + blend_radius, g);
}

module scoop_2d(g = 0) {
    r = scoop_length / 2;
    // Sit the scoop midway along the bare stretch of beam.
    cx = (channel_x0() + body_x0()) / 2;
    hull()
    for (dy = [-1, 1])
    translate([cx, beam_y() + dy * (scoop_width / 2 - r)])
    circle(r = r + g);
}

/**
 * @brief One convex piece of the pocket outline, optionally grown by g on every side.
 * @details Every piece is convex - a rounded rectangle, or a hull of two of them - which is
 *          what lets the rim below be chamfered one hull at a time. Growing a hull of rounded
 *          rectangles is the same shape as hulling the grown rectangles, so the tapers chamfer
 *          correctly too.
 */
POCKET_PIECES = 4;

module pocket_piece_2d(i, g = 0) {
    if (i == 0) hull() {
        channel_slice_2d(body_x0() - caliper_body_gap, body_x0(), g);
        body_2d(g);
    }
    if (i == 1) hull() { body_2d(g); jaw_2d(g); }
    if (i == 2) channel_2d(g);
    if (i == 3) scoop_2d(g);
}

// Body and jaws, plus the tapers that join them to each other and to the channel.
module deep_2d() {
    pocket_piece_2d(0);
    pocket_piece_2d(1);
}

module extrude_down(depth) {
    // Overshoot keeps the cutter's floor clear of the protected base's top face when the
    // pocket bottoms out on it, avoiding coplanar surfaces.
    translate([0, 0, -depth])
    linear_extrude(depth + (depth >= max_depth() ? 0.5 : 0))
    children();
}

// Thickness of the slices hulled together to make a chamfer.
CHAMFER_SLICE = 0.01;

module caliper_pocket() {
    color("olive")
    union() {
        extrude_down(deep()) {
            deep_2d();
            scoop_2d();
        }

        extrude_down(channel_depth()) channel_2d();

        // 45 degree rim: each piece's outline at the bottom of the chamfer, hulled to the same
        // outline grown by the chamfer at the top. One hull per piece, never one hull over
        // their union - that would bridge across the concave junctions between the jaw bay,
        // the body pocket and the scoop and fill them in. Extruding a single grown outline,
        // which is what this used to do, leaves a square step instead of a taper.
        for (i = [0 : POCKET_PIECES - 1])
        hull() {
            translate([0, 0, -chamfer])
            linear_extrude(CHAMFER_SLICE)
            pocket_piece_2d(i);

            translate([0, 0, -CHAMFER_SLICE])
            linear_extrude(CHAMFER_SLICE)
            pocket_piece_2d(i, chamfer);
        }
    }
}
