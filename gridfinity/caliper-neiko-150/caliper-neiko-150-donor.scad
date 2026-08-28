// Reconstruction of a downloaded Neiko caliper bin
// (~/Downloads/neiko-digital-caliper-gridfinity-bin.stl, exported by ATF 14.21.0).
//
// Not a byte clone: the pocket outline was measured off the mesh (1mm height map plus exact
// planar-wall extraction) and rebuilt from rounded rectangles joined by hulls, on a kennetek
// bin. Third-party design — do not publish without checking its licence.
//
// Measured from the donor mesh (its own datum: bin bottom -5, base top 0, infill top 16):
//   footprint            83.5 x 251.5 x 24.8         -> 6x2, 3u
//   deep floor  z=2      14mm below its infill top   -> jaws, slider body
//   shallow floor z=4    12mm below its infill top   -> beam channel, finger scoop
//   beam channel         x 44.95..62.75 (17.80 wide), runs to y 137.5
//   finger scoop         x 30.30..78.35 (48.05), y 41.5..74.5 (33) - obround, channel depth
//   slider body          x 25.5..74.5 (49.0), y ~152..214 (62)
//   jaw block            x 4.5..80.5 (76.0), y ~222..245.8 (23.8)
//   tapered transitions between channel -> body -> jaw block
//
// Both floors sit at the top of the gridfinity base in the donor, so the depths here are
// expressed against the kennetek infill instead of copying 14/12 literally: kennetek reserves
// 1.2mm at the top of the bin body for lip support, putting its infill top 1.2mm lower.
//
// Render: openscad -o caliper-neiko-150-donor.stl caliper-neiko-150-donor.scad

include <../gridfinity-rebuilt-openscad/src/core/standard.scad>
use <../gridfinity-rebuilt-openscad/src/core/bin.scad>
use <../gridfinity-rebuilt-openscad/src/core/gridfinity-rebuilt-holes.scad>
use <../gridfinity-rebuilt-openscad/src/core/gridfinity-rebuilt-utility.scad>

$fn = 128;

/* [Bin] */
gridx = 6;
gridy = 2;
gridz = 3;

magnet_holes = false;
screw_holes = false;

/* [Pocket] */
// Slider body and jaws. 0 = as deep as the infill allows (floor = top of the base).
deep_depth = 0;
// Beam channel and finger scoop, relative to deep_depth.
beam_step = 2;
// Lead-in chamfer around the top of the pocket.
chamfer = 1;
// Rounding of the pocket outline.
pocket_radius = 1.5;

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
    only_corners = false,
    thumbscrew = false,
    grid_dimensions = GRID_DIMENSIONS_MM
);

infill = bin_get_infill_size_mm(bin);

// Gridfinity conformance: height(gridz, 0, ...) is gridz * 7, but only whole units conform and
// nothing upstream checks it.
unit_mm = fromGridfinityUnits(1);
assert(gridx == round(gridx) && gridy == round(gridy) && gridz == round(gridz)
    && gridx > 0 && gridy > 0 && gridz > 0,
    "gridx, gridy and gridz must all be whole numbers.");
echo(str("Gridfinity: ", gridx, "x", gridy, "x", gridz, " -> body ",
    height(gridz, 0, false), "mm = ", gridz, " x ", unit_mm, ", external ",
    bin_get_bounding_box(bin).z, "mm including the stacking lip"));

// Donor datum -> bin centre. Its length ran along y; here it runs along x.
function dx(y) = y - 251.5 / 2;
function dy(x) = x - 83.5 / 2;

function deep() = deep_depth > 0 ? deep_depth : infill.z;
function shallow() = deep() - beam_step;

echo(str("Infill: ", infill, "  bounding box: ", bin_get_bounding_box(bin)));
echo(str("Pocket depths: deep ", deep(), "  channel ", shallow(),
    "   (donor: 14 / 12 against its own infill top)"));

assert(deep() <= infill.z, "Deep pocket is deeper than the infill.");
assert(shallow() > 0, "beam_step is larger than the pocket depth.");

bin_render(bin) {
    donor_pocket();
}

// ===== CONSTRUCTION ===== //

/**
 * @brief Rounded rectangle from donor coordinates.
 * @param y0,y1 Extent along the donor's length, which is this bin's x axis.
 * @param x0,x1 Extent across the donor's width, which is this bin's y axis.
 * @param r Corner radius. The donor's outline is heavily filleted.
 */
module station(y0, y1, x0, x1, r = 0) {
    length = y1 - y0;
    width = x1 - x0;
    // Grow a shrunken square rather than offset(r) offset(-r): the latter annihilates any
    // station thinner than 2r, which silently drops the thin taper slices.
    radius = min(r > 0 ? r : pocket_radius, length / 2 - 0.001, width / 2 - 0.001);
    translate([dx(y0) + radius, dy(x0) + radius])
    offset(r = radius)
    square([length - 2 * radius, width - 2 * radius]);
}

// Beam channel, from the open end up to where the body taper starts.
module channel_2d() { station(5.0, 140.0, 44.95, 62.75, 2); }

// Obround finger scoop straddling the channel.
module scoop_2d() {
    r = (74.5 - 41.5) / 2;
    hull()
    for (x = [30.30 + r, 78.35 - r])
    translate([dx((41.5 + 74.5) / 2), dy(x)])
    circle(r = r);
}

// The deep outline as a chain of cross-sections, hulled between neighbours. x = 3.95,
// x = 75.30 and y = 245.80 are exact planar walls in the donor mesh; everything else is
// filleted there, so those edges are fitted to the 1mm height map. The jaw block is not
// symmetric — the fixed and moving jaws sit at slightly different positions along the beam.
DEEP_STATIONS = [
    // [y0,    y1,    x0,    x1,    corner radius]
    [ 131.0, 135.0, 44.95, 62.75, 2],  // still channel width
    [ 138.0, 142.0, 37.50, 63.50, 3],  // taper opens fast
    [ 146.0, 152.0, 29.50, 66.50, 4],
    [ 156.0, 214.0, 25.00, 75.30, 6],  // slider body
    [ 214.0, 218.0, 17.50, 75.30, 4],  // jaw block opens
    [ 222.0, 226.0,  5.50, 75.30, 4],
    [ 228.0, 234.0,  3.95, 80.50, 4],  // both jaws at full reach
    [ 238.0, 242.0, 22.50, 80.50, 4],
    [ 244.0, 245.8, 37.50, 66.50, 2]   // closing end
];

module station_v(s) { station(s[0], s[1], s[2], s[3], s[4]); }

module deep_2d() {
    for (i = [0 : len(DEEP_STATIONS) - 2])
    hull() {
        station_v(DEEP_STATIONS[i]);
        station_v(DEEP_STATIONS[i + 1]);
    }
}

module extrude_down(depth) {
    // Overshoot keeps the cutter's floor off the base's top face, avoiding coplanar surfaces.
    translate([0, 0, -depth])
    linear_extrude(depth + (depth >= infill.z ? 0.5 : 0))
    children();
}

module donor_pocket() {
    color("olive")
    union() {
        extrude_down(deep()) deep_2d();

        extrude_down(shallow()) {
            channel_2d();
            scoop_2d();
        }

        translate([0, 0, -chamfer])
        linear_extrude(chamfer)
        offset(r = chamfer)
        union() {
            deep_2d();
            channel_2d();
            scoop_2d();
        }
    }
}
