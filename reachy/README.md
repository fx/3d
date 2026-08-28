# Reachy Mini

Cosmetic add-ons for the Pollen Robotics Reachy Mini, plus the reference
geometry they are fitted to.

```
head-helmet.scad / .stl        cosmetic helmet, slips over the assembled head
body-skin.scad                 variant A: tight skin, turns with the body
body-skin-front.stl / -back    the two halves it renders
body-shell.scad                variant B: static shell the robot sits inside
body-shell-front.stl / -back   the two halves it renders
body-outline.scad              GENERATED r(z, azimuth) of the body, for body-skin
body-envelope.scad             GENERATED r(z) profiles, for body-shell
reference/                     reframed assemblies used for fitting (generated)
reference/upstream/            unmodified upstream part meshes (see ATTRIBUTION)
reference/body_swept_profile.csv   swept radius of the turning assembly, per 5 mm
reference/body_outline.csv     the same outline table, for inspection
reference/body_insertion_envelope.csv   body profile and insertion envelope
tools/reachy_frames.py         frames, transforms, STL helpers
tools/fetch_reference.py       pull upstream meshes from LFS, build reference/
tools/measure_body.py          the body measurements quoted below
tools/make_body_outline.py     build body-outline.scad from body_rotating.stl
tools/make_insertion_envelope.py  build body-envelope.scad
tools/check_clearances.py      every part vs everything that moves; exits nonzero
tools/check_overhangs.py       downward faces steeper than 45 deg, per part
```

```
python3 tools/fetch_reference.py      # numpy only, talks to the LFS batch API
python3 tools/make_body_outline.py
python3 tools/make_insertion_envelope.py
for h in front back; do
  openscad -o body-skin-$h.stl  -D "HALF=\"$h\"" body-skin.scad
  openscad -o body-shell-$h.stl -D "HALF=\"$h\"" body-shell.scad
done
python3 tools/check_clearances.py
python3 tools/check_overhangs.py
```

## Frames

Everything is millimetres. Upstream MJCF is metres, so the tools scale by 1000.

**WORLD** — the MJCF world frame. `+Z` up, origin at the base of `body_foot`.
`+X` is the robot's **front** (the camera sits at azimuth 0). The `yaw_body`
axis is world `+Z` through `x = y = 0`, range ±160°.

**HEAD** — the local frame of `neck_reference_3dprint`, which is also the frame
`head_front` / `head_back` / `head_mic` are expressed in. `+X` left-right, `+Y`
towards the back, `+Z` up, origin at the centre of the head shell.

At the home pose HEAD is world-aligned but rotated 90° about Z:

| HEAD | WORLD |
|---|---|
| `+X` (the 151 mm width) | `+Y` |
| `+Y` (towards the back) | `−X` |
| `+Z` | `+Z` |
| origin | `(−5, 0, 202.07)` |

`tools/reachy_frames.py` holds `T_HEAD_IN_WORLD` and every intermediate
transform, transcribed from `mjcf/reachy_mini.xml` at the home pose.

## Head measurements

The assembled outer shell (`head_front` + `head_back` + `head_mic` +
`antenna_holder_*`) fits a superellipsoid in HEAD to within about a millimetre:

```
|x/75.7|^6 + |y/46.9|^6 + |z/47.4|^6 = 1
```

so 151 mm wide, 94 mm deep, 95 mm tall, shaped like a rounded box rather than an
ellipsoid — at 99 % of full height it is still 63 % of full width.

**Head plate pins.** `neck_reference_3dprint` carries the four bosses the head
shells screw onto. In its own local frame, pins along `+Z`, tops coplanar at
`z = −27.60`:

| pin | x | y | OD | bore | free length |
|---|---|---|---|---|---|
| 1 | −44 | −18 | 6.0 | 2.2 | 10.8 |
| 2 | −26 | +13 | 6.0 | 2.2 | 9.4 |
| 3 | +26 | +13 | 6.0 | 2.2 | 9.4 |
| 4 | +44 | −18 | 6.0 | 2.2 | 10.8 |

Mirror-symmetric about `x = 0`: front pair 88 mm apart, rear pair 52 mm, 31 mm
between rows. 2.2 mm bore is a self-tapping M2.5 boss.

**Antennas.** Hinges at HEAD `(±52.19, 31.76, 19.52)`, axes
`(±0.4973, −0.8613, −0.1045)`. No joint range in the MJCF and none in the SDK —
treat them as continuous rotation. In its own hinge frame one antenna sweeps:

| region | radius | along the axis |
|---|---|---|
| arm | 12 … 168.7 | −15.0 … −5.6 |
| base boss | 0 … 12 | −16.0 … +5.6 |

The arm sweep is a thin disc, and the head shell grazes it at `−4.51` — 0.8 mm
of designed-in clearance. Anything added to the outside of the head in that band
gets hit, which is what shapes the helmet's antenna scallops.

`reference/antenna_envelope_{left,right}.stl` are that envelope revolved through
a full turn, placed in HEAD.

## head-helmet

Purely cosmetic shell that slips over the assembled head from above. Parametric,
no mesh import.

| | |
|---|---|
| wall | 0.6 mm |
| fit | `CLEAR = −0.8`, i.e. 0.44 mm interference at the tightest patch; that friction is the only retention |
| rim | `z = −10` in HEAD |
| mass | 18.9 cm³, ~23 g PLA |
| coverage | 81 % of the head above the rim (front 100 %, top 89 %, rear 68 %) |
| antennas | full 360°, verified 0/1 512 864 sweep vertices inside the shell |

Rim height is set by clearance to `body_top` when the head rolls, not by looks.
At `RIM_Z = −20` the rim hit the body at 16° of roll, before the bare head does
at 24°. At `−10` the helmet is behind the head shell in every direction:

| part | pitch+ | pitch− | roll+ | roll− | gap at home |
|---|---|---|---|---|---|
| bare head + neck plate | 24.0° | 39.9° | 30.1° | 26.4° | 8.59 mm |
| helmet as built | >45° | >45° | 32.8° | 32.7° | 24.5 mm |

**The helmet needs support in either orientation** — that is measured, not a
guess. Rim up (dome on the bed) flags 9290 mm², 15.8 % of its area, on the
outer shoulder between z = −47 and −39; rim down flags 11 096 mm², 18.9 %, on
the underside of the flat top. Rim up is still the better choice: those supports
are on the outside where they can be removed and sanded, whereas rim down puts
them inside a shell whose only opening is the rim. The antenna opening feathers
below 0.8 mm over ~1.4 % of the surface and comes out ragged.
`CAMERA_WINDOW` and `VENT` flags exist, both off, so the camera and mics are
covered as built.

## Body

Two things move independently: the **turning assembly** (`body_down` +
`body_top` + the Stewart plate + speaker + head, all on the `yaw_body` hinge) and
the **static base** (`body_foot` + `body_turning`, welded to the world). The names
are misleading: `body_turning_3dprint` does not turn.

| group | z span | max radius |
|---|---|---|
| static base | −0.2 … 36.3 | 63.00 (at z 8.5–14.8), then ≤51.5 up to z 36.3 |
| turning assembly | 15.8 … 184.8 | **82.21 at z 66.9** |
| head at home | 146.1 … 248.6 | 77.50 |
| head over ±24° tilt | ≥140.4 | 79.72 |

Circumscribed radius of the turning assembly, per 5 mm band — full table in
`reference/body_swept_profile.csv`:

| z | 15 | 25 | 35 | 45 | 55 | **67** | 75 | 85 | 95 | 105 | 125 | 145 | 165 | 180 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| r | 73.9 | 77.3 | 80.1 | 81.3 | 82.1 | **82.2** | 81.8 | 81.2 | 81.3 | 78.0 | 78.5 | 75.1 | 70.8 | 63.8 |

**The top edge is a saddle, not a flat cut.** Per azimuth, measured from
`body_rotating.stl` (0° = front):

| az | 0 | 30 | 45 | 60 | 75 | 90 | 120 | 150 | 180 |
|---|---|---|---|---|---|---|---|---|---|
| top edge z | 184.7 | 181.8 | 174.8 | 158.3 | 138.3 | 140.3 | 153.4 | 164.3 | 167.6 |

High at the front, scooped down to 136.9 at the sides where the head swings,
back up to 167.6 at the rear. Full table as `BODY_TOP_Z` in `body-outline.scad`.
Any skin cut off flat floats above the body at the side scoops — a flat rim at
z = 158 stands 21 mm proud there.

A barrel: widest at z ≈ 67, tapering to 73.9 at the bottom skirt and 63.8 at the
neck. It is *nearly* but not quite a solid of revolution — in the one band where
all 72 azimuth bins see the outer skin cleanly (z 65–70) the radius runs
76.17 … 82.21, so about 6 mm out of round. The upstream visual meshes are
decimated and perforated, so per-azimuth minima elsewhere are unreliable; fit a
tight skin against `reference/body_rotating.stl` directly rather than against a
primitive, the way the head was fitted.

### body-skin — variant A, tight, turns with the body

| | |
|---|---|
| shape | the real outline from `body-outline.scad`, not a primitive |
| gap / wall | 0.40 / 0.60 mm |
| bottom rim | z 18.75, above the ~17 mm base, so the power jack needs no cutout |
| top edge | follows the body's own saddle: 183.7 at the front, 135.9 at the side scoops, 166.6 at the back |
| pieces | two halves, split on x = 0, seam down the left and right sides |
| joint | four seam ears at z 45 and 135, teardrop 2.2 mm bore, M2 × 16 + nut |
| mass | 43 cm³, 53 g PLA for both halves |

This skin turns with the body, so it can match the top edge contour exactly —
`TOP_TRIM` sets how far below it stops, default 1.0 mm. That also removes the
head-clearance problem instead of trading against it: the body's side scoops
exist precisely where the head's skirt swings widest, so following them is
automatically clear. Verified 0 intersections with the head and helmet over ±24°
of tilt even though the front of the skin now reaches z = 183.7, where a flat
top had to stop at 155.

- **Cannot be one piece.** The barrel bulges to 82.2 at z 67 and is narrower at
  both ends, so nothing rigid slides on from either direction.
- Clears the static base by 21 mm radially.
- "Tight" means 0.40 mm at the body's high spots; median standoff across the
  surface is ~2.8 mm and p95 ~5.7 mm, because the outline is a per-cell maximum
  over a 2.5 mm × 5° grid and the body has recesses and grilles.
- Inertia, not mass: 53 g at r ≈ 78 is about 3.2e−4 kg·m² about the yaw axis
  against `body_down`'s modelled 2.54e−3, so roughly **+13 % yaw inertia**.

### body-shell — variant B, static, the robot sits inside it

| | |
|---|---|
| bore | follows `BODY_SWEPT_R` + 1.50 mm: 73.4 at the skirt, 83.7 at the bulge (z 67), 77.4 at the top |
| wall | 0.80 mm, 2.5 × 3 mm flange at the bottom, no top bead |
| extent | z 0 … 132.9 = `BODY_TOP_MIN − TOP_MARGIN` |
| pieces | two halves, split on x = 0 (see below) |
| joint | four seam ears at z 40 and 110, teardrop 2.2 mm bore, M2 × 16 + nut |
| envelope | 169 × 176 × 133 mm per half |
| mass | 61 cm³, 76 g PLA for both halves |

The profile up the Z axis follows the body — flared-in skirt, bulge at z = 67,
then in over the shoulder. The cross section has to stay circular at every
height, because the turning assembly spins inside it.

**A static shell cannot follow the top edge contour.** The saddle turns with the
body, so matching it would mean matching a moving edge. All this shell can do is
stop below the deepest point of the scoops — `BODY_TOP_MIN` = 136.9 — so that no
yaw angle leaves it standing proud of the body. Hence 132.9. If you want the top
contour followed, that is variant A; this is the price of the shell being static.

**Why it is two parts.** A one-piece shell has to come down past the head, so
its bore can never be narrower than the widest thing above it at any height —
that running maximum is `ENV_R`. The head is 151 mm wide and the helmet 163 mm;
the shoulder this shell hugs is 155 mm across at z = 133. The bore would have to
be narrower than the head exactly where the head must pass through it. `ENV_R`
runs 82.21 at the bottom to 81.58 at the top: **0.6 mm of tuck over the whole
height, i.e. a plain tube.** Splitting removes the constraint. Two options if you
want one piece:

- `SPLIT = false` — bore forced to `ENV_R`, and you get the tube.
- Take the head shells off the neck plate's four M2.5 pins first, drop the shell
  on, put them back. Untested against the real hardware.

Power cutout: 26 mm wide, full height to z = 20, then a 45° gable to an apex at
33 — open at the bottom, so the barrel jack and its cable pass under the shell
rather than through a hole. Measured on the rendered STL, the shallowest
downward-facing face anywhere near the notch is 56.9° from horizontal.

### Verified

`tools/check_clearances.py` sweeps the head over ±24° of tilt in both axes and
tests every part against every moving assembly. Current state:

| check | result |
|---|---|
| B vs turning assembly | 0 inside the wall, tightest bore margin +1.49 mm |
| B vs head, ±24° | 0 inside the wall (never reaches below z = 133) |
| B vs helmet, ±24° | 0 inside the wall |
| A vs static base | +21.01 mm radial clearance |
| A vs head, ±24° | 0 inside the wall |
| A vs helmet, ±24° | 0 inside the wall |

`tools/check_overhangs.py` flags downward-facing faces shallower than 45° from
horizontal, per part, in the print orientation. All four body halves pass with
0.6–0.7 mm² flagged (the teardrop apexes of the seam-ear bores). Both body parts
print upright with no support; the seam ears have 45° undersides and teardrop
bores for that reason.

**Not modelled:** the Stewart platform also translates the head, and none of
these checks include that. The tilt margins above are the only ones verified.
Yaw is not swept because B is a solid of revolution and A turns with the body.

### Open items for both

- **Speaker.** The `5w_speaker` dummy is a box at world `x −40…24.9`,
  `y ±26.5`, `z 66.1…100.9`, centred near the axis — the MJCF does not say which
  way it fires or where the body's own grille is. Find the grille on the physical
  robot before cutting; either skin will muffle it otherwise.
- **USB / data ports** are not identifiable from the visual meshes. Check the
  real base; only the power jack is accounted for.
- The `yaw_body` range is ±160°, not continuous, so a co-rotating skin does not
  need to survive unlimited winding — but a cable to it would still need a
  service loop.

## Provenance

Reference meshes come from
[pollen-robotics/reachy_mini](https://github.com/pollen-robotics/reachy_mini),
`src/reachy_mini/descriptions/reachy_mini/mjcf/assets/`. Upstream code is Apache
2.0; **hardware design files, which is what these STLs are, are CC BY-SA-NC**.
See `reference/upstream/ATTRIBUTION.md`.

Two caveats on the reference geometry itself:

- `head_front_3dprint`, `head_back_3dprint` and `body_top_3dprint` are each
  exactly 1 048 584 bytes / 20 970 triangles — decimated to a 1 MiB budget.
  Visibly faceted. Treat ±0.5 mm as the uncertainty floor on any fit.
- The real CAD is Onshape document `7836ed39be931c6ece17e007` (the id is in every
  upstream `.part` sidecar), but the public API returns 403 and there is no
  public `pollen-robotics` hardware repo, so the decimated visual meshes are the
  best available source.
