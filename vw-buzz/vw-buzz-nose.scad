// VW ID. Buzz nose dome
// Hemispherical cap that presses over the front emblem.
// Geometry reconstructed from vw-buzz-nose.stl: R = 110 mm outside
// (220 mm diameter, 110 mm tall), flat face down, 128 facets around.

$fn = 128;

radius = 110;    // outer radius
wall   = 1.0;    // shell thickness; >= radius gives a solid dome
                 // constant radial thickness -> constant light path when backlit

seg = $fn / 4;   // profile segments over the 90 deg arc

// Quarter-circle profile, from the equator up to the pole.
function arc(r, from, to) = [
    for (i = [0 : seg]) let (a = from + (to - from) * i / seg)
        [r * cos(a), r * sin(a)]
];

module nose_dome(r = radius, t = wall) {
    rotate_extrude()
        polygon(t >= r
            ? concat(arc(r, 0, 90), [[0, 0]])
            : concat(arc(r, 0, 90), arc(r - t, 90, 0)));
}

nose_dome();
