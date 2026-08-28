# Keycaps

Cherry MX / Kailh BOX compatible keycaps. `keycap.scad` is the reference cap — a
flat slab with the maximum practical top area. Everything else derives from it.

| file | what |
|---|---|
| `keycap.scad` | parametric flat cap + cross socket + switch mock (preview only) |
| `fit-test.scad` | 8 socket pucks: 2 mounts × 4 tolerances — good for checking boss *shape*, not tolerance |
| `cap-fit-test.scad` | 5 whole caps at different tolerances — **this is the one that calibrates the fit** |
| `app-caps.scad` | skirtless 18 × 18 clear caps with a filled black logo (Plex / YouTube / Chrome) |
| `logos/` | 24 × 24 logo SVGs + the script that generates them |
| `make-3mf.py` | packs body + legend into one multi-filament 3MF |
| `keycap-1u-blank.stl` | 1u blank at the defaults below |
| `fit-test.stl`, `cap-fit-test.stl` | the fit tests |
| `{plex,youtube,chrome,keypad}.3mf` | the app caps — one file each, filaments assigned |

```
openscad -o keycap-1u-blank.stl keycap.scad
openscad -D 'mount="mx"' -o mx-only.stl keycap.scad
openscad -D 'legend="A"' -D 'part="body"'   -o esc-body.stl   keycap.scad
openscad -D 'legend="A"' -D 'part="legend"' -o esc-legend.stl keycap.scad
openscad -D 'part="preview"' keycap.scad     # cap seated on a mock switch, in the GUI
```

## Mount: MX and Kailh BOX

Two differences, and only one of them is free.

**The boss shape (free).** BOX switches put the cross inside a cylindrical
shroud, ~7.4 mm across with a ~6 mm bore. The usual MX cap boss is a 7.2 × 5.5
rectangle — it lands on that shroud and the cap never seats. A **round d5.4
boss** drops into the BOX shroud *and* into the MX housing mouth, and it is the
Signature Plastics / PMK standard cap mount (d5.512) anyway. No downside beyond
slightly less material around the socket.

**The arm thickness (not free).** BOX cross arms are thicker than MX:

| | X arm | Y arm |
|---|---|---|
| Cherry MX, measured | 1.25–1.27 | 1.07–1.09 |
| Kailh BOX, spec | 1.32 ±0.02 | 1.10 ±0.02 |

A socket cut for MX splits on a BOX switch (this is the known cause of cracked
GMK stems). A socket cut for BOX has ~0.08 mm of play on MX. There is no size
that is tight on both.

```
mount = "box"   default. Socket +0.07 / +0.03. Fits both; snug on BOX, MX has play.
mount = "mx"    Cherry only.
```

On BOX the cap ends up resting on the shroud rim rather than the cross tip — the
shroud is 4.20 tall and the cross 4.00, so the cap sits 0.2 mm high. Harmless,
and the rim is a wider bearing surface than the cross.

## The measurements that matter

### Mount (fixed — do not change)

| dim | value | note |
|---|---|---|
| cross, X arm | 4.03 long | Cherry spec is "cross 4.1 +0.05 wide, arms 1.17 ±0.02"; the per-tine split is KeyV2's |
| cross, Y arm | 4.23 long | the cross is *not* symmetric |
| arm thickness | see table above | mount-dependent — the whole fit question |
| cross height | 4.00 above the housing | BOX shroud is 4.20 |
| socket depth (`stem_throw`) | 4.0 | blind hole, floor = underside of the roof |
| stem boss | round, d5.4 | fits the MX mouth and the BOX shroud bore |
| travel | 4.0 | on MX the boss descends into the housing mouth |

### Switch / plate

| dim | value |
|---|---|
| key pitch | 19.05 (0.75") |
| top housing | 15.6 × 15.6 |
| housing top face above plate | 6.2 (11.20 body − 5.00 below-plate section) |
| plate cutout | 14.0 × 14.0 (switch body 13.95) |

### Cap defaults

| param | default | why |
|---|---|---|
| `cap_w` | `19.05·u − 0.85` = 18.2 | 0.85 total gap to the neighbour. 0.65 is the tightest that still clears print swell. |
| `cap_h` | 6.0 | floor is `roof + stem_throw` = 5.5; ceiling is ~7.7 before the skirt hits the plate |
| `roof` | 1.5 | top wall — must exceed `legend_depth` |
| `wall` | 1.0 | gives a 16.2 mm cavity = 0.3/side over the 15.6 housing |
| `corner_r` | 1.2 | plan-view corner |
| `top_chamfer` | 0.5 | 45° break on the top edge; also cancels elephant foot when printed face-down |
| `socket_slop` | −0.05 | **the number you tune** — grows the cross socket |
| `skirtless_slop` | 0.10 | added to `socket_slop` when `skirt = false` |

### Why it is built this way

```
                cap_w = 18.2
        +==========================+   top face, flat, chamfered edge
        |          roof 1.5        |
        +---+------------------+---+
        |   |   cross socket   |   |   round boss d5.4, 4.0 long,
   wall |   |   4.0 deep       |   |   hangs from the roof
   1.0  |   +------------------+   |
        +--+                   +---+   rim  <- 0.2 BELOW the housing top
     - - - | - - - - - - - - - | - - -      at rest, 4.2 below when pressed
           |     housing       |
           |     15.6 sq       |
        ---+-------------------+---     plate
```

Three consequences, and they are what make a *flat* cap different from a normal one:

1. **The skirt swallows the housing.** A 6 mm cap sits with its rim below the top
   of the switch, so the cavity has to be wider than 15.6 mm the whole way. That
   caps `wall` at ~1.1 mm.
2. **No internal ribs.** Any rib bridging boss to wall would hit the housing
   ~2 mm before the switch bottoms out. The roof alone carries the stem.
3. **On MX the boss goes into the switch.** At full travel it is ~3.8 mm inside
   the housing mouth — same as a factory cap. On BOX it stays in the shroud,
   which descends with the slider, so nothing moves relative to the cap.

### Printing

Upside down, top face on the plate. No supports, no overhangs, no bridging, and
the legend face picks up the plate texture.

- 0.2 mm layers, 4 walls, 25 % infill (the cap is nearly all perimeter anyway)
- two-colour legends: export `part="body"` and `part="legend"`, import both STLs
  into Bambu Studio as **one object with two parts**, assign filaments
- the letter inlay is only `legend_depth` = 0.8 mm deep, so a colour change is a
  first-layers swap if you would rather do it single-material

## Getting the fit right

1. `openscad -o fit-test.stl fit-test.scad`, print it (~20 min).
   Pucks are labelled `M00…M15` (MX arms) and `B00…B15` (BOX arms); the number is
   `socket_slop` in hundredths.
2. Push each puck onto **both** switch types:
   - falls off or rotates → too loose
   - snaps on, holds, comes off with a firm pull → correct
   - needs real force, or the boss splits → too tight
3. First check that any `B**` puck seats *fully* on a BOX switch — it must drop
   into the shroud, not perch on it. That validates the round boss.
4. Pick the `B**` that is right on BOX, then check that same puck on MX. If it is
   unusably loose there, keep `mount="box"` for BOX boards and print Cherry boards
   with `mount="mx"` at the best `M**`.
5. Put the winner in `socket_slop` (and `mount`) in `keycap.scad`.
6. Print one cap, mount it, **press it fully** — you should feel the switch bottom
   out, not the cap. If travel feels short the cap is bottoming on the housing:
   lower `wall` or shorten `cap_h`.

### Calibration log

| round | geometry | result |
|---|---|---|
| 1 | rectangular 7.2 × 5.5 boss, MX arms only | 0.10 was the only value with any grip, 0.15+ fell off, nothing fit BOX — prompted the round boss |
| 2 | round d5.4 boss, MX + BOX arms | M15 and B10 both hold and both pull off without excessive force; M15 noticeably tighter, B10 slightly looser. B pucks seat fully into the BOX shroud (round boss confirmed) and show no wobble on MX. |
| 3 | first real cap at B10 | Falls off by itself. Socket geometry in the STL is exactly B10 (measured: 1.353 / 1.213, boss d5.400), so the puck result did not transfer — see below. |
| 4 | whole caps, slop 0.10 / 0.05 / 0.00 / −0.05 + a skirtless control | **−0.05 is the fit.** 0.00 holds but looser; the skirtless control at 0.10 matched skirted 0.00, so a skirtless cap prints ~0.10 tighter than a skirted one at the same nominal size. |

**Defaults after round 4:** `socket_slop = -0.05`, and `skirtless_slop = 0.10` is
added automatically when `skirt = false`, so both shapes land on the same real
fit (skirted socket 1.303 / 1.163, skirtless 1.337 / 1.197 — both verified in the
exported geometry). At these numbers the model no longer describes the stem, it
compensates the printer: recalibrate after a nozzle, filament or profile change.

**Pucks over-report tightness.** Above the 1.5 mm plate a fit-test puck has
nothing on its layers except the boss, so the tower prints hot and the slot comes
out undersized — tight. In a real cap the boss shares each layer with an 18 mm
perimeter, prints at true size, and the same socket is far looser. Calibrate on
whole caps (`cap-fit-test.scad`), not pucks. The puck test is still the right
tool for one thing: checking that a boss *shape* seats in a given switch.

Defaults are **B10** — `mount="box"`, `socket_slop=0.10`. M15 is not a universal
option: its X-arm socket is 1.30 against a BOX arm of 1.32–1.34, so it interferes
by 0.02–0.04 mm. Use `mount="mx"` at `socket_slop=0.15` for Cherry-only boards
where the extra grip is worth a second variant.

Socket thickness for reference: M15 = 1.30 / 1.20, B10 = 1.353 / 1.213.

## App caps (clear PLA + black logo)

`app-caps.scad` — the first real caps. Skirtless: an 18 × 18 × 2 plate on a bare
boss, like the fit-test pucks, so the switch shows through the clear plastic.

`app` = `plex` | `youtube` | `chrome` | `keypad` (a 3 × 3 grid of squares, the
generic "keys" mark — chunkiest of the keyboard-ish glyphs, 1.6 mm clear gaps).

Ship as one 3MF per cap, both volumes inside, filaments already assigned:

```
openscad -D 'app="plex"' -D 'part="body"'   -o plex-body.stl   app-caps.scad
openscad -D 'app="plex"' -D 'part="legend"' -o plex-legend.stl app-caps.scad
python3 make-3mf.py plex.3mf plex-body.stl:1 plex-legend.stl:2
rm plex-body.stl plex-legend.stl
```

- filament 1 = body (clear PLA), filament 2 = legend (black), 0.8 mm deep and
  flush with the top face — filled, not engraved.
- the 3MF is emitted **pre-flipped** (top face on the bed) and centred at
  128, 128, so it opens in the print orientation with nothing to rotate.
- a filled logo cannot be one mesh: the black has to exist as its own volume.
  What the 3MF removes is the two-loose-files dance, not the two volumes. It is
  still a single printed object.
- logo is 13 mm on an 18 mm cap; thinnest clear gap inside the Chrome mark is
  0.80 mm, so nothing needs a smaller nozzle.
- `skirt = false` in `keycap.scad` gives this shape for any cap. It does not
  change how flat the cap is — the roof still sits 4 mm above the switch, since
  the socket depth sets that. It only removes the walls.
- with no skirt the plate is carried by the boss alone, so a hard corner press
  rocks it slightly, the same as the pucks.

### Logos

`logos/extract-glyphs.py` pulls the marks out of a Nerd Font (Material Design
Icons for Plex and YouTube, Font Awesome for Chrome) and writes 24 × 24 SVGs.

Do **not** substitute simple-icons SVGs: OpenSCAD 2021.01 imports their path data
with inverted fills — the YouTube mark comes in as just the play triangle, and
the Chrome mark as thin outlines. Font glyph outlines import correctly. The Plex
glyph is a chevron knocked out of a tile, so the script drops the outer contour
to leave a positive mark like the other two.

To add another app: find the glyph's codepoint, add it to `GLYPHS` in the script,
rerun it, and add the name to the `assert` in `app-caps.scad`.

## Deriving new caps

```openscad
use <keycap.scad>;

union() {
  keycap_cap();                        // shell + stem, no legend
  translate([0, 0, 6.0]) my_model();   // cap_h = 6.0
}
```

`keycap_cap()`, `keycap_body()`, `keycap_legend()`, `stem(od, slop, arm)` and
`switch_mock()` are all callable from other files. Note `use <>` does not carry
parameters across — pass values explicitly, or `include <>` and set `part="none"`
(that is what `fit-test.scad` does).

Anything sitting proud of the top face breaks the print-upside-down trick. For
sculpted tops, either print the cap upright with supports inside the cavity, or
split the model: flat cap printed face-down + the sculpt printed separately and
glued to the top.

Sources: [Deskthority — Keycap mount](https://deskthority.net/wiki/Keycap_mount),
[KeyV2](https://github.com/rsheldiii/KeyV2),
[KeebTalk — Kailh BOX stem measurements](https://www.keebtalk.com/t/kailh-box-switch-stem-measurements-and-possible-problems/2926),
[Kailh PG1511F datasheet (KH-PS2206-11)](https://cdn.shopify.com/s/files/1/0657/6075/5954/files/SPEC-CPG1511F01S138_Kailh_Box_Cream_Pro_Switch.pdf).
