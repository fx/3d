// Gridfinity 4x3 tray for two Fanttik Nex S1-sized capsules: plain round tubes, ~153mm long
// and Ø35, lying side by side down the length of the bin, over a bank of 1/4" hex bit sockets.
//
// 8u, which is the whole drawer budget: 6.8mm screw-together plate + 7 x 8 + 3.55mm of lip =
// 66.35mm, level with every other stack here. 7u is the shortest height that contains the
// capsule - interior 7 x 7 - 7 base - 1.2 lip support = 40.8mm against Ø35 - and it is 7mm
// lower, but the unit it saves cannot be spent: nothing gridfinity is 1 unit tall, so the
// choice is 7mm of air inside the tray or 7.65mm of air above it. 6u is not on offer at all.
// Its interior is 33.8mm, and buying the last 1.2mm means thinning the base to a shell, turning
// the guards off so its internal cell walls do not stand proud of the pocket floor, and then
// living with exactly 0mm of headroom over a diameter that was given rather than measured.
//
// At 8u the crown sits at 42mm against an infill top of 54.8, a stacking plane of 56 and a rim
// of 59.55: 12.8mm of slack on that Ø35 figure, and the tray still stacks.
//
// The lanes are cylindrical troughs, Ø36 for a Ø35 tube, cut into an 18mm block that fills the
// bottom of the pocket. The trough's axis is at the block's top face, so each capsule nests
// over its whole lower surface and is wrapped to 0.5mm past its own equator - it cannot shift
// in any direction but straight up, and straight up is clear because the trough is the larger
// radius of the two. Troughs run the full length of the mouth: nothing is gained by walling
// them in to the capsule's own length, and a few mm of end play costs nothing.
//
// GETTING A CAPSULE BACK OUT is what the cradle costs, and it is bought back in one place
// rather than everywhere. Material that cradles a tube below its equator is also material
// between your fingers and the tube below its equator; there is no shape that is both. So the
// block is broken clean through over 60mm at mid-length, and there the gaps beside each capsule
// run to the floor: 16.6mm on the outer flank, 17.1mm between the two, both past the ~15mm a
// finger needs. Thumb one side, finger the other, pinch across the widest point, lift straight
// out. Everywhere else the capsule is held.
//
// That the three gaps exist at all is the other sum worth keeping:
//
//   Two lanes at 35 + 2 x 0.5 clearance take 72mm of the 120.3mm the mouth actually offers,
//   leaving 16.1mm in each of three gaps - outer flank, between, outer flank. At Ø43.1 the same
//   sum gives 10.7mm per gap and no length of bin wins it back, the mouth being 120.3mm whether
//   the bin is 4 units long or 6. That is the assert that decides whether this layout is
//   possible at all.
//
// The block's top faces are otherwise dead area, so they carry hex sockets for 1/4" insert
// bits: three strips - one between the capsules, one outboard of each - broken by the same
// 60mm hole, giving six runs. Sockets are 15mm into an 18mm block, so a 25mm bit stands 10mm
// proud at 35mm, which is still 7mm below the capsule's crown and 14mm below the stacking
// plane; the bits change nothing about the tray's height or its stacking. The hexes lie flats-
// across-the-strip, because across corners is 8.08mm against 7.0 across flats and the middle
// strip is only 12.1mm wide - the orientation is what buys the wall.
//
// Capsule dimensions are as given, not measured here: ~153mm long, Ø35. Bits are the standard
// 25mm insert size, 6.35 across the flats, with the C-ring groove 8mm from the back - that
// groove is recorded but not used, since a printed detent would have to be a ~0.3mm bump and
// would make a bit fight its way in and out.
//
// Render:
//   openscad -o fanttik-nex-s1-tray-4x3x8u-167.5x125.5x59.5mm.stl fanttik-nex-s1-tray.scad

include <../gridfinity-rebuilt-openscad/src/core/standard.scad>
use <../gridfinity-rebuilt-openscad/src/core/bin.scad>
use <../gridfinity-rebuilt-openscad/src/core/gridfinity-rebuilt-holes.scad>
use <../gridfinity-rebuilt-openscad/src/core/gridfinity-rebuilt-utility.scad>

$fn = 128;

/* [Bin] */
gridx = 4;
gridy = 3;
// 8u: the full 8-unit drawer budget, 66.35mm on the screw-together plate. 7u also contains the
// capsule and is 7mm shorter, but nothing is 1 unit tall to fill the gap. See the header.
gridz = 8;

// Ø6.5 x 2mm magnet pockets in the base, with crush ribs, an insertion chamfer, and the
// supportless roof so they print without bridging.
magnet_holes = true;
screw_holes = false;
// Only put holes in the four corner bases instead of all twelve.
only_corners = false;
// Standard solid base. The pocket bottoms out on its top face, 4mm above the magnet roofs.
base_thickness = BASE_HEIGHT;

/* [Capsules] */
// Fanttik Nex S1 screwdriver capsule and its companion tube. Both as given, not measured.
capsule_diameter = 35;
capsule_length = 153;

/* [Bits] */
// 1/4" hex insert bits, standing in the block's top faces.
bits = true;
// Across the flats. 6.35 is the standard 1/4" size.
bit_across_flats = 6.35;
bit_length = 25;
// Added to the across-flats size. Generous on purpose: a socket a bit will not drop into is
// worse than one it rattles in.
bit_clearance = 0.65;
// Socket depth. What is left of the block under it is its floor.
bit_depth = 15;
// Minimum material around a socket, and what sets how many fit in a run.
bit_wall = 2.5;
// Lead-in around the mouth of a socket.
bit_chamfer = 0.5;

/* [Fit] */
// Per side, across the diameter. Also the difference between the trough radius and the tube's.
clearance = 0.5;
// Height of the block the troughs are cut into, which is how far up a capsule is wrapped.
// 0 = up to the trough's axis, i.e. a full half-cylinder, the deepest that still lifts out.
cradle_height = 0;
// 45 degree lead-in around the mouth of each trough.
cradle_chamfer = 2;
// Length of block removed at mid-length. The only place a finger reaches a capsule's flank,
// so it has to take two of them.
cradle_gap = 60;
// Clear space a finger needs beside a capsule.
finger_min = 15;
// Lead-in chamfer around the top of the pocket.
chamfer = 1;
pocket_radius = 2;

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

echo(str("Gridfinity: ", gridx, "x", gridy, "x", gridz, " -> body ", body_height, "mm = ",
    gridz, " x ", unit_mm, ", external ", bb, " including the stacking lip"));
echo(str("Suggested filename: fanttik-nex-s1-tray-", gridx, "x", gridy, "x", gridz, "u-",
    bb.x, "x", bb.y, "x", bb.z, "mm.stl"));

// ===== LAYOUT ===== //
// The cutter is a child of bin_render, so it is placed at the top of the infill: z = 0 is the
// infill's top face and the pocket is modelled downwards.
//
// THE MOUTH IS NARROWER THAN THE INTERIOR. The stacking lip protrudes STACKING_LIP_SIZE.x
// (2.6mm) inward from the bin's outer surface while the wall at infill level is only 0.95mm,
// so the lip overhangs the interior by the difference on every side, and bin_render unions the
// wall on after the cutter has been differenced. Laying the lanes out against the infill would
// hand back 3.3mm of width that nothing can actually be lowered through, which here is a fifth
// of a finger gap.
wall_mm = (bb.x - infill.x) / 2;
lip_inset = max(0, STACKING_LIP_SIZE.x - wall_mm);
ix = infill.x - 2 * lip_inset;
iy = infill.y - 2 * lip_inset;
iz = infill.z;

lane_r = capsule_diameter / 2 + clearance;
lane_w = 2 * lane_r;
// The full mouth. Walling the troughs in to the capsule's own length would buy a snug fit
// nobody asked for at the price of a non-standard end wall; the ends are the bin's own.
lane_l = ix;
end_play = lane_l - capsule_length;
// Whatever the two lanes leave, shared equally between the two outer gaps and the middle one.
gap_w = (iy - 2 * lane_w) / 3;
lane_cy = iy / 2 - gap_w - lane_r;

// A trough deeper than its own axis would wrap over the capsule; the axis is the limit.
cradle_h = cradle_height > 0 ? cradle_height : lane_r;
// Half-width of the trough's mouth, and how far round the tube the cradle reaches.
rim_hw = sqrt(max(0, lane_r * lane_r - pow(lane_r - cradle_h, 2)));
wrap_deg = asin(min(1, rim_hw / lane_r));

floor_z = base_thickness;
capsule_top_z = floor_z + capsule_diameter;
stack_plane_z = body_height;
equator_z = floor_z + capsule_diameter / 2;
cradle_top_z = floor_z + cradle_h;
// Clear space beside a capsule at the break, where the block is gone: the gap plus whatever
// the trough wall would have taken.
outer_reach = gap_w + clearance;
middle_reach = gap_w + 2 * clearance;
// Supportless roof costs three layers on top of the nominal magnet hole depth.
magnet_roof_z = MAGNET_HOLE_DEPTH + 3 * LAYER_HEIGHT;

// The three flat strips of block top, and how many sockets fit in a run of one.
strip_mid_w = 2 * (lane_cy - rim_hw - cradle_chamfer);
strip_out_w = iy / 2 - (lane_cy + rim_hw + cradle_chamfer);
strip_out_cy = iy / 2 - strip_out_w / 2;
bit_af = bit_across_flats + bit_clearance;
// A hexagon's corners stand 2/sqrt(3) further out than its flats. Laid flats-across-the-strip,
// this is the dimension that governs how many fit along a run.
bit_ac = bit_af * 2 / sqrt(3);
run_len = (lane_l - cradle_gap) / 2;
bit_n = bits ? floor((run_len - bit_wall) / (bit_ac + bit_wall)) : 0;
// Leftover shared out between all the walls of a run rather than dumped at one end.
bit_margin = bit_n > 0 ? (run_len - bit_n * bit_ac) / (bit_n + 1) : 0;
bit_pitch = bit_ac + bit_margin;
bit_proud = bit_length - bit_depth;
bit_top_z = cradle_top_z + bit_proud;

echo(str("Infill: ", infill, ", reachable mouth ", ix, " x ", iy, ", cutter datum its top face"));
echo(str("Troughs: 2 of Ø", lane_w, " x ", lane_l, " (the whole mouth), axes at y = +/-",
    lane_cy, ", z = ", floor_z + lane_r, "mm; capsule has ", end_play, "mm of end play"));
echo(str("Cradle: ", cradle_h, "mm block, trough mouth ", 2 * rim_hw, "mm wide, wrapping ",
    wrap_deg, " degrees of the tube to ", cradle_top_z, "mm - ", cradle_top_z - equator_z,
    "mm past its equator at ", equator_z, "mm"));
echo(str("Capsule: Ø", capsule_diameter, " x ", capsule_length, ", resting at ", floor_z,
    "mm, crown at ", capsule_top_z, "mm"));
echo(str("Contained: crown is ", floor_z + iz - capsule_top_z, "mm below the infill top, ",
    stack_plane_z - capsule_top_z, "mm below the stacking plane, ", bb.z - capsule_top_z,
    "mm below the rim"));
echo(str("Grip: ", cradle_gap, "mm break at mid-length, gaps to the floor of ", outer_reach,
    "mm on the outer flank and ", middle_reach, "mm between the two"));
echo(str(bits
    ? str("Bits: ", 6 * bit_n, " sockets (3 strips x 2 runs of ", bit_n, "), ", bit_af,
        " across flats / ", bit_ac, " across corners, ", bit_depth, "mm deep over a ",
        cradle_h - bit_depth, "mm floor, at ", bit_pitch, "mm pitch")
    : "No bit sockets"));
echo(str(bits
    ? str("Bit walls: ", (strip_mid_w - bit_af) / 2, "mm each side in the ", strip_mid_w,
        "mm middle strip, ", (strip_out_w - bit_af) / 2, "mm in the ", strip_out_w,
        "mm outer strips, ", bit_margin, "mm between sockets and at the ends of a run")
    : ""));
echo(str(bits
    ? str("A ", bit_length, "mm bit stands ", bit_proud, "mm proud at ", bit_top_z, "mm: ",
        capsule_top_z - bit_top_z, "mm below the capsule's crown, ",
        stack_plane_z - bit_top_z, "mm below the stacking plane")
    : ""));
echo(str("Loaded, on a ", PLATE_MM, "mm screw-together plate: ", PLATE_MM + bb.z,
    "mm of drawer; everything is inside, so this one does stack."));
echo(str(magnet_holes
    ? str("Magnet pockets: ", 4 * (only_corners ? 4 : gridx * gridy),
        " (", MAGNET_HOLE_RADIUS * 2, " x ", MAGNET_HEIGHT, "mm), ", floor_z - magnet_roof_z,
        "mm between a pocket roof and the pocket floor")
    : "No magnet pockets"));

assert(capsule_length <= lane_l, str("Capsule is longer than the bin's mouth: ",
    capsule_length, " > ", lane_l));

// The layout in one line: two capsules and three finger gaps have to share the mouth. At Ø35
// that is 72 + 48.3 of 120.3; at Ø43.1 it does not go, and no length of bin helps because the
// mouth is 120.3mm at 4 units and at 6.
assert(2 * lane_w + 3 * finger_min <= iy,
    str("Two Ø", capsule_diameter, " troughs plus three ", finger_min,
        "mm finger gaps need ", 2 * lane_w + 3 * finger_min, "mm of a ", iy,
        "mm mouth. Gaps would come out at ", gap_w,
        "mm. Either the capsule is too fat for a 3-deep bin or a flank has to be reached ",
        "from outside, through a notch in the wall."));

// The point of 7u: the capsule disappears below the rim rather than standing proud.
assert(capsule_diameter <= iz, str("Capsule is deeper than the infill: ", capsule_diameter,
    " > ", iz, ". Raise gridz - 6u leaves a Ø35 tube 1.2mm short."));
assert(capsule_top_z <= stack_plane_z,
    str("Capsule stands ", capsule_top_z - stack_plane_z,
        "mm above the stacking plane; a bin placed on top would rest on it. Raise gridz."));

// A trough taken past its axis closes over the tube: the mouth becomes narrower than the tube
// is wide and it can no longer be lifted straight out.
assert(cradle_h <= lane_r, str("Cradle is ", cradle_h, "mm against a trough radius of ", lane_r,
    "mm; past the axis the trough wraps over the capsule and traps it."));
assert(cradle_h <= iz, str("Cradle (", cradle_h, "mm) is taller than the ", iz, "mm pocket."));

// With the tube cradled to its equator there is no way in along the length, so the break is the
// only grip and it has to take two fingers.
assert(cradle_gap >= 2 * finger_min, str("Break is ", cradle_gap,
    "mm, under the ", 2 * finger_min,
    "mm two fingers need. It is the only place a capsule can be got hold of."));
assert(cradle_gap < lane_l - 40, str("Break ", cradle_gap,
    "mm leaves under 20mm of cradle at each end of a trough."));
assert(cradle_chamfer < gap_w / 2, str("Trough chamfer ", cradle_chamfer,
    "mm eats the whole ", gap_w, "mm gap beside it."));

// The middle strip is the binding one: 12.1mm against a 7.0mm hex laid flats-across.
assert(!bits || bit_n > 0, str("No bit socket fits a ", run_len, "mm run at ", bit_ac,
    "mm across corners plus ", bit_wall, "mm of wall."));
assert(!bits || bit_af + 2 * bit_wall <= strip_mid_w,
    str("A ", bit_af, "mm hex needs ", bit_af + 2 * bit_wall, "mm of the ", strip_mid_w,
        "mm middle strip. Turn the hex, shrink bit_wall, or drop the middle row."));
assert(!bits || bit_depth + 2 <= cradle_h, str("Sockets ", bit_depth,
    "mm deep leave ", cradle_h - bit_depth, "mm of floor under them in a ", cradle_h,
    "mm block."));
assert(!bits || bit_top_z <= stack_plane_z, str("A ", bit_length, "mm bit stands to ",
    bit_top_z, "mm, past the ", stack_plane_z,
    "mm stacking plane. Deepen the sockets or expect not to stack on this bin."));

assert(!magnet_holes || floor_z > magnet_roof_z,
    str("Magnet pockets break through the pocket floor: floor at ", floor_z,
        ", pocket roof at ", magnet_roof_z));

// Guards on: with a standard base_thickness the pocket bottoms out on the base's top face and
// there are no hollow cells or internal cell walls to cut through.
bin_render(bin) {
    tray_cut();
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
    rounded_rect([lane_l, iy], pocket_radius);
}

/**
 * @brief One open pocket across the whole mouth, cut to the base's top face.
 * @details Rim chamfer is a hull between the outline at the bottom of the chamfer and the same
 *          outline grown by it - a true taper, not the square step one grown offset() leaves.
 *          The pocket now reaches the mouth edge on all four sides, so nothing carries material
 *          at the rim; the chamfer is kept for the case where lane_l is pulled back in.
 */
module pocket_solid() {
    translate([0, 0, -iz - OVERCUT])
    linear_extrude(iz + OVERCUT)
    pocket_2d();

    hull() {
        translate([0, 0, -chamfer]) linear_extrude(CHAMFER_SLICE) pocket_2d();
        translate([0, 0, -CHAMFER_SLICE]) linear_extrude(CHAMFER_SLICE) pocket_2d(chamfer);
    }
}

/**
 * @brief One trough: the cylinder a capsule lies in, plus a 45 degree lead-in at its mouth.
 */
module trough(s) {
    len = lane_l + 10;
    ztop = -iz + cradle_h;
    // Half-width one chamfer below the mouth, so the lead-in follows the trough rather than
    // being struck off a width the trough does not have at that depth.
    below = min(lane_r, lane_r - cradle_h + cradle_chamfer);
    hw = sqrt(max(0, lane_r * lane_r - below * below));

    translate([0, s * lane_cy, -iz + lane_r])
    rotate([0, 90, 0])
    cylinder(h = len, r = lane_r, center = true);

    hull() {
        translate([-len / 2, s * lane_cy - hw, ztop - cradle_chamfer])
        cube([len, 2 * hw, CHAMFER_SLICE]);

        translate([-len / 2, s * lane_cy - rim_hw - cradle_chamfer, ztop - CHAMFER_SLICE])
        cube([len, 2 * (rim_hw + cradle_chamfer), CHAMFER_SLICE]);
    }
}

/**
 * @brief Regular hexagon, flats facing +/-y and corners on the x axis.
 * @details circle($fn=6) puts a vertex on +x, so across-corners runs along x and across-flats
 *          across y. That is the way round that fits: the middle strip is 12.1mm and would not
 *          take the 8.08mm across-corners plus wall, but takes the 7.0mm across-flats.
 */
module hex_2d(across_flats) {
    circle(r = across_flats / sqrt(3), $fn = 6);
}

/**
 * @brief One bit socket, cut down from the block's top face, with a lead-in at its mouth.
 */
module bit_socket(cx, cy) {
    ztop = -iz + cradle_h;

    translate([cx, cy, ztop - bit_depth])
    linear_extrude(bit_depth + 1)
    hex_2d(bit_af);

    hull() {
        translate([cx, cy, ztop - bit_chamfer])
        linear_extrude(CHAMFER_SLICE)
        hex_2d(bit_af);

        translate([cx, cy, ztop - CHAMFER_SLICE])
        linear_extrude(CHAMFER_SLICE)
        hex_2d(bit_af + 2 * bit_chamfer);
    }
}

/**
 * @brief Every socket: three strips of block top, two runs each side of the break.
 */
module bit_sockets() {
    for (sx = [-1, 1])
    for (i = [0 : bit_n - 1])
    for (cy = [0, strip_out_cy, -strip_out_cy])
    bit_socket(sx * (cradle_gap / 2 + bit_margin + bit_ac / 2 + i * bit_pitch), cy);
}

/**
 * @brief The block filling the bottom of the pocket: a trough per capsule, one break across it
 *        at mid-length, and the bit sockets in what is left of its top faces.
 * @details Built as slab-minus-cylinder rather than as pads placed beside a trough. That is the
 *          difference between a trough whose rim IS the surrounding floor and one whose rim
 *          stands above it - the latter leaves a wall that tapers to nothing where the cylinder
 *          becomes tangent to the floor's edge, which is a fin, not a wall.
 */
module cradle_solid() {
    zfloor = -iz - OVERCUT - 1;
    ztop = -iz + cradle_h;
    len = lane_l + 10;
    outer = iy / 2 + 5;

    difference() {
        translate([-len / 2, -outer, zfloor])
        cube([len, 2 * outer, ztop - zfloor]);

        for (s = [-1, 1]) trough(s);

        if (cradle_gap > 0)
        translate([-cradle_gap / 2, -outer - 1, zfloor - 1])
        cube([cradle_gap, 2 * outer + 2, (ztop - zfloor) + 3]);

        if (bits && bit_n > 0) bit_sockets();
    }
}

module tray_cut() {
    color("olive")
    difference() {
        pocket_solid();
        cradle_solid();
    }
}
