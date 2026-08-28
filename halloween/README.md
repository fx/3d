# Spider web

A 600 x 600 mm flat spider web (after `web.png`), split into nine 200 mm tiles
that fit an X1C plate with room to spare. Everything is **2.4 mm tall**,
seams included.

| file | size |
| --- | --- |
| `spider-web-r{row}c{col}.stl` | ≤ 208.5 x 208.5 x 2.4 mm |

`r0c0` is the bottom-left tile, `r2c2` the top-right. Total ≈ 137 cm³ of
filament (~170 g PLA).

## Joints

Roughly every 34 mm along a seam, a thread that crosses it steeply enough swells
into a **spindle** — a taper that runs *along* the thread and dies back into it
at both ends, so it reads as a thickening of the web rather than as a pad stuck
on top of one. That swelling is the joint:

- the left/lower tile grows a **tongue** across the seam, half the plate height,
  carrying a **peg** that rises to full height
- the right/upper tile is hollowed to its **upper half** there, with a matching
  hole

Threads running nearly parallel to a seam are skipped — their swelling would not
reach far enough across to hold a peg. Each tile pair ends up with 2–4 joints.

So tiles are laid down and simply **dropped onto** their neighbour — nothing has
to flex — and once seated the pegs lock them in the plane. Assemble in reading
order (`r0c0`, `r0c1`, `r0c2`, `r1c0`, …); every tile is male towards +x/+y and
female towards -x/-y, so a tile always drops onto ones already placed. A dab of
glue in the sockets makes it permanent; without it the web still holds itself
flat but the tiles can be lifted apart.

Fit clearance is 0.25 mm in plane. `./build.py --check` proves neighbouring
tiles touch only on the seam plane and never overlap.

## Printing

Flat on the plate, no supports. Use a **brim** — the tiles are thin threads with
a small footprint and lift easily. The sockets bridge over a ~9 mm opening in the
top 1.2 mm; that underside is hidden once assembled.

## Building

```
./build.py            # export + clean all nine tiles
./build.py --check    # verify the joint clearance
```

`build.py` only runs OpenSCAD and then discards the splinters the tile cut
leaves behind — short thread ends that the seam isolates from the rest of their
tile and that would otherwise print as loose crumbs. A single tile straight out
of OpenSCAD, splinters included, is:

```
openscad -o spider-web-r0c0.stl -D TI=0 -D TJ=0 spider-web.scad
```

`spider-web.scad` with no arguments renders the whole assembled web.

The web itself is parametric — `WEB_SIZE`, `TILES`, `PLATE_H`, `SPOKES`,
`RINGS` and `SEED` at the top of the file. `SEED` reshuffles the thread jitter
for a different but equally organic web.
