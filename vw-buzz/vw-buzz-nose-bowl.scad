// VW ID. Buzz nose - flattened dome, printed open side down
//
// An oblate half-spheroid: rim_r across, height tall. Flattening makes the
// overhangs worse, not better -- the local angle off vertical is
//
//     theta(z) = atan( (rim_r/height) * s / sqrt(1 - s^2) ),  s = z/height
//
// so the (rim_r/height) factor scales the whole dome steeper. This is printed
// rather than supported, by giving the slicer a wall it can corbel with:
//
//   wall = walls * extrusion_width, exactly, so the slicer lays n full
//   perimeters and no gap fill. A layer's band shifts inward by
//   layer * tan(theta); as long as that stays under (n - 0.5) * ew the band
//   still lands on the band below, which gives
//
//     theta_max = atan( (walls - 0.5) * ew / layer )
//
//   Raising walls or dropping layer both buy angle. See the echo below for
//   where this dome runs out and what has to close by bridging.
//
// The inlay is the bat prism intersected with the shell, so it is a curved
// patch of full wall thickness and follows the dome.
//
// Build the two-filament 3MF:
//   openscad -D 'part="body"' -o /tmp/body.stl vw-buzz-nose-bowl.scad
//   openscad -D 'part="logo"' -o /tmp/logo.stl vw-buzz-nose-bowl.scad
//   ./make-3mf.py /tmp/body.stl /tmp/logo.stl vw-buzz-nose-bowl.3mf

$fn = 192;

part       = "preview";   // "body" | "logo" | "preview"

rim_r      = 110;         // rim radius, sits against the car
height     = 60;          // dome height; rim_r would make it a hemisphere
walls      = 4;           // perimeters the slicer must lay
ew         = 0.42;        // extrusion width
layer      = 0.10;        // planned layer height over the top, for the report
logo_width = 120;         // symbol width, measured in projection

wall = walls * ew;
seg  = $fn / 2;

// ------------------------------------------------------------- printability

// Radius at which a given overhang angle is reached.
function radius_at(t) = let (k = t * height / rim_r) rim_r / sqrt(1 + k * k);

t_max = (walls - 0.5) * ew / layer;

echo(str("dome ", 2 * rim_r, " x ", height, " mm, wall ", wall, " mm (",
         walls, " x ", ew, ")"));
echo(str("free to 55 deg out to r = ", radius_at(tan(55)),
         " mm; corbel limit ", atan(t_max), " deg at ", layer,
         " mm layers -> unsupported cap dia ", 2 * radius_at(t_max), " mm"));
echo(str("inner surface closes at z = ", height - wall,
         ", leaving a solid cap dia ",
         2 * rim_r * sqrt(1 - pow((height - wall) / height, 2))));

// -------------------------------------------------------------------- shell

// Right half of the outer surface, rim to apex, plus a skirt below z = 0 so
// that insetting the section leaves the rim open instead of flooring it.
function dome_path() = concat(
    [[rim_r, -2 * wall]],
    [for (i = [0 : seg]) let (t = 90 * i / seg)
        [rim_r * cos(t), height * sin(t)]]);

// Mirrored across the axis, so offset() pulls in from the dome surface only.
function section() =
    let (p = dome_path())
    concat(p, [for (i = [len(p) - 2 : -1 : 0]) [-p[i][0], p[i][1]]]);

module right_half() {
    intersection() {
        children();
        translate([0, -2 * rim_r]) square([2 * rim_r, 4 * rim_r]);
    }
}

module shell() {
    intersection() {
        difference() {
            rotate_extrude() right_half() polygon(section());
            rotate_extrude() right_half() offset(delta = -wall) polygon(section());
        }
        cylinder(h = height, r = 2 * rim_r);
    }
}

// ---------------------------------------------------------------------- bat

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

bat_scale = logo_width / (2 * max([for (p = bat()) abs(p[0])]));

module symbol_2d() {
    pts  = bat();
    ymid = (max([for (p = pts) p[1]]) + min([for (p = pts) p[1]])) / 2;
    translate([0, -bat_scale * ymid]) scale(bat_scale) polygon(pts);
}

// The bat swept straight down the dome axis, clipped to the shell: a curved
// patch of full wall thickness that reads undistorted head on.
module inlay() {
    intersection() {
        shell();
        translate([0, 0, -1]) linear_extrude(height + 2) symbol_2d();
    }
}

// ------------------------------------------------------------------- parts

module body() {
    difference() {
        shell();
        translate([0, 0, -1]) linear_extrude(height + 2) symbol_2d();
    }
}

if (part == "body")      body();
else if (part == "logo") inlay();
else {
    color("Yellow")  body();
    color("DimGray") inlay();
}
