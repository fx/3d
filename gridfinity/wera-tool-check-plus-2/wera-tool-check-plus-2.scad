// Gridfinity 5x3 holder for a Wera Tool-Check PLUS 2 (part 05049056001), stored in its case.
//
// 5u, so the 22.5mm case sits fully below the plane a stacked bin rests on, over a solid
// floor. Finger pockets in the long walls give somewhere to grip it, since a flush case has
// nothing to grab.
//
// 5u rather than 4u because at 4u the pocket has to reach so deep that only ~0.8mm of material
// is left above the base's hollow region, which is both fragile and enough to make CGAL emit a
// corrupt mesh (three base cells came out with no floor at all). 5u leaves an 11.3mm solid
// floor with a standard base - no lowered base_thickness, no guard disabling, no slivers. The
// donor model picked 5u for the same reason. At 3u the case stands ~7mm proud and nothing can
// stack on it.
//
// Case dimensions:
//   width, height   measured by hand (85mm at the widest, just under 23mm thick)
//   length          from a third-party model, not measured: JuKoDa03's "Wera Toolcheck Plus
//                   Gridfinity", printables.com/model/1638487. Its pocket is 183 x 85 x 20
//                   deep in a 5x3 5u bin. A 150mm caliper cannot span a ~180mm case, which is
//                   why the hand-measured length (~160-170) reads short; the donor's 183 is
//                   the figure used. CC-BY-NC-SA, so keep any derivative non-commercial.
//
// Render: openscad -o wera-tool-check-plus-2.stl wera-tool-check-plus-2.scad

include <../gridfinity-rebuilt-openscad/src/core/standard.scad>
use <../gridfinity-rebuilt-openscad/src/core/bin.scad>
use <../gridfinity-rebuilt-openscad/src/core/gridfinity-rebuilt-holes.scad>
use <../gridfinity-rebuilt-openscad/src/core/gridfinity-rebuilt-utility.scad>

$fn = 128;

/* [Bin] */
gridx = 5;
gridy = 3;
// 5u swallows the 22.5mm case over a solid floor and stays stackable.
gridz = 5;

// Ø6.5 x 2mm magnet pockets in the base, with crush ribs, an insertion chamfer, and the
// supportless roof so they print without bridging.
magnet_holes = true;
screw_holes = false;
// Only put holes in the four corner bases instead of all fifteen.
only_corners = false;
// Standard solid base. At 5u there is no need to lower this to buy pocket depth, which is
// what makes the floor solid all the way down and lets the guards stay on.
base_thickness = BASE_HEIGHT;

/* [Case] */
// Donor model's pocket is 183 x 85; these plus clearance reproduce it.
case_length = 182;
case_width = 84;
// Measured just under 23mm.
case_height = 22.5;
// Moulded corners. Estimated - the donor's pocket is square-cornered.
case_corner_radius = 6;

/* [Fit] */
// Added around the case on every side.
clearance = 0.5;
// Pocket depth. 0 = as deep as the bin allows while keeping a floor over the magnet pockets.
pocket_depth_override = 0;
// Minimum floor left under the pocket. Not binding at 5u, where the case fits with 11.3mm to
// spare; it only kicks in if gridz is lowered. Keep it clear of the magnet pockets, whose
// supportless roof reaches 3mm, and of base_thickness - a thin sliver over either is what
// produced a corrupt mesh at 4u.
min_floor = 4.8;
// Finger pockets in the long walls, to lift a flush case out.
finger_pockets = true;
finger_radius = 18;
// How far a finger pocket eats into the wall beside the case.
finger_bite = 7;
// Lead-in chamfer around the top of the pocket.
chamfer = 1;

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

function pocket_length() = case_length + 2 * clearance;
function pocket_width() = case_width + 2 * clearance;

function infill_top_z() = base_thickness + infill.z;
// Deepest pocket that still leaves min_floor beneath it.
function max_depth() = infill.z - max(0, min_floor - (infill_top_z() - infill.z));
function depth() = pocket_depth_override > 0 ? pocket_depth_override
    : min(case_height, infill_top_z() - min_floor);
function floor_z() = infill_top_z() - depth();
function stack_plane_z() = height(gridz, 0, false);

// Supportless roof costs three layers on top of the nominal magnet hole depth.
magnet_roof_z = MAGNET_HOLE_DEPTH + 3 * LAYER_HEIGHT;
case_top_z = floor_z() + case_height;
rim_z = bin_get_bounding_box(bin).z;

echo(str("Infill: ", infill, "  bounding box: ", bin_get_bounding_box(bin)));
echo(str("Pocket: ", pocket_length(), " x ", pocket_width(), " x ", depth(), " deep"));

assert(pocket_length() <= infill.x, str("Case is longer than the bin interior: ",
    pocket_length(), " > ", infill.x));
assert(pocket_width() <= infill.y, str("Case is wider than the bin interior: ",
    pocket_width(), " > ", infill.y));
assert(depth() <= infill.z, str("Pocket is deeper than the bin allows: ", depth(),
    " > ", infill.z, ". Lower base_thickness or raise gridz."));
assert(!magnet_holes || floor_z() > magnet_roof_z,
    str("Magnet pockets break through the pocket floor: floor at ", floor_z(),
        ", pocket roof at ", magnet_roof_z));

echo(str("Walls: ", (infill.x - pocket_length()) / 2, "mm at the ends, ",
    (infill.y - pocket_width()) / 2, "mm at the sides, ", floor_z(), "mm of floor"));
echo(str(magnet_holes
    ? str("Magnet pockets: ", 4 * (only_corners ? 4 : gridx * gridy),
        " (", MAGNET_HOLE_RADIUS * 2, " x ", MAGNET_HEIGHT, "mm), ",
        floor_z() - magnet_roof_z, "mm between a pocket roof and the pocket floor")
    : "No magnet pockets"));

echo(str("Case captured ", depth(), " of ", case_height, "mm; top at ", case_top_z,
    "mm, infill top ", infill_top_z(), "mm, rim ", rim_z, "mm"));
echo(str("Case top at ", case_top_z, "mm; a stacked bin sits at ", stack_plane_z(),
    "mm -> ", stack_plane_z() - case_top_z, "mm of clearance"));

// The point of 4u is stackability, so this is a hard failure rather than a warning.
assert(case_top_z <= stack_plane_z(),
    str("Case stands ", case_top_z - stack_plane_z(),
        "mm above the stacking plane; a bin placed on top would rest on it. Raise gridz or ",
        "lower min_floor."));

assert(!finger_pockets || finger_bite < (infill.y - pocket_width()) / 2,
    str("Finger pockets would cut through the side wall: bite ", finger_bite,
        " into ", (infill.y - pocket_width()) / 2, "mm of wall"));

// Guards on, unlike the caliper holder: with a standard base_thickness the pocket never
// reaches the base, so there are no hollow cells or internal cell walls to cut through.
bin_render(bin) {
    case_pocket();
}

// ===== CONSTRUCTION ===== //

/**
 * @brief Rounded rectangle, grown from a shrunken square so that a radius larger than half
 *        the side cannot annihilate it.
 */
module rounded_rect(size, radius) {
    r = min(radius, size.x / 2 - 0.001, size.y / 2 - 0.001);
    translate([-size.x / 2 + r, -size.y / 2 + r])
    offset(r = r)
    square([size.x - 2 * r, size.y - 2 * r]);
}

module case_2d(grow = 0) {
    offset(r = grow)
    rounded_rect([pocket_length(), pocket_width()], case_corner_radius + clearance);
}

/**
 * @brief One of the pockets in the long walls, giving somewhere to grip a case that sits flush.
 */
module finger_one_2d(side, grow = 0) {
    translate([0, side * (pocket_width() / 2 + finger_bite - finger_radius)])
    circle(r = finger_radius + grow);
}

module finger_2d() {
    if (finger_pockets) for (side = [-1, 1]) finger_one_2d(side);
}

// Thickness of the slices hulled together to make a chamfer.
CHAMFER_SLICE = 0.01;

/**
 * @brief 45 degree rim on a single convex outline: the outline at the bottom of the chamfer,
 *        hulled to the same outline grown by the chamfer at the top.
 * @details One hull per outline, never one hull over their union - hulling the union would
 *          bridge straight across the concave junctions where the finger pockets meet the case
 *          pocket and fill them in. Unioning separately chamfered pieces leaves a crease at
 *          those junctions, which is what chamfering a union should look like.
 */
module chamfer_rim(c) {
    hull() {
        translate([0, 0, -c]) linear_extrude(CHAMFER_SLICE) children(0);
        translate([0, 0, -CHAMFER_SLICE]) linear_extrude(CHAMFER_SLICE) children(1);
    }
}

module case_pocket() {
    color("olive")
    union() {
        translate([0, 0, -depth()])
        linear_extrude(depth())
        union() {
            case_2d();
            finger_2d();
        }

        // Lead-in chamfer, so the case drops in without catching. A true taper rather than the
        // single square step a grown outline extruded on its own leaves behind.
        chamfer_rim(chamfer) { case_2d(); case_2d(chamfer); }

        if (finger_pockets)
        for (side = [-1, 1])
        chamfer_rim(chamfer) { finger_one_2d(side); finger_one_2d(side, chamfer); }
    }
}
