// Plain stackable gridfinity box, for stacking underneath a tool insert.
//
// This is upstream's standard bin - our own file only because upstream's top-level
// gridfinity-rebuilt-bins.scad does not parse on OpenSCAD 2021.01 (trailing comma in an
// echo(str(...)), see ../README.md).
//
// Render, with every relevant dimension in the filename:
//   openscad -o box-6x2x5u-251.5x83.5x38.5mm.stl -D gridx=6 -D gridy=2 -D gridz=5 box.scad

include <../gridfinity-rebuilt-openscad/src/core/standard.scad>
use <../gridfinity-rebuilt-openscad/src/core/bin.scad>
use <../gridfinity-rebuilt-openscad/src/core/cutouts.scad>
use <../gridfinity-rebuilt-openscad/src/core/gridfinity-rebuilt-holes.scad>
use <../gridfinity-rebuilt-openscad/src/core/gridfinity-rebuilt-utility.scad>
use <../gridfinity-rebuilt-openscad/src/helpers/grid.scad>
use <../gridfinity-rebuilt-openscad/src/helpers/grid_element.scad>
use <../gridfinity-rebuilt-openscad/src/helpers/generic-helpers.scad>

$fn = 128;

/* [Size] */
gridx = 6;
gridy = 2;
gridz = 5; // 7mm increments, excludes the stacking lip

/* [Compartments] */
divx = 1;
divy = 1;
// Compartment depth. 0 = full.
depth = 0;
// Scoop along one wall to sweep parts out. 1 = full, 0 = none, scales in between.
// Off by default: these are storage tubs, not parts bins, and a scoop eats the floor at one
// end and stops flat-bottomed things sitting square. The bottom edges keep the small fillet
// the compartment cutter always applies.
scoop = 0;

/* [Base] */
magnet_holes = true;
screw_holes = false;
only_corners = false;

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
    grid_dimensions = GRID_DIMENSIONS_MM
);

// Gridfinity conformance: height(gridz, 0, ...) is gridz * 7, but only whole units conform and
// nothing upstream checks it.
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

bb = bin_get_bounding_box(bin);

echo(str("Gridfinity: ", gridx, "x", gridy, "x", gridz, " -> body ", body_height, "mm = ",
    gridz, " x ", unit_mm, ", external ", bb, " including the stacking lip"));
echo(str("Suggested filename: box-", gridx, "x", gridy, "x", gridz, "u-",
    bb.x, "x", bb.y, "x", bb.z, "mm.stl"));
echo(str("Stacks: this box consumes ", body_height,
    "mm of stack height; a bin placed on top sits at ", body_height, "mm"));

// Compartment size, the same arithmetic cgs() would do: the grid element minus half a divider.
infill = bin_get_infill_size_mm(bin);
compartment = [
    infill.x / divx - d_div / 2,
    infill.y / divy - d_div / 2,
    depth > 0 ? depth : infill.z
];

echo(str("Compartments: ", divx, "x", divy, " of ", compartment));

bin_render(bin) {
    bin_subdivide(bin, [divx, divy]) {
        // compartment_cutter, not cut_compartment_auto: the latter reaches for
        // grid_element_current() to place label tabs, and that special variable does not
        // resolve from a `use`d file's children here. Tabs would need the auto version.
        compartment_cutter(compartment, scoop_percent = scoop, tab_width = 0);
    }
}
