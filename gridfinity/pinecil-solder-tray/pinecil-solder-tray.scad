// Gridfinity 5x3 soldering tray: a Pinecil with a tip fitted, a desoldering pump, and a bank
// of spare tips.
//
// Three lanes run the length of the bin:
//   pump     straight channel, Ø19 tube, ending short of the bin so the tube overhangs a pit
//   iron     stepped pocket - wide bay for the handle, narrow channel for the fitted tip
//   tips     as many parallel slots as the remaining width allows, in banks end to end
//
// Everything is laid out against the bin's MOUTH, not its interior. The stacking lip overhangs
// the interior by 1.65mm on every side, and a pocket taken out to the interior's edge is a
// pocket nothing can be lowered into - see the layout section. That costs 3.3mm of width here,
// which is two tip slots.
//
// GETTING THINGS BACK OUT is the constraint that shapes all of this. An opening is only
// useful if the item does not fill it in plan view:
//
//   * The tips are Ø5-ish in a 75.6mm-wide bank, so a well cut straight down through the bank
//     works: the tips bridge it, and there is 18.8mm of open pit under each one. Two wells per
//     bank, 30mm in from each end, over the tip's plain shaft rather than its collar.
//   * The pump and the iron each fill their lane to within a millimetre. A trough cut *under*
//     them is useless - the item is the lid of it, and no finger can get in. Both therefore
//     reach a shared open pit at the end of their lanes: the iron's handle butts up against
//     it (11.2mm of clearance under the butt to hook), and the pump's channel stops short so
//     the last ~14.5mm of tube overhangs the pit, with 21.7mm of open space beside it. A stop
//     wall past the pit keeps the tube from wandering into it.
//
// ~15mm of clear space beside an item is the target, and there is no way to get that at the
// *sides* of the pump or iron lanes: three lanes plus walls already consume all 120.3mm of
// reachable width. It has to come from the ends.
//
// 5u, not 4u. The pit's floor is the top of the base either way, so what 4u costs is the step
// between each item's own floor and that: the pump would get 1mm instead of 8, and the iron's
// butt 4.2mm instead of 11.2. 5u gives 26.8mm of infill against 19.8, and the tube's crown
// still finishes 1mm below the plane a stacked bin rests on. It also matches the Wera holder,
// so the tool layer is one height.
//
// Dimensions:
//   Pinecil V2      103mm without a tip. Cross-section 17.5 x 15 measured by hand WITH THE
//                   SILICONE SLEEVE ON, stored display up; Pine64 publishes 16.2 x 12.8 for a
//                   bare iron, and sizing off that made the pocket too small in both
//                   directions to take a sleeved one. Overall length with a tip fitted is
//                   155mm on the stock ST-B2; 175 here is measured with the longest tip in the
//                   set. pine64.org/documentation/Pinecil/Further_information/Specifications/
//   Tips            105mm, measured by hand (published figures for the long tips run
//                   103.8mm for TS-I, 106mm for TS-BC2). ~35mm of plain shaft, then a collar.
//                   Slot width is sized for the collar - see tip_slot_width, it is the one
//                   figure here that is not measured.
//   Pump            190 x Ø19. Diameter measured by hand across both pumps here; catalogue
//                   listings for the same tool say Ø20 x 190, and the length is taken from
//                   the catalogue since it is the safer way to be wrong.
//
// Not taken from ~/Downloads/rugged-multipart-pinecilts100ts80-case-v2-model_files.zip: that
// design is a rugged case whose inserts are generic rib-lined lanes (186 x 28 x 14 for the
// iron, 140 x 28 for tips, pinched by sprung ribs) rather than shaped pockets, so there was no
// tool geometry in it to reuse. Its lane sizes do agree with the figures above.
//
// Render:
//   openscad -o pinecil-solder-tray-5x3x5u-209.5x125.5x38.5mm.stl pinecil-solder-tray.scad
//
// 5 units of length, not 6. A sixth unit takes a second bank of tip slots end to end with the
// first - 16 tips instead of 8 - but it also makes the part 251.5mm long, which leaves 2.25mm
// per side on an X1C plate and cannot be rotated out of trouble (at 45 degrees it needs
// 266.6mm). 5x3 is a comfortable print, takes the pump and the iron unchanged since both fit
// within 5 units, and is what is actually in the drawer. Render the long one with
// -D gridx=6 if the tip count is ever worth the plate wrestling.

include <../gridfinity-rebuilt-openscad/src/core/standard.scad>
use <../gridfinity-rebuilt-openscad/src/core/bin.scad>
use <../gridfinity-rebuilt-openscad/src/core/gridfinity-rebuilt-holes.scad>
use <../gridfinity-rebuilt-openscad/src/core/gridfinity-rebuilt-utility.scad>

$fn = 128;

/* [Bin] */
// 5 units of length: enough for the pump and the iron, and one bank of 105mm tip slots.
// 6 would fit a second bank but does not fit an X1C plate comfortably - see the header.
gridx = 5;
gridy = 3;
// 5u. See the header: 4u leaves no step under the pump and halves the iron's butt clearance.
gridz = 5;

// Ø6.5 x 2mm magnet pockets in the base, with crush ribs, an insertion chamfer, and the
// supportless roof so they print without bridging.
magnet_holes = true;
screw_holes = false;
// Only put holes in the four corner bases instead of all eighteen.
only_corners = false;
// Standard solid base. Nothing here needs the extra depth a lite base would buy, and keeping
// it means the pockets never reach the base, so the guards can stay on.
base_thickness = BASE_HEIGHT;

/* [Pinecil] */
// Handle/body, no tip fitted.
iron_body_length = 103;
// Cross-section of the handle, stored display up: across the lane, then down into it.
// Hand-measured WITH THE SILICONE SLEEVE FITTED, which is what makes these bigger than
// Pine64's 16.2 x 12.8 for a bare iron - the sleeve adds ~1.3 across and ~2.2 in thickness.
// Sizing off the bare figures made the pocket 0.1mm too narrow to accept the sleeve at all and
// 1.6mm too shallow to keep the iron under the stacking plane.
iron_body_width = 17.5;
iron_body_thickness = 15;
// Overall length with the longest tip fitted. The difference from iron_body_length is how much
// tip sticks out.
iron_total_length = 175;
// Channel for the protruding tip. Wider than any tip so the taper does not have to be modelled.
iron_tip_width = 8;
// Run of the taper from the handle bay down to the tip channel, and the rounding at each end
// of it. Long and well blended rather than abrupt: the taper's shoulders are what stop the
// iron sliding forward, and at one lane width with no rounding they read as two sharp lips
// across the pocket instead of flowing into the tip channel.
iron_taper_length = 25;
iron_blend = 4;

/* [Tips] */
// Longest loose tip.
tip_length = 105;
// Across the widest tip. NOT measured: a plain conical tip is ~5mm at the shank, the collar
// behind it is wider, and chisel and hoof tips are wider still. 7 also leaves room to get a
// fingertip in beside one. Every extra millimetre here costs roughly one slot per bank.
tip_slot_width = 7;
// Slot depth. Only has to trap a tip lying flat.
tip_slot_depth = 8;
// Minimum wall between slots. The actual gap is this or wider - the leftover width is shared
// out between the walls rather than left at one edge, so this comes out at 2.8 in the part.
tip_slot_wall = 2;
// Wells cut through a bank to the base, so a tip can be lifted out. Two per bank, this far in
// from each end of the slots, and this long. 30mm in puts them over the tip's plain shaft
// (the first ~35mm) rather than its collar, and leaves ~15mm of slot at each end plus a
// stretch in the middle to keep the tip captive.
tip_well_inset = 30;
tip_well_length = 30;
// Deep ramp on the end of every slot wall where it meets a well, in place of the square
// 2 x 26.8mm end face the wall would otherwise present. Runs at 45 degrees, so this is both
// the depth below the wall's crown and the length it eats along the slot; the wall still
// stands this much less than tip_slot_depth proud of the slot floor at the well's edge, which
// is what keeps a tip in its lane. Only applied along the slots - across them the wells stay
// square, or they would eat the lane wall beside the bank.
well_ramp = 5;
// Corner rounding of a slot. Small on purpose: rounding the ends off with the obvious
// half-the-slot-width radius costs usable length, because a tip is a rod with square
// shoulders and not a stadium. At 3.5 a 106mm slot only takes a 103.9mm tip.
tip_slot_radius = 1;

/* [Pump] */
// Standard aluminium desoldering pump. Length is the catalogue figure, which is longer than
// the ~185 measured by hand, so the lane takes either. Diameter is hand-measured across both
// pumps here; catalogue listings for the same tool say 20. At 20 the channel is a millimetre
// wider, which costs a tip slot per bank - set it back if a fatter pump turns up.
pump_length = 190;
pump_diameter = 19;
// Shortest run of channel the tube may keep. Only binds if the iron is made much shorter -
// the pump channel normally ends where the iron's pocket does, so both share the access pit.
pump_min_support = 150;

/* [Fit] */
// Added around the iron on every side.
clearance = 0.6;
// Added around the pump and the tips.
loose_clearance = 0.5;
// Wall between lanes, and between the banks and compartments along a lane.
lane_wall = 3;
// Open pit past the end of the pump and iron lanes, spanning both. This is the only place a
// finger can reach either of them: the iron's butt sits at its edge and the pump's tube
// overhangs into it.
access_pit_length = 27;
// How far the pump channel and the iron pocket cut on into the pit. Puts their corner fillets
// inside it, where the deeper cut takes them, instead of leaving a lip for the item to butt
// against. Anything from about the corner radius upwards does the job.
pit_overlap = 3;
// Leftover space at the end of a lane becomes a compartment if it is at least this wide.
spare_min_width = 15;
// 45 degree lead-in chamfer around the top of a pocket. The tip figure is much smaller
// because a chamfer grows an outline in every direction: at 1mm it would take both sides of a
// ~2mm slot wall and leave the bank a row of knife edges. Anything whose rim crosses the tip
// banks - the wells, the second spare compartment - uses the small one too.
chamfer = 1;
tip_chamfer = 0.4;
// Clearance kept between the highest point of any stored item and the plane a stacked bin
// rests on. Also sets how deep the pump channel has to be: the shallowest channel that still
// respects this is used, because every millimetre it is shallower is a millimetre more step
// under the overhanging end of the tube.
top_clearance = 1;
// Rounding of the pocket outlines.
pocket_radius = 2;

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

// ===== LAYOUT ===== //
// The cutter is a child of bin_render, so it is placed at the top of the infill: z = 0 is the
// infill's top face and pockets are modelled downwards.

iz = infill.z;

// THE MOUTH IS NARROWER THAN THE INTERIOR. The stacking lip protrudes STACKING_LIP_SIZE.x
// (2.6mm) inward from the bin's outer surface, while the wall at infill level is only 0.95mm,
// so the lip overhangs the interior by the difference on every side. bin_render unions the
// wall on after the cutter has been differenced, so a pocket taken right out to the infill
// edge keeps that overhang: it is a pocket you cannot lower anything into. Laying out against
// the infill made the Ø19 pump's channel 20mm wide with an 18.4mm mouth.
//
// Everything is therefore laid out inside the infill inset by that overhang, which is what
// can actually be reached from above.
wall_mm = (bb.x - infill.x) / 2;
lip_inset = max(0, STACKING_LIP_SIZE.x - wall_mm);
ix = infill.x - 2 * lip_inset;
iy = infill.y - 2 * lip_inset;
x_min = -ix / 2;
x_max =  ix / 2;
y_min = -iy / 2;

// Lanes across the width, pump at one edge and tips at the other.
pump_lane_w = pump_diameter + 2 * loose_clearance;
iron_lane_w = iron_body_width + 2 * clearance;
tips_lane_w = iy - pump_lane_w - iron_lane_w - 2 * lane_wall;

pump_y0 = y_min;
pump_y1 = pump_y0 + pump_lane_w;
iron_y0 = pump_y1 + lane_wall;
iron_y1 = iron_y0 + iron_lane_w;
tips_y0 = iron_y1 + lane_wall;
tips_y1 = tips_y0 + tips_lane_w;

// Lengths along the lane.
iron_bay_len = iron_total_length + 2 * clearance;
iron_body_len = iron_body_length + 2 * clearance;
tip_bay_len = tip_length + 2 * loose_clearance;

// The pump channel and the iron pocket both end at the access pit, so the pit serves both.
bay_len = max(iron_bay_len, pump_min_support);
pit_x0 = x_min + bay_len;
pit_x1 = pit_x0 + access_pit_length;

// Both cuts run pit_overlap past the pit's edge, so their corner fillets end up inside the
// pit where the deeper cut takes them rather than forming a lip the item butts against.
iron_pocket_x1 = pit_x0 + pit_overlap;
iron_body_x0 = x_min + iron_bay_len - iron_body_len;
iron_taper_x0 = iron_body_x0 - iron_taper_length;
iron_tip_y0 = (iron_y0 + iron_y1 - iron_tip_width) / 2;

// Tip slots: as many as fit, with the leftover shared out between the walls.
tip_slot_count = floor((tips_lane_w + tip_slot_wall) / (tip_slot_width + tip_slot_wall));
tip_slot_gap = tip_slot_count > 1
    ? (tips_lane_w - tip_slot_count * tip_slot_width) / (tip_slot_count - 1)
    : 0;
tip_slot_pitch = tip_slot_width + tip_slot_gap;

// Tip banks end to end along the length, each with a well in from either end.
tip_bank_count = floor((ix + lane_wall) / (tip_bay_len + lane_wall));
function tip_bank_x0(i) = x_min + i * (tip_bay_len + lane_wall);
tip_well_x = [for (bank = [0 : tip_bank_count - 1]) for (d = [tip_well_inset,
        tip_bay_len - tip_well_inset])
    tip_bank_x0(bank) + d];

// Depths. Everything that is not a shaped pocket is cut to the top of the base.
full_depth = iz;

// Absolute heights, measured from the bottom of the bin.
infill_top_z = base_thickness + iz;
function floor_z(depth) = infill_top_z - depth;
stack_plane_z = body_height;

// The shallowest pump channel that still keeps the tube's crown below the stacking plane.
// Shallower is better: the tube then sits higher, and the step below its overhanging end -
// the only thing a finger can hook - is that much taller.
pump_depth = min(full_depth,
    max(pump_diameter / 2 + 2, infill_top_z + pump_diameter - (stack_plane_z - top_clearance)));
iron_depth = min(iz, iron_body_thickness + clearance);

// Highest point of each stored item once it is in place.
pump_top_z = floor_z(pump_depth) + pump_diameter;
iron_top_z = floor_z(iron_depth) + iron_body_thickness;

// What a finger actually gets: the drop from the item's underside to the pit or well floor.
pump_step = floor_z(pump_depth) - floor_z(full_depth);
iron_step = floor_z(iron_depth) - floor_z(full_depth);
tip_step = floor_z(tip_slot_depth) - floor_z(full_depth);
// Open pit beside the overhanging end of the tube, across the lane wall and the iron lane.
pump_side_room = lane_wall + iron_lane_w;

/**
 * @brief How far a rounded slot's corner holds a flat-ended rod back from the slot's end.
 * @details The rod's shoulders meet the corner fillet before its face meets the end wall, so
 *          a slot is shorter than it measures. Zero once the rod is narrow enough to pass
 *          inside the fillet centres.
 */
function slot_end_loss(width, r, rod) =
    let (off = rod / 2 - (width / 2 - r))
    off > 0 ? r - sqrt(max(0, r * r - off * off)) : 0;

function slot_rod_length(len, width, r, rod) = len - 2 * slot_end_loss(width, r, rod);

// Tube pushed as far from the pit as it will go, which is the least it can overhang.
pump_overhang = pump_length
    + slot_end_loss(pump_lane_w, pocket_radius, pump_diameter)
    - bay_len;

// Supportless roof costs three layers on top of the nominal magnet hole depth.
magnet_roof_z = MAGNET_HOLE_DEPTH + 3 * LAYER_HEIGHT;

// Leftover past the pit and the tip banks, which becomes a compartment.
spare_a_x0 = pit_x1 + lane_wall;
spare_b_x0 = x_min + tip_bank_count * (tip_bay_len + lane_wall);
spare_a_w = x_max - spare_a_x0;
spare_b_w = x_max - spare_b_x0;
spare_a = spare_a_w >= spare_min_width;
spare_b = spare_b_w >= spare_min_width;

// ===== CHECKS ===== //

echo(str("Infill: ", infill, "  cutter datum is its top face"));
echo(str("Mouth: ", ix, " x ", iy, "mm - the interior inset by ", lip_inset,
    "mm per side, which is how far the stacking lip overhangs it"));
echo(str("Lanes across ", iy, "mm: pump ", pump_lane_w, ", iron ", iron_lane_w,
    ", tips ", tips_lane_w, " (", lane_wall, "mm walls between)"));

assert(iron_bay_len <= ix, str("Iron is longer than the reachable interior: ", iron_bay_len,
    " > ", ix));
assert(tip_bay_len <= ix, str("Tips are longer than the reachable interior: ", tip_bay_len,
    " > ", ix));
assert(tips_lane_w >= tip_slot_width,
    str("Nothing left for the tip lane: ", tips_lane_w, "mm. Raise gridy, or narrow the ",
        "pump/iron lanes."));
assert(tip_slot_count >= 1, "No tip slots fit.");
assert(tip_bank_count >= 1, "No tip bank fits along the length.");
assert(iron_body_len < iron_bay_len,
    "The iron is not longer than its own handle - no tip is fitted, so there is no tip channel.");
assert(iron_tip_width <= iron_lane_w, "Tip channel is wider than the iron lane.");
// Measured at the top of the bank, where the ramp on each wall end has already widened both
// wells by well_ramp at either side.
tip_support_mid = tip_bay_len - 2 * tip_well_inset - tip_well_length - 2 * well_ramp;
tip_support_end = tip_well_inset - tip_well_length / 2 - well_ramp;
assert(tip_support_mid > 0,
    str("Tip wells meet in the middle once ramped: 2 x ", tip_well_inset, " + ",
        tip_well_length, " + 2 x ", well_ramp, " >= ", tip_bay_len,
        ". A tip would have nothing to rest on."));
assert(tip_support_end > 0,
    str("A ramped well opens into the end of the bank; nothing would hold a tip. Lower ",
        "well_ramp or tip_well_length, or raise tip_well_inset."));
assert(well_ramp < tip_slot_depth,
    str("well_ramp ", well_ramp, " is not shallower than the ", tip_slot_depth,
        "mm slot, so a wall reaches nothing at the well's edge and a tip could wander ",
        "between slots."));
// A slot measures longer than it holds; see slot_end_loss.
tip_usable_len = slot_rod_length(tip_bay_len, tip_slot_width, tip_slot_radius,
    tip_slot_width - 2 * loose_clearance);
assert(tip_usable_len >= tip_length,
    str("A ", tip_length, "mm tip does not fit a ", tip_bay_len, "mm slot: the ",
        tip_slot_radius, "mm end rounding leaves ", tip_usable_len,
        "mm for a rod as wide as the slot. Lower tip_slot_radius."));

assert(iron_taper_length > 2 * iron_blend,
    str("Iron taper is shorter than its own blends: ", iron_taper_length, " <= 2 x ",
        iron_blend));
assert(iron_taper_length < iron_bay_len - iron_body_len,
    str("Iron taper is longer than the tip channel it tapers into: ", iron_taper_length,
        " >= ", iron_bay_len - iron_body_len));

// The tube has to fit between the end wall and the stop wall past the pit, and its middle has
// to stay over the channel or it tips into the pit.
assert(pit_x1 <= x_max, str("No room for the access pit: it would end at ", pit_x1,
    " against an interior edge at ", x_max));
assert(pump_length + 2 * loose_clearance <= bay_len + access_pit_length,
    str("Pump does not fit between the wall and the stop past the pit: ",
        pump_length + 2 * loose_clearance, " > ", bay_len + access_pit_length));
assert(pump_length / 2 < bay_len,
    str("Pump's midpoint would sit past the end of its channel (", pump_length / 2, " > ",
        bay_len, "), so it would tip into the access pit."));
assert(pump_overhang > 0,
    str("Pump does not reach the access pit (", pump_overhang,
        "mm short), so there is no way to get a finger to it."));

assert(pump_depth <= iz, str("Pump channel is deeper than the bin allows: ", pump_depth,
    " > ", iz));
assert(pump_depth > pump_diameter / 2,
    str("Pump channel is shallower than the tube's radius (", pump_depth,
        "mm), so the tube is not captured. Raise gridz or lower top_clearance."));
assert(iron_depth <= iz, str("Iron pocket is deeper than the bin allows: ", iron_depth,
    " > ", iz));
assert(!magnet_holes || floor_z(full_depth) > magnet_roof_z,
    str("Magnet pockets break through the deepest floor: floor at ", floor_z(full_depth),
        ", pocket roof at ", magnet_roof_z));

echo(str("Pump: channel ", bay_len, " x ", pump_lane_w, " x ", pump_depth,
    " deep, tube crown at ", pump_top_z, "mm (field is ", infill_top_z, "mm)"));
echo(str("Iron: pocket ", iron_bay_len, " long (", iron_body_len, " of handle bay ",
    iron_lane_w, " wide, ", iron_bay_len - iron_body_len, " of ", iron_tip_width,
    "mm tip channel) x ", iron_depth, " deep, handle top at ", iron_top_z, "mm"));
echo(str("Tips: ", tip_bank_count, " banks x ", tip_slot_count, " slots = ",
    tip_bank_count * tip_slot_count, " tips, each ", tip_bay_len, " x ", tip_slot_width,
    " x ", tip_slot_depth, " deep, ", tip_slot_gap, "mm walls"));

// How each item is actually got hold of. This is the whole point of the layout, so it is
// echoed in full rather than left to be worked out from the numbers above.
echo(str("Access - pump: at least ", pump_overhang, "mm of tube overhangs a ",
    access_pit_length,
    " x ", pump_lane_w + pump_side_room, "mm pit, ", pump_step,
    "mm of step under it and ", pump_side_room, "mm of open pit beside it"));
echo(str("Access - iron: butt sits at the same pit, ", iron_step, "mm of clearance under it, ",
    iron_lane_w, "mm wide"));
echo(str("Access - tips: ", 2 * tip_bank_count, " wells of ", tip_well_length, " x ",
    tips_lane_w, "mm cut to the base, ", tip_step, "mm under a tip, ", tip_slot_pitch,
    "mm of open pit across each slot"));
echo(str("Tip walls: ", well_ramp, "mm ramp into each well, leaving ",
    tip_slot_depth - well_ramp, "mm of wall at its edge and ", tip_support_end, " / ",
    tip_support_mid, " / ", tip_support_end, "mm of full-height crown between wells"));
echo(str("Iron taper: ", iron_taper_length, "mm from the ", iron_lane_w, "mm bay to the ",
    iron_tip_width, "mm channel, blended r", iron_blend));
echo(str("Spare compartments: ",
    spare_a ? str(spare_a_w, " x ", pump_lane_w + pump_side_room) : "none",
    " past the pit, ",
    spare_b ? str(spare_b_w, " x ", tips_lane_w) : "none",
    " past the tips, both ", full_depth, "mm deep"));
echo(str("Floors: ", floor_z(pump_depth), "mm under the pump, ", floor_z(iron_depth),
    "mm under the iron, ", floor_z(tip_slot_depth), "mm under the tips, ",
    floor_z(full_depth), "mm in the pit, wells and compartments"));
echo(str(magnet_holes
    ? str("Magnet pockets: ", 4 * (only_corners ? 4 : gridx * gridy),
        " (", MAGNET_HOLE_RADIUS * 2, " x ", MAGNET_HEIGHT, "mm), ",
        floor_z(full_depth) - magnet_roof_z, "mm between a pocket roof and the deepest floor")
    : "No magnet pockets"));

// Nothing may stand proud of the plane a stacked bin's base rests on.
echo(str("Stacking plane at ", stack_plane_z, "mm -> ", stack_plane_z - pump_top_z,
    "mm over the pump, ", stack_plane_z - iron_top_z, "mm over the iron"));
assert(pump_top_z + top_clearance <= stack_plane_z + 1e-9,
    str("Pump crown at ", pump_top_z, "mm leaves less than ", top_clearance,
        "mm under the stacking plane at ", stack_plane_z, "mm. Raise gridz."));
assert(iron_top_z + top_clearance <= stack_plane_z,
    str("Iron at ", iron_top_z, "mm leaves less than ", top_clearance,
        "mm under the stacking plane at ", stack_plane_z, "mm. Raise gridz."));

echo(str("Bed: ", bb.x, " x ", bb.y, "mm",
    bb.x <= 250 && bb.y <= 250 ? " - fits an X1C with margin"
        : bb.x <= 256 && bb.y <= 256 ? " - fits an X1C, but only just"
        : " - LARGER THAN AN X1C BED"));

// Guards on: with a standard base_thickness the deepest cut stops at the top of the base, so
// there is nothing to protect the base from and no lite-base cell walls to leave behind.
bin_render(bin) {
    tray_cutter();
}

// ===== CONSTRUCTION ===== //

// Thickness of the slices hulled together to make a chamfer. Small enough not to matter,
// large enough that CGAL keeps them.
CHAMFER_SLICE = 0.01;

/**
 * @brief Rounded rectangle, grown from a shrunken square so that a radius larger than half a
 *        side cannot annihilate it (offset(r) offset(-r) silently drops thin shapes).
 */
module slot_2d(x0, x1, y0, y1, r = -1) {
    length = x1 - x0;
    width = y1 - y0;
    radius = min(r < 0 ? pocket_radius : r, length / 2 - 0.001, width / 2 - 0.001);
    translate([x0 + radius, y0 + radius])
    offset(r = radius)
    square([length - 2 * radius, width - 2 * radius]);
}

/**
 * @brief One rectangular pocket, cut downwards from the top of the infill, rim chamfered at 45.
 * @param depth Below the top of the infill. At or past full_depth the cut overshoots the base,
 *              so its floor is never coplanar with the base's top face; the guards restore it.
 * @param r Corner radius. Defaults to pocket_radius.
 * @param ch Chamfer. Defaults to chamfer.
 * @details The chamfer is a hull between the outline at the bottom of the chamfer and the same
 *          outline grown by the chamfer at the top - a true taper, not the single square step
 *          that one grown offset() pass leaves behind. The difference is not cosmetic where
 *          pockets run close together: a step at the mouth of a tip well notches the top
 *          millimetre out of every tip wall the well crosses, and takes a millimetre off the
 *          crown of the lane wall beside it. A taper of the same size bevels those ends
 *          instead, which is what they should look like anyway.
 */
module pocket(x0, x1, y0, y1, depth, r = -1, ch = -1, ch_x = -1) {
    radius = r < 0 ? pocket_radius : r;
    cy = ch < 0 ? chamfer : ch;
    cx = ch_x < 0 ? cy : ch_x;
    // Deepest of the two, so a chamfer that is generous along one axis and tight across the
    // other comes out at 45 degrees on its deep axis rather than being scaled down to the
    // tight one.
    c = max(cx, cy);
    over = depth >= full_depth ? 0.5 : 0;

    translate([0, 0, -depth - over])
    linear_extrude(depth + over)
    slot_2d(x0, x1, y0, y1, radius);

    hull() {
        translate([0, 0, -c])
        linear_extrude(CHAMFER_SLICE)
        slot_2d(x0, x1, y0, y1, radius);

        translate([0, 0, -CHAMFER_SLICE])
        linear_extrude(CHAMFER_SLICE)
        slot_2d(x0 - cx, x1 + cx, y0 - cy, y1 + cy, radius + min(cx, cy));
    }
}

/**
 * @brief Pump channel, running from the far wall into the access pit.
 * @details Square-cornered at the pit end and overlapping into the pit, which matters more
 *          than it looks. Drawn as an obround (radius = half the lane width) the channel ends
 *          in a 10.5mm dome, and the tube's flat end face - 20mm of it - jams against the
 *          shoulders of that dome 7.3mm before the pit, so nothing overhangs and the pit is
 *          unreachable. The overlap puts the corner fillets inside the pit, where the deeper
 *          cut removes them, leaving the full lane width clear right to the edge.
 */
module pump_cut() {
    pocket(x_min, iron_pocket_x1, pump_y0, pump_y1, pump_depth);
}

/**
 * @brief Handle bay at the pit end, tip channel running back to the far end, tapered between.
 */
module iron_cut() {
    // Overlaps into the pit for the same reason as the pump channel, so the corner fillets
    // cannot hold the handle's butt off the edge.
    pocket(iron_body_x0, iron_pocket_x1, iron_y0, iron_y1, iron_depth);
    pocket(x_min, iron_body_x0, iron_tip_y0, iron_tip_y0 + iron_tip_width, iron_depth,
        iron_tip_width / 2);

    // Taper, so a tip guided into the channel is not stopped by a square shoulder. Chamfered
    // the same way as a pocket; growing a hull by c is the same shape as hulling the grown
    // outlines, so the taper's own rim comes out at 45 too.
    translate([0, 0, -iron_depth])
    linear_extrude(iron_depth)
    iron_taper_2d(0);

    hull() {
        translate([0, 0, -chamfer])
        linear_extrude(CHAMFER_SLICE)
        iron_taper_2d(0);

        translate([0, 0, -CHAMFER_SLICE])
        linear_extrude(CHAMFER_SLICE)
        iron_taper_2d(chamfer);
    }
}

/**
 * @brief Cross-section of the taper between the handle bay and the tip channel.
 * @details Both ends are rounded rectangles 2 * iron_blend long, not the near-zero-length
 *          slices this used to hull. slot_2d clamps its corner radius to half the shorter
 *          side, so a 0.01mm-long slice can only carry a 0.004mm corner - the shoulders came
 *          out as two sharp lips across the pocket, which is not what the code asked for. At
 *          iron_blend = half the tip channel's width the channel end becomes a full circle,
 *          and the taper flows into the channel rather than meeting it at a corner.
 */
module iron_taper_2d(g) {
    hull() {
        slot_2d(iron_body_x0 - g, iron_body_x0 + 2 * iron_blend + g,
            iron_y0 - g, iron_y1 + g, iron_blend + g);
        slot_2d(iron_taper_x0 - g, iron_taper_x0 + 2 * iron_blend + g,
            iron_tip_y0 - g, iron_tip_y0 + iron_tip_width + g, iron_blend + g);
    }
}

module tips_cut() {
    for (bank = [0 : tip_bank_count - 1])
    for (slot = [0 : tip_slot_count - 1])
    let (sy = tips_y0 + slot * tip_slot_pitch)
    pocket(tip_bank_x0(bank), tip_bank_x0(bank) + tip_bay_len, sy, sy + tip_slot_width,
        tip_slot_depth, tip_slot_radius, tip_chamfer);
}

/**
 * @brief The only openings a finger can get into: one pit shared by the pump and the iron at
 *        the end of their lanes, and wells cut straight through the tip banks.
 * @details Cut to the top of the base, so each is as deep as the bin allows. Anything whose
 *          rim crosses the tip banks is chamfered with tip_chamfer rather than chamfer: at 1mm
 *          a rim would bevel away most of a 2mm tip wall's crown where it passes.
 */
module access_cut() {
    // The pit usually overlaps a tip well along the length, which leaves the wall between the
    // iron and tip lanes as a 3mm fin for that stretch. It is short and supported at both
    // ends, unlike a fin running the length of two aligned troughs, so it stays.
    pocket(pit_x0, pit_x1, pump_y0, iron_y1, full_depth);

    // Deep ramp along the slots, so each wall ends in a bevel running down toward the slot
    // floor instead of a square face. Nothing across them: a chamfer is taken over the depth
    // of its deeper axis, so even 0.4mm of side growth would be applied over the ramp's 5mm
    // and cut a 5mm-tall groove down the lane wall and the outer wall wherever a well passes.
    // The slots' own chamfer already bevels those crowns, over the whole length of the bank
    // rather than in patches.
    for (cx = tip_well_x)
    pocket(cx - tip_well_length / 2, cx + tip_well_length / 2, tips_y0, tips_y1,
        full_depth, pocket_radius, 0, well_ramp);
}

module spares_cut() {
    if (spare_a) pocket(spare_a_x0, x_max, pump_y0, iron_y1, full_depth);
    // Ramped along the slots like a well, and square across them for the same reason. The far
    // end of a bank presents the same wall ends against this compartment as it does against a
    // well. Growing toward +x as well only reaches the bin wall, which is never cut.
    if (spare_b) pocket(spare_b_x0, x_max, tips_y0, tips_y1, full_depth, pocket_radius,
        0, well_ramp);
}

module tray_cutter() {
    color("olive")
    union() {
        pump_cut();
        iron_cut();
        tips_cut();
        access_cut();
        spares_cut();
    }
}
