// VW ID. Buzz nose - support-free, two-colour, printed nose-down
//
// The nose points at the bed, the open rim goes against the car. In that
// orientation every down-facing surface has to stay within 45 deg of vertical,
// which bounds the whole part inside a 45 deg cone rising from the rim: from
// r = 110 the surface can only reach the axis after 110 mm of height. A smooth
// dome runs out of budget at 77.8 mm (see shape = "sphere"); a staircase of
// vertical risers and 45 deg flares spends the budget more slowly and reads as
// a much deeper object (shape = "steps").
//
// The flat tip prints against the bed and carries an inlay running from
// layer 0 to the cavity, for a second filament.
//
// Build the two-filament 3MF:
//   openscad -D 'part="body"' -o /tmp/body.stl vw-buzz-nose-flat.scad
//   openscad -D 'part="logo"' -o /tmp/logo.stl vw-buzz-nose-flat.scad
//   ./make-3mf.py /tmp/body.stl /tmp/logo.stl vw-buzz-nose-flat.3mf
//
// Slicer: the tip must be 100 % solid or the infill shows when lit. The bed
// side is the side you see, so an asymmetric symbol needs mirroring in X.

$fn = 128;

part       = "preview";   // "body" | "logo" | "preview"
shape      = "steps";     // "steps" | "sphere"
face       = "flat";      // relief on the tip: "flat" | "rings" | "hex" | "star"

radius     = 110;         // rim radius, against the car
height     = 60;          // how far the nose stands off the car
wall       = 1.0;         // shell thickness, perpendicular
lens       = 2.0;         // tip thickness = inlay depth
logo_width = 120;         // symbol width across the tip

steps      = 5;           // "steps": number of terraces
tip_r      = 70;          // "steps": flat tip radius

depth      = 2.0;         // relief cut into the tip
halo       = 3.0;         // flat margin kept around the inlay
margin     = 6.0;         // relief keeps this far from the tip edge
ring_pitch = 8.0;
hex_flats  = 9.0;
hex_pitch  = 11.0;
star_arms  = 24;
star_hub   = 30.0;

flare  = (radius - tip_r) / steps;          // radial gain per terrace
rise   = height / steps - flare;            // vertical riser per terrace
face_r = shape == "steps" ? tip_r : sqrt(radius * radius - height * height);

assert(shape != "sphere" || height <= radius / sqrt(2),
       "sphere: height above radius/sqrt(2) puts the outer wall past 45 deg");
assert(shape != "steps" || rise >= 0,
       "steps: height too low for this tip_r, the flares alone exceed it");
assert(face == "flat" || depth < lens,
       "relief deeper than the lens would break into the cavity");

seg = $fn / 4;

// ---------------------------------------------------------------- profile

// Right half of the outer surface, axis outwards, as a (r, z) path.
function sphere_path() =
    [for (i = [0 : seg]) let (a = asin(height / radius) * (1 - i / seg))
        [radius * cos(a), height - radius * sin(a)]];

function step_path() = concat(
    [[tip_r, 0]],
    [for (i = [0 : steps - 1], k = [0, 1])
        let (r0 = tip_r + i * flare, z0 = i * (rise + flare))
        k == 0 ? [r0, z0 + rise]                        // vertical riser
               : [r0 + flare, z0 + rise + flare]]);     // 45 deg flare

// Cross-section of the solid, mirrored across the axis so that insetting it
// pulls in from the outer surface only, and run past the rim so the inset
// leaves the rim open rather than capping it.
function section() =
    let (p = concat([[0, 0]],
                    shape == "steps" ? step_path() : sphere_path(),
                    [[radius, height + 2 * wall]]))
    concat(p, [for (i = [len(p) - 1 : -1 : 1]) [-p[i][0], p[i][1]]]);

module right_half() {
    intersection() {
        children();
        translate([0, -2 * radius]) square([2 * radius, 4 * radius]);
    }
}

module shell() {
    intersection() {
        difference() {
            rotate_extrude() right_half() polygon(section());
            intersection() {
                rotate_extrude() right_half() offset(delta = -wall) polygon(section());
                translate([0, 0, lens]) cylinder(h = 2 * height, r = 2 * radius);
            }
        }
        cylinder(h = height, r = 2 * radius);
    }
}

// ----------------------------------------------------------------- bat

// The 2011 "Batman equation", upper and lower halves, x in [-7, 7].
function bat_up(x) =
    let (ax = abs(x))
    ax >= 3    ? 3 * sqrt(max(0, 1 - ax * ax / 49)) :
    ax >= 1    ? 6 * sqrt(10) / 7 + (1.5 - 0.5 * ax)
                 - (6 * sqrt(10) / 14) * sqrt(max(0, 4 - (ax - 1) * (ax - 1))) :
    ax >= 0.75 ? 9 - 8 * ax :
    ax >= 0.5  ? 3 * ax + 0.75 :
                 2.25;

function bat_dn(x) =
    let (ax = abs(x))
    ax >= 4 ? -3 * sqrt(max(0, 1 - ax * ax / 49))
            : ax / 2 - (3 * sqrt(33) - 7) / 112 * ax * ax - 3
              + sqrt(max(0, 1 - (ax / 2 - 1) * (ax / 2 - 1)));

// Right half of each curve; the straight pieces only need their endpoints.
function bat_right_up() = concat(
    [[0, 2.25], [0.5, 2.25], [0.75, 3], [1, 1]],
    [for (i = [1 : 24]) let (x = 1 + 2 * i / 24) [x, bat_up(x)]],
    [for (i = [1 : 64]) let (x = 3 + 4 * i / 64) [x, bat_up(x)]]);

function bat_right_dn() = concat(
    [for (i = [0 : 32]) let (x = 7 - 3 * i / 32) [x, bat_dn(x)]],
    [for (i = [1 : 64]) let (x = 4 - 4 * i / 64) [x, bat_dn(x)]]);

function bat() =
    let (ru = bat_right_up(),
         rl = bat_right_dn(),
         up = concat([for (i = [len(ru) - 1 : -1 : 1]) [-ru[i][0], ru[i][1]]], ru),
         dn = concat(rl, [for (i = [len(rl) - 2 : -1 : 0]) [-rl[i][0], rl[i][1]]]))
    concat(up, [for (i = [1 : len(dn) - 2]) dn[i]]);

bat_scale  = logo_width / (2 * max([for (p = bat()) abs(p[0])]));
bat_height = bat_scale * (max([for (p = bat()) p[1]]) - min([for (p = bat()) p[1]]));

assert(norm([logo_width, bat_height]) / 2 + halo <= face_r,
       "symbol does not fit on the tip: raise tip_r or lower logo_width");

module symbol_2d() {
    pts  = bat();
    ymid = (max([for (p = pts) p[1]]) + min([for (p = pts) p[1]])) / 2;
    translate([0, -bat_scale * ymid]) scale(bat_scale) polygon(pts);
}

module inlay() {
    linear_extrude(lens) symbol_2d();
}

// ---------------------------------------------------------------- relief
//
// Optional detail on the flat tip. Same rule as the body: V-grooves (flank =
// depth = half width) and vertical-walled pockets only.

module ring_grooves() {
    // start a full pitch out: a groove touching the axis pinches to a
    // non-manifold point
    for (r0 = [ring_pitch : ring_pitch : face_r - margin])
        rotate_extrude()
            polygon([[r0 - depth, 0], [r0 + depth, 0], [r0, depth]]);
}

module hex_pockets() {
    n = ceil(face_r / hex_pitch) + 1;
    for (i = [-n : n], j = [-n : n]) {
        x = hex_pitch * (i + j / 2);
        y = hex_pitch * j * sqrt(3) / 2;
        if (norm([x, y]) < face_r)
            translate([x, y, 0])
                cylinder(h = depth, r = hex_flats / sqrt(3), $fn = 6);
    }
}

// A box turned 45 deg about its own axis leaves a 45 deg V above z = 0.
module star_grooves() {
    w = depth * sqrt(2);
    for (a = [0 : 360 / star_arms : 359.9])
        rotate([0, 0, a])
            translate([star_hub + face_r / 2, 0, 0])
                rotate([45, 0, 0]) cube([face_r, w, w], center = true);
}

module relief() {
    difference() {
        intersection() {
            if (face == "rings")     ring_grooves();
            else if (face == "hex")  hex_pockets();
            else if (face == "star") star_grooves();
            cylinder(h = depth, r = face_r - margin);
        }
        linear_extrude(depth) offset(r = halo) symbol_2d();
    }
}

// ---------------------------------------------------------------- parts

module body() {
    difference() {
        shell();
        inlay();
        if (face != "flat") relief();
    }
}

echo(str(shape, ": height ", height, " mm, tip dia ", 2 * face_r,
         " mm, riser ", rise, " mm, flare ", flare, " mm"));

if (part == "body")      body();
else if (part == "logo") inlay();
else {
    color("Yellow")   body();
    color("DimGray")  inlay();
}
