// Gridfinity 6x5 holder for an iFixit Manta Driver Kit (112-bit), stripped out of its case:
// the case's top lying flat in the bottom of the pocket, the bit tray sitting on top of it,
// bits standing proud. The case bottom is thrown away; the pocket is the case bottom.
//
// 6 units is the binding constraint and it is a plate constraint, not a fit constraint: 251.5mm
// against the X1C's 255. 5 units the other way is what a 177mm-deep tray needs and is the widest
// bin in this repo by a long way - 251.5 x 209.5 is most of a plate and most of a day.
//
// 8u, and the whole height design is one measurement: 51.4mm, bottom of the case top to the tip
// of the tallest bit, measured off the kit. The pocket floor is the base's own top face at 7mm,
// which is the lowest a floor goes without thinning the base to a shell, so the contents finish
// at 58.4 against an 8u rim of 59.55 - 1.15mm inside it - and the whole thing is 66.35mm on the
// screw-together plate, level with every other stack here.
//
//   That margin is 1.15mm and it is the only thing standing between this and a 9u bin that
//   overruns the drawer by 7mm, so it is asserted rather than assumed. An earlier draft of this
//   file had 56mm of contents (19 + 21 + 16, one donor figure and two estimates) and went to 9u
//   for it. The 51.4 is measured; the 56 was arithmetic on numbers nobody had a caliper on.
//
// Nothing stacks on this: the contents stand 2.4mm over the 56mm stacking plane. That costs
// nothing, because 8 units is the entire drawer budget and this bin is all 8 of them.
//
// The floor bottoms out on the base's top face, so the cut runs past it and `bin_render`'s
// guards put the base back. That is the deepest a pocket goes over a solid base, and it is 4mm
// clear of the magnet pockets' supportless roofs.
//
// ONE POCKET, NOT TWO. The donor slides the case top in through a slot in the long face and
// seats the bit tray on its roof. That roof is a 217.5 x 16.75 x 32mm bar carried at its two
// ends only - a 217mm bridge, printed base-down, with the supports to remove afterwards
// reachable only through a 19 x 177mm slot. Dropping the slot costs the ability to pull the top
// without lifting the tray, which is a thing nobody does, and buys a pocket that prints with no
// supports at all. The top lies on the floor, the tray lies on the top, and the finger scallops
// reach past both.
//
// The scallops are the other thing the donor does not have. A tray that fills 217.5 x 177 of a
// 217.5 x 177 pocket has no edge to get hold of and no gap to reach into, so the pocket grows
// two R22 bites into the long walls at mid-length, 10mm past the pocket face and running the
// full depth. Thumb one side, fingers the other, pinch the tray's flank, lift. Full depth rather
// than down to the tray's seat because the same scallop then reaches the case top too, and a
// scallop that stops short would leave the top as unreachable as the tray was.
//
// 10mm of bite is what the wall affords, not what a finger would prefer. The wall is 15.3mm
// below the stacking lip but only 13.65 at the lip, the lip protruding 2.6mm inward against a
// 0.95mm wall, so the binding number is 13.65 - 10 = 3.65mm of material at the mouth. That is
// the assert. 12mm of bite leaves 1.65 and is not a wall.
//
// THE FOOTPRINT IS THE ONE NUMBER NOBODY MEASURED. It is the donor's: "iFixit Manta Gridfinity",
// a 6x5x9u SolidWorks solid, whose cavity reads 217.5 x 177.0 x 19.0 for the top (floor at
// z=12) and 217.5 x 176.0 for the tray above it, R6 internal corners, 17.0/16.25mm walls. The
// pocket here is the larger of the two, which contains both. iFixit gives the case as
// 215.9 x 177.8 x 38.1 (8.5 x 7 x 1.5"), which is the same part plus its own walls - so the
// long axis has 1.6mm of room and the short axis is 0.8mm SHORT of the published figure. Both
// published figures are round inches and so are nominal, but that is an argument, not a
// measurement. Print ifixit-manta-fit-test.scad first; it is twenty minutes against eleven
// hours.
//
// Render:
//   openscad -o ifixit-manta-tray-6x5x8u-251.5x209.5x59.5mm.stl ifixit-manta-tray.scad

include <../gridfinity-rebuilt-openscad/src/core/standard.scad>
use <../gridfinity-rebuilt-openscad/src/core/bin.scad>
use <../gridfinity-rebuilt-openscad/src/core/gridfinity-rebuilt-holes.scad>
use <../gridfinity-rebuilt-openscad/src/core/gridfinity-rebuilt-utility.scad>

$fn = 128;

/* [Bin] */
gridx = 6;
gridy = 5;
// 8u: the whole drawer budget, 6.8 + 7 x 8 + 3.55 = 66.35mm. 51.4mm of contents over a 7mm
// floor finishes 1.15mm inside the rim, which is what makes 8u possible at all.
gridz = 8;

// Ø6.5 x 2mm magnet pockets in the base, with crush ribs, an insertion chamfer, and the
// supportless roof so they print without bridging.
magnet_holes = true;
screw_holes = false;
// Only put holes in the four corner bases instead of all thirty.
only_corners = false;
// Standard solid base. The pocket bottoms out on its top face; there is no need to thin it,
// and thinning it would put the base's internal cell walls through the pocket floor.
base_thickness = BASE_HEIGHT;

/* [Pocket] */
// Donor cavity, larger of its two levels. Contains the case top (217.5 x 177) and the bit
// tray (217.5 x 176) both. NOT MEASURED - see the header, and print the fit test.
pocket_length = 217.5;
pocket_width = 177.0;
// Donor's internal corner radius.
pocket_radius = 6;
// Lead-in chamfer around the top of the pocket.
chamfer = 1;

/* [Contents] */
// Measured off the kit: bottom of the case top to the tip of the tallest bit, everything that
// goes in the pocket, in one number. This is what decides gridz.
contents_height = 51.4;
// Case top, lying flat on the floor. The donor's slot height, not measured, and used only to
// report where the bit tray ends up sitting - nothing is cut for it.
top_height = 19.0;

/* [Fit] */
// Finger scallops in the long walls, to pinch a tray that fills the pocket.
finger_pockets = true;
finger_radius = 22;
// How far a scallop eats into the wall beside the pocket. 10 leaves 3.65mm at the mouth, which
// is the thinnest point; see the header.
finger_bite = 10;
// Material that has to survive beside a scallop, measured at the stacking lip.
finger_min_wall = 3;

// Screw-together baseplate, for the drawer arithmetic in the echoes. See ../README.md.
PLATE_MM = 6.8;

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
bb = bin_get_bounding_box(bin);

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

// The plate constraint the whole design is built around.
PLATE_LIMIT_MM = 255;
assert(bb.x <= PLATE_LIMIT_MM && bb.y <= PLATE_LIMIT_MM,
    str("Bin is ", bb.x, " x ", bb.y, "mm, past the ", PLATE_LIMIT_MM,
        "mm plate. 6 units is the most that fits."));

echo(str("Gridfinity: ", gridx, "x", gridy, "x", gridz, " -> body ", body_height, "mm = ",
    gridz, " x ", unit_mm, ", external ", bb, " including the stacking lip"));
echo(str("Suggested filename: ifixit-manta-tray-", gridx, "x", gridy, "x", gridz, "u-",
    bb.x, "x", bb.y, "x", bb.z, "mm.stl"));

// ===== LAYOUT ===== //
// The cutter is a child of bin_render, so it is placed at the top of the infill: z = 0 is the
// infill's top face and the pocket is modelled downwards.
//
// THE MOUTH IS NARROWER THAN THE INTERIOR. The stacking lip protrudes STACKING_LIP_SIZE.x
// (2.6mm) inward from the bin's outer surface while the wall at infill level is only 0.95mm,
// so the lip overhangs the interior by the difference on every side. What a scallop has to
// leave standing is measured there, not at the infill.
wall_mm = (bb.x - infill.x) / 2;
lip_inset = max(0, STACKING_LIP_SIZE.x - wall_mm);
mouth_x = infill.x - 2 * lip_inset;
mouth_y = infill.y - 2 * lip_inset;

// The pocket takes the whole infill: its floor is the base's top face, which is as deep as a
// pocket goes over a solid base.
pocket_floor = base_thickness;
infill_top_z = base_thickness + infill.z;
depth = infill_top_z - pocket_floor;
stack_plane_z = body_height;
rim_z = bb.z;

// Wall left beside the pocket, at the infill and at the tighter mouth.
side_wall_infill = (infill.y - pocket_width) / 2;
side_wall_mouth = (mouth_y - pocket_width) / 2;
end_wall_mouth = (mouth_x - pocket_length) / 2;
// Half-width of a scallop's opening where it breaks into the pocket wall.
finger_half_span = sqrt(max(0, pow(finger_radius, 2) - pow(finger_radius - finger_bite, 2)));

// Supportless roof costs three layers on top of the nominal magnet hole depth.
magnet_roof_z = MAGNET_HOLE_DEPTH + 3 * LAYER_HEIGHT;

tray_seat_z = pocket_floor + top_height;
contents_top_z = pocket_floor + contents_height;

echo(str("Infill: ", infill, ", reachable mouth ", mouth_x, " x ", mouth_y,
    ", cutter datum its top face"));
echo(str("Pocket: ", pocket_length, " x ", pocket_width, " x ", depth,
    " deep, floor at ", pocket_floor, "mm (the base's top face), R", pocket_radius, " corners"));
echo(str("Walls: ", end_wall_mouth, "mm at the ends and ", side_wall_mouth,
    "mm at the sides measured at the lip (", (mouth_x - pocket_length) / 2, " / ",
    side_wall_infill, "mm at the infill), ", pocket_floor, "mm of floor"));

echo(str("Contents: ", contents_height, "mm measured, standing on a ", pocket_floor,
    "mm floor -> top at ", contents_top_z, "mm. Bit tray seats at ", tray_seat_z,
    "mm on a ", top_height, "mm case top (donor figure, reported only)."));
echo(str("Against the bin: ", rim_z - contents_top_z, "mm under the rim at ", rim_z, ", ",
    contents_top_z - infill_top_z, "mm over the pocket mouth at ", infill_top_z,
    " (clear - the pocket is far inside the lip), ", contents_top_z - stack_plane_z,
    "mm over the stacking plane at ", stack_plane_z));
echo(str(contents_top_z <= stack_plane_z
    ? str("Contents clear the stacking plane by ", stack_plane_z - contents_top_z,
        "mm: this bin stacks.")
    : str("Contents stand ", contents_top_z - stack_plane_z,
        "mm over the stacking plane. Nothing stacks on this bin - which costs nothing, ",
        gridz, " units being the whole drawer budget.")));
echo(str("Drawer: ", PLATE_MM, "mm screw-together plate + ", rim_z, " = ", PLATE_MM + rim_z,
    "mm, everything inside the rim."));

echo(str(finger_pockets
    ? str("Scallops: 2 x R", finger_radius, " biting ", finger_bite, "mm into the long walls, ",
        2 * finger_half_span, "mm across at the pocket face, full ", depth,
        "mm depth; ", side_wall_mouth - finger_bite, "mm of wall left at the lip")
    : "No finger scallops - nothing to grip the tray by"));
echo(str(magnet_holes
    ? str("Magnet pockets: ", 4 * (only_corners ? 4 : gridx * gridy),
        " (", MAGNET_HOLE_RADIUS * 2, " x ", MAGNET_HEIGHT, "mm), ", pocket_floor - magnet_roof_z,
        "mm between a pocket roof and the pocket floor")
    : "No magnet pockets"));

// ===== ASSERTS ===== //

assert(pocket_length <= mouth_x, str("Pocket is longer than the reachable mouth: ",
    pocket_length, " > ", mouth_x, ". Raise gridx."));
assert(pocket_width <= mouth_y, str("Pocket is wider than the reachable mouth: ",
    pocket_width, " > ", mouth_y, ". Raise gridy."));

// The one that decides gridz, and the whole reason this bin is 8u rather than 9u. 1.15mm.
assert(contents_top_z <= rim_z,
    str("Contents finish at ", contents_top_z, "mm, past the ", rim_z, "mm rim by ",
        contents_top_z - rim_z, ". At a ", pocket_floor, "mm floor, ", gridz,
        " units holds ", rim_z - pocket_floor, "mm; ", contents_height, " needs gridz = ",
        ceil((pocket_floor + contents_height - (bb.z - body_height)) / unit_mm),
        ". Note gridz 9 overruns the ~67mm drawer."));

assert(!magnet_holes || pocket_floor > magnet_roof_z,
    str("Magnet pockets break through the pocket floor: floor at ", pocket_floor,
        ", pocket roof at ", magnet_roof_z));

// The scallop is cut into the thinnest part of the wall, which is at the lip, not at the infill.
assert(!finger_pockets || finger_bite <= side_wall_mouth - finger_min_wall,
    str("Scallops would leave ", side_wall_mouth - finger_bite, "mm of wall at the lip, under ",
        finger_min_wall, "mm. The wall is ", side_wall_mouth,
        "mm there against ", side_wall_infill, "mm at the infill; the lip is what binds."));
assert(!finger_pockets || finger_bite < finger_radius,
    str("Bite ", finger_bite, "mm is past the R", finger_radius,
        " scallop's own axis; it would no longer meet the wall as a curve."));
assert(!finger_pockets || 2 * finger_half_span + 2 * pocket_radius <= pocket_length,
    str("A scallop opens ", 2 * finger_half_span, "mm into a ", pocket_length,
        "mm face that already spends ", 2 * pocket_radius, "mm on corners."));

// Guards on: the pocket bottoms out on the base's top face, so there are no hollow cells or
// internal cell walls to cut through - the cut overshoots and the guards restore the base.
bin_render(bin) {
    pocket();
}

// ===== CONSTRUCTION ===== //

// Thickness of the slices hulled together to make a chamfer.
CHAMFER_SLICE = 0.01;
// The cut overshoots the base, so its floor is never coplanar with the base's top face; the
// guards restore it.
OVERCUT = 0.5;

/**
 * @brief Rounded rectangle, grown from a shrunken square so that a radius larger than half the
 *        side cannot annihilate it.
 */
module rounded_rect(size, radius) {
    r = min(radius, size.x / 2 - 0.001, size.y / 2 - 0.001);
    translate([-size.x / 2 + r, -size.y / 2 + r])
    offset(r = r)
    square([size.x - 2 * r, size.y - 2 * r]);
}

module pocket_2d(grow = 0) {
    offset(r = grow)
    rounded_rect([pocket_length, pocket_width], pocket_radius);
}

/**
 * @brief One scallop in a long wall, placed so it breaks finger_bite past the pocket's face.
 */
module finger_one_2d(side, grow = 0) {
    translate([0, side * (pocket_width / 2 + finger_bite - finger_radius)])
    circle(r = finger_radius + grow);
}

/**
 * @brief 45 degree rim on a single convex outline: the outline at the bottom of the chamfer,
 *        hulled to the same outline grown by the chamfer at the top.
 * @details One hull per outline, never one hull over their union - hulling the union would
 *          bridge straight across the concave junctions where a scallop meets the pocket and
 *          fill them in. Unioning separately chamfered pieces leaves a crease at those
 *          junctions, which is what chamfering a union should look like.
 */
module chamfer_rim(c) {
    hull() {
        translate([0, 0, -c]) linear_extrude(CHAMFER_SLICE) children(0);
        translate([0, 0, -CHAMFER_SLICE]) linear_extrude(CHAMFER_SLICE) children(1);
    }
}

/**
 * @brief The whole cavity: one plain box for the case top and the bit tray stacked in it, plus
 *        the two scallops, cut to full depth so they reach the top as well as the tray.
 */
module pocket() {
    color("olive")
    union() {
        translate([0, 0, -depth - OVERCUT])
        linear_extrude(depth + OVERCUT)
        union() {
            pocket_2d();
            if (finger_pockets) for (side = [-1, 1]) finger_one_2d(side);
        }

        chamfer_rim(chamfer) { pocket_2d(); pocket_2d(chamfer); }

        if (finger_pockets)
        for (side = [-1, 1])
        chamfer_rim(chamfer) { finger_one_2d(side); finger_one_2d(side, chamfer); }
    }
}
