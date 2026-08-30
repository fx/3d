// Footprint gauge for ifixit-manta-tray.scad. Print this before the bin.
//
// The bin is 251.5 x 209.5 x 59.5 and takes most of a day. Exactly one number in it can make
// that day wasted, and it is not a number anybody here measured:
//
//   the pocket is 217.5 x 177.0, taken from the donor STEP. iFixit gives the case as
//   215.9 x 177.8 (8.5 x 7 inches). The long axis has 1.6mm of room; the short axis is 0.8mm
//   SHORT of the published figure. Both published figures are round inches, so they are
//   nominal and most likely rounded up - but "most likely" is not what you want to find out
//   after eleven hours of printing.
//
// The height has slack, but not much of it: 51.4mm of measured contents on a 7mm floor finishes
// 1.15mm inside the 8u rim. That margin is real but it is asserted, and it fails loudly. The
// footprint is not asserted against anything, because there is nothing to assert it against.
//
// So this is the pocket's outline and nothing else: same 217.5 x 177.0, same R6 corners, same
// two R22 scallops, driven by the same variables through `use`, so it cannot drift from the
// bin. Drop the case top into it. If it seats flat, print the bin. If it fouls, measure the
// top and set pocket_length / pocket_width in ifixit-manta-tray.scad to the real numbers plus
// clearance - and check the scallop assert still passes, since widening the pocket is taken
// out of the wall the scallops bite into.
//
// gauge_height = 5 is a ~20 minute print and answers the footprint question. Raise it to 20 to
// also stand the case top in it and confirm the 19mm the donor claims for it - the bin seats
// the bit tray at z=26 on that figure, and it is reported rather than cut for.
//
// Print with a brim - it is a thin unsupported ring and the corners will lift otherwise.
//
// Render: openscad -o ifixit-manta-fit-test.stl ifixit-manta-fit-test.scad

use <ifixit-manta-tray.scad>

$fn = 128;

/* [Gauge] */
// Wall of the ring. Enough to be stiff in plane, which is the only stiffness that matters.
gauge_wall = 3;
// 5 checks the footprint. 20 also checks the case top's thickness against the tray seat.
gauge_height = 5;

// ===== IMPLEMENTATION ===== //
// pocket_2d() and finger_one_2d() come from the bin, so the gauge measures the pocket that
// will actually be cut rather than a copy of it that somebody forgot to update.

module outline_2d() {
    pocket_2d();
    for (side = [-1, 1]) finger_one_2d(side);
}

linear_extrude(gauge_height)
difference() {
    offset(r = gauge_wall) outline_2d();
    outline_2d();
}
