# Gridfinity

Three kinds of thing live here:

- **Baseplates** (`baseplates/`) — generated straight from upstream
  [kennetek/gridfinity-rebuilt-openscad](https://github.com/kennetek/gridfinity-rebuilt-openscad)
  with nothing but `-D` overrides. No `.scad` of ours; the commands below are the source.
- **Tool holders** — one folder per tool, our own `.scad` built against upstream's `src/`
  modules.
- **Boxes** (`boxes/`) — one parametric plain bin, for stacking under a tool holder.

Upstream is a submodule pinned to `910e22d8` (main as of 2025-08-31), which is what every
STL here was built from:

```sh
git submodule update --init gridfinity/gridfinity-rebuilt-openscad
```

## OpenSCAD version

Upstream's top-level `gridfinity-rebuilt-bins.scad` does **not** parse on OpenSCAD 2021.01
— trailing comma in the `echo(str(...))` at line 125; it needs a dev build. Upstream's
`src/` modules and `gridfinity-rebuilt-baseplate.scad` are fine on 2021.01, so our holders
`use` the `src/` modules directly and never touch that file.

`$fn=128` is this repo's convention (see `../CLAUDE.md`). It overrides upstream's `$fa`/`$fs`;
drop it for a faster, coarser render.

## Tool holders

One folder per tool, `.scad` and `.stl` together. Render from inside the folder — the
`use <../gridfinity-rebuilt-openscad/…>` paths are relative to it.

| Folder | Bin | External (mm) | Holds |
| --- | --- | --- | --- |
| `caliper-neiko-150/` | 6x2, 3u | 251.5 × 83.5 × 24.55 | Neiko 6"/150 mm digital caliper |
| `wera-tool-check-plus-2/` | 5x3, 5u | 209.5 × 125.5 × 38.55 | Wera Tool-Check PLUS 2, in its case |
| `pinecil-solder-tray/` | 5x3, 5u | 209.5 × 125.5 × 38.55 | Sleeved Pinecil + tip, desoldering pump, 8 spare tips |
| `fanttik-nex-s1-tray/` | 4x3, 8u | 167.5 × 125.5 × 59.55 | Two Ø35 × 153 mm capsules (Fanttik Nex S1 + companion), 24 hex bits |
| `ifixit-manta-tray/` | 6x5, 8u | 251.5 × 209.5 × 59.55 | iFixit Manta 112-bit kit — case top and bit tray, out of the case |

Every one of them asserts its own fit and echoes the resulting pocket, wall and floor
dimensions on each render, so a bad parameter fails loudly instead of printing.

```sh
cd caliper-neiko-150 && openscad -o caliper-neiko-150.stl caliper-neiko-150.scad
cd wera-tool-check-plus-2 && openscad -o wera-tool-check-plus-2.stl wera-tool-check-plus-2.scad
cd pinecil-solder-tray \
  && openscad -o pinecil-solder-tray-5x3x5u-209.5x125.5x38.5mm.stl pinecil-solder-tray.scad
cd fanttik-nex-s1-tray \
  && openscad -o fanttik-nex-s1-tray-4x3x8u-167.5x125.5x59.5mm.stl fanttik-nex-s1-tray.scad
cd ifixit-manta-tray \
  && openscad -o ifixit-manta-fit-test.stl ifixit-manta-fit-test.scad \
  && openscad -o ifixit-manta-tray-6x5x8u-251.5x209.5x59.5mm.stl ifixit-manta-tray.scad
```

### Gridfinity conformance

Every holder asserts that `gridx`, `gridy` and `gridz` are whole numbers, and that the
resulting body height is an exact multiple of 7 mm. Upstream does not check this: a
fractional `gridz` renders happily, and `enable_zsnap` would quietly round it up rather than
complain. Failing loudly beats resizing the bin behind your back.

Note that this is about the *bin*, not the contents. A holder is only useful in a stack if
whatever it holds also stays below the plane a stacked bin rests on — that is a separate
assert in each file, and it is what drives the choice of `gridz`.

### caliper-neiko-150

Neiko 6"/150mm digital caliper, stored closed and lying flat, display up. Beam channel,
a body pocket one back-plate step (2 mm) deeper so the caliper lies flat rather than
rocking, a full-width jaw bay, tapered transitions, an obround finger scoop cut to the deep
floor so a fingertip gets under the beam, and a 1 mm lead-in chamfer. Prints pocket-up, no
supports.

Caliper dimensions were **measured off the donor bin below** (subtracting its clearance),
not off a caliper. Verify before printing:

| Parameter | Value | Meaning |
| --- | --- | --- |
| `caliper_length` | 240 | Overall, jaws closed and depth rod retracted |
| `caliper_beam_width` | 16.8 | Beam width |
| `caliper_jaw_external` | 40 | External jaw reach past the beam's near edge |
| `caliper_jaw_internal` | 17 | Knife jaw reach past the beam's far edge |
| `caliper_jaw_length` | 23 | Jaw block along the beam, jaws closed |
| `caliper_body_length` / `_below` / `_above` | 57 / 19 / 12 | Slider body along the beam, and its reach either side |
| `caliper_body_gap` | 8 | Jaw block to body, along the beam |
| `caliper_body_thickness` | 14 | Thickest point, incl. thumb roller and lock screw |
| `caliper_slider_back_step` | 2 | Slider back plate proud of the beam's back face |

At those values: pocket 241.2 × 75.0, walls 4.2 mm at the ends and 3.3 mm beside the jaw
bay, body pocket 12.8 mm deep (bottoming out on the base), beam channel 10.8 mm. The
caliper stands 1.2 mm proud of the infill with 3.5 mm to spare under the rim. The file
asserts it fits and echoes all of the above.

Magnet pockets are on: `magnet_holes = true` gives 48 Ø6.5 × 2 mm pockets, four per base,
with crush ribs, an insertion chamfer, and kennetek's supportless roof so they bridge
themselves. `only_corners = true` drops that to 16. The caliper pocket bottoms out on the
base, so clearance between the two matters — there is 4 mm of material between a magnet
pocket's roof and the caliper pocket floor, echoed on every render. `screw_holes` is
available too but off.

### caliper-neiko-150-donor

Reconstruction of a downloaded third-party bin for the same caliper. The pocket was measured
off the mesh — a 1 mm height map for the outline plus exact planar-wall extraction for the
faces that are flat — and rebuilt as a chain of rounded cross-sections hulled together.
**Verified at IoU 0.959** against the original pocket footprint (112 mm² in the donor only,
265 mm² in the reconstruction only).

Its floors sit 1.2 mm lower relative to the bin body than kennetek's can: the donor's pocket
bottoms out on the top of the gridfinity base, and kennetek reserves 1.2 mm at the top of
the body for lip support. Depths here are therefore expressed against the infill rather than
copying the donor's literal 14 / 12 mm. Third-party design — check its licence before
publishing anything derived from it.

Its `magnet_holes` stays off: the original has no magnet pockets, and this file exists to
match it. Flip the flag if you want them anyway.

### wera-tool-check-plus-2

Wera Tool-Check PLUS 2 (05049056001) stored in its own case: one rounded pocket
183 × 85 × 22.5, plus finger pockets (r=18, biting 7 mm into the long walls) because a case
lying flush has nothing to grab.

Case width and thickness are hand-measured (85 mm at the widest, just under 23 mm). The
**length, 183 mm, is second-hand** — taken from JuKoDa03's
[Wera Toolcheck Plus Gridfinity](https://www.printables.com/model/1638487) (CC-BY-NC-SA, so
keep derivatives non-commercial), not measured. The hand-measured 160–170 mm reads short and
was not used; a 150 mm caliper cannot span the case, which is the cross-check.

5u, not 4u, and this is the interesting part. At 4u the pocket has to reach so deep that only
**0.8 mm of fill** is left above the base's hollow region. An earlier attempt at 0.3 mm made
CGAL emit `assertion violation!` and produce a mesh with three base cells that had **no floor
at all** — a real hole, not a preview artifact. 5u with a standard `base_thickness` leaves an
11.3 mm solid floor: no lowered base, no `enable_guards = false`, no slivers. The case top
lands at 33.8 mm against a 35 mm stacking plane, 1.2 mm clear.

### pinecil-solder-tray

Three lanes down the length of a 5x3 bin, printed and in use. Every cross-section is
hand-measured, because
[Pine64's published figures](https://pine64.org/documentation/Pinecil/Further_information/Specifications/)
are for a **bare** iron (16.2 × 12.8) and the one being stored has a silicone sleeve on it
(17.5 × 15, display up). Sizing off the published numbers made the pocket 0.1 mm too narrow to
accept the sleeve at all and 1.6 mm too shallow to keep the iron under the stacking plane —
the sleeve is worth more than a millimetre in both directions. The pump is likewise Ø19
measured against a catalogue Ø20.

Everything is laid out against the bin's **mouth**, 204.3 × 120.3, not its interior of
207.6 × 123.6 — see the gotcha below; the lip overhangs the interior by 1.65 mm per side, and
a pocket taken out to the interior's edge cannot be loaded from above. That costs 3.3 mm of
width, which is two tip slots.

| Lane | Across | Pocket | Depth |
| --- | --- | --- | --- |
| Pump | 20 | 176.2 × 20 straight channel, Ø19 tube | 18.8 |
| Iron | 18.7 | 104.2 handle bay tapering to a 72 × 8 tip channel | 15.6 |
| Tips | 75.6 | 2 banks × 8 slots of 106 × 7, walls 2.8 | 8 |

Leftovers become two plain compartments (40.1 × 41.7 and 28.3 × 75.6, both 26.8 mm deep).
Slot count is derived, not hard-coded: as many as fit at `tip_slot_width + tip_slot_wall`,
with the leftover width shared out between the walls instead of dumped at one edge. Every
extra millimetre of `tip_slot_width` costs about one slot per bank. That width, 7 mm, is
sized for the collar behind a tip's shaft and is the one figure here that is not measured —
worth checking against your own set.

**Getting things back out is what shapes the whole layout**, and the rule is that an opening
is only useful if the item does not fill it in plan view:

| Item | Fills its lane? | Opening | What a finger gets |
| --- | --- | --- | --- |
| Tips | No — Ø5-ish in a 75.6 mm bank | 2 wells of 30 × 75.6 cut to the base | 18.8 mm under a tip, 9.8 mm of open pit across each slot |
| Iron | Yes — 17.5 in 18.7 | Shared pit at the end of the lane | Butt at the pit edge, 11.2 mm of clearance under it |
| Pump | Yes — Ø19 in 20 | Same pit; the channel stops short | ≥14.5 mm of tube overhanging a 27 × 41.7 pit, 21.7 mm of open space beside it, 8 mm of step under it |

A trough cut *under* a lane-filling item is useless — the item is the lid of it and no finger
can get in. That was the first version of this tray and it was wrong. There is no room for a
~15 mm scoop at the *sides* of the pump or iron lanes either, because three lanes plus walls
already consume all 120.3 mm of reachable width, so the access has to come from the ends. Both lanes
therefore run into one shared open pit, with a stop wall past it so the pump cannot wander in
and tip.

Tip wells sit 30 mm in from each end of a bank, which puts them over the tip's plain shaft
(the first ~35 mm) rather than its collar, and leaves ~15 mm of slot at each end plus a
stretch in the middle to hold the tip captive.

Each slot wall ends in a **5 mm ramp** where it meets a well (`well_ramp`), instead of the
square 2.8 × 26.8 mm face it would otherwise present. The ramp runs along the slots only —
across them the wells are dead square. A chamfer is taken over the depth of its deeper axis,
so even 0.4 mm of side growth gets applied over the ramp's 5 mm and cuts a 5 mm-tall groove
down the lane wall and the outer wall wherever a well passes. The slots' own chamfer already
bevels those crowns, over the whole length of the bank instead of in patches — this is what
`pocket()`'s separate `ch`/`ch_x` chamfers exist for.

The ramp leaves 3 mm of wall standing at the well's edge, which is what keeps a Ø5 tip in its
own lane, and 10 / 6 / 10 mm of full-height crown between the wells. All three are asserted,
so a bigger ramp fails with the arithmetic rather than quietly merging the wells.

The taper from the handle bay into the tip channel runs 25 mm with a 4 mm blend at each end.
At `iron_blend` = half the channel width the channel end of the taper becomes a full circle,
so the shoulders flow into the channel instead of meeting it at a corner. They used to be two
sharp lips, because the taper hulled two 0.01 mm-thin slices and `slot_2d` clamps its radius
to half the shorter side — those slices could only carry a 0.004 mm corner.

`pump_depth` is derived rather than set: the shallowest channel that still keeps the tube's
crown `top_clearance` below the stacking plane. Every millimetre shallower is a millimetre
more step under the overhanging end, so at 5u it comes out at 18.8 mm — 8 mm of step, and
the crown finishes 0.2 mm proud of the surrounding field, which is another thing to catch.

5u, not 4u, for the same reason. The pit's floor is the top of the base either way, so what 4u
costs is the step between each item's own floor and that: the pump would get 1 mm instead of
8, and the iron's butt 4.2 mm instead of 11.2. 5u also matches the Wera holder, so the tool
layer is one height.

**5 units of length, not 6.** A sixth unit takes a second bank of tip slots end to end with
the first — 16 tips instead of 8 — but it also makes the part 251.5 mm long, which leaves
2.25 mm per side on an X1C plate and cannot be rotated out of trouble (45° needs 266.6 mm).
5x3 matches the Wera footprint, takes the pump and the iron unchanged since both fit inside
5 units, and is the one that got printed and put in the drawer. `-D gridx=6` renders the long
one if the tip count is ever worth the plate wrestling.

The rugged-case model set for the Pinecil
([Printables 345083](https://www.printables.com/model/345083)) contributed nothing but
corroboration: its inserts are generic rib-lined lanes — 186 × 28 × 14 for the iron,
140 × 28 for tips, pinched by sprung ribs — rather than shaped pockets, so there was no tool
geometry in it to reuse.

### fanttik-nex-s1-tray

Two plain round tubes side by side down the length of a 4x3 bin — the Fanttik Nex S1
screwdriver capsule and its companion, both ~Ø35 × 153 mm — over 24 sockets for 1/4" hex insert
bits. Those figures are **as given, not measured here**. The troughs run the full 162.3 mm of
the mouth rather than being walled in to the capsule's own length: that would buy a snug fit
nobody wants at the price of a non-standard end wall, so the ends are the bin's own 2.6 mm and
a capsule has 9.3 mm of end play.

**The whole layout is one sum: two capsules and three finger gaps have to share the mouth.**

| | Ø35 (this tray) | Ø43.1 (the first attempt) |
| --- | --- | --- |
| Two lanes, + 0.5 mm clearance a side | 72.0 | 88.2 |
| Left of the 120.3 mm mouth | 48.3 | 32.1 |
| Per gap, three of them | **16.1** | 10.7 |
| Verdict | pinch either flank from above | no gap a finger fits |

No length of bin changes that: the mouth is 120.3 mm whether the bin is 4 units long or 6. At
Ø43.1 the only way to reach the outer flank was a notch cut clean through the long wall and the
stacking lip, and the bin then had to be 8u to bury a tube it could no longer get hold of. At
Ø35 the sum comes out and both problems go away at once — the assert
`2 × lane_w + 3 × finger_min <= iy` is the one that decides it, and it fails loudly with the
arithmetic if a fatter capsule is ever put in.

**8u, which is the whole drawer budget** — 6.8 + 7×8 + 3.55 = 66.35 mm, level with every other
stack here. The height question has three answers and only one of them is free:

| | Interior | Headroom over the crown | Verdict |
| --- | --- | --- | --- |
| 6u | 33.8 | — | 1.2 mm short of Ø35. Reaching it needs the base thinned to a shell, guards off, and 0.0 mm of headroom |
| 7u | 40.8 | 5.8 | Fits, 7 mm shorter — but nothing gridfinity is 1 unit tall, so the unit it saves cannot be spent |
| **8u** | 47.8 | 12.8 | Fills the drawer exactly; the spare unit becomes air inside the tray instead of above it |

7u and 8u occupy the same drawer either way, so 8u is the default: it costs 7 mm of air and
buys a level drawer plus 12.8 mm of slack on a Ø35 figure that was **given, not measured**. The
crown sits at 42 mm against an infill top of 54.8, a stacking plane of 56 and a rim of 59.55,
and unlike every other holder here this one still stacks with its contents in.

The lanes are **cylindrical troughs**, Ø36 for a Ø35 tube, cut into an 18 mm block that fills
the bottom of the pocket. The trough's axis sits exactly at the block's top face, so each
capsule nests over its whole lower surface and is wrapped to 0.5 mm past its own equator. It
cannot move in any direction but straight up, and straight up is clear because the trough is
the larger radius of the two — at every height above the contact line the trough is wider than
the tube. Taking the trough any deeper than its axis would close the mouth over the capsule and
trap it, which is `cradle_height`'s assert.

Height-mapped down the trough: 7.0 mm at the axis, then 9.5 / 12.6 / 15.2 / 19.3 climbing to
the 25.0 mm rim — `25 − √(18² − d²)` to within 0.1 mm at every sample, so it is a true circle
and not a stepped approximation of one.

**A cradle and a finger cannot occupy the same millimetres.** Material that holds a tube below
its equator is also material between your fingers and the tube below its equator; no shape is
both. So the block is broken clean through over 60 mm at mid-length, and there the gaps run to
the floor — 16.6 mm on the outer flank, 17.1 mm between the two. Thumb one side, finger the
other, pinch across the widest point, lift straight out. That break is the only grip the tray
has, which is why it is asserted to be at least two fingers wide; the alternative, a shallower
trough that leaves the flanks reachable along the whole length, costs the nesting and is
`cradle_height` set below the radius.

**The block's top faces are dead area, so they carry the bits.** Three strips — one between the
capsules, one outboard of each — cut by the same 60 mm break into six runs, four sockets to a
run, 24 in all:

| | Width | Wall each side of a socket |
| --- | --- | --- |
| Middle strip | 12.1 | 2.55 |
| Outer strips | 14.1 | 3.55 |
| Along a run | 4 sockets at 11.85 pitch | 3.76 between, and at both ends |

The hexes lie **flats across the strip**, and that is the only reason the middle row exists: a
hexagon's corners stand 2/√3 further out than its flats, so 7.0 mm across flats is 8.08 mm
across corners, and 8.08 + 2 × 2.5 mm of wall does not go into 12.1 mm while 7.0 + 5.0 does.
Turned the other way the middle strip has to be dropped, costing 8 of the 24 sockets.

Sockets are 15 mm into the 18 mm block, leaving a 3 mm floor, so a standard 25 mm bit stands
10 mm proud at 35 mm — 7 mm below the capsule's crown and 21 mm below the stacking plane. The
bits change nothing about the tray's height or its stacking, and that is asserted rather than
assumed: 50 mm power bits would break it. Socket clearance is deliberately loose at 0.65 mm on
the across-flats size, because a socket a bit will not drop into is worse than one it rattles
in. The C-ring groove 8 mm from a bit's back end is recorded in the header and **not used** — a
printed detent would have to be a ~0.3 mm bump and would make every bit fight its way in and
out.

### ifixit-manta-tray

The iFixit Manta 112-bit driver kit, taken out of its case: the case **top** lying flat on the
floor, the **bit tray** sitting on the top, bits standing proud. The case bottom is thrown
away — the pocket is the case bottom. One plain 217.5 × 177 × 49.8 mm box with R6 corners, a
1 mm lead-in chamfer and two finger scallops; nothing else.

Manta dimensions are the **donor's, not measured**: "iFixit Manta Gridfinity" from Printables,
a 6x5x9u SolidWorks solid, read out of its STEP with FreeCAD. Its cavity is two levels —
217.5 × 177.0 × 19.0 for the case top (floor at z=12) and 217.5 × 176.0 above it for the bit
tray, R6 internal corners, 17.0 / 16.25 mm walls. The pocket here is the larger of the two, so
it contains both.

The only independent check is iFixit's own 215.9 × 177.8 × 38.1 mm (8.5 × 7 × 1.5"), and **it
does not fully agree**:

| | Pocket | iFixit | Margin |
| --- | --- | --- | --- |
| Long axis | 217.5 | 215.9 | +1.6 |
| Short axis | **177.0** | **177.8** | **−0.8** |

Both iFixit figures are round inches, so they are nominal and near-certainly rounded up — but
that is an argument, not a measurement, which is what the fit test is for. Widening the pocket is
not free either: 177 → 179 takes the scallops' wall from 3.65 mm to 2.65 at the lip.

**One pocket, not the donor's two.** The donor slides the case top in through a slot in the long
face and seats the bit tray on the slot's roof. That roof is a 217.5 × 16.75 × 32 mm bar carried
at its two ends only: printed base-down it is a 217 mm bridge at z=31, and the supports under it
come out through a 19 × 177 mm slot. Dropping the slot loses the ability to pull the case top
without lifting the tray, and buys a bin that prints with no supports at all.

**The scallops are the other thing the donor does not have.** A tray filling 217.5 × 177 of a
217.5 × 177 pocket has no edge to grip and no gap to reach into, so the pocket grows two R22
bites into the long walls at mid-length — 10 mm past the pocket face, 36.9 mm across where they
break through, cut to the full 49.8 mm depth. Thumb one side, fingers the other, pinch the
tray's flank, lift. Full depth rather than down to the tray's seat because the same scallop then
reaches the case top too; a scallop stopping at z=31 would leave the top as unreachable as the
tray was.

10 mm of bite is what the wall affords, not what a finger would prefer, and the binding number
is not the one at the infill:

| | Wall beside the pocket | Left after a 10 mm bite |
| --- | --- | --- |
| At the infill (0.95 mm wall) | 15.3 | 5.3 |
| **At the stacking lip (2.6 mm inward)** | **13.65** | **3.65** |

The lip is what binds, and it is what the assert measures. 12 mm of bite leaves 1.65 mm and is
not a wall.

**8u, on one measurement: 51.4 mm**, bottom of the case top to the tip of the tallest bit. The
pocket floor is the base's own top face at 7 mm — the lowest a floor goes over a solid base — so
everything finishes at 58.4 against an 8u rim of 59.55:

| | z | Against the bin |
| --- | --- | --- |
| Pocket floor (= base top) | 7 | 4 mm clear of the magnet pockets' roofs |
| Bit tray seats | 26 | on the case top's 19 mm — donor figure, reported, not cut for |
| Top of the tallest bit | **58.4** | **1.15 mm under the rim**, 3.6 over the pocket mouth, 2.4 over the stacking plane |

6.8 + 59.55 = **66.35 mm on the screw-together plate**, level with every other stack here.
Nothing stacks on it, which costs nothing: 8 units is the whole budget and this bin is all of
them. The 1.15 mm is the only thing between this and a 9u bin that overruns the drawer by 7 mm,
so it is asserted rather than assumed.

The first draft of this file was 9u, for 56 mm of contents that were one donor figure plus two
estimates (19 + 21 + 16). The 51.4 is measured. That is the whole difference between a bin that
fits the drawer and one that does not.

**Print `ifixit-manta-fit-test.scad` first.** It is the pocket's outline — same variables, pulled
in through `use`, so it cannot drift — as a 3 mm ring, 5 mm tall, ~20 minutes. Drop the case top
in. If it seats, print the bin; if it fouls, measure the top and set `pocket_length` /
`pocket_width`, checking the scallop assert still passes. Print the gauge with a brim.

## Boxes

`boxes/box.scad` is upstream's standard bin with nothing added. It exists as our own file
only because upstream's top-level `gridfinity-rebuilt-bins.scad` does not parse on
OpenSCAD 2021.01 (see above). Its purpose is to fill the space *under* a tool holder, so the
drawer is not half air.

```sh
cd boxes
openscad -o box-5x3x3u-209.5x125.5x24.5mm.stl -D gridx=5 -D gridy=3 -D gridz=3 box.scad
```

Every relevant dimension goes in the filename, and the file echoes the name it thinks it
should have. Parameters: `gridx`, `gridy`, `gridz`, `divx`/`divy` (compartment grid), `depth`
(0 = full), `scoop` (1 = full sweep-out scoop, **0 = none, the default**), `magnet_holes`, `screw_holes`,
`only_corners`.

Checked in: `box-6x2x5u`, `box-5x3x4u`, `box-5x3x3u`, `box-6x3x3u`, `box-3x3x8u`,
`box-3x3x4u`, `box-4x3x8u`, `box-4x3x4u`, `box-6x5x8u`.

`box-6x5x8u` is the largest box the plate allows without touching printer settings: same
251.5 × 209.5 footprint as `ifixit-manta-tray`, a full drawer's 8 units, 30 grid cells of
open tub. 6x6 (251.5 × 251.5) does render and clears the plate by the same 2.25 mm per side,
but with only 4.5 mm of total slack in Y it cannot be nudged out of the filament-cutter
exclusion zone — it needs AMS cutting off (see [Printing on an X1C](#printing-on-an-x1c)).

The 3x3s and 4x3s are free-standing storage rather than stack fillers, and the 8u/4u pair
splits the drawer budget exactly: on the 6.8 mm screw-together plate, one 8u box comes to
66.35 mm and two 4u boxes stacked come to the same, so either arrangement lands level with
the tool stacks.

Every checked-in box is square inside: one full-depth compartment, flat floor, `scoop = 0`.
A scoop only helps when you tip a bin to pour parts out; in a stacked drawer it just steals
floor at one end and stops flat-bottomed things sitting level. The bottom edges keep the
small fillet `compartment_cutter()` always applies. Verified flat — a topmost-surface height
map over the whole interior reads a constant 7.0 mm floor.

It uses `compartment_cutter()` with an explicit size rather than upstream's
`cut_compartment_auto()`. The latter reaches for `grid_element_current()` to place label
tabs, and that special variable does not resolve from a `use`d file's children — the cost is
no label tabs.

## Stacking and drawer height

Gridfinity stacks unconditionally — that part is measured, not assumed. Two 3u bins
intersect at an offset of 20.5 mm and are clear at 21.0 mm, so the pitch is exactly 7 mm per
unit. What is *not* guaranteed is that the contents clear the plane a stacked bin sits on:
that plane is the bin body's top face, 7·u above its own base, and anything proud of it
fouls the bin above.

That is why `caliper-neiko-150.scad` uses `base_thickness = 4` instead of the default 7. With
a full base, a 3u bin only offers 12.8 mm of pocket, leaving the 14 mm-thick caliper 1.2 mm
proud — exactly flush with the stacking plane, so a bin on top would rest on the caliper's
display. Lowering `base_thickness` hands 3 mm of the base over to the infill, which allows
the full 14 mm pocket at the same external height. The caliper now tops out at 19.8 mm
against a stacking plane of 21 mm: **1.2 mm of clearance**, asserted on every render.

That change alone is not enough, and the failure is invisible unless you map the whole floor.
A lowered `base_thickness` makes the base a shell, and its internal cell walls stand at
z=7.0 — 1.18 mm above the 5.82 mm pocket floor, on a 42 mm grid straight through the pocket
(555 mm² of ridge). The caliper would have rested on the ridges, back at 21.0 mm and flush
again. Hence `bin_render(bin, enable_guards = false)`, which puts the base inside the
difference so the cutter takes them. Verified after: 0 mm² of floor between z 6.0 and 7.5,
two levels only (5.82 deep, 7.82 channel), with the base's outer profile, the stacking lip
and the magnet pockets all untouched — the cutter is inset ≥3.3 mm from the walls.

The alternative, if the shell ever causes trouble: `gridz = 4` with a normal solid base gives
the same 1.2 mm clearance with no ridges to fight, and costs nothing in the drawer —
4u + 4u is the same 8 units as 3u + 5u. The Wera holder took exactly that route, for a
different reason (see above): a thin sliver of fill over a lowered base is not just fragile,
it is enough to make CGAL produce a corrupt mesh. The caliper's floor is 1.8 mm of fill over
its lowered base, which renders clean — the same mechanism at a little over twice the margin.

How much each baseplate raises a bin off the drawer floor, measured the same way (the bin's
base sinks into the plate):

| Under the bin | Plate height | Adds to the stack |
| --- | --- | --- |
| Nothing | — | 0 |
| Thin plate (`style_plate=0`) | 5 | 0.25 |
| Magnet-light (`style_plate=2`) | 9.35 | 4.4 |
| Screw-together (`style_plate=3`) | 11.75 | 6.8 |

Total = plate + 7 mm × (all bin units) + 3.55 mm for the top bin's lip.

**The drawer these are for is ~67 mm.** On the screw-together baseplate that is a budget of
**8 bin units**: 6.8 + 7×8 + 3.55 = 66.35 mm, with 0.65 mm to spare. Nine units overruns at
73.35. On the magnet-light plate the same 8 units come to 63.95 mm, leaving 3 mm.

The tool holders go on top, with a plain box under each to fill the rest of the budget —
stacking two shaped holders on each other wastes the pocket of the lower one:

| Stack (bottom → top) | Units | Height on screw-together |
| --- | --- | --- |
| `box-5x3x3u` + `pinecil-solder-tray` (5u) | 8 | 66.35 |
| `box-5x3x3u` + `wera-tool-check-plus-2` (5u) | 8 | 66.35 |
| `box-6x2x5u` + `caliper-neiko-150` (3u) | 8 | 66.35 |
| `box-3x3x8u` / `box-4x3x8u` / `box-6x5x8u` alone | 8 | 66.35 |
| two 4u boxes of the same footprint | 8 | 66.35 |
| `fanttik-nex-s1-tray` (8u) alone | 8 | 66.35 |
| `ifixit-manta-tray` (8u) alone | 8 | 66.35 |

`ifixit-manta-tray` is the tightest of these and the only one whose *contents* decide `gridz`
rather than its pocket: 51.4 mm of measured kit on a 7 mm floor finishes 1.15 mm inside the 8u
rim. 9u would have overrun the drawer by 7 mm.

`box-5x3x3u` partners both 5u holders, so print two. `box-5x3x4u` is left over from the Wera
holder's earlier 4u form and `box-6x3x3u` from the tray's earlier 6-wide form; neither has a
partner now.

## Printing on an X1C

The 6-unit length is the problem: 251.5 mm against a 256 × 256 mm plate. Rotating helps only
if the part is narrow, because a 45° bounding box is `(w + h) / √2` on both axes.

| Part | 0° | 45° | Verdict |
| --- | --- | --- | --- |
| 6x2 (caliper) | 251.5 × 83.5 | **236.9 × 236.9** | Rotate 45°: 9.5 mm all round. |
| 5x3 (Wera, tray) | **209.5 × 125.5** | 236.9 × 236.9 | Fine at 0°. |
| 6x3 (`-D gridx=6` tray, `box-6x3x3u`) | 251.5 × 125.5 | 266.6 — does not fit | 0° only, 2.25 mm per side. |
| 3x3 (`box-3x3x8u`, `box-3x3x4u`) | **125.5 × 125.5** | 177.5 × 177.5 | Fine at 0°, half the plate. |
| 4x3 (`box-4x3x8u`, `box-4x3x4u`, `fanttik-nex-s1-tray`) | **167.5 × 125.5** | 207.2 × 207.2 | Fine at 0°. |
| 6x5 (`ifixit-manta-tray`, `box-6x5x8u`) | 251.5 × 209.5 | 326.0 — does not fit | 0° only, 2.25 mm per side. The plate is why 6 units is the ceiling. |
| 6x6 (not checked in) | 251.5 × 251.5 | 355.7 — does not fit | Fits by 2.25 mm per side, but 4.5 mm of slack in Y is not enough to clear the filament-cutter zone: AMS cutting off only. |

For the 6x2, rotated 45° and centred, a corner lands about 9.5 mm from the front-left plate
corner, which is inside the 18 × 28 mm filament-cutter exclusion zone. Either nudge the part
~10 mm toward the back-right (236.9 + 19 = 255.9 mm, so it still fits), or print without AMS
filament cutting, which is when that zone applies.

For a 6x3 there is no rotation that helps: print it at 0°, with no brim, and expect the
slicer to grumble about the plate boundary. This is why the tray is 5 units long rather than
6, at the cost of a bank of tip slots.

All of these print pockets-up with no supports. The magnet pockets bridge themselves
(`supportless = true`), and every pocket wall is vertical.

## Baseplates

`baseplates/baseplate-*-magnet-m3-countersink.stl` — screw-together, magnet pockets, M3 holes
to bolt neighbouring plates together, countersunk through-holes for mounting.

Named `<gridx>x<gridy>` with the **larger number first**, so the name is also the print
orientation: X is the long axis. A plate is 90°-symmetric, so `5x3` and `3x5` are the same
part — only one of each pair is checked in.

Footprint is a flat 42 mm per base, unlike a bin's 41.5 mm — the plate is the full pitch.

| File | Bases | Footprint (mm) |
| --- | --- | --- |
| `baseplate-3x1-…` | 3 | 126 × 42 |
| `baseplate-5x1-…` | 5 | 210 × 42 |
| `baseplate-6x1-…` | 6 | 252 × 42 |
| `baseplate-4x3-…` | 12 | 168 × 126 |
| `baseplate-5x3-…` | 15 | 210 × 126 |
| `baseplate-6x3-…` | 18 | 252 × 126 |
| `baseplate-5x4-…` | 20 | 210 × 168 |
| `baseplate-5x5-…` | 25 | 210 × 210 |

All are 11.75 mm tall. The 6-wide plates are 252 mm on an X1C's 256 mm plate — 2 mm per
side, 0° only, and no rotation helps (see [Printing on an X1C](#printing-on-an-x1c)).

```sh
cd gridfinity-rebuilt-openscad
for size in 3x1 5x1 6x1 4x3 5x3 6x3 5x4 5x5; do
  x=${size%x*}; y=${size#*x}
  openscad -o ../baseplates/baseplate-$size-magnet-m3-countersink.stl \
    -D gridx=$x -D gridy=$y -D style_plate=3 -D style_hole=1 \
    -D enable_magnet=true -D '$fn=128' \
    gridfinity-rebuilt-baseplate.scad
done
```

Same plate without the screw-together holes — functional equivalent of
[Magnet Light Baseplate](https://www.printables.com/model/250550-gridfinity-magnet-light-baseplate)
(that model is Fusion-only; no OpenSCAD source exists). Not checked in:

```sh
cd gridfinity-rebuilt-openscad
openscad -o ../baseplates/baseplate-3x1-magnet.stl \
  -D gridx=3 -D gridy=1 -D style_plate=2 \
  -D enable_magnet=true -D '$fn=128' \
  gridfinity-rebuilt-baseplate.scad
```

### Baseplate parameters

| Parameter | Values |
| --- | --- |
| `gridx`, `gridy` | Bases per axis. 42 mm each. |
| `style_plate` | `0` thin, `1` weighted, `2` skeletonized, `3` screw together, `4` screw together minimal |
| `style_hole` | `0` none, `1` countersink, `2` counterbore — mounting holes only |
| `enable_magnet` | Ø6.5 × 2 mm pockets, 4 per base |
| `crush_ribs`, `chamfer_holes` | Press fit + insertion chamfer on the magnet pockets, both default true |
| `d_screw`, `d_screw_head`, `n_screws` | Screw-together geometry. Defaults 3.35 / 5 / 1 — M3 clearance. |
| `distancex`, `distancey`, `fitx`, `fity` | Pad out to a drawer size instead of a whole number of bases |

Resulting heights: `style_plate=0` → 5 mm, `2` → 9.35 mm, `3`/`4` → 11.75 mm.

## Gotchas

- **`style_plate=0` and `4` ignore `enable_magnet` and `style_hole`.** Both set `minimal`,
  which skips the hole cutters entirely; the thin plate is only 5 mm tall, with nowhere to
  seat a magnet. Use `2` for magnets without side screws, `3` for magnets with them.
- **Countersinks flare on the bottom face**, not the socket side — `cone()` is widest at
  z=0 and tapers upward. The screw head recesses toward the drawer, so a screw driven down
  from inside the socket sits proud. No upstream option flips this.
- **Magnet pockets open upward** into the socket floor, so magnets go in from the top.
- **`bin_render()` children are cutters** placed at the top of the bin infill, and must be
  modelled downwards from z=0. That is the hook our holders use. Children are differenced
  before the base is unioned on, so a cutter deeper than the infill is harmlessly clamped —
  the base's top face becomes the pocket floor.
- **A lowered `base_thickness` leaves ridges in the pocket floor.** The base becomes a shell
  whose internal cell walls reach BASE_HEIGHT, standing above any pocket cut deeper than that
  on a 42 mm grid. Pair it with `enable_guards = false` or the extra depth is fictional for
  anything rigid. Probing two points is not enough to catch this — map the floor.
- **Never round corners with `offset(r) offset(-r)`** — it silently deletes anything thinner
  than 2r, which quietly dropped every thin taper station in the caliper pockets (the deep
  pocket came out at 2918 mm² instead of 5970). Grow a shrunken square instead, with the
  radius clamped to half the smaller side.
- **A sliver of fill over a lowered base produces a corrupt mesh, not a thin floor.** 0.3 mm
  of material above the hollow region of a lite base gave `CGAL ERROR: assertion violation!`
  and an STL with three base cells that had no floor at all. Keep several millimetres, or use
  a standard base and one more unit of height. This is what `min_floor` in the Wera holder
  guards against.
- **Extruding a grown outline gives a step, not a chamfer.** `offset(r=c)` extruded `c` tall
  is a square ledge, and where it crosses a wall it notches the top `c` out of it — on the
  solder tray that put a 1 × 1 mm notch in every tip wall at every well edge, and took a
  millimetre off the crown of the lane wall beside it. A real 45° taper is a `hull()` between
  the outline at the bottom of the chamfer and the same outline grown by the chamfer at the
  top. All three holders now do that.
- **Chamfer one convex piece at a time, never their union.** `hull()` over a union bridges
  straight across concave junctions and fills them in — the caliper's jaw bay would swallow
  its scoop. Keep every pocket outline convex (a rounded rectangle, or a hull of two of them),
  chamfer each separately, and union the results; the crease left at each junction is what
  chamfering a union should look like anyway.
- **A chamfer still grows every outline toward its neighbours.** A 1 mm chamfer on slots 2 mm
  apart leaves nothing of the wall between them. Chamfer thin-walled banks smaller —
  `tip_chamfer = 0.4` in the solder tray, vs `chamfer = 1` everywhere else, and anything whose
  rim crosses the tip banks uses the small one. Where a chamfer wants to be generous along one
  axis and tight across the other, grow the two axes separately rather than compromising on
  one figure — but note the depth comes from the *deeper* axis, so a small growth on the other
  is applied over that whole depth. 0.4 mm across a 5 mm ramp is not a 0.4 mm bevel, it is a
  5 mm-tall groove. Use zero on the tight axis unless the neighbour can spare the material.
- **`slot_2d` clamps its radius to half the shorter side, and a thin slice has no shorter side
  to spare.** Hulling two 0.01 mm slices to make a taper silently reduces the requested corner
  to 0.004 mm, so the taper's shoulders come out as sharp wedges no matter what radius the
  code asks for. Give each end of a taper real length — at least twice its radius.
- **Verify a render by counting shells, not by probing points.** Spot probes disagreed with
  each other on the caliper's floor ridges and missed the Wera's missing floors entirely.
  Height-map the whole floor, and check the mesh is closed and single-shelled.
- **Rounded pocket ends hold a flat-ended item back from the end of the pocket**, by
  `r − √(r² − off²)` at the item's shoulders. It bites hardest at the obvious radius: a Ø20
  tube in an obround 21 mm channel stops **7.3 mm** short of the end, which silently deleted
  the pump's entire overhang into the access pit, and a 106 mm slot rounded at 3.5 only holds
  a 103.9 mm tip. Either use a small radius, or run the cut on past the end into whatever
  deeper cut follows it so the fillets land inside that instead (`pit_overlap`).
- **A bin's mouth is 1.65 mm narrower per side than `bin_get_infill_size_mm` says.** The
  stacking lip protrudes `STACKING_LIP_SIZE.x` = 2.6 mm inward from the outer surface while
  the wall at infill level is 0.95 mm, so it overhangs the interior by the difference — and
  `bin_render` unions the wall on *after* differencing the cutter, so a pocket taken out to the
  infill edge keeps that overhang. It is a pocket nothing can be lowered into. This made the
  solder tray's 20 mm pump channel an 18.4 mm mouth for a Ø19 tube, invisible in every
  cross-section because the constriction is 3 mm above the floor. Lay pockets out inside
  `infill − 2 × (STACKING_LIP_SIZE.x − wall)` and check with a vertical ray: an overhang shows
  up as a *second* material span above the pocket. The caliper and Wera pockets are inset far
  enough not to care; a plain box's compartments are overhung, which is true of every
  gridfinity bin and fine for loose contents.
- **Published dimensions describe the bare tool, and you are not storing the bare tool.**
  Pine64's 16.2 × 12.8 is a Pinecil with no silicone sleeve; the sleeved one is 17.5 × 15,
  which is more than a millimetre in both directions and enough to make the pocket unusable.
  The Wera holder went wrong the other way, off packaging dimensions rather than the tool.
  Measure the thing in the state it will be put away in — sleeve, case, tip fitted — and put
  in the header where each number came from.
- **A finger needs an opening the item does not fill in plan view.** Cutting a trough under
  something that fills its lane produces a slot with the item as its lid — geometrically
  deeper, practically useless. It works for tips (Ø5 in a 79 mm bank) and not for a Ø20 tube
  in a 21 mm channel. Lane-filling items need an opening at the end of the lane, or borrowed
  from a neighbour's dead space; and the answer is never "add depth", it is "add plan area".
- **Burying an item is only free if there is plan area left beside it.** Enclosing something is
  what makes a bin stackable, but it also takes away the one grip that always works — reaching
  over the top of a thing that stands proud — so it has to be paid for in width. Two Ø35 tubes
  leave 16.1 mm in each of three gaps, enough to reach either flank wherever the cradle is
  broken, so burying them is free; two Ø43.1 tubes leave 10.7 mm, and burying those meant a
  notch hacked through the wall to reach a flank at all. Do the width sum before
  choosing the height. If a bin genuinely has to be deeper than it is reachable, the clearance
  can be taken from *outside*: a notch through the wall and the stacking lip, cut in a
  top-level `difference()` around `bin_render` — `bin_render` unions the wall and the lip on
  *after* differencing its children, so a cutter handed to it cannot reach them — stopping a
  couple of millimetres above the pocket floor so it is not coplanar with it.
- **A hexagon is 2/√3 wider across its corners than across its flats, so its orientation is a
  fit constraint, not a detail.** A 1/4" bit socket at 7.0 mm across flats needs 8.08 mm of
  strip if a corner faces the narrow way. On the Fanttik tray's 12.1 mm middle strip that is
  the difference between 2.55 mm walls and none at all — turn the hex and the row disappears.
  Lay hexes flats-across-the-narrow-dimension by default: `circle($fn=6)` puts a vertex on +x,
  so it already is, but only until something rotates it.
- **A cradle and a finger want the same millimetres, so break the cradle rather than shrink
  it.** Anything holding a round item below its equator also stands between your fingers and
  the part of it worth pinching, and there is no profile that does one and not the other. The
  choice is where along the length to spend it: a shallow cradle gives a weak nest and access
  everywhere, a full one gives a perfect nest and access nowhere. Cutting the full cradle clean
  through at one station gives both — the Fanttik tray wraps 90° of each capsule over 96 mm of
  its length and has a 60 mm hole through the block at mid-length, which is where a hand goes
  anyway. Size that break for two fingers, not one, and assert it.
- **Cut a cylindrical trough out of a slab; never set pads beside one.** Both give the same
  cradle, but if the floor beside the trough is at a different level from the trough's *rim*,
  the material between them tapers to nothing where the cylinder goes tangent to that floor's
  edge — a fin rising the full difference, not a wall. `slab − cylinder` cannot produce one,
  because the trough's rim is the slab's top face by construction and the two surfaces meet at
  a real edge. Then the trough's depth is just how tall the slab is, and the mouth width falls
  out of it as `2√(r² − (r − h)²)`.
- **Every bin from `bin_render` has a few thousand edges shared by more than two faces**, all
  of them inside the magnet pockets at z 0.4–1.8 — upstream's crush ribs. It is identical in
  kind and count across every bin here (4128 for the Wera, 4348 for a plain box, 4824 for the
  solder tray), there are no boundary edges, and each mesh is one closed shell. Not worth
  chasing.
- `gridx=0`/`gridy=0` (padding-only spacer strips) is broken upstream: `grid_foreach`
  evaluates `[0:count-1]` as `[0:-1]`, which OpenSCAD reverses, tripping the negative-index
  assertion in `src/helpers/grid.scad`. Needs a `count > 0` guard, plus padding-aware depth
  in `cutter_screw_together` if the strip is wider than 21 mm.
