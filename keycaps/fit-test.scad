// Socket fit test  --  print this before any real keycap.
//
// Round 2. Round 1 (rectangular 7.2 x 5.5 boss, MX arms) landed on 0.10 being
// the only value with grip, and did not fit Kailh BOX at all. This round tests
// the round d5.4 boss on both mounts:
//
//   M** = MX arm thicknesses      (1.25 / 1.15)
//   B** = BOX arm thicknesses     (1.32 / 1.18)  <- also meant to fit MX
//   **  = socket_slop in hundredths
//
// Print exactly like a keycap: labelled face DOWN on the plate, no supports.
//
// Push each puck onto BOTH switch types:
//   falls off / rotates          -> too loose
//   snaps on, holds, pulls off   -> correct
//   needs force / splits the boss-> too tight
//
// What we want to learn:
//   1. does the round boss now seat fully on a BOX switch (it must drop into
//      the shroud, not sit on top of it)
//   2. which B** is right on BOX, and whether that same B** is acceptable on MX
//   3. if no B** works on MX, which M** to use for Cherry-only boards
//
//   openscad -o fit-test.stl fit-test.scad

include <keycap.scad>;
part = "none";     // suppress keycap.scad's own render

$fn = 128;

slops   = [0.00, 0.05, 0.10, 0.15];
arms    = [["M", ARM_MX], ["B", ARM_BOX]];
puck    = 14;
gap     = 3;
label_d = 0.6;

module puck_one(s, a, tag) {
  difference() {
    union() {
      translate([0, 0, stem_throw])
        linear_extrude(roof)
          offset(r = 1.5) square([puck - 3, puck - 3], center = true);
      stem(stem_od, s, a);
    }
    translate([0, 0, stem_throw + roof - label_d])
      linear_extrude(label_d + 0.01)
        text(str(tag, s < 0.1 ? "0" : "", round(s * 100)),
             size = 3.6, font = "Liberation Sans:style=Bold",
             halign = "center", valign = "center");
  }
}

for (r = [0 : len(arms) - 1])
  for (c = [0 : len(slops) - 1])
    translate([c * (puck + gap) - (len(slops) - 1) * (puck + gap) / 2,
               r * (puck + gap) - (len(arms) - 1) * (puck + gap) / 2, 0])
      puck_one(slops[c], arms[r][1], arms[r][0]);
